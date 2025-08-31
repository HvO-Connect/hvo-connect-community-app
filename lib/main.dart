import 'package:app/components/notifier/protocol_evaluation_notifier.dart';
import 'package:app/src/auth/local_login_page.dart';
import 'package:app/src/secure_store.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_gen/gen_l10n/app_localizations.dart';
import 'package:app/components/notifier/online_status_notifier.dart';
import 'package:app/components/online_status_banner.dart';
import 'package:package_info_plus/package_info_plus.dart';
import 'package:provider/provider.dart';
import 'package:app/components/notifier/user_manager_notifier.dart';
import 'package:app/components/notifier/language_notifier.dart';
import 'package:app/components/notifier/theme_notifier.dart';
import 'package:app/components/notifier/category_change_notifier.dart';
import 'components/notifier/navbar_notifier.dart';
import 'package:app/components/deep_link_handler.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final info = await PackageInfo.fromPlatform();
  final currentVersion = info.version;
  final storedVersion = await SecureStore.read(key: 'appVersion');

  if (storedVersion == null || storedVersion != currentVersion) {
    await SecureStore.write(key: 'appVersion', value: currentVersion);
  }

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
  @override
  void initState() {
    super.initState();

    WidgetsBinding.instance.addPostFrameCallback((_) {
      widget.deepLinkHandler.init(context);
    });
  }

  // This widget is the root of your application.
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
          create: (_) => ProtocolEvaluationNotifier(),
        ),
        ChangeNotifierProvider(
            create: (_) => BottomNavNotifier()
        ),
      ],
      child: Builder(
        builder: (context) {
          return MaterialApp(
            title: 'HvO-Connect-Community',
            theme: ThemeData(
              splashColor: Colors.transparent,
              highlightColor: Colors.transparent,
              colorScheme: ColorScheme.light(
                primary: Colors.blueGrey, // Primärfarbe für Buttons, Akzente usw.
                onPrimary: Color(0xFFABB1B1), // Textfarbe auf primären Elementen
                surface: Color(0xFFDFDFDF), // Hintergrundfarbe für Oberflächen wie Karten, Dialoge
                onSurface: Color(0xFF000000), // Textfarbe auf Oberflächen (dunkles Grau)
              ),
              elevatedButtonTheme: ElevatedButtonThemeData(
                style: ElevatedButton.styleFrom(
                  foregroundColor: Colors.white, // Textfarbe auf ElevatedButton
                  backgroundColor: Colors.blueGrey, // Hintergrundfarbe des ElevatedButton
                ),
              ),
              outlinedButtonTheme: OutlinedButtonThemeData(
                style: OutlinedButton.styleFrom(
                  foregroundColor: Colors.white, // Textfarbe
                  backgroundColor: Colors.blueGrey, // Hintergrundfarbe (wie bei ElevatedButton)
                  side: BorderSide(color: Colors.blueGrey), // Rahmenfarbe
                ),
              ),
              cardTheme: CardTheme(
                color: Color(0xFFD1D1D1), // Spezifische Hintergrundfarbe für Cards
                shadowColor: Color(0xFF9E9E9E), // Optional: Schattenfarbe
              ),
              chipTheme: ChipThemeData(
                backgroundColor: Colors.grey, // Hintergrundfarbe für nicht ausgewählte Chips
                selectedColor: Colors.blueGrey, // Hintergrundfarbe für ausgewählte Chips
                secondarySelectedColor: Colors.blueGrey, // Sekundäre Auswahlfarbe
                labelStyle: const TextStyle(color: Colors.black), // Textfarbe für nicht ausgewählte Chips
                secondaryLabelStyle: const TextStyle(color: Colors.black), // Textfarbe für ausgewählte Chips
                surfaceTintColor: Colors.transparent, // Verhindert ungewollte Farbüberlagerungen
                side: BorderSide(color: Colors.transparent), // Keine Rahmenfarbe
                shadowColor: Colors.transparent, // Schatten entfernen
              ),
              timePickerTheme: TimePickerThemeData(
                dayPeriodColor: WidgetStateColor.resolveWith((states) {
                  if (states.contains(WidgetState.selected)) {
                    return Colors.blueGrey; // Hintergrundfarbe der ausgewählten AM/PM-Schaltfläche
                  }
                  return Colors.white; // Hintergrund, wenn nicht ausgewählt
                }),
                dayPeriodTextColor: WidgetStateColor.resolveWith((states) {
                  if (states.contains(WidgetState.selected)) {
                    return Colors.black;
                  }
                  return Colors.black;
                }),
              ),
              inputDecorationTheme: InputDecorationTheme(
                hintStyle: TextStyle(
                  color: Colors.grey,
                  fontStyle: FontStyle.italic,
                ),
                labelStyle: TextStyle(
                  color: Colors.grey,
                  fontStyle: FontStyle.italic,
                ),
              ),
              appBarTheme: const AppBarTheme(
                backgroundColor: Color(0xFFDFDFDF), // Hintergrund der AppBar
                foregroundColor: Color(0xFF202020), // Textfarbe in der AppBar (dunkles Grau)
                systemOverlayStyle: SystemUiOverlayStyle(
                  statusBarColor: Color(0xFFDFDFDF), // Status bar
                ),
              ),
              useMaterial3: true,
            ),

            darkTheme: ThemeData(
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
                ),
              ),
              outlinedButtonTheme: OutlinedButtonThemeData(
                style: OutlinedButton.styleFrom(
                  foregroundColor: Colors.white, // Textfarbe
                  backgroundColor: Color(0xFF3E525A), // Hintergrundfarbe (wie bei ElevatedButton)
                  side: BorderSide(color: Color(0xFF3E525A)), // Rahmenfarbe
                ),
              ),
              cardTheme: CardTheme(
                color: Color(0xFF3A3A3A),
                shadowColor: Color(0xFF4E4E4E),
              ),
              chipTheme: ChipThemeData(
                backgroundColor: Colors.grey, // Hintergrundfarbe für nicht ausgewählte Chips
                selectedColor: Colors.blueGrey, // Hintergrundfarbe für ausgewählte Chips
                secondarySelectedColor: Colors.blueGrey, // Sekundäre Auswahlfarbe
                labelStyle: const TextStyle(color: Colors.black), // Textfarbe für nicht ausgewählte Chips
                secondaryLabelStyle: const TextStyle(color: Colors.black), // Textfarbe für ausgewählte Chips
                surfaceTintColor: Colors.transparent, // Verhindert ungewollte Farbüberlagerungen
                side: BorderSide(color: Colors.transparent), // Keine Rahmenfarbe
                shadowColor: Colors.transparent, // Schatten entfernen
              ),
              timePickerTheme: TimePickerThemeData(
                dayPeriodColor: WidgetStateColor.resolveWith((states) {
                  if (states.contains(WidgetState.selected)) {
                    return Colors.blueGrey; // Hintergrundfarbe der ausgewählten AM/PM-Schaltfläche
                  }
                  return Colors.grey[800]!; // Hintergrund, wenn nicht ausgewählt
                }),
                dayPeriodTextColor: WidgetStateColor.resolveWith((states) {
                  if (states.contains(WidgetState.selected)) {
                    return Colors.white;
                  }
                  return Colors.white70;
                }),
              ),
              inputDecorationTheme: InputDecorationTheme(
                hintStyle: TextStyle(
                  color: Colors.grey,
                  fontStyle: FontStyle.italic,
                ),
                labelStyle: TextStyle(
                  color: Colors.grey,
                  fontStyle: FontStyle.italic,
                ),
              ),
              appBarTheme: const AppBarTheme(
                backgroundColor: Color(0xFF191919),
                foregroundColor: Colors.white,
                systemOverlayStyle: SystemUiOverlayStyle(
                  statusBarColor: Color(0xFF191919), // Status bar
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

              return ScaffoldMessenger(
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
              );
            },
            home: const LocalLoginPage(),
          );
        },
      ),
    );
  }
}
