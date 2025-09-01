import 'package:app/src/auth/validate_jwt.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:jose/jose.dart';

void main() {
  group('ValidateJwt', () {
    test('jwt valid', () async {
      var builder = JsonWebSignatureBuilder();
      builder.jsonContent = {
        "sub": "1234567890",
        "name": "Test",
        "iat": DateTime.now().millisecondsSinceEpoch ~/ 1000,
        "exp": DateTime.now().add(const Duration(hours: 1)).millisecondsSinceEpoch ~/ 1000
      };
      builder.setProtectedHeader("createdAt", DateTime.now().toIso8601String());
      builder.addRecipient(
        JsonWebKey.fromJson({
          "kty": "oct",
          "k": "AyM1SysPpbyDfgZld3umj1qzKObwVMkoqQ-EstJQLr_T-1qS0gZH75aKtMN3Yj0iPS4hcgUuTwjAzZr1Z9CAow"
        }),
        algorithm: "HS256",
      );
      var jws = builder.build();
      final jwtToken = jws.toCompactSerialization();

      final isValid = await ValidateJwt.validateJwt(jwtToken, 'url');
      expect(isValid, true);
    });

    test('jwt not valid', () async {
      final invalidToken = "invalid_token";

      final isValid = await ValidateJwt.validateJwt(invalidToken, 'url');
      expect(isValid, false);
    });
  });

  group('validateJwtByTime Tests', () {
    String _createToken({
      int? exp,
      int? nbf,
    }) {
      var builder = JsonWebSignatureBuilder();

      final claims = <String, dynamic>{};

      if (exp != null) {
        claims['exp'] = exp;
      }
      if (nbf != null) {
        claims['nbf'] = nbf;
      }
      builder.jsonContent = claims;
      builder.addRecipient(
        JsonWebKey.fromJson({
          "kty": "oct",
          "k":
          "AyM1SysPpbyDfgZld3umj1qzKObwVMkoqQ-EstJQLr_T-1qS0gZH75aKtMN3Yj0iPS4hcgUuTwjAzZr1Z9CAow"
        }),
        algorithm: "HS256",
      );

      final jws = builder.build();
      return jws.toCompactSerialization();
    }

    test('No exp and nbf => should be true', () async {
      final token = _createToken();
      final isValid = await ValidateJwt.validateJwtByTime(token);
      expect(isValid, true);
    });

    test('exp in future, no nbf => should be true', () async {
      final exp = DateTime.now()
          .add(const Duration(minutes: 5))
          .millisecondsSinceEpoch ~/
          1000;
      final token = _createToken(exp: exp);
      final isValid = await ValidateJwt.validateJwtByTime(token);
      expect(isValid, true);
    });

    test('exp in future, nbf in past => should be true', () async {
      final exp = DateTime.now()
          .add(const Duration(minutes: 5))
          .millisecondsSinceEpoch ~/
          1000;
      final nbf = DateTime.now()
          .subtract(const Duration(minutes: 1))
          .millisecondsSinceEpoch ~/
          1000;
      final token = _createToken(exp: exp, nbf: nbf);
      final isValid = await ValidateJwt.validateJwtByTime(token);
      expect(isValid, true);
    });

    test('exp in past => should be false', () async {
      final exp = DateTime.now()
          .subtract(const Duration(minutes: 1))
          .millisecondsSinceEpoch ~/
          1000;
      final token = _createToken(exp: exp);
      final isValid = await ValidateJwt.validateJwtByTime(token);
      expect(isValid, false);
    });

    test('nbf in future => should be false', () async {
      final nbf = DateTime.now()
          .add(const Duration(minutes: 1))
          .millisecondsSinceEpoch ~/
          1000;
      final token = _createToken(nbf: nbf);
      final isValid = await ValidateJwt.validateJwtByTime(token);
      expect(isValid, false);
    });
  });
}
