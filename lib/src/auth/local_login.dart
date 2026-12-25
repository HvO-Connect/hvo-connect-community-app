import 'package:flutter/foundation.dart';
import 'package:local_auth/local_auth.dart';
import 'package:local_auth_android/local_auth_android.dart';
import '../../components/app_logger.dart';

// Result of the device unlock. Only "unlocked" opens the app.
enum LocalUnlockResult { unlocked, noScreenLock, canceled, lockedOut, failed }

class LocalLogin {
  LocalLogin({LocalAuthentication? auth}) : auth = auth ?? LocalAuthentication();

  final LocalAuthentication auth;

  // Whether the device supports local authentication.
  Future<bool> checkLocalAuthentication() async {
    bool canAuthenticate = false;
    try {
      if (kIsWeb){
        return false;
      }
      final bool canAuthenticateWithBiometrics = await auth.canCheckBiometrics;
      canAuthenticate = canAuthenticateWithBiometrics || await auth.isDeviceSupported();
    } catch (e) {
      AppLogger.e('LOCAL LOGIN', error: e);
    }
    return canAuthenticate;
  }

  // Asks for the screen lock of the device.
  // Every error counts as not unlocked.
  Future<LocalUnlockResult> unlock({
    required String reason,
    required String promptTitle,
    required String promptHint,
  }) async {
    try {
      if (!await auth.isDeviceSupported()) return LocalUnlockResult.noScreenLock;

      final authenticated = await auth.authenticate(
        localizedReason: reason,
        authMessages: [AndroidAuthMessages(signInTitle: promptTitle, signInHint: promptHint)],
        persistAcrossBackgrounding: true,
        biometricOnly: false,
      );
      return authenticated ? LocalUnlockResult.unlocked : LocalUnlockResult.canceled;
    } on LocalAuthException catch (e) {
      AppLogger.e('LOCAL LOGIN', error: e);
      switch (e.code) {
        case LocalAuthExceptionCode.noCredentialsSet:
        case LocalAuthExceptionCode.noBiometricsEnrolled:
        case LocalAuthExceptionCode.noBiometricHardware:
          return LocalUnlockResult.noScreenLock;
        case LocalAuthExceptionCode.userCanceled:
        case LocalAuthExceptionCode.systemCanceled:
        case LocalAuthExceptionCode.timeout:
          return LocalUnlockResult.canceled;
        case LocalAuthExceptionCode.temporaryLockout:
        case LocalAuthExceptionCode.biometricLockout:
          return LocalUnlockResult.lockedOut;
        default:
          return LocalUnlockResult.failed;
      }
    } catch (e) {
      AppLogger.e('LOCAL LOGIN', error: e);
      return LocalUnlockResult.failed;
    }
  }
}
