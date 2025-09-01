import 'dart:async';
import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:openidconnect/openidconnect.dart';
import 'package:app/src/secure_store.dart';
import 'package:app/src/auth/save_auth_in_secure_store.dart';
import 'package:app/src/auth/get_token.dart';
import 'package:app/components/notifier/user_manager_notifier.dart';
import 'package:app/src/db/database_service.dart';
import 'package:app/src/auth/validate_jwt.dart';
import 'package:provider/provider.dart';
import 'package:url_launcher/url_launcher.dart';

import '../backend_service_page.dart';

class OIDCWebAuth {
  OIDCWebAuth._();
  static final OIDCWebAuth _instance = OIDCWebAuth._();
  factory OIDCWebAuth() => _instance;
  static OIDCWebAuth get instance => _instance;

  final databaseService = DatabaseService();

  bool _isInitialized = false;
  bool _isInitializing = false;
  String? _currentAttemptId;

  bool get isInitialized => _isInitialized;
  bool get isInitializing => _isInitializing;

  OpenIdConnectClient? _client;
  OpenIdConfiguration? _conf;
  String? _issuer;
  String? _clientId;
  Timer? _refreshTimer;

  Future<void> persistFromIdentity(OpenIdIdentity id) async {
    final groups = await fetchGroupIdsInternal(id.accessToken);
    final mapped = mapIdentity(id, groupIds: groups);
    await save(mapped);
    scheduleRefresh(id.expiresAt);

    await SecureStore.write(key: 'idToken', value: id.idToken);
  }

  Future<void> persistFromAuthResponse(AuthorizationResponse  id) async {
    final groups = await fetchGroupIdsInternal(id.accessToken);
    final mapped = mapAuthResponse(id, groupIds: groups);
    await save(mapped);
    scheduleRefresh(id.expiresAt);

    await SecureStore.write(key: 'idToken', value: id.idToken);
  }

  Future<void> init({required String issuer, required String clientId}) async {
    if (!kIsWeb) return;
    final attemptId = DateTime.now().millisecondsSinceEpoch.toString();
    _currentAttemptId = attemptId;

    _issuer = issuer;
    _clientId = clientId;

    if (_isInitialized) return;

    if (_isInitializing) {
      while (_isInitializing) {
        if (_currentAttemptId != attemptId) return;
        await Future.delayed(const Duration(milliseconds: 50));
      }
      if (_isInitialized) return;
      throw Exception('OIDCWebAuth initialization failed.');
    }

    _isInitializing = true;

    final discoveryUrl = issuer.endsWith('/')
        ? '$issuer.well-known/openid-configuration'
        : '$issuer/.well-known/openid-configuration';
    final redirect = '${Uri.base.origin}/callback.html';

    try {
      _conf = await OpenIdConnect.getConfiguration(discoveryUrl);

      final prc = await OpenIdConnect.processStartup(
        clientId: clientId,
        redirectUrl: redirect,
        scopes: const ['openid', 'profile', 'email'],
        configuration: _conf!,
      );

      if (_currentAttemptId != attemptId) return;

      if (prc != null && prc.accessToken.isNotEmpty) {
        await persistFromAuthResponse(prc);
        return;
      }

      // Nur für interaktiven Login
      _client ??= await OpenIdConnectClient.create(
        discoveryDocumentUrl: discoveryUrl,
        clientId: clientId,
        redirectUrl: redirect,
        autoRefresh: false,
        webUseRefreshTokens: true,
        scopes: const ['openid', 'profile', 'email'],
      );

      if (_currentAttemptId != attemptId) return;

      _isInitialized = true;
    } catch (e) {
      _isInitialized = false;
      rethrow;
    } finally {
      _isInitializing = false;
    }
  }

  Future<void> login(BuildContext context) async {
    if (!_isInitialized) {
      if (_issuer == null || _clientId == null) {
        throw StateError('no issuer and clientId.');
      }
      await init(issuer: _issuer!, clientId: _clientId!);
    }

    final already = await isLoggedIn();
    if (already) return;

    if (_client == null) {
      throw StateError('No client.');
    }

    final id = await _client!.loginInteractive(
      context: context,
      title: 'Login',
      useWebPopup: false,
    );

    await persistFromIdentity(id);
  }

  Future<void> logout(BuildContext context) async {
    _refreshTimer?.cancel();
    _refreshTimer = null;

    try {
      final idToken = await SecureStore.read(key: 'idToken');
      String? endSessionEndpoint = _conf?.endSessionEndpoint;
      final postLogoutRedirect = Uri.base.origin;

      if (endSessionEndpoint != null && idToken != null && idToken.isNotEmpty) {
        final logoutUrl = Uri.parse(endSessionEndpoint).replace(queryParameters: {
          'id_token_hint': idToken,
          'post_logout_redirect_uri': postLogoutRedirect,
        });


        await launchUrl(logoutUrl, webOnlyWindowName: '_self');
      }
    }catch (_) {

    } finally{
      _isInitialized = false;
      _isInitializing = false;
      _currentAttemptId = null;
      _client = null;
      _conf = null;
      await databaseService.clearDatabase();
      await SecureStore.storage.deleteAll();

      final userManager = context.read<UserManager>();
      userManager.stopAutoRefresh();
      userManager.clearUserData();
    }

    if (context.mounted) {
      Navigator.of(context).pushAndRemoveUntil(
        MaterialPageRoute(builder: (_) => const BackendServicePage()),
            (_) => false,
      );
    }
  }


  Future<String?> ensureFreshAccessToken() async {
    final access  = await SecureStore.read(key: 'accessToken');
    final refresh = await SecureStore.read(key: 'refreshToken');

    if (access != null && access.isNotEmpty) {
      final exp = readExpJWT(access);
      if (exp != null) {
        final remaining = DateTime.fromMillisecondsSinceEpoch(exp * 1000, isUtc: true)
            .difference(DateTime.now().toUtc());
        if (remaining > const Duration(seconds: 60)) return access;
      } else {
        //-> refresh?
        return access;
      }
    }

    if (refresh == null || refresh.isEmpty) return null;

    final ok = await tryRefresh();
    if (!ok) return null;

    return await SecureStore.read(key: 'accessToken');
  }

  Future<bool> tryRefresh() async {
    try {
      final refresh = await SecureStore.read(key: 'refreshToken');
      if (refresh == null || refresh.isEmpty) return false;
      if (_conf == null || _clientId == null) return false;

      final tokenEndpoint = _conf!.tokenEndpoint;

      final body = <String, String>{
        'grant_type': 'refresh_token',
        'client_id': _clientId!,
        'refresh_token': refresh,
      };

      final res = await http.post(
        Uri.parse(tokenEndpoint),
        headers: {'Content-Type': 'application/x-www-form-urlencoded'},
        body: body,
      ).timeout(const Duration(seconds: 10));

      if (res.statusCode != 200) {
        return false;
      }

      final json = jsonDecode(res.body) as Map<String, dynamic>;
      final newAccess   = json['access_token']  as String?;
      final newRefresh  = (json['refresh_token'] as String?) ?? refresh;
      final expiresIn   = (json['expires_in'] as num?)?.toInt() ?? 0;

      if (newAccess == null || newAccess.isEmpty) return false;

      final expiresAt = DateTime.now().toUtc().add(Duration(seconds: expiresIn));

      await SecureStore.write(key: 'accessToken',  value: newAccess);
      await SecureStore.write(key: 'refreshToken', value: newRefresh);
      await SecureStore.write(key: 'expiresIn', value: expiresIn.toString());

      scheduleRefresh(expiresAt);
      return true;
    } catch (e) {
      return false;
    }
  }

  void scheduleRefresh(DateTime expiresAtUtc) {
    _refreshTimer?.cancel();
    final now = DateTime.now().toUtc();
    final delta = expiresAtUtc.difference(now) - const Duration(seconds: 60);
    final wait = delta.isNegative ? const Duration(seconds: 5) : delta;
    _refreshTimer = Timer(wait, () async {
      final ok = await tryRefresh();
      debugPrint('[OIDC] auto refreshed');
      if (!ok) debugPrint('[OIDC] auto refresh failed');
    });
  }

  Future<bool> isLoggedIn() async {
    final certsUrl = await SecureStore.read(key: 'certsUrl');

    final access = await SecureStore.read(key: 'accessToken');
    if (access != null && access.isNotEmpty && certsUrl != null) {
      final ok = await ValidateJwt.validateJwt(access, certsUrl);
      if (ok) return true;
    }

    final refresh = await SecureStore.read(key: 'refreshToken');
    if (refresh != null && refresh.isNotEmpty) {
      final ok = await ValidateJwt.validateJwtByTime(refresh);
      if (ok) return true;
    }
    return false;
  }

  Future<List> fetchGroupIdsInternal(String token) async {
    try {
      var groupUrl =
          '${(await SecureStore.read(key: "apiUrl"))!}/v1/user/groups';
      var groupResponse = await http.get(
        Uri.parse(groupUrl),
        headers: {'Authorization': 'Bearer $token'},
      ).timeout(const Duration(seconds: 5),
          onTimeout: () => http.Response('Error: Timeout', 408));
      if (groupResponse.statusCode == 200) {
        return jsonDecode(groupResponse.body) as List;
      } else {
        debugPrint(
            '[OIDC] groups ${groupResponse.statusCode}: ${groupResponse.body}');
      }
    } catch (e) {
      debugPrint('[OIDC] groups error: $e');
    }
    return const [];
  }

  Future<void> save(AccessToken t) async {
    await SaveAuthInSecureStore().call(t);
  }

  int? readExpJWT(String jwt) {
    try {
      final parts = jwt.split('.');
      if (parts.length < 2) return null;

      final payloadJson = utf8.decode(
        base64Url.decode(base64Url.normalize(parts[1])),
      );
      final payload = json.decode(payloadJson) as Map<String, dynamic>;
      final exp = payload['exp'];
      if (exp is int) return exp;
      if (exp is num) return exp.toInt();
      if (exp is String) return int.tryParse(exp);
    } catch (_) {}
    return null;
  }

  Map<String, dynamic>? readAccessJWT(String jwt) {
    try {
      final parts = jwt.split('.');
      if (parts.length < 2) return null;

      final payloadJson = utf8.decode(
        base64Url.decode(base64Url.normalize(parts[1])),
      );
      final payload = json.decode(payloadJson) as Map<String, dynamic>;
      return payload;
    } catch (_) {}
    return null;
  }

  AccessToken mapIdentity(OpenIdIdentity id, {List groupIds = const []}) {
    var a = readAccessJWT(id.accessToken);
    return AccessToken(
      accessToken: id.accessToken,
      expiresIn: id.expiresAt.difference(DateTime.now().toUtc()).inSeconds,
      refreshToken: id.refreshToken ?? '',
      refreshExpiresIn: 0,
      groupIds: groupIds,
      name: a?['name'] ?? '',
      preferred_username: a?['preferred_username'] ??'',
      given_name: a?['given_name'] ?? '',
      family_name: a?['family_name'] ?? '',
      email_verified: (a?['email_verified'] as bool?) ?? false,
      email: a?['email'] ?? '',
    );
  }

  AccessToken mapAuthResponse(AuthorizationResponse r, {List groupIds = const []}) {
    var a = readAccessJWT(r.accessToken);
    return AccessToken(
      accessToken: r.accessToken,
      expiresIn: r.expiresAt.difference(DateTime.now().toUtc()).inSeconds,
      refreshToken: r.refreshToken ?? '',
      refreshExpiresIn: 0,
      groupIds: groupIds,
      name: a?['name'] ?? '',
      preferred_username: a?['preferred_username'] ??'',
      given_name: a?['given_name'] ?? '',
      family_name: a?['family_name'] ?? '',
      email_verified: (a?['email_verified'] as bool?) ?? false,
      email: a?['email'] ?? '',
    );
  }
}
