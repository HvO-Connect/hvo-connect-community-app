import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'package:app/components/app_logger.dart';
import 'package:app/src/auth/authenticator.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:app/src/secure_store.dart';
import 'package:libsignal_protocol_dart/libsignal_protocol_dart.dart';
import '../src/auth/backend_service_page.dart';
import '../src/e2ee/e2ee_device_registration.dart';
import '../src/e2ee/e2ee_lock_manager.dart';
import '../src/e2ee/e2ee_send_context.dart';
import '../src/e2ee/binary_encryption_service.dart';
import '../src/e2ee/e2ee_startup_coordinator.dart';
import 'hiorg_session_stamp.dart';
import 'notifier/online_status_notifier.dart';
import 'package:app/src/auth/web_support/oidc_web_auth.dart';
import 'package:openid_client/openid_client.dart';
import 'package:app/src/e2ee/e2ee_manager.dart';
import 'package:app/src/error_reports/auth_error_report.dart';
import 'package:app/src/error_reports/error_report_target.dart';

enum HttpMethod { GET, POST, PUT, DELETE, DELETE_WITH_BODY  }

class HttpRequest {
  final Duration timeout;
  final String apiVersion;
  static bool _handlingUnauthorized = false;
  HttpRequest({this.timeout = const Duration(seconds: 3), this.apiVersion = 'v1'}) {
  }

  Future<String?> getBaseUrl() async {
    return await SecureStore.read(key: "apiUrl");
  }

  Future<Uri> buildUrl(String endpoint) async {
    final baseUrl = await getBaseUrl();
    final fullUrl = '${baseUrl!.endsWith('/') ? baseUrl.substring(0, baseUrl.length - 1) : baseUrl}'
        '/$apiVersion'
        '${endpoint.startsWith('/') ? endpoint : '/$endpoint'}';
    AppLogger.i("Constructed URL: $fullUrl");
    return Uri.parse(fullUrl);
  }

  Future<String?> getBearerToken() async {
    if (kIsWeb) {
      return await OIDCWebAuth.instance.ensureFreshAccessToken();
    } else {
      var c = await AuthenticatorOpenID().getCredential();
      var tokenResponse = await c.getTokenResponse();
      return tokenResponse.accessToken;
    }
  }

  Future<Map<String, String>> getHeaders() async {
    final token = await getBearerToken();
    if (token == null || token.isEmpty) {
      throw Exception('No access token available');
    }
    return {
      'Authorization': 'Bearer $token',
    };
  }

  Future<String> _encryptWithE2EE({
    required String recipientUserId,
    required int recipientDeviceId,
    required String plaintext,
  }) async {
    if (recipientUserId.isEmpty) {
      throw Exception('E2EE recipientUserId missing');
    }
    if (recipientDeviceId == 0) {
      throw Exception('E2EE recipientDeviceId invalid (0)');
    }

    final manager = E2EEManager();

    final hasSession = await manager.hasSession(
      userId: recipientUserId,
      deviceId: recipientDeviceId,
    );

    if (!hasSession) {
      await manager.establishSession(
        userId: recipientUserId,
        deviceId: recipientDeviceId,
      );
    }

    final encrypted = await manager.encryptMessage(
      userId: recipientUserId,
      deviceId: recipientDeviceId,
      plaintext: plaintext,
    );

    if (encrypted.isEmpty) {
      throw Exception('E2EE encryption returned empty ciphertext');
    }

    return encrypted;
  }

  Future<String> _buildE2EELockKey() async {
    final serverUserId =
        (await SecureStore.read(key: 'e2ee_server_user_id'))?.trim() ?? '';
    final serverDeviceId =
        (await SecureStore.read(key: 'e2ee_server_device_id'))?.trim() ?? '';

    if (serverUserId.isNotEmpty && serverDeviceId.isNotEmpty) {
      return 'e2ee:$serverUserId:$serverDeviceId';
    }

    final apiUrl = (await SecureStore.read(key: 'apiUrl'))?.trim() ?? '';
    final provider =
        (await SecureStore.read(key: 'authProviderId'))?.trim().toLowerCase() ?? '';
    final email =
        (await SecureStore.read(key: 'email'))?.trim().toLowerCase() ?? '';
    final preferredUsername =
        (await SecureStore.read(key: 'preferred_username'))?.trim().toLowerCase() ?? '';

    final userIdentity = email.isNotEmpty ? email : preferredUsername;

    return 'e2ee-bootstrap:$apiUrl|$provider|$userIdentity';
  }

  // Response bodies that contain keys or images are never logged.
  // Requests that are no longer needed are skipped before they are encrypted.
  Future<http.Response> sendRequest({
    required HttpMethod method,
    required String endpoint,
    dynamic data,
    Map<String, dynamic>? queryParameters,
    BuildContext? context,
    Set<int> allowedStatusCodes = const {},
    bool fastFailIfOffline = false,
    bool Function()? isStillNeeded,
  }) async {
    if (fastFailIfOffline) {
      final online = await OnlineStatusNotifier().checkIfSystemIsOnline();
      if (!online) {
        throw Exception('Backend unreachable (fast-fail)');
      }
    }
    final baseUrl = await buildUrl(endpoint);
    final url = queryParameters == null || queryParameters.isEmpty
        ? baseUrl
        : baseUrl.replace(
      queryParameters: queryParameters.map(
            (k, v) => MapEntry(k, v?.toString()),
      ),
    );

    final normalizedEndpoint = endpoint.startsWith('/') ? endpoint : '/$endpoint';

    final endpointRequiresE2EE =
        normalizedEndpoint.startsWith('/group') ||
            normalizedEndpoint.startsWith('/statistic') ||
            normalizedEndpoint.startsWith('/user') ||
            normalizedEndpoint.startsWith('/protocol') ||
            normalizedEndpoint.startsWith('/template') ||
            normalizedEndpoint.startsWith('/system') ||
            normalizedEndpoint.startsWith('/vehicle') ||
            normalizedEndpoint.startsWith('/odometer') ||
            normalizedEndpoint.startsWith('/web-storage-key') ||
            normalizedEndpoint.startsWith('/error-report/app');

    final errorReportTarget = ErrorReportTarget.forEndpoint(
      method == HttpMethod.DELETE_WITH_BODY ? 'DELETE' : method.name,
      normalizedEndpoint,
    );

    final logResponseBody = !normalizedEndpoint.startsWith('/web-storage-key') &&
        !normalizedEndpoint.startsWith('/branding');

    final methodCanCarryEncryptedBody =
        method == HttpMethod.POST ||
            method == HttpMethod.PUT ||
            method == HttpMethod.DELETE_WITH_BODY;

    final shouldEncrypt = endpointRequiresE2EE && methodCanCarryEncryptedBody;

    final shouldRequestE2EEResponseHint =
        endpointRequiresE2EE && (method == HttpMethod.GET || method == HttpMethod.DELETE);

    final shouldUsePeerLock =
        endpointRequiresE2EE && (shouldEncrypt || shouldRequestE2EEResponseHint);

    String? capturedRecipientId;
    int capturedRecipientDeviceId = 0;

    Future<void> onE2eeReset() async {
      final rid = capturedRecipientId;
      final rdid = capturedRecipientDeviceId;

      E2EEStartupCoordinator.instance.reset(
        reason: 'x-e2ee-reset received',
      );

      if (rid == null || rid.isEmpty || rdid == 0) {
        AppLogger.d('[E2EE] X-E2EE-Reset: fehlende Empfängerinformationen, Reset übersprungen');
        return;
      }

      AppLogger.d('[E2EE] X-E2EE-Reset: setze Session + IdentityKey zurück für $rid:$rdid');

      final manager = E2EEManager();
      await manager.resetSessionAndIdentity(
        userId: rid,
        deviceId: rdid,
      );
    }

    Future<void> onE2eeReregister() async {
      E2EEStartupCoordinator.instance.reset(
        reason: 'force device re-register',
      );

      await E2EEDeviceRegistration.forceReregisterCurrentDevice();
    }

    Future<http.Response> performRawRequest() async {
      if (endpointRequiresE2EE) {
        await E2EEStartupCoordinator.instance.ensureReady();
      }

      final headers = await getHeaders();
      dynamic bodyData = data;

      E2EESendContext? responseHintCtx;
      if (shouldRequestE2EEResponseHint) {
        responseHintCtx = await E2EESendContextResolver.resolveE2EESendContext(null);

        capturedRecipientId = responseHintCtx.recipientId;
        capturedRecipientDeviceId = responseHintCtx.recipientDeviceId;
      }

      var willEncrypt = shouldEncrypt;
      if (willEncrypt) {
        final ctx = await E2EESendContextResolver.resolveE2EESendContext(data);

        capturedRecipientId = ctx.recipientId;
        capturedRecipientDeviceId = ctx.recipientDeviceId;

        String plaintext;
        if (bodyData is String) {
          plaintext = bodyData;
        } else if (bodyData != null) {
          plaintext = jsonEncode(bodyData);
        } else {
          plaintext = '{}';
        }

        if (plaintext.trim().isEmpty) {
          plaintext = '{}';
        }

        final encryptedPayload = await _encryptWithE2EE(
          recipientUserId: ctx.recipientId,
          recipientDeviceId: ctx.recipientDeviceId,
          plaintext: plaintext,
        );

        final encryptedMap = jsonDecode(encryptedPayload) as Map<String,
            dynamic>;
        final rawType = encryptedMap['type'];
        final cipherBody = encryptedMap['body']?.toString() ?? '';
        final signalType = rawType is int ? rawType : int.tryParse(
            rawType?.toString() ?? '');

        int messageType;
        if (signalType == CiphertextMessage.prekeyType) {
          messageType = CiphertextMessage.prekeyType;
        } else if (signalType == CiphertextMessage.whisperType) {
          messageType = CiphertextMessage.whisperType;
        } else {
          throw Exception('Unsupported Signal ciphertext type: $signalType');
        }

        AppLogger.d('[E2EE][REQ] senderId=${ctx.senderId}');
        AppLogger.d('[E2EE][REQ] senderDeviceId=${ctx.senderDeviceId}');
        AppLogger.d('[E2EE][REQ] recipientId=${ctx.recipientId}');
        AppLogger.d('[E2EE][REQ] recipientDeviceId=${ctx.recipientDeviceId}');
        AppLogger.d('[E2EE][REQ] messageType=$messageType');

        if (cipherBody.isEmpty) {
          throw Exception('E2EE ciphertext body is empty');
        }

        final envelope = <String, dynamic>{
          'senderId': ctx.senderId,
          'senderDeviceId': ctx.senderDeviceId,
          'messageType': messageType,
          'ciphertext': cipherBody,
          'timestamp': DateTime.now().toUtc().toIso8601String(),
          'recipientId': ctx.recipientId,
          'recipientDeviceId': ctx.recipientDeviceId,
        };

        bodyData = jsonEncode(envelope);
        AppLogger.i("E2EE envelope size: ${bodyData.length}");
      }

      if (bodyData != null && bodyData is! String) {
        bodyData = jsonEncode(bodyData);
      }

      AppLogger.i("Sending request to $url with method $method");
      AppLogger.i("Body data length: ${bodyData?.toString().length ?? 0}");

      final requestHeaders = Map<String, String>.from(headers);

      if (responseHintCtx != null) {
        requestHeaders['X-E2EE-Request'] = '1';
        requestHeaders['X-E2EE-Recipient-Id'] = responseHintCtx.senderId;
        requestHeaders['X-E2EE-Recipient-DeviceId'] = responseHintCtx.senderDeviceId.toString();
      }

      if (bodyData != null) {
        requestHeaders['Content-Type'] =
        willEncrypt ? 'application/x-e2ee+json' : 'application/json';
      }

      switch (method) {
        case HttpMethod.GET:
          return http.get(url, headers: requestHeaders);
        case HttpMethod.POST:
          return http.post(url, headers: requestHeaders, body: bodyData);
        case HttpMethod.PUT:
          return http.put(url, headers: requestHeaders, body: bodyData);
        case HttpMethod.DELETE:
          return http.delete(url, headers: requestHeaders);
        case HttpMethod.DELETE_WITH_BODY:
          final req = http.Request('DELETE', url)
            ..headers.addAll(requestHeaders)
            ..body = bodyData ?? "";
          final streamed = await req.send();
          return http.Response.fromStream(streamed);
      }
    }

    Future<http.Response> executeWithRetryAndReset() {
      if (isStillNeeded != null && !isStillNeeded()) {
        throw RequestCancelledException(endpoint);
      }

      return _makeRequest(
        performRawRequest,
        context,
        allowedStatusCodes: allowedStatusCodes,
        logResponseBody: logResponseBody,
        onE2eeReset: (shouldEncrypt || shouldRequestE2EEResponseHint) ? onE2eeReset : null,
        onE2eeReregister: (shouldEncrypt || shouldRequestE2EEResponseHint) ? onE2eeReregister : null,
        errorReportTarget: errorReportTarget,
        encryptionRequired: endpointRequiresE2EE,
        isRead: _onlyReadsData(method, normalizedEndpoint),
      );
    }

    if (!shouldUsePeerLock) {
      return executeWithRetryAndReset();
    }

    final peerLockKey = await _buildE2EELockKey();

    return E2EEPeerLockManager.instance.runLocked(
      key: peerLockKey,
      action: () => executeWithRetryAndReset(),
    );
  }

  // Exports are sent as POST but do not change anything on the server.
  static bool _onlyReadsData(HttpMethod method, String endpoint) =>
      method == HttpMethod.GET || (method == HttpMethod.POST && endpoint.startsWith('/statistic/csv/'));

  // Data is only accepted if the server encrypted it.
  // Error responses may be plain, because the server can fail before it encrypts.
  // Binary attachments are decrypted with the key from the message.
  Future<http.Response> _decryptResponse(
    http.Response response, {
    required bool encryptionRequired,
    ErrorReportTarget? errorReportTarget,
  }) async {
    if (response.bodyBytes.isEmpty) return response;

    http.Response reject(ResponseProblem problem) {
      if (response.statusCode < 200 || response.statusCode >= 300) return response;
      throw RejectedResponseException(problem);
    }

    Map<String, dynamic>? map;
    try {
      final parsed = jsonDecode(response.body);
      if (parsed is Map<String, dynamic>) map = parsed;
    } catch (_) {
      // Not JSON, so it is not an encrypted message.
    }

    final isWrapped = map != null &&
        map.containsKey('payload') &&
        map.containsKey('messageType') &&
        (map.containsKey('success') || map.containsKey('error'));

    if (!isWrapped) {
      return encryptionRequired ? reject(ResponseProblem.plain) : response;
    }

    final payload = map['payload'];
    final messageType = map['messageType'];
    final serverDeviceId = map['serverDeviceId'];
    if (map['success'] == false || payload is! String || payload.trim().isEmpty) {
      return encryptionRequired ? reject(ResponseProblem.plain) : response;
    }

    if (messageType == 0) return reject(ResponseProblem.base64);

    String decryptedPayload;
    try {
      final serverUserId = await SecureStore.read(key: 'e2ee_server_user_id');
      if (serverUserId == null || serverUserId.isEmpty) {
        throw Exception('E2EE serverUserId missing');
      }

      final manager = E2EEManager();
      AppLogger.d('[E2EE][RESP] messageType=$messageType');
      AppLogger.d('[E2EE][RESP] serverUserId=$serverUserId');
      AppLogger.d('[E2EE][RESP] serverDeviceId=$serverDeviceId');
      AppLogger.d('[E2EE][RESP] payloadLength=${payload.length}');
      decryptedPayload = await manager.decryptMessage(
        userId: serverUserId,
        deviceId: serverDeviceId as int,
        messageType: messageType as int,
        payload: payload,
      );
    } catch (e) {
      AppLogger.e('Response decrypt failed: $e');
      errorReportTarget?.recordE2ee('response_decrypt_failed', e, response.statusCode);
      return reject(ResponseProblem.undecryptable);
    }

    final type = map['type'];
    if (type == 'binary_attachment') {
      final attachmentMap = map['attachment'];
      if (attachmentMap is! Map<String, dynamic>) {
        AppLogger.e('[E2EE][BINARY] binary_attachment response missing attachment field');
        return reject(ResponseProblem.undecryptable);
      }
      final ciphertextB64 = attachmentMap['ciphertext'];
      if (ciphertextB64 is! String || ciphertextB64.isEmpty) {
        AppLogger.e('[E2EE][BINARY] binary_attachment response missing ciphertext');
        return reject(ResponseProblem.undecryptable);
      }

      AppLogger.d('[E2EE][BINARY] Decrypting binary attachment, ciphertextLength=${ciphertextB64.length}');

      try {
        final rawBytes = BinaryEncryptionService.unwrapBinaryAttachment(
          keyMaterialJson: decryptedPayload,
          ciphertextB64: ciphertextB64,
        );

        AppLogger.d('[E2EE][BINARY] AES-256-GCM decryption successful, size=${rawBytes.length}');

        final originalContentType =
            (map['contentType'] as String?)?.isNotEmpty == true
                ? map['contentType'] as String
                : 'application/octet-stream';

        final newHeaders = Map<String, String>.from(response.headers);
        newHeaders['content-type'] = originalContentType;
        newHeaders.remove('content-length');

        return http.Response.bytes(
          rawBytes,
          response.statusCode,
          headers: newHeaders,
          request: response.request,
          isRedirect: response.isRedirect,
          persistentConnection: response.persistentConnection,
          reasonPhrase: response.reasonPhrase,
        );
      } catch (e) {
        AppLogger.e('[E2EE][BINARY] AES-256-GCM decryption failed: $e');
        return reject(ResponseProblem.undecryptable);
      }
    }

    final newHeaders = Map<String, String>.from(response.headers);
    newHeaders['content-type'] = 'application/json; charset=utf-8';
    newHeaders.remove('content-length');

    return http.Response(
      decryptedPayload,
      response.statusCode,
      headers: newHeaders,
      request: response.request,
      isRedirect: response.isRedirect,
      persistentConnection: response.persistentConnection,
      reasonPhrase: response.reasonPhrase,
    );
  }

  bool _hasE2EEResetHeader(http.Response response) {
    final value = response.headers['x-e2ee-reset'];
    return value != null && value.toLowerCase() == 'true';
  }

  // Only server errors are collected for the error report.
  // After a failed login a 401 is returned, so callers can handle it.
  Future<http.Response> _makeRequest(
      Future<http.Response> Function() requestFunc, BuildContext? context,
      {Set<int> allowedStatusCodes = const {},
      bool logResponseBody = true,
      Future<void> Function()? onE2eeReset,
      Future<void> Function()? onE2eeReregister,
      ErrorReportTarget? errorReportTarget,
      bool encryptionRequired = false,
      bool isRead = true,
      }) async {
    try {
      var rawResponse = await requestFunc().timeout(timeout);

      if (rawResponse.statusCode == 400 &&
          _hasE2EEResetHeader(rawResponse) &&
          onE2eeReset != null) {
        AppLogger.d('[E2EE] X-E2EE-Reset empfangen – Session zurücksetzen und Request wiederholen');

        await onE2eeReset();
        rawResponse = await requestFunc().timeout(timeout);

        if (rawResponse.statusCode == 400 &&
            _hasE2EEResetHeader(rawResponse) &&
            onE2eeReregister != null) {
          AppLogger.d('[E2EE] X-E2EE-Reset nach Retry weiterhin vorhanden – Gerät neu registrieren und Request einmal erneut senden');

          await onE2eeReregister();
          rawResponse = await requestFunc().timeout(timeout);

          if (rawResponse.statusCode == 400 && _hasE2EEResetHeader(rawResponse)) {
            errorReportTarget?.recordE2ee('reset_after_reregister', null, rawResponse.statusCode);
          }
        }
      }

      http.Response response;
      try {
        response = await _decryptResponse(rawResponse,
            encryptionRequired: encryptionRequired, errorReportTarget: errorReportTarget);
      } on RejectedResponseException catch (e) {
        AppLogger.e('[E2EE] $e');
        if (e.problem != ResponseProblem.undecryptable) {
          errorReportTarget?.recordE2ee('response_not_encrypted', e, rawResponse.statusCode);
        }
        if (isRead) rethrow;
        // The server already saved the data, so only the content is dropped.
        response = http.Response('', rawResponse.statusCode, request: rawResponse.request);
      }

      if (response.statusCode >= 500 && !allowedStatusCodes.contains(response.statusCode)) {
        errorReportTarget?.recordServerError(response);
      }

      AppLogger.i("Response status: ${response.statusCode}");
      AppLogger.i("Response body: ${logResponseBody ? response.body : '<redacted>'}");

      if (response.statusCode == 401 && context != null && context.mounted) {
        if (_handlingUnauthorized) return response;
        _handlingUnauthorized = true;

        try {
          if (kIsWeb) {
            await OIDCWebAuth.instance.logout(context);
          } else {
            await AuthenticatorOpenID().logout(context);
          }
        } finally {
          _handlingUnauthorized = false;
        }
        return response;
      }

      return _handleResponse(response,
          allowedStatusCodes: allowedStatusCodes, logResponseBody: logResponseBody);
    } on SocketException catch (e, st) {
      AppLogger.e("SocketException: $e\n$st");
      OnlineStatusNotifier().registerRequestFailure();
      throw Exception('Network error – possibly offline');
    } on TimeoutException catch (e, st) {
      AppLogger.e("TimeoutException: $e\n$st");
      OnlineStatusNotifier().registerRequestFailure();
      errorReportTarget?.recordTimeout();
      throw Exception('Request timeout');
    } on OpenIdException catch (e) {
      AppLogger.e("OpenIdException detected: $e");
      await AuthErrorReport.recordRefresh(e);
      if (context != null && context.mounted) {
        try {
          await AuthenticatorOpenID().forceLocalLogout(context);
        } catch (logoutError) {
          AppLogger.e("Logout failed: $logoutError");
          Navigator.pushAndRemoveUntil(
            context,
            MaterialPageRoute(builder: (context) => const BackendServicePage()),
                (route) => false,
          );
        }
      }
      return http.Response('{"error": "Authentication failed", "details": "${e.toString()}"}', 401);
    } on HttpException catch (e, st) {
      AppLogger.e("HttpException: $e\n$st");
      throw BackendStatusException(e.statusCode);
    } catch (e, st) {
      AppLogger.e("Request error: $e\n$st");
      final e2eeCode = ErrorReportTarget.e2eeErrorCode(e);
      if (e2eeCode != null) errorReportTarget?.recordE2ee(e2eeCode, e);
      throw Exception('Request error: $e');
    }
  }

  // Sends a file end-to-end encrypted.
  // The file is encrypted with a random key, and the key is sent inside
  // the encrypted message.
  Future<http.Response> sendBinaryRequest({
    required HttpMethod method,
    required String endpoint,
    required Uint8List fileBytes,
    required String contentType,
    Map<String, dynamic>? queryParameters,
    BuildContext? context,
    Set<int> allowedStatusCodes = const {},
  }) async {
    final binaryEnvelope = BinaryEncryptionService.wrapBinaryUpload(
      bytes: fileBytes,
      contentType: contentType,
    );

    AppLogger.d('[E2EE][BINARY] Uploading binary file, contentType=$contentType, '
        'size=${fileBytes.length}, envelopeLength=${binaryEnvelope.length}');

    return sendRequest(
      method: method,
      endpoint: endpoint,
      data: binaryEnvelope,
      queryParameters: queryParameters,
      context: context,
      allowedStatusCodes: allowedStatusCodes,
    );
  }

  http.Response _handleResponse(http.Response response,
      {Set<int> allowedStatusCodes = const {}, bool logResponseBody = true}) {
    if (response.statusCode >= 200 && response.statusCode < 300 || allowedStatusCodes.contains(response.statusCode)) {
      unawaited(SessionStamp.markOnlineOkThrottled());
      OnlineStatusNotifier().registerRequestSuccess();
      return response;
    } else {
      final loc = response.headers['location'];
      final body = logResponseBody ? response.body : '<redacted>';
      AppLogger.i("Request failed with status: ${response.statusCode} and body: $body");
      AppLogger.i("Location: $loc");
      AppLogger.i("Headers: ${response.headers}");
      throw HttpException(response.statusCode, body);
    }
  }
}

enum ResponseProblem { plain, base64, undecryptable }

// Thrown when the data of a response was not encrypted correctly.
class RejectedResponseException implements Exception {
  final ResponseProblem problem;
  RejectedResponseException(this.problem);

  @override
  String toString() => 'RejectedResponseException: ${problem.name}';
}

// Error status from the backend.
class BackendStatusException implements Exception {
  final int statusCode;
  BackendStatusException(this.statusCode);

  @override
  String toString() => 'Exception: Backend responded with error: $statusCode';
}

class HttpException implements Exception {
  final int statusCode;
  final String body;
  HttpException(this.statusCode, this.body);

  @override
  String toString() => 'HttpException: $statusCode – $body';
}

// Thrown when a request is no longer needed, e.g. because the page was left.
// Callers should ignore it.
class RequestCancelledException implements Exception {
  final String endpoint;
  RequestCancelledException(this.endpoint);

  @override
  String toString() => 'RequestCancelledException: $endpoint is no longer needed';
}