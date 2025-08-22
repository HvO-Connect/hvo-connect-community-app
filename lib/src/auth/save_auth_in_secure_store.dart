import 'dart:convert';

import 'package:app/src/secure_store.dart';

import 'get_token.dart';

class SaveAuthInSecureStore {
  Future<void> call(AccessToken auth) async {
    await SecureStore.write(key: "accessToken", value: auth.accessToken);
    await SecureStore.write(key: "refreshToken", value: auth.refreshToken);
    await SecureStore.write(
        key: "expiresIn", value: auth.expiresIn.toString());
    await SecureStore.write(
        key: "refreshExpiresIn", value: auth.refreshExpiresIn.toString());
    await SecureStore.write(key: "groupIds", value: jsonEncode(auth.groupIds));
    await SecureStore.write(key: "name", value: auth.name);
    await SecureStore.write(
        key: "preferred_username", value: auth.preferred_username);
    await SecureStore.write(key: "given_name", value: auth.given_name);
    await SecureStore.write(key: "family_name", value: auth.family_name);
    await SecureStore.write(
        key: "email_verified", value: auth.email_verified.toString());
    await SecureStore.write(key: "email", value: auth.email);
  }

  Future<AccessToken> getSavedAuth() async {
    var test =  AccessToken(
      accessToken: await SecureStore.read(key: "accessToken") ?? "",
      refreshToken: await SecureStore.read(key: "refreshToken") ?? "",
      expiresIn: int.parse(await SecureStore.read(key: "expiresIn") ?? ""),
      refreshExpiresIn: int.parse(
          await SecureStore.read(key: "refreshExpiresIn") ?? ""),
      groupIds: (await SecureStore.read(key: "groupIds") ?? "").split(','),
      name: await SecureStore.read(key: "name") ?? "",
      preferred_username: await SecureStore.read(key: "preferred_username") ??
          "",
      given_name: await SecureStore.read(key: "given_name") ?? "",
      family_name: await SecureStore.read(key: "family_name") ?? "",
      email_verified: await SecureStore.read(key: "email_verified") == "true",
      email: await SecureStore.read(key: "email") ?? "",);
    return test;
  }
}


