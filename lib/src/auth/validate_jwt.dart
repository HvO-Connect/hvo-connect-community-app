import 'package:jose/jose.dart';

class ValidateJwt {
  static Future<bool> validateJwt(String accessToken, String certsUrl) async {
    try {
      var jwt = JsonWebToken.unverified(accessToken);
      var validation = jwt.claims.validate();
      if (validation.isNotEmpty) {
        return false;
      }
      return true;
    } catch (e) {
      return false;
    }
  }

  static Future<bool> validateJwtByTime(String accessToken) async {
    try {
      var jwt = JsonWebToken.unverified(accessToken);
      if (jwt.claims.expiry == null && jwt.claims.notBefore == null) {
        return true;
      } else if (jwt.claims.expiry != null) {
        if (jwt.claims.expiry!.isAfter(DateTime.now()) &&
            jwt.claims.notBefore == null) {
          return true;
        } else if (jwt.claims.expiry!.isAfter(DateTime.now()) &&
            jwt.claims.notBefore!.isBefore(DateTime.now())) {
          return true;
        } else {
          return false;
        }
      } else if (jwt.claims.expiry == null) {
        if (jwt.claims.notBefore!.isBefore(DateTime.now())) {
          return true;
        } else {
          return false;
        }
      } else {
        return false;
      }
    } catch (e) {
      return false;
    }
  }
}
