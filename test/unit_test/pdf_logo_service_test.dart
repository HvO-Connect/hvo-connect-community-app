import 'dart:typed_data';

import 'package:app/components/http_request.dart';
import 'package:app/components/pdf_logo/pdf_logo_service.dart';
import 'package:app/l10n/gen/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('parsePdfLogoUploadResponse', () {
    test('200 ist ok', () {
      expect(() => parsePdfLogoUploadResponse(200, '{"width":600,"height":200}'), returnsNormally);
    });

    test('400 mit Code wird zu PdfLogoUploadException mit Limit', () {
      expect(
        () => parsePdfLogoUploadResponse(400, '{"code":"dimensions_too_large","limit":8000}'),
        throwsA(isA<PdfLogoUploadException>()
            .having((e) => e.code, 'code', 'dimensions_too_large')
            .having((e) => e.limit, 'limit', 8000)),
      );
    });

    test('400 ohne Code und andere Status werden zu HttpException', () {
      expect(() => parsePdfLogoUploadResponse(400, '{"title":"Bad Request"}'), throwsA(isA<HttpException>()));
      expect(() => parsePdfLogoUploadResponse(403, ''), throwsA(isA<HttpException>()));
    });
  });

  group('PdfLogoService.upload prüft vorab', () {
    test('leere Datei', () {
      expect(
        () => PdfLogoService().upload(Uint8List(0), 'logo.png'),
        throwsA(isA<PdfLogoUploadException>().having((e) => e.code, 'code', 'empty_file')),
      );
    });

    test('zu große Datei', () {
      expect(
        () => PdfLogoService().upload(Uint8List(PdfLogoService.maxFileBytes + 1), 'logo.png'),
        throwsA(isA<PdfLogoUploadException>().having((e) => e.code, 'code', 'file_too_large')),
      );
    });
  });

  test('pdfLogoErrorText kennt alle Backend-Codes', () {
    final l10n = lookupAppLocalizations(const Locale('de'));

    expect(pdfLogoErrorText(l10n, const PdfLogoUploadException('unsupported_format')), l10n.pdfLogoErrorUnsupportedFormat);
    expect(pdfLogoErrorText(l10n, const PdfLogoUploadException('empty_file')), l10n.pdfLogoErrorEmptyFile);
    expect(pdfLogoErrorText(l10n, const PdfLogoUploadException('file_too_large')), l10n.pdfLogoErrorFileTooLarge);
    expect(pdfLogoErrorText(l10n, const PdfLogoUploadException('dimensions_too_large', limit: 8000)), contains('8000'));
    expect(pdfLogoErrorText(l10n, const PdfLogoUploadException('something_new')), 'something_new');
  });
}
