import 'package:app/components/app_version.dart';
import 'package:app/components/early_access_badge.dart';
import 'package:app/components/help_links.dart';
import 'package:app/l10n/gen/app_localizations.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';

Widget _app(Widget child) => MaterialApp(
      locale: const Locale('de'),
      localizationsDelegates: const [
        AppLocalizations.delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
      ],
      supportedLocales: AppLocalizations.supportedLocales,
      home: child,
    );

void main() {
  final appVersion = AppVersion.instance;

  tearDown(() {
    appVersion.earlyAccess = false;
    appVersion.earlyAccessUrl = null;
    debugDefaultTargetPlatformOverride = null;
  });

  test('loadEarlyAccess: stored values, empty url → null, nothing stored → false', () async {
    FlutterSecureStorage.setMockInitialValues({'earlyAccess': 'true', 'earlyAccessUrl': ''});
    await appVersion.loadEarlyAccess();
    expect(appVersion.earlyAccess, isTrue);
    expect(appVersion.earlyAccessUrl, isNull);

    FlutterSecureStorage.setMockInitialValues({});
    await appVersion.loadEarlyAccess();
    expect(appVersion.earlyAccess, isFalse);
  });

  test('platform guide links', () {
    debugDefaultTargetPlatformOverride = TargetPlatform.iOS;
    expect(earlyAccessGuideUrl(), endsWith('#anleitung-ios'));
    debugDefaultTargetPlatformOverride = TargetPlatform.android;
    expect(earlyAccessGuideUrl(), endsWith('#anleitung-android'));
  });

  testWidgets('badge hidden without early access', (tester) async {
    await tester.pumpWidget(_app(const Scaffold(body: EarlyAccessBadge())));
    expect(find.text('Early Access'), findsNothing);
  });

  testWidgets('badge tap shows sheet with guide and download', (tester) async {
    appVersion.earlyAccess = true;
    appVersion.earlyAccessUrl = 'https://testflight.apple.com/join/UZqxdhWD';
    await tester.pumpWidget(_app(const Scaffold(body: EarlyAccessBadge())));
    await tester.tap(find.text('Early Access'));
    await tester.pumpAndSettle();
    expect(find.text('Anleitung für dein Gerät'), findsOneWidget);
    expect(find.text('Neueste Version herunterladen'), findsOneWidget);
    expect(find.text('Mehr zum Programm'), findsOneWidget);
  });

  testWidgets('update page unchanged without early access', (tester) async {
    await tester.pumpWidget(_app(const ForceUpdatePage(storeUrl: 'x')));
    expect(find.text('Update erforderlich'), findsOneWidget);
    expect(find.text('Anleitung anzeigen'), findsNothing);
  });

  testWidgets('update page with early access on iOS', (tester) async {
    debugDefaultTargetPlatformOverride = TargetPlatform.iOS;
    appVersion.earlyAccess = true;
    await tester.pumpWidget(_app(const ForceUpdatePage(storeUrl: 'x')));
    expect(find.text('Neue Version verfügbar'), findsOneWidget);
    expect(find.textContaining('TestFlight'), findsOneWidget);
    expect(find.text('Anleitung anzeigen'), findsOneWidget);
    debugDefaultTargetPlatformOverride = null;
  });
}
