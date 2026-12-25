import 'dart:convert';
import 'dart:typed_data';

import 'package:app/components/http_request.dart';
import 'package:app/l10n/gen/app_localizations.dart';
import 'package:http/http.dart' as http;

const String _endpoint = '/branding/pdf-logo';

// The logo was rejected, the previous one is still in use.
class PdfLogoUploadException implements Exception {
  final String code;
  // Exceeded limit in bytes or pixels, else null.
  final int? limit;

  const PdfLogoUploadException(this.code, {this.limit});

  @override
  String toString() => 'PdfLogoUploadException($code)';
}

// Throws when the logo was rejected or the upload failed.
void parsePdfLogoUploadResponse(int statusCode, String body) {
  if (statusCode == 200) return;
  if (statusCode == 400) {
    final decoded = jsonDecode(body);
    if (decoded is Map && decoded['code'] is String) {
      throw PdfLogoUploadException(decoded['code'], limit: decoded['limit'] is int ? decoded['limit'] : null);
    }
  }
  throw HttpException(statusCode, body);
}

// Logo shown on every page of the generated PDFs.
class PdfLogoService {
  static const int maxFileBytes = 2 * 1024 * 1024;
  static const List<String> allowedExtensions = ['png', 'jpg', 'jpeg'];

  // The stored logo, or null when none is configured.
  Future<Uint8List?> fetch() async {
    final response = await HttpRequest().sendRequest(
      method: HttpMethod.GET,
      endpoint: _endpoint,
      allowedStatusCodes: const {404},
    );
    return response.statusCode == 404 ? null : response.bodyBytes;
  }

  // Replaces the logo.
  Future<void> upload(Uint8List bytes, String fileName) async {
    if (bytes.isEmpty) throw const PdfLogoUploadException('empty_file');
    if (bytes.length > maxFileBytes) {
      throw const PdfLogoUploadException('file_too_large', limit: maxFileBytes);
    }

    final api = HttpRequest();
    final request = http.MultipartRequest('PUT', await api.buildUrl(_endpoint))
      ..headers.addAll(await api.getHeaders())
      ..files.add(http.MultipartFile.fromBytes('file', bytes, filename: fileName));

    final response = await http.Response.fromStream(await request.send()).timeout(const Duration(seconds: 30));
    parsePdfLogoUploadResponse(response.statusCode, response.body);
  }

  Future<void> delete() => HttpRequest().sendRequest(method: HttpMethod.DELETE, endpoint: _endpoint);
}

String pdfLogoErrorText(AppLocalizations l10n, PdfLogoUploadException error) => switch (error.code) {
      'empty_file' => l10n.pdfLogoErrorEmptyFile,
      'file_too_large' => l10n.pdfLogoErrorFileTooLarge,
      'unsupported_format' => l10n.pdfLogoErrorUnsupportedFormat,
      'dimensions_too_large' => l10n.pdfLogoErrorDimensionsTooLarge(error.limit?.toString() ?? ''),
      _ => error.code,
    };
