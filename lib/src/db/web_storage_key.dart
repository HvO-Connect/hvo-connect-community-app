import 'dart:convert';

import 'package:app/components/app_logger.dart';
import 'package:app/components/http_request.dart';

import 'web_storage_cipher.dart';

// Key of the web database, only kept in memory.
class WebStorageKey {
  final String keyId;
  final List<int> bytes;

  WebStorageKey(this.keyId, this.bytes);
}

enum WebStorageKeyFailure {
  // Not logged in yet.
  notLoggedIn,

  // Offline or timeout.
  unreachable,

  // Server problem, try again later.
  server,

  // User unknown or removed.
  unauthorized,

  // Invalid request.
  badRequest,
}

// The web database cannot be opened. Local data stays untouched.
class WebStorageKeyException implements Exception {
  final WebStorageKeyFailure failure;
  const WebStorageKeyException(this.failure);

  @override
  String toString() => 'WebStorageKeyException: ${failure.name}';
}

// Loads the key from the backend. It is never logged.
Future<WebStorageKey> fetchWebStorageKey() async {
  final request = HttpRequest(timeout: const Duration(seconds: 20));
  final String? token;
  try {
    token = await request.getBearerToken();
  } catch (_) {
    throw const WebStorageKeyException(WebStorageKeyFailure.notLoggedIn);
  }
  if (token == null || token.isEmpty) {
    throw const WebStorageKeyException(WebStorageKeyFailure.notLoggedIn);
  }

  final int statusCode;
  final String body;
  try {
    final response = await request.sendRequest(
      method: HttpMethod.GET,
      endpoint: '/web-storage-key',
      allowedStatusCodes: const {400, 401, 403, 404, 500, 503},
    );
    statusCode = response.statusCode;
    body = response.body;
  } catch (e) {
    AppLogger.e('[WebStorageKey] request failed: ${e.runtimeType}');
    throw const WebStorageKeyException(WebStorageKeyFailure.unreachable);
  }

  switch (statusCode) {
    case 200:
      return parseWebStorageKey(body);
    case 401:
      throw const WebStorageKeyException(WebStorageKeyFailure.unauthorized);
    case 400:
      AppLogger.e('[WebStorageKey] 400: request without E2EE headers?');
      throw const WebStorageKeyException(WebStorageKeyFailure.badRequest);
    default:
      AppLogger.e('[WebStorageKey] server answered $statusCode');
      throw const WebStorageKeyException(WebStorageKeyFailure.server);
  }
}

// Reads the key from the response.
WebStorageKey parseWebStorageKey(String body) {
  try {
    final map = jsonDecode(body) as Map;
    final keyId = map['keyId']?.toString() ?? '';
    final bytes = base64Decode(map['key'] as String);
    if (keyId.isNotEmpty && bytes.length == WebStorageCipher.keyLength) {
      return WebStorageKey(keyId, bytes);
    }
  } catch (_) {
    // The error is thrown below without details.
  }
  AppLogger.e('[WebStorageKey] invalid key response');
  throw const WebStorageKeyException(WebStorageKeyFailure.server);
}
