import 'dart:io';

import 'package:app/config/app_config.dart';
import 'package:app/l10n/gen/app_localizations_de.dart';
import 'package:app/l10n/gen/app_localizations_en.dart';
import 'package:app/l10n/gen/app_localizations_uk.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  final languages = [AppLocalizationsDe(), AppLocalizationsEn(), AppLocalizationsUk()];

  test('messages contain the contact address only if there is one', () {
    for (final l10n in languages) {
      for (final message in [
        l10n.archiveGroupConfirmationContent,
        l10n.hiorgSetupMessage,
        l10n.vehicleArchiveConfirmationContent,
      ]) {
        expect(message('https://example.com/help'), contains('https://example.com/help'));
        expect(message('none'), isNot(contains('none')));
        expect(message('none'), isNot(contains('http')));
        expect(message('none'), endsWith('.'));
      }
    }
  });

  test('the scheme of the login is registered on Android and iOS', () {
    final scheme = Uri.parse(AppConfig.loginRedirectUrl).scheme;
    expect(File('android/app/src/main/AndroidManifest.xml').readAsStringSync(), contains('"$scheme"'));
    expect(File('ios/Runner/Info.plist').readAsStringSync(), contains('<string>$scheme</string>'));
  }, skip: !Directory('android').existsSync() ? 'only for the mobile apps' : false);
}
