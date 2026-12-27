import 'package:app/components/app_logger.dart';
import 'package:app/components/app_storage_guard.dart';
import 'package:app/src/auth/local_login_page.dart';
import 'package:app/src/secure_store.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:app/l10n/gen/app_localizations.dart';
import 'package:app/components/notifier/online_status_notifier.dart';
import 'package:app/components/online_status_banner.dart';
import 'package:flutter_native_splash/flutter_native_splash.dart';
import 'package:package_info_plus/package_info_plus.dart';
import 'package:provider/provider.dart';
import 'package:app/components/notifier/user_manager_notifier.dart';
import 'package:app/components/notifier/language_notifier.dart';
import 'package:app/components/notifier/theme_notifier.dart';
import 'package:app/components/notifier/category_change_notifier.dart';
import 'components/app_version.dart';
import 'components/notifier/navbar_notifier.dart';
import 'package:app/components/deep_link_handler.dart';
import 'package:app/components/alarm_import_service.dart';
import 'package:app/components/field_handler/fields/personal_data_field.dart';
import 'package:app/components/notification_bar.dart';
import 'package:app/src/auth/web_support/oidc_web_auth.dart';
import 'package:app/src/db/database_service.dart';
import 'package:app/src/db/web_database_opener.dart';
import 'package:flutter/foundation.dart';

final GlobalKey<NavigatorState> navigatorKey = GlobalKey<NavigatorState>();

Future<void> main() async {
  final widgetsBinding = WidgetsFlutterBinding.ensureInitialized();
  FlutterNativeSplash.preserve(widgetsBinding: widgetsBinding);
  await SystemChrome.setEnabledSystemUIMode(
    SystemUiMode.manual,
    overlays: [SystemUiOverlay.top],
  );
  AppLogger.init(enableInRelease: false, minLevel: 0);

  await AppStorageGuard.clearTemporaryFiles();
  await AppStorageGuard.excludeAppDataFromBackup();

  final info = await PackageInfo.fromPlatform();
  final currentVersion = info.version;
  final storedVersion = await SecureStore.read(key: 'appVersion');

  if (storedVersion == null || storedVersion != currentVersion) {
    await SecureStore.write(key: 'appVersion', value: currentVersion);
  }

  await AppVersion.instance.loadEarlyAccess();
  final deepLinkHandler = DeepLinkHandler();
  await deepLinkHandler.handleInitialUri();

  runApp(MyApp(deepLinkHandler: deepLinkHandler));
}

class MyApp extends StatefulWidget {
  final DeepLinkHandler deepLinkHandler;
  const MyApp({super.key, required this.deepLinkHandler});

  @override
  State<MyApp> createState() => _MyAppState();
}

class _MyAppState extends State<MyApp> {
  final appVersion = AppVersion.instance;

  @override
  void initState() {
    super.initState();

    WidgetsBinding.instance.addPostFrameCallback((_) {
      widget.deepLinkHandler.init(context);
      FlutterNativeSplash.remove();

      DeepLinkHandler.onAlarmImport = (alarmData, source) {
        if (!kIsWeb && !LocalLoginPage.isUnlocked) return;

        final currentContext = navigatorKey.currentContext;
        if (currentContext == null || !currentContext.mounted) {
          return;
        }

        try {
          final userManager = currentContext.read<UserManager>();
          final currentUser = userManager.currentUser;

          if (currentUser != null && currentUser.groupPermissions.isNotEmpty) {
            DeepLinkHandler.pendingAlarmData = null;
            DeepLinkHandler.pendingAlarmSource = null;

            AlarmImportService.handleAlarmImport(currentContext, alarmData, source);
          } else {
            AppLogger.d('User not logged in yet, data stays in pending for HomePage');
          }
        } catch (e) {
          AppLogger.e('[main.dart] Error checking user status: $e');
          AppLogger.e('[main.dart] Data stays in pending for HomePage');
        }
      };

      if (kIsWeb) {
        DatabaseService.onWebStorageNotice = _showWebStorageNotice;
      }

      appVersion.attachNavigator(navigatorKey);
      appVersion.startPeriodicChecks(interval: const Duration(minutes: 6));
    });
  }

  // Informs the user about a problem with the web database.
  void _showWebStorageNotice(WebStorageNotice notice) {
    final context = navigatorKey.currentContext;
    final overlay = navigatorKey.currentState?.overlay;
    if (context == null || !context.mounted) return;
    final l10n = AppLocalizations.of(context)!;
    switch (notice.kind) {
      case WebStorageNoticeKind.unreachable:
        ErrorNotification(l10n.webStorageUnreachable).show(context, overlay: overlay);
      case WebStorageNoticeKind.serverError:
        ErrorNotification(l10n.webStorageServerError).show(context, overlay: overlay);
      case WebStorageNoticeKind.unsyncedDataDiscarded:
        ErrorNotification(l10n.webStorageUnsyncedDiscarded(notice.unsyncedCount)).show(context, overlay: overlay);
      case WebStorageNoticeKind.unauthorized:
        OIDCWebAuth.instance.logout(context);
    }
  }

  @override
  void dispose() {
    appVersion.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider(
          create: (_) => UserManager(),
        ),
        ChangeNotifierProvider(
          create: (_) => OnlineStatusNotifier(),
        ),
        ChangeNotifierProvider(
          create: (_) => LocaleManager(),
        ),
        ChangeNotifierProvider(
          create: (_) => ThemeManager(),
        ),
        ChangeNotifierProvider(
          create: (_) => MandatoryStatusNotifier(),
        ),
        ChangeNotifierProvider(
            create: (_) => BottomNavNotifier()
        ),
        Provider<PersonalDataServices>.value(value: const PersonalDataServices()),
      ],
      child: Builder(
        builder: (context) {
          return MaterialApp(
            navigatorKey: navigatorKey,
            title: 'HvO-Connect',
            scrollBehavior: const MaterialScrollBehavior().copyWith(
              keyboardDismissBehavior:
              ScrollViewKeyboardDismissBehavior.onDrag,
            ),
            theme: ThemeData(
              splashFactory: InkSparkle.splashFactory,
              splashColor: Colors.transparent,
              highlightColor: Colors.transparent,
              colorScheme: ColorScheme.light(
                primary: Colors.blueGrey,
                onPrimary: Color(0xFFABB1B1),
                surface: Color(0xFFF4F4F4),
                onSurface: Color(0xFF000000),
              ),
              elevatedButtonTheme: ElevatedButtonThemeData(
                style: ElevatedButton.styleFrom(
                  foregroundColor: Colors.white,
                  backgroundColor: Colors.blueGrey,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(16),
                  ),
                ),
              ),
              outlinedButtonTheme: OutlinedButtonThemeData(
                style: OutlinedButton.styleFrom(
                  foregroundColor: Colors.white,
                  backgroundColor: Colors.blueGrey,
                  side: BorderSide(color: Colors.blueGrey),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(16),
                  ),
                ),
              ),
              textButtonTheme: TextButtonThemeData(
                style: TextButton.styleFrom(
                  foregroundColor: Colors.blueGrey,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(16),
                  ),
                ),
              ),
              floatingActionButtonTheme: FloatingActionButtonThemeData(
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(16),
                ),
              ),
              cardTheme: const CardThemeData(
                color: Color(0xFFFFFFFF),
                shadowColor: Color(0xFF9E9E9E),
              ),
              chipTheme: ChipThemeData(
                backgroundColor: Colors.grey,
                selectedColor: const Color(0xFF4C6E77),
                secondarySelectedColor: const Color(0xFF4C6E77),
                labelStyle: const TextStyle(color: Colors.black),
                secondaryLabelStyle: const TextStyle(color: Colors.black),
                surfaceTintColor: Colors.transparent,
                side: BorderSide(color: Colors.transparent),
                shadowColor: Colors.transparent,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
              ),
              checkboxTheme: CheckboxThemeData(
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(6)),
                side: const BorderSide(color: Color(0xFF8FA3A3), width: 1.4),
                fillColor: WidgetStateProperty.resolveWith((states) {
                  if (states.contains(WidgetState.selected)) {
                    return const Color(0xFF4C6E77);
                  }
                  return Colors.transparent;
                }),
                checkColor: const WidgetStatePropertyAll(Colors.white),
              ),
              radioTheme: RadioThemeData(
                fillColor: WidgetStateProperty.resolveWith((states) {
                  if (states.contains(WidgetState.selected)) {
                    return const Color(0xFF4C6E77);
                  }
                  return const Color(0xFF8FA3A3);
                }),
              ),
              timePickerTheme: TimePickerThemeData(
                dayPeriodColor: WidgetStateColor.resolveWith((states) {
                  if (states.contains(WidgetState.selected)) {
                    return Colors.blueGrey;
                  }
                  return Colors.white;
                }),
                dayPeriodTextColor: WidgetStateColor.resolveWith((states) {
                  if (states.contains(WidgetState.selected)) {
                    return Colors.black;
                  }
                  return Colors.black;
                }),
              ),
              inputDecorationTheme: InputDecorationTheme(
                filled: true,
                fillColor: const Color(0xFFE3ECEC),
                hintStyle: TextStyle(
                  color: Colors.grey,
                  fontStyle: FontStyle.italic,
                ),
                labelStyle: TextStyle(
                  color: Colors.grey,
                  fontStyle: FontStyle.italic,
                ),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: const BorderSide(color: Color(0xFFB7C7C7), width: 1),
                ),
                enabledBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: const BorderSide(color: Color(0xFFB7C7C7), width: 1),
                ),
                focusedBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: const BorderSide(color: Color(0xFF4C6E77), width: 1.8),
                ),
              ),
              appBarTheme: const AppBarTheme(
                backgroundColor: Color(0xFFF4F4F4),
                foregroundColor: Color(0xFF202020),
                systemOverlayStyle: SystemUiOverlayStyle(
                  statusBarColor: Color(0xFFF4F4F4),
                ),
              ),
              useMaterial3: true,
            ),

            darkTheme: ThemeData(
              splashFactory: InkSparkle.splashFactory,
              splashColor: Colors.transparent,
              highlightColor: Colors.transparent,
              colorScheme: ColorScheme.dark(
                primary: Colors.blueGrey,
                onPrimary: Color(0xFF202020),
                surface: Color(0xFF191919),
                onSurface: Colors.white,
              ),
              elevatedButtonTheme: ElevatedButtonThemeData(
                style: ElevatedButton.styleFrom(
                  foregroundColor: Colors.white,
                  backgroundColor: Color(0xFF3E525A),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(16),
                  ),
                ),
              ),
              outlinedButtonTheme: OutlinedButtonThemeData(
                style: OutlinedButton.styleFrom(
                  foregroundColor: Colors.white,
                  backgroundColor: Color(0xFF3E525A),
                  side: BorderSide(color: Color(0xFF3E525A)),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(16),
                  ),
                ),
              ),
              textButtonTheme: TextButtonThemeData(
                style: TextButton.styleFrom(
                  foregroundColor: Colors.white70,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(16),
                  ),
                ),
              ),
              floatingActionButtonTheme: FloatingActionButtonThemeData(
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(16),
                ),
              ),
              cardTheme: const CardThemeData(
                color: Color(0xFF3A3A3A),
                shadowColor: Color(0xFF4E4E4E),
              ),
              chipTheme: ChipThemeData(
                backgroundColor: Colors.grey,
                selectedColor: const Color(0xFF82A9B0),
                secondarySelectedColor: const Color(0xFF82A9B0),
                labelStyle: const TextStyle(color: Colors.black),
                secondaryLabelStyle: const TextStyle(color: Colors.black),
                surfaceTintColor: Colors.transparent,
                side: BorderSide(color: Colors.transparent),
                shadowColor: Colors.transparent,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
              ),
              checkboxTheme: CheckboxThemeData(
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(6)),
                side: const BorderSide(color: Color(0xFF8FA8AC), width: 1.4),
                fillColor: WidgetStateProperty.resolveWith((states) {
                  if (states.contains(WidgetState.selected)) {
                    return const Color(0xFF82A9B0);
                  }
                  return Colors.transparent;
                }),
                checkColor: const WidgetStatePropertyAll(Color(0xFF14191B)),
              ),
              radioTheme: RadioThemeData(
                fillColor: WidgetStateProperty.resolveWith((states) {
                  if (states.contains(WidgetState.selected)) {
                    return const Color(0xFF82A9B0);
                  }
                  return const Color(0xFF8FA8AC);
                }),
              ),
              timePickerTheme: TimePickerThemeData(
                dayPeriodColor: WidgetStateColor.resolveWith((states) {
                  if (states.contains(WidgetState.selected)) {
                    return Colors.blueGrey;
                  }
                  return Colors.grey[800]!;
                }),
                dayPeriodTextColor: WidgetStateColor.resolveWith((states) {
                  if (states.contains(WidgetState.selected)) {
                    return Colors.white;
                  }
                  return Colors.white70;
                }),
              ),
              inputDecorationTheme: InputDecorationTheme(
                filled: true,
                fillColor: const Color(0xFF707374),
                hintStyle: TextStyle(
                  color: Colors.grey,
                  fontStyle: FontStyle.italic,
                ),
                labelStyle: TextStyle(
                  color: Colors.grey,
                  fontStyle: FontStyle.italic,
                ),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: const BorderSide(color: Color(0xFF8C8F90), width: 1),
                ),
                enabledBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: const BorderSide(color: Color(0xFF8C8F90), width: 1),
                ),
                focusedBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: const BorderSide(color: Color(0xFF82A9B0), width: 1.8),
                ),
              ),
              appBarTheme: const AppBarTheme(
                backgroundColor: Color(0xFF191919),
                foregroundColor: Colors.white,
                systemOverlayStyle: SystemUiOverlayStyle(
                  statusBarColor: Color(0xFF191919),
                ),
              ),
              useMaterial3: true,
            ),

            themeMode: context.watch<ThemeManager>().themeMode,
            localizationsDelegates: const [
              GlobalMaterialLocalizations.delegate,
              GlobalWidgetsLocalizations.delegate,
              GlobalCupertinoLocalizations.delegate,
              AppLocalizations.delegate,
            ],
            supportedLocales: const [
              Locale('en'),
              Locale('de'),
              Locale('uk'),
            ],
            locale: context.watch<LocaleManager>().locale,
            builder: (context, child) {
              if (child == null) return const SizedBox.shrink();

              return Actions(
                  actions: <Type, Action<Intent>>{
                  EditableTextTapOutsideIntent:
                  CallbackAction<EditableTextTapOutsideIntent>(
                  onInvoke: (intent) {
                  FocusManager.instance.primaryFocus?.unfocus();
                  return null;
                  },
                  ),
                  },
                  child: ScaffoldMessenger(
                child: Stack(
                  children: [
                    child,
                    const Positioned(
                      top: 0,
                      left: 0,
                      right: 0,
                      child: OnlineStatusBanner(),
                    ),
                  ],
                ),
              ),
              );
            },
            home: const LocalLoginPage(),
          );
        },
      ),
    );
  }
}
