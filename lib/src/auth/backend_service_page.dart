import 'dart:async';
import 'dart:convert';
import 'package:app/pages/home_page.dart';
import 'package:app/src/auth/authenticator.dart';
import 'package:app/src/auth/validate_jwt.dart';
import 'package:app/src/secure_store.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:app/l10n/gen/app_localizations.dart';
import 'package:http/http.dart' as http;
import 'package:openid_client/openid_client.dart' show OpenIdException;
import 'package:app/components/notification_bar.dart';
import 'package:app/components/base_info_dialog.dart';
import 'package:app/components/base_confirmation_dialog.dart';
import 'package:provider/provider.dart';
import 'package:app/components/notifier/online_status_notifier.dart';
import 'package:app/components/notifier/user_manager_notifier.dart';
import 'package:app/components/vehicle_handler.dart';
import 'package:app/components/address_book/address_book_service.dart';
import 'package:app/components/user_group_loader.dart';
import 'package:app/src/role-checker/permission_table.dart';
import 'package:app/components/saver/protocol_template_creation_related/backend_template_saver.dart';
import 'package:app/components/saver/protocol_template_fill_related/fillable_template_saver.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:app/config/app_config.dart';
import '../../components/app_logger.dart';
import '../../components/app_version.dart';
import '../../components/deep_link_handler.dart';
import '../../components/hiorg_session_stamp.dart';
import '../../components/help_links.dart';
import '../db/database_service.dart';
import '../e2ee/e2ee_lock_manager.dart';
import '../e2ee/e2ee_startup_coordinator.dart';
import '../error_reports/auth_error_report.dart';
import '../error_reports/error_report_prompt.dart';
import '../error_reports/error_report_store.dart';
import 'get_token.dart';
import 'package:app/src/auth/web_support/oidc_web_auth.dart';
import 'package:app/src/auth/web_support/url_handling/url_tools.dart' as urltools;

import 'local_login_page.dart';
import '../widgets/backend_service_qr_scanner.dart';
import '../widgets/startup_progress.dart';
import 'recent_customer_codes.dart';

final appVersion = AppVersion.instance;

// Whether the server belongs to the default domain.
// Other servers have to be confirmed by the user.
@visibleForTesting
bool isHvoConnectServer(String input) {
  final value = input.trim();
  if (RegExp(r'^[a-zA-Z0-9-]+$').hasMatch(value)) return true;
  final uri = Uri.tryParse(value);
  if (uri == null || uri.scheme != 'https') return false;
  final host = uri.host.toLowerCase();
  return host == AppConfig.customerDomain || host.endsWith('.${AppConfig.customerDomain}');
}

Future<void> _goHome(BuildContext context) async {
  final blocked = await appVersion.checkVersionAndBlockIfNeeded(context);
  if (blocked) return;

  if (!context.mounted) return;
  Navigator.of(context).pushAndRemoveUntil(
    MaterialPageRoute(builder: (_) => const HomePage()),
        (_) => false,
  );
}

void _showWebLoginProblemsDialog(BuildContext context) {
  final l10n = AppLocalizations.of(context)!;
  showDialog(
    context: context,
    builder: (ctx) => BaseInfoDialog(
      title: l10n.helpLoginProblems,
      content: l10n.webLoginProblemsContent,
      confirmText: l10n.okOption,
      onConfirm: () => Navigator.of(ctx).pop(),
      link: AppConfig.knownIssuesUrl.isEmpty ? null : AppConfig.knownIssuesUrl,
      linkText: l10n.webLoginProblemsMoreLink,
      onLinkPressed: () => openHelpLink(ctx, AppConfig.knownIssuesUrl),
    ),
  );
}

Future<bool> _hasUsableOfflineState() async {
  final cachedPermissions = await SecureStore.read(key: 'cachedPermissions');
  return cachedPermissions != null && cachedPermissions.isNotEmpty;
}

// Loads the fillable templates once per app start.
// If it fails, the stored ones are kept.
Future<void> _cacheFillableTemplates(BuildContext context) async {
  try {
    final templates = await BackendTemplateSaver().fetchTemplates(context);
    if (templates.isNotEmpty) {
      final templateSaver = FillableTemplateSaver();
      await templateSaver.clearAllTemplatesLocally();
      await templateSaver.saveAllTemplatesLocally(templates);
    }
    final ids = templates.map((t) => t['id']).whereType<String>().toList();
    await UserGroupLoader().loadGroupsFromAllowedList(ids);
  } catch (e) {
    AppLogger.w('Fillable templates could not be cached at startup: $e');
  }
}

Future<bool> _finishAuthenticatedStartup(
    BuildContext context, {
      required bool allowOfflineWithCurrentState,
      required bool allowOfflineHiOrgGrace,
      bool? online
    }) async {
  final userManager = context.read<UserManager>();
  final provider = (await SecureStore.read(key: 'authProviderId') ?? '').trim().toLowerCase();

  online ??= await OnlineStatusNotifier().checkIfSystemIsOnline();

  if (!online) {
    if (allowOfflineWithCurrentState) {
      final hasOfflineState = await _hasUsableOfflineState();
      if (hasOfflineState) {
        if (!context.mounted) return true;
        await _goHome(context);
        return true;
      }
    }

    if (allowOfflineHiOrgGrace  && provider == 'hiorg') {
      final hasOfflineState = await _hasUsableOfflineState();
      final ok = hasOfflineState && await SessionStamp.withinGrace(const Duration(days: 7));
      if (ok) {
        if (!context.mounted) return true;
        await _goHome(context);
        return true;
      }
    }
    return false;
  }

  Future<bool> abortAfterLogout() async {
    if (kIsWeb) return false;
    final apiUrl = await SecureStore.read(key: 'apiUrl');
    if (apiUrl != null && apiUrl.isNotEmpty) return false;
    AppLogger.w('[Startup] Logged out during startup -> aborting startup');
    await AuthenticatorOpenID().clearLocalSession(userManager);
    return true;
  }

  var failureRecorded = false;
  try {
    _startupStep.value = StartupStep.userData;
    await E2EEStartupCoordinator.instance.ensureReady();
    await userManager.fetchAndSetUserData();

    final userDataError = userManager.lastFetchError;
    if (userDataError != null) {
      failureRecorded = true;
      await AuthErrorReport.recordStartupFailure(StartupStep.userData, userDataError);
    }
    _startupStep.value = StartupStep.templates;
    // ignore: use_build_context_synchronously
    await _cacheFillableTemplates(context);
    if (await abortAfterLogout()) return true;
    _startupStep.value = StartupStep.vehicles;
    await VehicleHandler().cacheVehiclesForOwnGroups();
    _startupStep.value = StartupStep.groupMembers;
    final canFillProtocols = [Permission.readTemplates, Permission.writeProtocols]
        .every((perm) => userManager.hasPermission(perm));
    if (canFillProtocols) {
      try {
        await UserGroupLoader().loadUsersInGroups();
      } catch (e) {
        AppLogger.w('Members of own groups could not be cached at startup: $e');
      }
    }
    _startupStep.value = StartupStep.addressBook;
    await AddressBookLoader().refresh();
    _startupStep.value = StartupStep.groupNames;
    await UserGroupLoader().loadGroupNamesForProtocols();

    if (!context.mounted) return true;
    await _goHome(context);
    return true;
  } catch (e) {
    final step = _startupStep.value;
    if (step != null && !failureRecorded) await AuthErrorReport.recordStartupFailure(step, e);
    if (await abortAfterLogout()) return true;
    rethrow;
  } finally {
    _startupStep.value = null;
  }
}

final ValueNotifier<StartupStep?> _startupStep = ValueNotifier(null);

bool _isSessionRejected(OpenIdException e) => e.code == 'invalid_grant';

Future<bool> _isSessionRejectedOnRefresh() async {
  try {
    final c = await AuthenticatorOpenID().getCredential();
    await c.getTokenResponse().timeout(const Duration(seconds: 3));
    return false;
  } on OpenIdException catch (e) {
    if (!_isSessionRejected(e)) return false;
    await AuthErrorReport.recordRefresh(e);
    return true;
  } catch (_) {
    return false;
  }
}

Future<bool> _hasHalfSession() async {
  final hasAuthState = await SecureStore.read(key: 'accessToken') != null ||
      await SecureStore.read(key: 'refreshToken') != null ||
      await SecureStore.read(key: 'oidc_credential') != null;
  if (!hasAuthState) return false;
  final apiUrl = await SecureStore.read(key: 'apiUrl');
  return apiUrl == null || apiUrl.isEmpty;
}

// HiOrg users can also log in offline for a limited time.
Future<bool> validateToken(BuildContext context, {required bool onlineStatus}) async {
  if (kIsWeb) {
    final fresh = await OIDCWebAuth.instance.ensureFreshAccessToken();
    if (fresh != null) {
      return await _finishAuthenticatedStartup(
        context,
        online: onlineStatus,
        allowOfflineWithCurrentState: true,
        allowOfflineHiOrgGrace: false,
      );
    }
    return false;
  }

  final userManager  = context.read<UserManager>();
  final accessToken  = await SecureStore.read(key: "accessToken");
  final refreshToken = await SecureStore.read(key: "refreshToken");
  final provider     = await SecureStore.read(key: "authProviderId");

  AppLogger.d('[VT] access? ${accessToken != null}, refresh? ${refreshToken != null}');

  if (await _hasHalfSession()) {
    AppLogger.w('[VT] Auth state without backend config -> clearing local session');
    await AuthenticatorOpenID().clearLocalSession(userManager);
    return false;
  }

  if (accessToken != null && await ValidateJwt.validateJwt(accessToken)) {
    return await _finishAuthenticatedStartup(
      context,
      online: onlineStatus,
      allowOfflineWithCurrentState: true,
      allowOfflineHiOrgGrace: false,
    );
  }
  final online = await context.read<OnlineStatusNotifier>().checkIfSystemIsOnline();
  if (provider == 'keycloak'){
    if (refreshToken != null && await ValidateJwt.validateJwtByTime(refreshToken)) {
      if (online && await _isSessionRejectedOnRefresh()) {
        AppLogger.w('[VT] A2: refresh rejected by provider -> clearing local session');
        await AuthenticatorOpenID().clearLocalSession(userManager);
        if (context.mounted) {
          ErrorNotification(
            AppLocalizations.of(context)!.loginFailed,
            Icons.error_outline,
          ).show(context);
        }
        return false;
      }
      return await _finishAuthenticatedStartup(
        context,
        online: onlineStatus,
        allowOfflineWithCurrentState: true,
        allowOfflineHiOrgGrace: false,
      );
    }
  } else if (!online && provider == 'hiorg'){
    return await _finishAuthenticatedStartup(
      context,
      online: onlineStatus,
      allowOfflineWithCurrentState: false,
      allowOfflineHiOrgGrace: true,
    );
  }

  if (online) {
    final hasStoredCredential = AuthenticatorOpenID().c != null ||
        await SecureStore.read(key: 'oidc_credential') != null;
    try {
      final c = await AuthenticatorOpenID().getCredential();
      final tokenResponse = await c.getTokenResponse();
      final access = tokenResponse.accessToken;

      if (access == null || access.isEmpty) {
        throw Exception('No access token');
      }

      return await _finishAuthenticatedStartup(
        context,
        online: onlineStatus,
        allowOfflineWithCurrentState: false,
        allowOfflineHiOrgGrace: false,
      );
    } catch (e) {
      if (e is OpenIdException) await AuthErrorReport.recordRefresh(e);
      if (e is OpenIdException && _isSessionRejected(e)) {
        AppLogger.w('[VT] A1: refresh rejected by provider -> clearing local session');
        await AuthenticatorOpenID().clearLocalSession(userManager);
      }
      if (!hasStoredCredential || !context.mounted) return false;
      ErrorNotification(
        AppLocalizations.of(context)!.loginFailed,
        Icons.error_outline,
      ).show(context);
      return false;
    }
  }
  ErrorNotification(
    AppLocalizations.of(context)!.loginFailed,
    Icons.error_outline,
  ).show(context);
  return false;
}

class BackendServicePage extends StatefulWidget {
  const BackendServicePage({super.key});

  @override
  State<BackendServicePage> createState() => _BackendServicePage();
}

class _BackendServicePage extends State<BackendServicePage> {
  final urlController = TextEditingController();
  final databaseService = DatabaseService();
  StreamSubscription<Uri>? _linkSubscription;
  Uri? _lastProcessedUri;

  // Asks the user to confirm a server outside of the default domain,
  // so a foreign link or QR code cannot open another login page.
  Future<bool> _confirmForeignServer(String input) async {
    if (isHvoConnectServer(input)) return true;
    if (!mounted) return false;
    final uri = Uri.tryParse(input.trim());
    final host = (uri != null && uri.host.isNotEmpty) ? uri.host : input.trim();
    final l10n = AppLocalizations.of(context)!;
    final confirmed = await showDialog<bool>(
      context: context,
      barrierDismissible: false,
      builder: (ctx) => BaseConfirmationDialog(
        title: l10n.foreignServerTitle,
        content: l10n.foreignServerMessage(host),
        confirmText: l10n.confirm,
        cancelText: l10n.cancel,
        onConfirm: () => Navigator.pop(ctx, true),
        onCancel: () => Navigator.pop(ctx, false),
      ),
    );
    return confirmed == true;
  }

  bool _isLoggingIn = true;
  List<String> _recentCustomerCodes = [];

  bool _isWaitingForBrowserLogin = false;
  bool _loginCancelledByUser = false;

  bool _webLoginFailed = false;

  int _logoTapCount = 0;
  DateTime? _lastLogoTapTime;

  void _handleLogoTap() {
    if (kIsWeb || _isLoggingIn) return;
    final now = DateTime.now();
    if (_lastLogoTapTime == null || now.difference(_lastLogoTapTime!) > const Duration(seconds: 2)) {
      _logoTapCount = 0;
    }
    _lastLogoTapTime = now;
    _logoTapCount++;
    if (_logoTapCount < 7) return;
    _logoTapCount = 0;

    final l10n = AppLocalizations.of(context)!;
    showDialog(
      context: context,
      builder: (ctx) => BaseConfirmationDialog(
        title: l10n.forcedLogoutTitle,
        content: l10n.forcedLogoutContent,
        confirmText: l10n.yesOption,
        cancelText: l10n.cancel,
        onConfirm: () async {
          Navigator.of(ctx).pop();
          final userManager = context.read<UserManager>();
          setState(() => _isLoggingIn = true);
          try {
            await AuthenticatorOpenID().clearLocalSession(userManager, reason: 'manual reset on login page');
          } finally {
            if (mounted) setState(() => _isLoggingIn = false);
          }
          if (!mounted) return;
          SuccessNotification(l10n.localDataCleared).show(context);
        },
        onCancel: () => Navigator.of(ctx).pop(),
      ),
    );
  }

  void _markWebLoginFailed() {
    if (!kIsWeb || !mounted) return;
    setState(() => _webLoginFailed = true);
  }

  Future<void> _cancelPendingLogin() async {
    _loginCancelledByUser = true;
    if (mounted) {
      setState(() {
        _isWaitingForBrowserLogin = false;
      });
    }
    await AuthenticatorOpenID().cancelPendingLogin();
  }

  @override
  void initState() {
    super.initState();

    if (!kIsWeb) {
      RecentCustomerCodes.getAll().then((codes) {
        if (!mounted) return;
        setState(() {
          _recentCustomerCodes = codes;
        });
      });
    }

    WidgetsBinding.instance.addPostFrameCallback((_) async {
      if (!mounted) return;
      setState(() {
        _isLoggingIn = true;
      });
      try {
        if (kIsWeb) {
          final localLogin = Uri.base.queryParameters['localLogin'] == '1';
          if (localLogin) {
            _clearHiOrgSetupParamsFromUrl();
            if (!mounted) return;
            Navigator.of(context).pushAndRemoveUntil(
              MaterialPageRoute(builder: (_) => const LocalLoginPage()),
                  (_) => false,
            );
            return;
          }

          final issuer   = await SecureStore.read(key: "authIssuer") ?? "";
          final clientId = await SecureStore.read(key: "authClientId") ?? "";

          AppLogger.d('[WEB] initState: issuer=${issuer.isNotEmpty}, clientId=${clientId.isNotEmpty}');

        if (issuer.isNotEmpty && clientId.isNotEmpty) {
          final isSetupReturn = Uri.base.queryParameters['hiorgSetup'] == '1';
            final setupDone = Uri.base.queryParameters['hiorgSetupDone'] == '1';
            final isSetupFailed = Uri.base.queryParameters['hiorgSetupFailed'] == '1';
            if (isSetupFailed) {
              ErrorNotification(
                AppLocalizations.of(context)!.hiorgSetupFailed,
              ).show(context);

              await SecureStore.storage.delete(key: 'hiorgSetupInProgress');
              await SecureStore.storage.delete(key: 'hiorgSetupClientId');

              _clearHiOrgSetupParamsFromUrl();
              return;
            }
            if (isSetupReturn) {
              try {
                await OIDCWebAuth.instance.init(issuer: issuer, clientId: clientId);
              } catch (_) {
                ErrorNotification(
                  AppLocalizations.of(context)!.hiorgSetupFailed,
                ).show(context);
              } finally {
                _clearHiOrgSetupParamsFromUrl();
              }
              return;
            }
            if (setupDone) {
              SuccessNotification(
                AppLocalizations.of(context)!.hiorgSetupSuccess,
              ).show(context);
              _clearHiOrgSetupParamsFromUrl();
              return;
            }
            AppLogger.d('[WEB] calling OIDCWebAuth.init()');
            try {
              await OIDCWebAuth.instance.init(issuer: issuer, clientId: clientId);
              final logged = await OIDCWebAuth.instance.isLoggedIn();
              AppLogger.d('[WEB] isLoggedIn() after init -> $logged');
            } catch (e) {
              AppLogger.e('[WEB] OIDCWebAuth.init() failed, resetting auth state: $e');
              await AuthErrorReport.recordLogin(e);
              await OIDCWebAuth.instance.hardClearWebAuthState();
              if (mounted) {
                _markWebLoginFailed();
                ErrorNotification(
                  AppLocalizations.of(context)!.loginFailed,
                ).show(context);
              }
            }
        }
      }
        final online = await OnlineStatusNotifier().checkIfSystemIsOnline();
        final didRedirect = await validateToken(context, onlineStatus: online);
        if (didRedirect) return;

        if (online) {
          await _runHealthCheck(context);
        }

        final deeplinkApiUrl = DeepLinkHandler.pendingApiUrl;
        DeepLinkHandler.pendingApiUrl = null;
        if (deeplinkApiUrl != null) {
          urlController.text = deeplinkApiUrl;
          await Future.delayed(Duration.zero);
          await onPressed(force: true);
        }
      } finally {
        if (mounted) {
          setState(() {
            _isLoggingIn = false;
          });
          unawaited(ErrorReportPrompt.maybePromptLogin(context));
        }
      }
    });

    _linkSubscription = DeepLinkHandler().uriStream.listen((uri) async {
      if (_lastProcessedUri?.toString() == uri.toString()) return;
      _lastProcessedUri = uri;

      final apiUrl = uri.queryParameters['apiUrl'];
      if (apiUrl != null && mounted) {
        final decoded = Uri.decodeComponent(apiUrl);
        urlController.text = decoded;

        DeepLinkHandler.pendingApiUrl = null;

        await Future.delayed(Duration.zero);
        await onPressed(force: true);
      }
    });
  }

  @override
  void dispose() {
    _linkSubscription?.cancel();
    super.dispose();
  }

  void _clearHiOrgSetupParamsFromUrl() {
    if (!kIsWeb) return;

    final qp = Map<String, String>.from(Uri.base.queryParameters);

    for (final k in [
      'localLogin',
      'hiorgSetup',
      'hiorgSetupDone',
      'hiorgSetupFailed',
    ]) {
      qp.remove(k);
    }

    final newUri = Uri.base.replace(queryParameters: qp.isEmpty ? null : qp);
    urltools.replaceUrl(newUri.toString());
  }

  Future<void> _runHealthCheck(BuildContext context) async {
    if (kIsWeb) return;
    final userManager = context.read<UserManager>();

    final oidcJson = await SecureStore.read(key: 'oidc_credential');
    if (oidcJson == null) {
      final accessToken  = await SecureStore.read(key: "accessToken");
      final refreshToken = await SecureStore.read(key: "refreshToken");
      final hasToken     = accessToken != null || refreshToken != null;
      if (hasToken) {
        await login();
        return;
      }
      return;
    }

    final accessToken  = await SecureStore.read(key: "accessToken");
    final refreshToken = await SecureStore.read(key: "refreshToken");
    final hasToken     = accessToken != null || refreshToken != null;
    if (!hasToken) {
      await AuthenticatorOpenID().logout(context);
      return;
    }

    final cached = await SecureStore.read(key: 'cachedPermissions');
    final Map<String, dynamic>? cachedMap = cached == null
        ? null
        : jsonDecode(cached) as Map<String, dynamic>;
    final hasGroupsInCache = (cachedMap?.isNotEmpty ?? false);
    if (hasGroupsInCache) {
      return;
    }

    await userManager.fetchAndSetUserData();
    final hasGroupsFromBackend = userManager.currentUser?.groupPermissions.keys.isNotEmpty ?? false;
    if (hasGroupsFromBackend) {
      return;
    }

    await AuthenticatorOpenID().logout(context);
  }

  Future<void> login() async {
    if (!mounted) return;
    setState(() {
      _isLoggingIn = true;
    });
    try{
      var authIssuer = await SecureStore.read(key: "authIssuer") ?? "";
      final authClientId = await SecureStore.read(key: "authClientId") ?? "";
      final authProviderId = await SecureStore.read(key: "authProviderId") ?? '';
      final apiUrl = await SecureStore.read(key: "apiUrl");

      if (kIsWeb) {
        if (authProviderId == 'hiorg') {
          try {
            final configureUri = Uri.parse('$apiUrl/v1/meta/configure-hiorg');
            final response = await http.get(
                configureUri,
                headers: {'Content-Type': 'application/json'}
            );
            ErrorReportStore.recordLoginResponse(response, 'GET', configureUri);

            if (response.statusCode == 200) {
              final data = jsonDecode(response.body);
              final isConfigured = data['configured'] as bool;

              if (!isConfigured) {
                final hiorgV2 = data['hiorgV2'] as Map<String, dynamic>?;
                if (hiorgV2 != null) {
                  final setupClientId = hiorgV2['clientId'] as String?;

                  if (setupClientId != null) {
                    if (mounted) {
                      await showDialog(
                        context: context,
                        barrierDismissible: false,
                        builder: (ctx) => BaseInfoDialog(
                          title: AppLocalizations.of(context)!.hiorgSetupTitle,
                          content: AppLocalizations.of(context)!.hiorgSetupMessage(contactForMessage()),
                          confirmText: AppLocalizations.of(context)!.continueButton,
                          onConfirm: () => Navigator.of(ctx).pop(),
                        ),
                      );
                    }

                    try {
                      await OIDCWebAuth.instance.init(
                        issuer: authIssuer,
                        clientId: setupClientId,
                        context: context,
                        initialHiOrgSetup: true,
                      );
                    } catch (e) {
                      ErrorNotification(
                        AppLocalizations.of(context)!.hiorgSetupFailed,
                      ).show(context);
                      return;
                    }

                    return;
                  }
                } else {
                }
              }
            } else if (response.statusCode == 404) {
            }
          } catch (e) {
            _markWebLoginFailed();
            ErrorNotification(
              AppLocalizations.of(context)!.loginFailed,
            ).show(context);
            return;
          }
        }

        try {
          await OIDCWebAuth.instance.init(issuer: authIssuer, clientId: authClientId);
          await OIDCWebAuth.instance.login(context);
        } catch (e) {
          await AuthErrorReport.recordLogin(e);
          rethrow;
        }

        final ok = await _finishAuthenticatedStartup(
          context,
          allowOfflineWithCurrentState: false,
          allowOfflineHiOrgGrace: false,
        );

        if (!ok) {
          _markWebLoginFailed();
          ErrorNotification(
            AppLocalizations.of(context)!.loginFailed,
            Icons.error_outline,
          ).show(context);
        }
        return;
      }

      if (authProviderId == 'hiorg') {
        try {
          final configureUri = Uri.parse('$apiUrl/v1/meta/configure-hiorg');
          final response = await http.get(
              configureUri,
              headers: {'Content-Type': 'application/json'}
          );
          ErrorReportStore.recordLoginResponse(response, 'GET', configureUri);

          if (response.statusCode == 200) {
            final data = jsonDecode(response.body);
            final isConfigured = data['configured'] as bool;

            if (!isConfigured) {
              final hiorgV2 = data['hiorgV2'] as Map<String, dynamic>?;
              if (hiorgV2 != null) {
                final setupClientId = hiorgV2['clientId'] as String?;

                if (setupClientId != null) {
                  if (mounted) {
                    await showDialog(
                      context: context,
                      barrierDismissible: false,
                      builder: (ctx) => BaseInfoDialog(
                        title: AppLocalizations.of(context)!.hiorgSetupTitle,
                        content: AppLocalizations.of(context)!.hiorgSetupMessage(contactForMessage()),
                        confirmText: AppLocalizations.of(context)!.continueButton,
                        onConfirm: () => Navigator.of(ctx).pop(),
                      ),
                    );
                  }

                  try {
                    await authenticate(
                      authIssuer: Uri.parse(authIssuer),
                      clientId: setupClientId,
                      initialHiOrgSetup: true,
                      context: context,
                    );

                    SuccessNotification(
                      AppLocalizations.of(context)!.hiorgSetupSuccess,
                    ).show(context);
                  } catch (e) {
                    ErrorNotification(
                      AppLocalizations.of(context)!.hiorgSetupFailed,
                    ).show(context);
                    return;
                  }

                  return;
                }
              } else {
              }
            }
          } else if (response.statusCode == 404) {
          }
        } catch (e) {
          ErrorNotification(
            AppLocalizations.of(context)!.loginFailed,
          ).show(context);
        }
      }

      if (mounted) {
        setState(() {
          _isWaitingForBrowserLogin = true;
        });
      }
      final tokens = await authenticate(
          authIssuer: Uri.parse(authIssuer),
          clientId: await SecureStore.read(key: "authClientId") ?? "",
          context: context);

      if (tokens != null) {
        final ok = await _finishAuthenticatedStartup(
          context,
          allowOfflineWithCurrentState: false,
          allowOfflineHiOrgGrace: false,
        );

        if (!ok) {
          ErrorNotification(
            AppLocalizations.of(context)!.loginFailed,
            Icons.error_outline,
          ).show(context);
        }
      } else {
        AppLogger.e('Login failed');
        ErrorNotification(
          AppLocalizations.of(context)!.loginFailed,
        ).show(context);
      }
    }catch(e){
      if (_loginCancelledByUser) {
        AppLogger.d('[OIDC] login cancelled by user');
      } else {
        AppLogger.e('[OIDC] login failed: $e');
        if (kIsWeb) {
          await OIDCWebAuth.instance.hardClearWebAuthState();
        }
        _markWebLoginFailed();
        ErrorNotification(
          AppLocalizations.of(context)!.loginFailed,
        ).show(context);
      }
    } finally {
      _loginCancelledByUser = false;
      if (mounted) {
        setState(() {
          _isLoggingIn = false;
          _isWaitingForBrowserLogin = false;
        });
      }
    }
  }

  Future<void> onPressed({bool force = false}) async {
    if (_isLoggingIn && !force) return;

    setState(() {
      _isLoggingIn = true;
    });
    try {
      if (kIsWeb) {
        AppLogger.i("WEB");
        E2EEStartupCoordinator.instance.reset(
          reason: 'backend/provider configuration changed',
        );
        E2EEPeerLockManager.instance.clearAll();
        await login();
        return;
      }
      AppLogger.i("APP");
      final input = urlController.text.trim();
      if (input.isEmpty) {
        ErrorNotification(
          AppLocalizations.of(context)!.backendServiceUrlEmpty,
        ).show(context);
        return;
      }
      String baseUrl;
      String? customerCode;
      if (input.startsWith('http://') || input.startsWith('https://')) {
        baseUrl = input;
      } else if (RegExp(r'^[a-zA-Z0-9-]+$').hasMatch(input)) {
        baseUrl = 'https://api.$input.${AppConfig.customerDomain}';
        customerCode = input;
      } else {
        ErrorNotification(
          AppLocalizations.of(context)!.backendServiceUrlInvalid,
          Icons.error_outline,
        ).show(context);
        return;
      }
      if (!await _confirmForeignServer(input)) return;
      String url;
      if (baseUrl.endsWith('/')) {
        url = '${baseUrl}v1/meta';
      } else {
        url = '$baseUrl/v1/meta';
      }
      final response = await http.get(Uri.parse(url)).timeout(
        const Duration(seconds: 3),
        onTimeout: () {
          return http.Response('Error', 408);
        },
      );
      ErrorReportStore.recordLoginResponse(response, 'GET', Uri.parse(url));
      if (response.statusCode == 200) {
        try {
          final content = json.decode(response.body);
          final provider = content['authProviderId'];
          await SecureStore.write(key: "authProviderId", value: provider);
          await SecureStore.write(key: "authUrl", value: content['authUrl']);
          await SecureStore.write(key: "authClientId", value: content['authClientId']);
          await SecureStore.write(key: "apiUrl", value: baseUrl);
          await SecureStore.write(key: "authIssuer", value: content['authIssuer']);

          if (provider.toLowerCase() != 'hiorg') {
            await SecureStore.write(key: "certsUrl", value: content['certsUrl']);
            await SecureStore.write(key: "authLogoutUrl", value: content['authLogoutUrl']);
          }
          if (customerCode != null) {
            await RecentCustomerCodes.add(customerCode);
          }
          E2EEStartupCoordinator.instance.reset(
            reason: 'backend/provider configuration changed',
          );
          E2EEPeerLockManager.instance.clearAll();
          await login();
        } catch (e) {
          AppLogger.i('Error parsing response: $e');
          ErrorNotification(
            AppLocalizations.of(context)!.backendServiceError,
          ).show(context);
        }
      } else {
        ErrorNotification(
          AppLocalizations.of(context)!.backendServiceUrlNotReachable,
        ).show(context);
      }
    } finally {
      if (mounted) {
        setState(() {
          _isLoggingIn = false;
        });
      }
    }
  }

  Widget _recentCodeChip(String code) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final accent = isDark ? const Color(0xFF64B5F6) : const Color(0xFF3B82F6);
    final enabled = !_isLoggingIn;

    return Material(
      color: accent.withValues(alpha: enabled ? 0.10 : 0.05),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(8),
        side: BorderSide(color: accent.withValues(alpha: enabled ? 0.45 : 0.2)),
      ),
      child: InkWell(
        borderRadius: BorderRadius.circular(8),
        onTap: enabled ? () => setState(() => urlController.text = code) : null,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
          child: Text(
            code,
            style: TextStyle(
              color: accent.withValues(alpha: enabled ? 1 : 0.5),
              fontWeight: FontWeight.w600,
              fontSize: 13,
            ),
          ),
        ),
      ),
    );
  }

  Future<void> openUrl(String url) async {
    final uri = Uri.parse(url);
    final ok = await launchUrl(uri, mode: LaunchMode.externalApplication);
    if (!ok && mounted) {
      ErrorNotification(AppLocalizations.of(context)!.backendServiceUrlInvalid).show(context);
    }
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;

    return Scaffold(
      appBar: AppBar(
      ),
      body: SafeArea(
        child: LayoutBuilder(
          builder: (context, constraints) {
            final bottomInset = MediaQuery.of(context).viewInsets.bottom;
            return SingleChildScrollView(
              padding: EdgeInsets.fromLTRB(16, 16, 16, 16 + bottomInset),
              child: Align(
                alignment: Alignment.topCenter,
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 700),
                  child: Card(
                    elevation: 6,
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                    child: Padding(
                      padding: const EdgeInsets.all(20),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Row(
                            children: [
                              GestureDetector(
                                onTap: kIsWeb ? null : _handleLogoTap,
                                child: Container(
                                  width: 56,
                                  height: 56,
                                  padding: const EdgeInsets.all(8),
                                  decoration: BoxDecoration(
                                    color: scheme.primary.withValues(alpha: 0.12),
                                    borderRadius: BorderRadius.circular(20),
                                  ),
                                  child: ClipRRect(
                                    borderRadius: BorderRadius.circular(10),
                                    child: SvgPicture.asset(
                                      'assets/icon.svg',
                                      fit: BoxFit.contain,
                                      semanticsLabel: 'App Logo',
                                      placeholderBuilder: (context) => Icon(Icons.cloud, color: scheme.primary, size: 28),
                                    ),
                                  ),
                                ),
                              ),
                              const SizedBox(width: 16),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      AppLocalizations.of(context)!.backendServiceInfoTitle,
                                      style: Theme.of(context).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.bold),
                                    ),
                                    if (!kIsWeb) ...[
                                      const SizedBox(height: 6),
                                      Text(
                                        AppLocalizations.of(context)!.backendServiceInfoBody('https://api.musterverein.${AppConfig.customerDomain}'),
                                        style: Theme.of(context).textTheme.bodyMedium,
                                      ),
                                    ],
                                  ],
                                ),
                              ),
                              if (AppConfig.websiteUrl.isNotEmpty)
                                IconButton(
                                  onPressed: () => openUrl(AppConfig.websiteUrl),
                                  icon: Icon(Icons.open_in_new, color: scheme.primary),
                                  tooltip: AppLocalizations.of(context)!.manufacturerWebsite,
                                ),
                            ],
                          ),
                          const SizedBox(height: 18),

                          if (!kIsWeb) ...[
                            Row(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Expanded(
                                  child: ValueListenableBuilder<TextEditingValue>(
                                    valueListenable: urlController,
                                    builder: (context, value, _) {
                                      return TextFormField(
                                        controller: urlController,
                                        keyboardType: TextInputType.url,
                                        enabled: !_isLoggingIn,
                                        decoration: InputDecoration(
                                          prefixIcon: const Icon(Icons.link),
                                          hintText: AppLocalizations.of(context)!.backendServiceUrl,
                                          border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                                          suffixIcon: (!_isLoggingIn && value.text.isNotEmpty)
                                              ? IconButton(
                                                  icon: const Icon(Icons.clear),
                                                  onPressed: () => setState(() => urlController.clear()),
                                                )
                                              : null,
                                        ),
                                        onFieldSubmitted: (_) => onPressed(),
                                      );
                                    },
                                  ),
                                ),
                                if (!kIsWeb) ...[
                                  const SizedBox(width: 4),
                                  BackendServiceQrScannerButton(
                                    onScanned: (url) {
                                      setState(() => urlController.text = url);
                                      onPressed();
                                    },
                                  ),
                                ],
                              ],
                            ),
                            if (_recentCustomerCodes.isNotEmpty) ...[
                              const SizedBox(height: 10),
                              Align(
                                alignment: Alignment.centerLeft,
                                child: Text(
                                  AppLocalizations.of(context)!.backendServiceRecentCodes,
                                  style: Theme.of(context).textTheme.labelSmall?.copyWith(
                                        color: scheme.onSurfaceVariant,
                                      ),
                                ),
                              ),
                              const SizedBox(height: 6),
                              SizedBox(
                                width: double.infinity,
                                child: SingleChildScrollView(
                                  scrollDirection: Axis.horizontal,
                                  child: Row(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      for (final code in _recentCustomerCodes) ...[
                                        _recentCodeChip(code),
                                        const SizedBox(width: 8),
                                      ],
                                    ],
                                  ),
                                ),
                              ),
                            ],
                            const SizedBox(height: 12),
                          ],

                          ValueListenableBuilder<StartupStep?>(
                            valueListenable: _startupStep,
                            builder: (context, step, loginButton) => AnimatedSwitcher(
                              duration: const Duration(milliseconds: 350),
                              switchInCurve: Curves.easeOutCubic,
                              switchOutCurve: Curves.easeInCubic,
                              transitionBuilder: (child, animation) => FadeTransition(
                                opacity: animation,
                                child: SizeTransition(sizeFactor: animation, alignment: Alignment.topCenter, child: child),
                              ),
                              child: step == null
                                  ? KeyedSubtree(key: const ValueKey('loginButton'), child: loginButton!)
                                  : StartupProgress(key: const ValueKey('startupProgress'), step: step),
                            ),
                            child: Row(
                            children: [
                              Expanded(
                                child: ElevatedButton(
                                  onPressed: _isLoggingIn ? null : onPressed,
                                  style: ElevatedButton.styleFrom(
                                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                                    padding: const EdgeInsets.symmetric(vertical: 14),
                                  ),
                                  child: _isLoggingIn
                                      ? SizedBox(
                                          height: 18,
                                          width: 18,
                                          child: CircularProgressIndicator(
                                            strokeWidth: 2.2,
                                            valueColor: AlwaysStoppedAnimation(Theme.of(context).colorScheme.onPrimary),
                                          ),
                                        )
                                      : Text(
                                          kIsWeb ? AppLocalizations.of(context)!.loginButton : AppLocalizations.of(context)!.backendServiceButton,
                                        ),
                                ),
                              ),
                            ],
                          ),
                          ),
                          if (_isWaitingForBrowserLogin) ...[
                            const SizedBox(height: 4),
                            Align(
                              alignment: Alignment.centerRight,
                              child: TextButton(
                                onPressed: _cancelPendingLogin,
                                child: Text(AppLocalizations.of(context)!.cancelButton),
                              ),
                            ),
                          ],
                          const SizedBox(height: 8),

                          Align(
                            alignment: Alignment.centerLeft,
                            child: Wrap(
                              spacing: 4,
                              runSpacing: 0,
                              children: [
                                // The login help of the web version also works without a link.
                                for (final link in kHelpLinks.where((link) =>
                                    link.url.isNotEmpty || (kIsWeb && link == kKnownIssuesLink)))
                                  TextButton.icon(
                                    onPressed: kIsWeb && link == kKnownIssuesLink
                                        ? () => _showWebLoginProblemsDialog(context)
                                        : () => openHelpLink(context, link.url),
                                    style: _webLoginFailed && link == kKnownIssuesLink
                                        ? TextButton.styleFrom(foregroundColor: Colors.deepOrange)
                                        : null,
                                    icon: _webLoginFailed && link == kKnownIssuesLink
                                        ? Badge(
                                            label: const Text('!'),
                                            backgroundColor: Colors.deepOrange,
                                            child: Icon(link.icon, size: 18),
                                          )
                                        : Icon(link.icon, size: 18),
                                    label: Text(link == kKnownIssuesLink
                                        ? AppLocalizations.of(context)!.helpLoginProblems
                                        : link.title(AppLocalizations.of(context)!)),
                                  ),
                                if (AppConfig.websiteUrl.isNotEmpty)
                                  TextButton(
                                    onPressed: () => openUrl(AppConfig.websiteUrl),
                                    child: Text(AppLocalizations.of(context)!.manufacturerWebsite),
                                  ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            );
          },
        ),
      ),
    );
  }
}
