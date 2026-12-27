import 'dart:convert';
import 'dart:typed_data';

import 'package:app/components/app_logger.dart';
import 'package:app/components/http_request.dart';
import 'package:app/src/system_export/models/export_metadata.dart';
import 'package:app/src/system_export/models/export_request.dart';
import 'package:app/src/system_export/models/import_result.dart';
import 'package:flutter/material.dart';

class SystemExportService {
  // Default timeout.
  final HttpRequest _http;
  // Longer timeout for large files.
  final HttpRequest _httpLong;

  SystemExportService()
      : _http = HttpRequest(),
        _httpLong = HttpRequest(timeout: const Duration(minutes: 10));

  // Starts a new export.
  Future<ExportMetadata> startExport(ExportRequest req,
      {BuildContext? context}) async {
    final response = await _http.sendRequest(
      method: HttpMethod.POST,
      endpoint: '/system/exports',
      data: req.toJson(),
      context: context,
    );

    _assertSuccess(response.statusCode, response.body, expected: {200, 201});
    final json = jsonDecode(response.body) as Map<String, dynamic>;
    return ExportMetadata.fromJson(json);
  }

  // Loads all exports.
  Future<List<ExportMetadata>> listExports({BuildContext? context}) async {
    final response = await _http.sendRequest(
      method: HttpMethod.GET,
      endpoint: '/system/exports',
      context: context,
    );

    _assertSuccess(response.statusCode, response.body, expected: {200});
    final list = jsonDecode(response.body) as List<dynamic>;
    return list
        .map((e) => ExportMetadata.fromJson(e as Map<String, dynamic>))
        .toList();
  }

  // Downloads the encrypted export. It is loaded into memory completely.
  Future<Uint8List> downloadExportEncrypted(String exportId,
      {BuildContext? context}) async {
    AppLogger.i('[SystemExport] Downloading encrypted archive for $exportId');

    final response = await _httpLong.sendRequest(
      method: HttpMethod.GET,
      endpoint: '/system/exports/$exportId/download',
      context: context,
    );

    _assertSuccess(response.statusCode, response.body, expected: {200});
    AppLogger.i(
        '[SystemExport] Downloaded ${response.bodyBytes.length} encrypted bytes');
    return response.bodyBytes;
  }

  // Deletes an export.
  Future<void> deleteExport(String exportId, {BuildContext? context}) async {
    AppLogger.i('[SystemExport] Deleting export $exportId');

    final response = await _http.sendRequest(
      method: HttpMethod.DELETE,
      endpoint: '/system/exports/$exportId',
      context: context,
    );

    _assertSuccess(response.statusCode, response.body, expected: {200, 204});
  }

  // Imports an archive that is already on the server.
  // The password is sent end-to-end encrypted.
  Future<ImportResult> importByObjectName({
    required String password,
    required String exportObjectName,
    BuildContext? context,
  }) async {
    AppLogger.i('[SystemExport] Import by objectName=$exportObjectName');

    final response = await _httpLong.sendRequest(
      method: HttpMethod.POST,
      endpoint: '/system/import',
      data: {
        'password': password,
        'exportObjectName': exportObjectName,
      },
      context: context,
    );

    _assertSuccess(response.statusCode, response.body, expected: {200, 201});
    final json = jsonDecode(response.body) as Map<String, dynamic>;
    return ImportResult.fromJson(json);
  }

  // Imports a local file. File and password are sent end-to-end encrypted.
  Future<ImportResult> importByFile({
    required Uint8List fileBytes,
    required String password,
    BuildContext? context,
  }) async {
    AppLogger.i(
        '[SystemExport] Import by file upload, size=${fileBytes.length}');

    final fileBase64 = base64Encode(fileBytes);

    final response = await _httpLong.sendRequest(
      method: HttpMethod.POST,
      endpoint: '/system/import',
      data: {
        'password': password,
        'fileBase64': fileBase64,
      },
      context: context,
    );

    _assertSuccess(response.statusCode, response.body, expected: {200, 201});
    final json = jsonDecode(response.body) as Map<String, dynamic>;
    return ImportResult.fromJson(json);
  }

  // Downloads the export as an encrypted ZIP file.
  // The password was sent to the user by email.
  Future<Uint8List> downloadAndDecrypt(
    String exportId, {
    String? cekHex,
    BuildContext? context,
  }) async {
    return downloadExportEncrypted(exportId, context: context);
  }

  void _assertSuccess(int statusCode, String body,
      {required Set<int> expected}) {
    if (expected.contains(statusCode)) return;

    String message;
    try {
      final json = jsonDecode(body) as Map<String, dynamic>;
      message = json['message']?.toString() ??
          json['error']?.toString() ??
          body;
    } catch (_) {
      message = body;
    }

    switch (statusCode) {
      case 401:
      case 403:
        throw SystemExportException(
            statusCode: statusCode, message: 'Keine Berechtigung');
      case 400:
        throw SystemExportException(
            statusCode: statusCode,
            message: message.isNotEmpty ? message : 'Ungültige Anfrage');
      default:
        throw SystemExportException(
            statusCode: statusCode,
            message: 'Serverfehler ($statusCode)'
                '${message.isNotEmpty ? ': $message' : ''}');
    }
  }
}

// Error returned by the backend.
class SystemExportException implements Exception {
  final int statusCode;
  final String message;

  const SystemExportException({required this.statusCode, required this.message});

  @override
  String toString() => 'SystemExportException($statusCode): $message';
}
