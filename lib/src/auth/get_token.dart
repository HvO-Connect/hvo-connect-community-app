import 'dart:convert';
import 'package:app/src/auth/authenticator.dart';
import 'package:app/src/auth/save_auth_in_secure_store.dart';
import 'package:dart_jsonwebtoken/dart_jsonwebtoken.dart';
import 'package:flutter/cupertino.dart';
import 'package:http/http.dart' as http;
import '../../components/app_logger.dart';
import '../error_reports/auth_error_report.dart';
import '../secure_store.dart';
import 'package:openid_client/openid_client.dart';

class AccessToken {
  final String accessToken;
  final int expiresIn;
  final String refreshToken;
  final int refreshExpiresIn;
  final String name;
  final String preferred_username;
  final String given_name;
  final String family_name;
  final bool email_verified;
  final String email;

  AccessToken(
      {required this.accessToken,
      required this.expiresIn,
      required this.refreshToken,
      required this.refreshExpiresIn,
      required this.name,
      required this.preferred_username,
      required this.given_name,
      required this.family_name,
      required this.email_verified,
      required this.email,
      });
}

Future<AccessToken?> authenticate({
  required Uri authIssuer,
  required String clientId,
  bool initialHiOrgSetup = false,
  required BuildContext context,
}) async {
  await AuthenticatorOpenID().initializeAuthenticator(authIssuer, clientId, initialHiOrgSetup: initialHiOrgSetup);

  if (initialHiOrgSetup) {
    return null;
  }

  var c = await AuthenticatorOpenID().getCredential();

  final AccessToken tokens;
  try {
    tokens = await extractAccessToken(c);
  } catch (e) {
    await AuthErrorReport.recordLogin(e);
    rethrow;
  }
  await SaveAuthInSecureStore().call(tokens);

  return tokens;
}

Future<AccessToken> extractAccessToken(Credential c) async {
  var userInfo = await c.getUserInfo();
  AppLogger.d('User info: $userInfo');
  var tokenResponse = await c.getTokenResponse();

  final authProvider = await SecureStore.read(key: "authProviderId") ?? '';
  int refreshExpiresIn = 0;
  if (authProvider == 'keycloak' && tokenResponse.refreshToken != null && tokenResponse.refreshToken!.isNotEmpty) {
    try {
      refreshExpiresIn = JWT.decode(tokenResponse.refreshToken!).payload['exp'] ?? 0;
    } catch (e) {
      AppLogger.e('Failed to decode refresh token expiry: $e');
      refreshExpiresIn = 0;
    }
  }

  return AccessToken(
      accessToken: tokenResponse.accessToken ?? "",
      expiresIn: tokenResponse.expiresIn?.inSeconds ?? 0,
      refreshToken: tokenResponse.refreshToken ?? "",
      refreshExpiresIn: refreshExpiresIn,
      name: userInfo.name ?? "",
      preferred_username: userInfo.preferredUsername ?? "",
      given_name: userInfo.givenName ?? "",
      family_name: userInfo.familyName ?? "",
      email_verified: userInfo.emailVerified ?? false,
      email: userInfo.email ?? "");
}
