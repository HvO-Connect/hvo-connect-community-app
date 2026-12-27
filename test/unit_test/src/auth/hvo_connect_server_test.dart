import 'package:app/config/app_config.dart';
import 'package:app/src/auth/backend_service_page.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  const domain = AppConfig.customerDomain;

  group('isHvoConnectServer (servers without confirmation)', () {
    test('accepts customer codes and https on the own domain', () {
      for (final input in [
        'wache-1',
        ' kunde ',
        'https://api.kunde.$domain',
        'https://dev.$domain/',
        'https://$domain',
        'https://API.Kunde.${domain.toUpperCase()}',
      ]) {
        expect(isHvoConnectServer(input), isTrue, reason: input);
      }
    });

    test('rejects other hosts, http and look-alikes', () {
      for (final input in [
        'https://evil.example',
        'http://api.kunde.$domain',
        'https://$domain.evil.example',
        'https://evil$domain',
        'https://api.$domain@evil.example',
        'https://evil.example#.$domain',
        'https://evil.example/?x=.$domain',
        'http://localhost:3000',
        'api.kunde.$domain',
        '',
      ]) {
        expect(isHvoConnectServer(input), isFalse, reason: input);
      }
    });
  });
}
