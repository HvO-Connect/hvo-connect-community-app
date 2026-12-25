import 'dart:async';
import 'package:app/config/app_config.dart';
import 'package:app/components/app_logger.dart';
import 'package:app/components/app_storage_guard.dart';
import 'package:app/src/auth/web_support/oidc_web_auth.dart';
import 'package:app/l10n/gen/app_localizations.dart';
import 'dart:convert';
import 'dart:math';
import 'package:app/src/db/database_service.dart';
import 'package:app_links/app_links.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart' hide Flow;
import 'package:app/src/secure_store.dart';
import 'package:provider/provider.dart';
import 'package:url_launcher/url_launcher.dart';
// Needed for the web build.
// ignore: unnecessary_import
import 'package:openid_client/openid_client.dart' show Issuer, Client, Credential;
import 'package:app/src/auth/web_support/authenticator_stub.dart';
import 'package:app/components/notification_bar.dart';
import 'package:app/components/notifier/online_status_notifier.dart';
import 'package:app/components/notifier/user_manager_notifier.dart';
import '../e2ee/e2ee_lock_manager.dart';
import '../e2ee/e2ee_manager.dart';
import '../e2ee/e2ee_startup_coordinator.dart';
import '../error_reports/auth_error_report.dart';
import '../error_reports/error_report_store.dart';
import 'backend_service_page.dart';
import 'local_login.dart';
import 'package:dart_jsonwebtoken/dart_jsonwebtoken.dart';
import 'package:app/src/e2ee/e2ee_device_registration.dart';
import 'package:crypto/crypto.dart';
import 'package:http/http.dart' as http;
import 'package:app/components/http_request.dart';

class AuthenticatorOpenID {
  AuthenticatorOpenID._internal();
  static final AuthenticatorOpenID _instance = AuthenticatorOpenID._internal();
  factory AuthenticatorOpenID() => _instance;

  Credential? c;
  final databaseService = DatabaseService();
  bool _isInitialized = false;
  bool _isInitializing = false;
  Uri? authIssuer;
  String? clientId;

  String? _currentAttemptId;
  StreamSubscription? _tokenChangeSubscription;
  Authenticator? _pendingMobileAuth;
  bool _loginCancelled = false;

  Future<void> cancelPendingLogin() async {
    _loginCancelled = true;
    await _pendingMobileAuth?.cancel();
  }

  // Late callbacks after a logout are ignored, so no old tokens are stored.
  void _attachTokenListener() {
    final cred = c;
    if (cred == null) return;

    _tokenChangeSubscription?.cancel();
    _tokenChangeSubscription = cred.onTokenChanged.listen((tokenRespone) async {
      if (!identical(cred, c)) return;
      await SecureStore.write(key: "oidc_credential", value: jsonEncode(cred.toJson()));

      if (!identical(cred, c)) return;
      if (tokenRespone.accessToken != null && tokenRespone.accessToken!.isNotEmpty) {
        await SecureStore.write(key: "accessToken", value: tokenRespone.accessToken!);
      }
      if (!identical(cred, c)) return;
      if (tokenRespone.refreshToken != null && tokenRespone.refreshToken!.isNotEmpty) {
        await SecureStore.write(key: "refreshToken", value: tokenRespone.refreshToken!);
      }
    });
  }

  Future<Credential> getCredential() async {
    if (c != null) {
      return c!;
    }
    final jsonString = await SecureStore.read(key: "oidc_credential");
    if (jsonString != null) {
      final Map<String, dynamic> jsonMap = jsonDecode(jsonString);

      c = Credential.fromJson(jsonMap);
      _attachTokenListener();
      return c!;
    }

    throw Exception("No stored credential found – please login");
  }

  Future<void> storeRefreshExpiry(String refreshToken) async {
    final payload = JWT.decode(refreshToken).payload;
    final dynamic expValue = payload['exp'];
    int? expSeconds;

    if (expValue is int) {
      expSeconds = expValue;
    } else if (expValue is double) {
      expSeconds = expValue.toInt();
    } else if (expValue is String) {
      expSeconds = int.tryParse(expValue);
    }

    if (expSeconds == null) {
      return;
    }
    await SecureStore.write(
      key: 'refreshTokenExpiry',
      value: expSeconds.toString(),
    );
  }

  Future<void> safeLaunchUrl(String uri) async {
    final parsedUri = Uri.parse(uri);
    if (!await canLaunchUrl(parsedUri)) return;

    try {
			await launchUrl(
				parsedUri,
				mode: LaunchMode.externalApplication,
			);
    } catch (e) {
      AppLogger.e('launchUrl failed: $e');
    }
  }

  Future<void> initializeAuthenticator(Uri authIssuer, String clientId, {bool initialHiOrgSetup = false, bool reconnect = false}) async {
    if (kIsWeb) {
      throw UnsupportedError('Web uses OIDCWebAuth.');
    }
    final attemptId = DateTime.now().millisecondsSinceEpoch.toString();
    _currentAttemptId = attemptId;

    this.authIssuer = authIssuer;
    this.clientId = clientId;

    if (initialHiOrgSetup) {
      await handleHiOrgSetupFlow(clientId, attemptId, reconnect: reconnect);
      return;
    }

    if (_isInitialized) {
      return;
    }

    if (_isInitializing) {
      while (_isInitializing) {
        if (_currentAttemptId != attemptId) {
          return;
        }
        await Future.delayed(const Duration(milliseconds: 50));
      }
      if (_isInitialized) return;
      throw Exception("Authenticator initialization failed.");
    }

    _isInitializing = true;
    _loginCancelled = false;

    try {
      final providerRaw = await SecureStore.read(key: "authProviderId");
      if (providerRaw == null || providerRaw.trim() == '') {
        throw Exception("authProviderId not found in secure store");
      }
      final provider = providerRaw.trim().toLowerCase();

      final computedScopes = provider == 'hiorg'
          ? <String>['openid', 'profile', 'email']
          : <String>['openid', 'profile', 'email', if (await LocalLogin().checkLocalAuthentication()) 'offline_access'];

      var issuer = await Issuer.discover(authIssuer);
      var client = Client(issuer, clientId);

      urlLauncher(String  uri) async {
				await safeLaunchUrl(uri);
      }

			final appLinks = AppLinks();
			StreamSubscription<Uri>? linkSub;
			linkSub = appLinks.uriLinkStream.listen((Uri? uri) async {
				if (uri == null) return;
        if (uri.queryParameters.containsKey('apiUrl')) {
          AppLogger.d('[OIDC] deep link contains apiUrl -> ignoring in Authenticator');
          return;
        }
				try {
					final redirect = Uri.parse(AppConfig.loginRedirectUrl);
					if (uri.scheme == redirect.scheme && uri.host == redirect.host) {
						try {
							await processResult(Map<String, String>.from(uri.queryParameters));
						} catch (_) {
							final params = Map<String, String>.from(uri.queryParameters);
							if (uri.fragment.isNotEmpty) {
								try { params.addAll(Uri.splitQueryString(uri.fragment)); } catch (_) {}
							}
							if (params.isNotEmpty) await processResult(params);
						}
					}
				} catch (e) { AppLogger.e('[OIDC] link processing error: $e'); }
			});

			final flow = OidcFlow.authorizationCodeWithPKCE(client, scopes: computedScopes);
			flow.redirectUri = Uri.parse(AppConfig.loginRedirectUrl);

			final mobileAuth = Authenticator.fromFlow(
				flow,
				urlLancher: urlLauncher,
			);
			_pendingMobileAuth = mobileAuth;

			try {
				c = await mobileAuth.authorize().timeout(const Duration(seconds: 90));
			} on TimeoutException catch (e) {
        AppLogger.d('[OIDC] mobile authorize timed out: $e');
        await AuthErrorReport.recordLogin(e, errorCode: 'authorize_timeout');
				_isInitialized = false;
				_isInitializing = false;
				c = null;
				return;
			} catch (e) {
        if (_loginCancelled) {
          AppLogger.d('[OIDC] mobile authorize cancelled by user');
          _isInitialized = false;
          _isInitializing = false;
          c = null;
          return;
        }
        rethrow;
			} finally {
				_pendingMobileAuth = null;
				await linkSub.cancel();
				closeInAppWebView();
			}

      if (_currentAttemptId != attemptId) return;
      if (c == null) {
        _isInitialized = false;
        _isInitializing = false;
        return;
      }

      final cJson = jsonEncode(c!.toJson());
      await SecureStore.write(key: "oidc_credential", value: cJson);

      _attachTokenListener();

      _isInitialized = true;
    } catch (e) {
      AppLogger.e("Error while initialising Authenticator: $e");
      await AuthErrorReport.recordLogin(e);
      _isInitialized = false;
      rethrow;
    } finally {
      _isInitializing = false;
    }
  }

  Future<void> logout(BuildContext context) async {
    if (kIsWeb) {
      await OIDCWebAuth.instance.logout(context);
    } else {
      final isOnline = await context.read<OnlineStatusNotifier>()
          .checkIfSystemIsOnline();
      if (!isOnline) {
        ErrorNotification(
          AppLocalizations.of(context)!.errorLoggingOut,
          Icons.error_outline,
        ).show(context);
        return;
      }
      if (c == null) {
        AppLogger.w("Authenticator not initialized");
        await forceLocalLogout(context);
        return;
      }

      final provider = await SecureStore.read(key: "authProviderId") ?? '';
      final isHiOrg = provider.trim().toLowerCase() == 'hiorg';

      if (isHiOrg) {
        await forceLocalLogout(context);
        return;
      }

      Uri? url;
      try {
        url = c?.generateLogoutUrl();
      } catch (e) {
        ErrorNotification(
          AppLocalizations.of(context)!.errorLoggingOut,
          Icons.error_outline,
        ).show(context);
        return;
      }

      try {
        if (await canLaunchUrl(url!)) {
          await launchUrl(url, mode: LaunchMode.inAppWebView);
        } else {
          throw Exception("Could not launch logout URL");
        }
      } catch (e) {
        AppLogger.e("Remote logout failed: $e");
        ErrorNotification(
          AppLocalizations.of(context)!.errorLoggingOut,
          Icons.error_outline,
        ).show(context);
        return;
      }
    }
    await clearLocalSession(context.read<UserManager>(), reason: 'logout');

    if (!kIsWeb) closeInAppWebView();
    Navigator.of(context).pushAndRemoveUntil(
      MaterialPageRoute(builder: (context) => const BackendServicePage()),
          (Route<dynamic> route) => false,
    );
  }

  Future<void> forceLocalLogout(BuildContext context) async {
    await clearLocalSession(context.read<UserManager>(), reason: 'logout');

    if (!kIsWeb) closeInAppWebView();

    Navigator.of(context).pushAndRemoveUntil(
      MaterialPageRoute(builder: (context) => const BackendServicePage()),
          (Route<dynamic> route) => false,
    );
  }

  Future<void> clearLocalSession(UserManager? userManager, {String reason = 'clear local session'}) async {
    AppLogger.w('[Auth] Clearing local session ($reason)');

    Future<void> step(String name, FutureOr<void> Function() action) async {
      try {
        await action();
      } catch (e) {
        AppLogger.e('[Auth] Clearing local session: "$name" failed: $e');
      }
    }

    await step('stop user auto refresh', () => userManager?.stopAutoRefresh());
    await step('revoke E2EE device', () async {
      final accessToken = await SecureStore.read(key: 'accessToken');
      final apiUrl = await SecureStore.read(key: 'apiUrl');
      if (accessToken != null && apiUrl != null) {
        await E2EEDeviceRegistration.deleteDeviceFromBackend();
      }
    });

    await step('reset in-memory session', _resetInMemorySession);
    await step('clear user data', () => userManager?.clearUserData());
    await step('clear database', databaseService.clearDatabase);
    await step('clear temporary files', AppStorageGuard.clearTemporaryFiles);
    await step('reset E2EE startup coordinator', () => E2EEStartupCoordinator.instance.reset(reason: reason));
    await step('clear E2EE peer locks', E2EEPeerLockManager.instance.clearAll);
    await step('reset local E2EE state', E2EEManager().resetLocalState);
    await step('wipe keychain', SecureStore.storage.deleteAll);
    await step('reset in-memory session', _resetInMemorySession);
  }

  Future<void> _resetInMemorySession() async {
    c = null;
    _isInitialized = false;
    _isInitializing = false;
    _currentAttemptId = null;
    final subscription = _tokenChangeSubscription;
    _tokenChangeSubscription = null;
    await subscription?.cancel();
  }

  Future<void> handleHiOrgSetupFlow(String clientId, String attemptId, {bool reconnect = false}) async {
    final authorizeUrl = 'https://www.hiorg-server.de/api/oauth2/v2/authorize.php';
    final tokenUrl = 'https://www.hiorg-server.de/api/oauth2/v2/token.php';
    final redirectUri = AppConfig.loginRedirectUrl;
    final scopes = 'openid personal:read';

    final random = Random.secure();
    final codeVerifier = base64UrlEncode(List<int>.generate(32, (_) => random.nextInt(256))).replaceAll('=', '');
    final codeChallenge = base64UrlEncode(sha256.convert(utf8.encode(codeVerifier)).bytes).replaceAll('=', '');
    final state = base64UrlEncode(List<int>.generate(16, (_) => random.nextInt(256))).replaceAll('=', '');

    final authUri = Uri.parse(authorizeUrl).replace(queryParameters: {
      'response_type': 'code',
      'client_id': clientId,
      'redirect_uri': redirectUri,
      'scope': scopes,
      'state': state,
      'code_challenge_method': 'S256',
      'code_challenge': codeChallenge,
    });

    AppLogger.d('[HIORG-SETUP] Auth URL: $authUri');
    await safeLaunchUrl(authUri.toString());

    final appLinks = AppLinks();
    final completer = Completer<void>();
    StreamSubscription<Uri>? linkSub;

    linkSub = appLinks.uriLinkStream.listen((Uri? uri) async {
      if (uri == null || _currentAttemptId != attemptId) return;

      try {
        final redirect = Uri.parse(redirectUri);
        if (uri.scheme == redirect.scheme && uri.host == redirect.host) {
          final code = uri.queryParameters['code'];
          final returnedState = uri.queryParameters['state'];

          if (code == null || returnedState != state) {
            throw Exception('Invalid callback: missing code or state mismatch');
          }


          http.Response tokenResponse;
          try {
            tokenResponse = await http.post(
              Uri.parse(tokenUrl),
              headers: {'Content-Type': 'application/x-www-form-urlencoded'},
              body: {
                'grant_type': 'authorization_code',
                'code': code,
                'redirect_uri': redirectUri,
                'client_id': clientId,
                'code_verifier': codeVerifier,
              },
            ).timeout(const Duration(seconds: 5));
          } catch (e) {
            throw Exception('Token exchange request failed: $e');
          }

          if (tokenResponse.statusCode != 200) {
            throw Exception('Token exchange failed: ${tokenResponse.statusCode} ${tokenResponse.body}');
          }

          final tokenData = jsonDecode(tokenResponse.body);
          final accessToken = tokenData['access_token'] as String?;
          final refreshToken = tokenData['refresh_token'] as String?;
          final expiresIn = tokenData['expires_in'] as int?;

          if (accessToken == null || refreshToken == null) {
            throw Exception('No access or refresh token in response');
          }

          final apiUrl = await SecureStore.read(key: "apiUrl");
          if (apiUrl != null && apiUrl.isNotEmpty) {
            final connectUrl = '$apiUrl/v1/meta/connect';

            if (reconnect){
              try {
                await HttpRequest().sendRequest(
                  method: HttpMethod.POST,
                  endpoint: '/meta/connect/reconnect',
                  allowedStatusCodes: {409},
                  data: {
                    'refreshToken': refreshToken,
                    'accessToken': accessToken,
                    'expiresInSeconds': expiresIn,
                  },
                );
              } catch (e) {
                throw Exception('[HIORG-SETUP] Backend reconnect failed: $e');
              }
            } else {
              try {
                final resp = await http.post(
                  Uri.parse(connectUrl),
                  headers: {
                    'Authorization': 'Bearer $accessToken',
                    'Content-Type': 'application/json',
                  },
                  body: jsonEncode({
                    'refreshToken': refreshToken,
                    'accessToken': accessToken,
                    'expiresInSeconds': expiresIn,
                  }),
                ).timeout(const Duration(seconds: 5));
                ErrorReportStore.recordLoginResponse(resp, 'POST', Uri.parse(connectUrl));

                if (resp.statusCode != 200 && resp.statusCode != 409) {
                  throw Exception('[HIORG-SETUP] Backend ${reconnect ? "reconnect" : "connect"} failed: '
                      '${resp.statusCode} ${resp.body}',
                  );
                } else {
                  AppLogger.d('[HIORG-SETUP] Backend notified successfully');
                }
              } catch (e) {
                if (e is TimeoutException) ErrorReportStore.recordLoginTimeout('POST', Uri.parse(connectUrl));
                throw Exception('[HIORG-SETUP] Warning: Backend notification failed: $e');
              }
            }
          } else {
            throw StateError('Missing apiUrl for /v1/meta/connect');
          }

          if (!completer.isCompleted) {
            completer.complete();
          }
        }
      } catch (e) {
        AppLogger.e('[HIORG-SETUP] Error: $e');
        if (!completer.isCompleted) {
          completer.completeError(e);
        }
      }
    });

    try {
      await completer.future.timeout(const Duration(seconds: 120), onTimeout: () {
        throw TimeoutException('[HIORG-SETUP] User did not complete authorization in time');
      });
    } finally {
      await linkSub.cancel();
      closeInAppWebView();
    }
  }

  Future<bool> runHiOrgReconnectFromSettings(BuildContext context) async {
    if (kIsWeb) {
      throw UnsupportedError('Use web reconnect flow on web.');
    }

    final isOnline = await context.read<OnlineStatusNotifier>().checkIfSystemIsOnline();
    if (!isOnline) {
      if (context.mounted) {
        ErrorNotification(
          AppLocalizations.of(context)!.hiOrgReconfigurationFailed,
          Icons.error_outline,
        ).show(context);
      }
      return false;
    }

    final provider = ((await SecureStore.read(key: 'authProviderId')) ?? '')
        .trim()
        .toLowerCase();

    if (provider != 'hiorg') {
      throw StateError('HiOrg reconnect requested, but authProviderId="$provider".');
    }

    final authIssuerStr = await SecureStore.read(key: 'authIssuer');
    final apiUrl = await SecureStore.read(key: 'apiUrl');

    if (authIssuerStr == null || authIssuerStr.isEmpty) {
      throw StateError('Missing authIssuer.');
    }
    if (apiUrl == null || apiUrl.isEmpty) {
      throw StateError('Missing apiUrl.');
    }

    final configureUri = Uri.parse('$apiUrl/v1/meta/configure-hiorg');
    final http.Response response;
    try {
      response = await http.get(
        configureUri,
        headers: {'Content-Type': 'application/json'},
      ).timeout(const Duration(seconds: 5));
    } on TimeoutException {
      ErrorReportStore.recordLoginTimeout('GET', configureUri);
      rethrow;
    }
    ErrorReportStore.recordLoginResponse(response, 'GET', configureUri);

    if (response.statusCode != 200) {
      throw Exception('configure-hiorg failed: ${response.statusCode} ${response.body}');
    }

    final data = jsonDecode(response.body) as Map<String, dynamic>;
    final hiorgV2 = data['hiorgV2'] as Map<String, dynamic>?;
    final setupClientId = hiorgV2?['clientId'] as String?;

    if (setupClientId == null || setupClientId.isEmpty) {
      throw StateError('No HiOrg setup clientId returned.');
    }

    await initializeAuthenticator(
      Uri.parse(authIssuerStr),
      setupClientId,
      initialHiOrgSetup: true,
      reconnect: true,
    );

    return true;
  }
}
