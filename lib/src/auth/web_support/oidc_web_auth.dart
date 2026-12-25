import 'dart:async';
import 'dart:convert';
import 'package:app/components/app_logger.dart';
import 'package:app/src/auth/local_login_page.dart';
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
import 'package:app/src/e2ee/e2ee_device_registration.dart';
import 'package:app/src/error_reports/auth_error_report.dart';

import '../../e2ee/e2ee_lock_manager.dart';
import '../../e2ee/e2ee_manager.dart';
import '../../e2ee/e2ee_startup_coordinator.dart';

class OIDCWebAuth {
  OIDCWebAuth._();
  static final OIDCWebAuth _instance = OIDCWebAuth._();
  factory OIDCWebAuth() => _instance;
  static OIDCWebAuth get instance => _instance;

  static const _setupStillVaidInMs = 3 * 60 * 1000; // 3 minutes

  // The package requires this value but does not use it.
  static const _unusedEncryptionKey = '';

  final databaseService = DatabaseService();

  bool _isInitialized = false;
  bool _isInitializing = false;
  String? _currentAttemptId;

  bool get isInitialized => _isInitialized;
  bool get isInitializing => _isInitializing;

  OpenIdConnectClient? _client;
  OpenIdConnectClient? _setupClient;
  OpenIdConfiguration? _conf;
  String? _issuer;
  String? _clientId;
  Timer? _refreshTimer;

  Future<(bool setupActive, String? setupClientId)> readSetupState() async {
    final authProviderId = ((await SecureStore.read(key: "authProviderId")) ?? '').trim().toLowerCase();
    if (authProviderId.isNotEmpty && authProviderId != 'hiorg') {
      return (false, null);
    }
    final tsStr = await SecureStore.read(key: 'hiorgSetupInProgress');
    final ts = int.tryParse(tsStr ?? '');
    final active = ts != null &&
        (DateTime.now().millisecondsSinceEpoch - ts) < _setupStillVaidInMs;

    final cid = await SecureStore.read(key: 'hiorgSetupClientId');
    final setupCid = (cid != null && cid.isNotEmpty) ? cid : null;

    if (!active || setupCid == null) {
      await SecureStore.storage.delete(key: 'hiorgSetupInProgress');
      await SecureStore.storage.delete(key: 'hiorgSetupClientId');
      AppLogger.d('[OIDC] readSetupState: no active setup (active=$active, cid=$setupCid)');
      return (false, null);
    }
    AppLogger.d('[OIDC] readSetupState: setup active, clientId=$setupCid');
    return (true, setupCid);
  }

  // Stores the tokens of the login.
  Future<void> persistFromIdentity(OpenIdIdentity id) async {
    final mapped = mapIdentity(id, isHiOrg: await SecureStore.read(key: "authProviderId") == 'hiorg');
    await save(mapped);
    scheduleRefresh(id.expiresAt);

    await SecureStore.write(key: 'idToken', value: id.idToken);
  }

  Future<void> persistFromAuthResponse(AuthorizationResponse  id) async {
    final mapped = mapAuthResponse(id, isHiOrg: await SecureStore.read(key: "authProviderId") == 'hiorg');
    await save(mapped);
    scheduleRefresh(id.expiresAt);

    await SecureStore.write(key: 'idToken', value: id.idToken);
  }

  Future<void> init({required String issuer, required String clientId, BuildContext? context, bool initialHiOrgSetup = false}) async {
    if (!kIsWeb) return;

    if (initialHiOrgSetup) {
      if (context == null) {
        throw ArgumentError('context is required when initialHiOrgSetup is true');
      }
      await runHiOrgInitialSetupWeb(context: context, issuer: issuer, clientId: clientId);
      return;
    }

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

    try {
      _conf = await OpenIdConnect.getConfiguration(discoveryUrl);

      final isSetupReturn = Uri.base.queryParameters['hiorgSetup'] == '1';
      final (setupActive, setupClientId) = await readSetupState();
      final effectiveSetup = isSetupReturn;
      if (isSetupReturn && setupClientId == null) {
        throw StateError('Setup return without stored setupClientId');
      }

      final effectiveClientId =
      (isSetupReturn && setupClientId != null) ? setupClientId : clientId;

      _clientId = effectiveClientId;
      AppLogger.d('[OIDC] init: setupActive=$setupActive');

      final redirect = '${Uri.base.origin}/${effectiveSetup ? "callback_hiorg.html" : "callback.html"}';

      final scopes = effectiveSetup
          ? <String>['openid', 'personal:read']
          : <String>['openid', 'profile', 'email'];

      final prc = await OpenIdConnect.processStartup(
        clientId: effectiveClientId,
        redirectUrl: redirect,
        scopes: scopes,
        configuration: _conf!,
      );

      if (_currentAttemptId != attemptId) return;

      if (isSetupReturn && (prc == null || prc.accessToken.isEmpty)) {
        throw StateError('Setup return, but no auth response found (processStartup returned null).');
      }

      if (prc != null && prc.accessToken.isNotEmpty) {
        if (effectiveSetup) {
          await finalizeHiOrgSetupFromCallback(prc, discoveryUrl: discoveryUrl, redirect: redirect, clientId: effectiveClientId);
          return;
        }

        await persistFromAuthResponse(prc);
        return;
      }

      _client ??= await OpenIdConnectClient.create(
        discoveryDocumentUrl: discoveryUrl,
        clientId: effectiveClientId,
        redirectUrl: redirect,
        autoRefresh: false,
        webUseRefreshTokens: true,
        scopes: scopes,
        encryptionKey: _unusedEncryptionKey,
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

  Future<void> finalizeHiOrgSetupFromCallback(AuthorizationResponse prc, {
    required String discoveryUrl,
    required String redirect,
    required String clientId,
  }) async {
    var ok = false;
    try {
      AppLogger.d('[HIORG-SETUP] Finalizing HiOrg setup with callback data');
      final apiUrl = await SecureStore.read(key: "apiUrl");
      if (apiUrl == null || apiUrl.isEmpty) {
        throw StateError('Missing apiUrl for /v1/meta/connect');
      }

      final now = DateTime.now().toUtc();
      final expiresInSeconds = prc.expiresAt.isAfter(now)
          ? prc.expiresAt.difference(now).inSeconds
          : 0;

      final connectUrl = '$apiUrl/v1/meta/connect';
      final resp = await http.post(
        Uri.parse(connectUrl),
        headers: {
          'Authorization': 'Bearer ${prc.accessToken}',
          'Content-Type': 'application/json',
        },
        body: jsonEncode({
          'refreshToken': prc.refreshToken,
          'accessToken': prc.accessToken,
          'expiresInSeconds': expiresInSeconds,
        }),
      ).timeout(const Duration(seconds: 5));

      if (resp.statusCode == 200 || resp.statusCode == 201 || resp.statusCode == 409) {
        ok = true;
        return;
      }

      throw Exception('HiOrg setup connect failed: ${resp.statusCode} ${resp.body}');
    } finally {
      await SecureStore.storage.delete(key: 'hiorgSetupInProgress');
      await SecureStore.storage.delete(key: 'hiorgSetupClientId');

      await hardClearWebAuthState();

      final target = Uri.parse(Uri.base.origin).replace(
        path: '/',
        queryParameters: ok ? {'hiorgSetupDone': '1'} : {'hiorgSetupFailed': '1'},
      );
      await launchUrl(target, webOnlyWindowName: '_self');
    }
  }

  Future<void> hardClearWebAuthState() async {
    for (final k in [
      'accessToken','refreshToken','idToken','expiresIn','refreshExpiresIn',
      'groupIds','name','preferred_username','given_name','family_name','email_verified','email'
    ]) {
      try { await SecureStore.storage.delete(key: k); } catch (_) {}
    }
    _refreshTimer?.cancel();
    _refreshTimer = null;
    _isInitialized = false;
    _isInitializing = false;
    _currentAttemptId = null;
    _conf = null;
    _issuer = null;
    _clientId = null;

    try { await _setupClient?.clearIdentity(); } catch (_) {}
    _setupClient = null;
    _client = null;
    try { await OpenIdIdentity.clear(); } catch (_) {}
    try { await _client?.clearIdentity(); } catch (_) {}
    AppLogger.d('[HIORG-SETUP] HiOrgSetup cleaning: done');
  }

  Future<void> runHiOrgInitialSetupWeb({
    required BuildContext context,
    required String issuer,
    required String clientId,
  }) async {
    try {
      try { await _setupClient?.clearIdentity(); } catch (_) {}
      _setupClient = null;
      AppLogger.d('[HIORG-SETUP] Starting initial HiOrg setup flow');
      await SecureStore.write(
        key: 'hiorgSetupInProgress',
        value: DateTime.now().millisecondsSinceEpoch.toString(),
      );
      await SecureStore.write(key: 'hiorgSetupClientId', value: clientId);

      final discoveryUrl = issuer.endsWith('.well-known/openid-configuration')
          ? issuer
          : (issuer.endsWith('/') ? '$issuer.well-known/openid-configuration' : '$issuer/.well-known/openid-configuration');
      final redirect = '${Uri.base.origin}/callback_hiorg.html';
      AppLogger.d('[HIORG-SETUP] discoveryUrl=$discoveryUrl, redirect=$redirect');

      _setupClient = await OpenIdConnectClient.create(
        discoveryDocumentUrl: discoveryUrl,
        clientId: clientId,
        redirectUrl: redirect,
        autoRefresh: false,
        webUseRefreshTokens: true,
        scopes: ['openid', 'personal:read'],
        encryptionKey: _unusedEncryptionKey,
      );

      AppLogger.d('[HIORG-SETUP] Client created, starting interactive login');
      await _setupClient!.loginInteractive(
        context: context,
        title: 'HiOrg Setup',
        useWebPopup: false,
      );
      AppLogger.d('[HIORG-SETUP] loginInteractive completed');

    } catch (e) {
      AppLogger.e('[HIORG-SETUP] Error during setup: $e');
      final msg = e.toString();
      if (msg.contains('user_closed')) {
        return;
      }

      await SecureStore.storage.delete(key: 'hiorgSetupInProgress');
      await SecureStore.storage.delete(key: 'hiorgSetupClientId');
      rethrow;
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

  Future<void> _clearLocalLogoutState(BuildContext context) async {
    _isInitialized = false;
    _isInitializing = false;
    _currentAttemptId = null;
    _client = null;
    _setupClient = null;
    _conf = null;
    _issuer = null;
    _clientId = null;

    await databaseService.clearDatabase();

    try {
      E2EEStartupCoordinator.instance.reset(reason: 'logout');
      E2EEPeerLockManager.instance.clearAll();
      await E2EEManager().resetLocalState();
    } catch (e) {
      AppLogger.e('[E2EE] resetLocalState failed during web logout: $e');
    }

    await SecureStore.storage.deleteAll();

    final userManager = context.read<UserManager>();
    userManager.stopAutoRefresh();
    userManager.clearUserData();
  }

  Future<void> logout(BuildContext context) async {
    if (!kIsWeb) return;
    _refreshTimer?.cancel();
    _refreshTimer = null;
    final idToken = await SecureStore.read(key: 'idToken');
    String? endSessionEndpoint = _conf?.endSessionEndpoint;

    final provider = await SecureStore.read(key: "authProviderId") ?? '';
    final isHiOrg = provider.trim().toLowerCase() == 'hiorg';

    final postLogoutRedirect = isHiOrg ? '${Uri.base.origin}/?localLogin=1' : Uri.base.origin;

    final accessToken = await SecureStore.read(key: 'accessToken');
    final apiUrl = await SecureStore.read(key: 'apiUrl');

    if (accessToken != null && apiUrl != null) {
      await E2EEDeviceRegistration.deleteDeviceFromBackend();
    }

    await _clearLocalLogoutState(context);

    try {
      if (endSessionEndpoint != null && idToken != null && idToken.isNotEmpty) {
        final logoutUrl = Uri.parse(endSessionEndpoint).replace(queryParameters: {
          'id_token_hint': idToken,
          'post_logout_redirect_uri': postLogoutRedirect,
        });


        await launchUrl(logoutUrl, webOnlyWindowName: '_self');
        return;
      }
    }catch (e) {
      AppLogger.e('[OIDC] logout redirect failed: $e');
    }
    if (context.mounted) {
      Navigator.of(context).pushAndRemoveUntil(
        MaterialPageRoute(builder: (_) => const LocalLoginPage()),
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
        AppLogger.e('[OIDC] refresh failed ${res.statusCode}: ${res.body}');
        await AuthErrorReport.recordRefreshResponse(res);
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
      AppLogger.e('[OIDC] refresh error: $e');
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
      AppLogger.d('[OIDC] auto refreshed');
      if (!ok) AppLogger.e('[OIDC] auto refresh failed');
    });
  }

  Future<bool> isLoggedIn() async {
    final access = await SecureStore.read(key: 'accessToken');
    if (access != null && access.isNotEmpty) {
      final ok = await ValidateJwt.validateJwt(access);
      if (ok) return true;
    }

    final refresh = await SecureStore.read(key: 'refreshToken');
    if (refresh != null && refresh.isNotEmpty) {
      final ok = await ValidateJwt.validateJwtByTime(refresh);
      if (ok) return true;
    }
    return false;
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
      if (jwt.isEmpty) return null;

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

  AccessToken mapIdentity(OpenIdIdentity id, {bool isHiOrg = false}) {
    final a = isHiOrg
        ? (readAccessJWT(id.idToken) ?? readAccessJWT(id.accessToken))
        : readAccessJWT(id.accessToken);
    AppLogger.d('[OIDC] mapIdentity: isHiOrg=$isHiOrg, user=${a?['preferred_username']}');
    return AccessToken(
      accessToken: id.accessToken,
      expiresIn: id.expiresAt.difference(DateTime.now().toUtc()).inSeconds,
      refreshToken: id.refreshToken ?? '',
      refreshExpiresIn: 0,
      name: a?['name'] ?? '',
      preferred_username: a?['preferred_username'] ??'',
      given_name: a?['given_name'] ?? '',
      family_name: a?['family_name'] ?? '',
      email_verified: (a?['email_verified'] as bool?) ?? false,
      email: a?['email'] ?? '',
    );
  }

  AccessToken mapAuthResponse(AuthorizationResponse r, {bool isHiOrg = false}) {
    final a = isHiOrg
        ? (readAccessJWT(r.idToken) ?? readAccessJWT(r.accessToken))
        : readAccessJWT(r.accessToken);
    AppLogger.d('[OIDC] mapAuthResponse: isHiOrg=$isHiOrg, user=${a?['preferred_username']}');
    return AccessToken(
      accessToken: r.accessToken,
      expiresIn: r.expiresAt.difference(DateTime.now().toUtc()).inSeconds,
      refreshToken: r.refreshToken ?? '',
      refreshExpiresIn: 0,
      name: a?['name'] ?? '',
      preferred_username: a?['preferred_username'] ??'',
      given_name: a?['given_name'] ?? '',
      family_name: a?['family_name'] ?? '',
      email_verified: (a?['email_verified'] as bool?) ?? false,
      email: a?['email'] ?? '',
    );
  }
}