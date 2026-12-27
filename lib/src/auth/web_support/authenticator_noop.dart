class Authenticator {
  Authenticator(Object client, {required List<String> scopes, Function(String)? urlLancher});
  Future<T> authorize<T>() async =>
      throw UnsupportedError('Web uses OIDCWebAuth.');

  // Only needed for the compiler.
  Future<void> cancel() async {}

  // Not used on the web, only needed for the compiler.
  static Authenticator fromFlow(Object flow, {Function(String)? urlLancher}) {
    return Authenticator(flow, scopes: const []);
  }
}

// Not used on the web, only needed for the compiler.
Future<void> processResult(Map<String, String> params) async {
  throw UnsupportedError('Web uses OIDCWebAuth.');
}

// Not used on the web, only needed for the compiler.
class OidcFlow {
  Uri? redirectUri;
  OidcFlow();

  // Not used on the web, only needed for the compiler.
  static OidcFlow authorizationCodeWithPKCE(Object client, {List<String>? scopes}) {
    return OidcFlow();
  }
}
