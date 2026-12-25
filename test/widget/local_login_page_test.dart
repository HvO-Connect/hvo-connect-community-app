import 'package:app/l10n/gen/app_localizations.dart';
import 'package:app/src/auth/local_login.dart';
import 'package:app/src/auth/local_login_page.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:local_auth/local_auth.dart';
import 'package:local_auth_android/local_auth_android.dart';

class _FakeAuth implements LocalAuthentication {
  bool supported = true;
  Object? isSupportedError;
  // Results of the next login attempts, in order.
  final List<Object> authResults = [];
  int authCalls = 0;
  Iterable<AuthMessages>? lastMessages;

  @override
  Future<bool> isDeviceSupported() async {
    if (isSupportedError != null) throw isSupportedError!;
    return supported;
  }

  @override
  Future<bool> authenticate({
    required String localizedReason,
    Iterable<AuthMessages> authMessages = const [],
    bool biometricOnly = false,
    bool sensitiveTransaction = true,
    bool persistAcrossBackgrounding = false,
  }) async {
    authCalls++;
    lastMessages = authMessages;
    final next = authResults.removeAt(0);
    if (next is bool) return next;
    throw next;
  }

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

LocalAuthException _authError(LocalAuthExceptionCode code) => LocalAuthException(code: code);

void main() {
  group('LocalLogin.unlock', () {
    Future<LocalUnlockResult> unlockWith(_FakeAuth auth) =>
        LocalLogin(auth: auth).unlock(reason: 'r', promptTitle: 't', promptHint: 'h');

    test('does not prompt on a device without screen lock', () async {
      final auth = _FakeAuth()..supported = false;
      expect(await unlockWith(auth), LocalUnlockResult.noScreenLock);
      expect(auth.authCalls, 0);
    });

    test('only a confirmed authentication unlocks', () async {
      expect(await unlockWith(_FakeAuth()..authResults.add(true)), LocalUnlockResult.unlocked);
      expect(await unlockWith(_FakeAuth()..authResults.add(false)), LocalUnlockResult.canceled);
    });

    test('maps the plugin errors and never unlocks', () async {
      const expected = {
        LocalAuthExceptionCode.noCredentialsSet: LocalUnlockResult.noScreenLock,
        LocalAuthExceptionCode.noBiometricsEnrolled: LocalUnlockResult.noScreenLock,
        LocalAuthExceptionCode.noBiometricHardware: LocalUnlockResult.noScreenLock,
        LocalAuthExceptionCode.userCanceled: LocalUnlockResult.canceled,
        LocalAuthExceptionCode.systemCanceled: LocalUnlockResult.canceled,
        LocalAuthExceptionCode.timeout: LocalUnlockResult.canceled,
        LocalAuthExceptionCode.temporaryLockout: LocalUnlockResult.lockedOut,
        LocalAuthExceptionCode.biometricLockout: LocalUnlockResult.lockedOut,
        LocalAuthExceptionCode.uiUnavailable: LocalUnlockResult.failed,
        LocalAuthExceptionCode.authInProgress: LocalUnlockResult.failed,
        LocalAuthExceptionCode.biometricHardwareTemporarilyUnavailable: LocalUnlockResult.failed,
      };
      for (final code in LocalAuthExceptionCode.values) {
        final result = await unlockWith(_FakeAuth()..authResults.add(_authError(code)));
        expect(result, isNot(LocalUnlockResult.unlocked), reason: '$code');
        if (expected.containsKey(code)) expect(result, expected[code], reason: '$code');
      }
    });

    test('fails closed when the device check itself throws', () async {
      final auth = _FakeAuth()..isSupportedError = Exception('no plugin');
      expect(await unlockWith(auth), LocalUnlockResult.failed);
      expect(auth.authCalls, 0);
    });

    test('passes the localized texts to the Android prompt', () async {
      final auth = _FakeAuth()..authResults.add(true);
      await LocalLogin(auth: auth).unlock(reason: 'r', promptTitle: 'Titel', promptHint: 'Hinweis');
      final messages = auth.lastMessages!.whereType<AndroidAuthMessages>().single;
      expect(messages.signInTitle, 'Titel');
      expect(messages.signInHint, 'Hinweis');
    });
  });

  group('LocalLoginPage', () {
    late int unlockedCalls;

    setUp(() {
      unlockedCalls = 0;
      LocalLoginPage.isUnlocked = false;
    });

    Future<AppLocalizations> pumpPage(WidgetTester tester, _FakeAuth auth) async {
      await tester.pumpWidget(MaterialApp(
        locale: const Locale('de'),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: LocalLoginPage(
          localLogin: LocalLogin(auth: auth),
          onUnlocked: () => unlockedCalls++,
        ),
      ));
      await tester.pumpAndSettle();
      return AppLocalizations.of(tester.element(find.byType(LocalLoginPage)))!;
    }

    testWidgets('no screen lock: hint page, no access, and it stays open', (tester) async {
      final auth = _FakeAuth()..supported = false;
      final l10n = await pumpPage(tester, auth);

      expect(find.text(l10n.localAuthNoLockTitle), findsOneWidget);
      expect(unlockedCalls, 0);

      await tester.tap(find.text(l10n.localAuthCheckAgain));
      await tester.pumpAndSettle();
      await tester.tap(find.text(l10n.localAuthCheckAgain));
      await tester.pumpAndSettle();
      await tester.tap(find.text(l10n.localAuthCheckAgain));
      await tester.pumpAndSettle();

      expect(find.text(l10n.localAuthNoLockTitle), findsOneWidget);
      expect(unlockedCalls, 0);
    });

    testWidgets('screen lock set up in the settings: checks again on return', (tester) async {
      final auth = _FakeAuth()..supported = false;
      final l10n = await pumpPage(tester, auth);
      expect(find.text(l10n.localAuthNoLockTitle), findsOneWidget);

      auth.supported = true;
      auth.authResults.add(true);
      tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed);
      await tester.pump();

      expect(unlockedCalls, 1);
    });

    testWidgets('canceled prompt: no access, no automatic retry, unlock button retries', (tester) async {
      final auth = _FakeAuth()..authResults.add(_authError(LocalAuthExceptionCode.userCanceled));
      final l10n = await pumpPage(tester, auth);

      expect(find.text(l10n.localAuthCanceledTitle), findsOneWidget);
      expect(unlockedCalls, 0);
      expect(LocalLoginPage.isUnlocked, isFalse);

      tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed);
      await tester.pumpAndSettle();
      expect(auth.authCalls, 1);

      auth.authResults.add(true);
      await tester.tap(find.text(l10n.localAuthUnlockButton));
      await tester.pump();

      expect(auth.authCalls, 2);
      expect(unlockedCalls, 1);
      expect(LocalLoginPage.isUnlocked, isTrue);
    });

    testWidgets('lockout and errors get their own page without access', (tester) async {
      final lockedOut = _FakeAuth()..authResults.add(_authError(LocalAuthExceptionCode.temporaryLockout));
      var l10n = await pumpPage(tester, lockedOut);
      expect(find.text(l10n.localAuthLockedOutTitle), findsOneWidget);

      await tester.pumpWidget(const SizedBox());
      final failed = _FakeAuth()..isSupportedError = Exception('no plugin');
      l10n = await pumpPage(tester, failed);
      expect(find.text(l10n.localAuthFailedTitle), findsOneWidget);
      expect(unlockedCalls, 0);
      expect(LocalLoginPage.isUnlocked, isFalse);
    });
  });
}
