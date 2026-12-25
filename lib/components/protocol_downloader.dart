import 'dart:io' as io;
import 'package:app/components/app_logger.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/foundation.dart';
import 'package:app/l10n/gen/app_localizations.dart';
import 'package:app/components/http_request.dart';
import 'package:open_filex/open_filex.dart';
import 'package:universal_html/html.dart' as html;
import 'package:path_provider/path_provider.dart';

class ProtocolDownloader {

  Future<void> openDownloadedFile(String filePath) async {
    final result = await OpenFilex.open(filePath);
    AppLogger.d("PATH: $filePath");
    if (result.type == ResultType.done) {
    } else {
      AppLogger.e("Fehler beim Öffnen der Datei: ${result.message}");
    }
  }

  Future<void> saveFileTemporary(Uint8List fileBytes, String fileName) async {
    try {
      final directory = await getTemporaryDirectory();

      String filePath = '${directory.path}/$fileName';

      io.File file = io.File(filePath);
      await file.writeAsBytes(fileBytes);

      await openDownloadedFile(filePath);

    } catch (e) {
      throw Exception('Fehler beim Speichern und Öffnen der Datei');
    }
  }


  Future<void> downloadProtocol(BuildContext context, String protocolId) async {
    try {
      final response = await HttpRequest().sendRequest(
        method: HttpMethod.GET,
        endpoint: '/protocol/pdf/$protocolId',
      );

      if (response.statusCode == 200) {
        Uint8List fileBytes = response.bodyBytes;
        String fileName = '${AppLocalizations.of(context)!.downloadProtocolName}_$protocolId.pdf';

        if (kIsWeb) {
          final blob = html.Blob([fileBytes]);
          final url = html.Url.createObjectUrlFromBlob(blob);
          final anchor = html.AnchorElement(href: url)
            ..setAttribute('download', fileName)
            ..click();
          html.Url.revokeObjectUrl(url);
        } else {
          if (io.Platform.isAndroid || io.Platform.isIOS) {
            await saveFileTemporary(fileBytes, fileName);
          } else {
            throw Exception('Plattform nicht unterstützt');
          }
        }
      } else {
        throw Exception('Fehler beim Herunterladen: ${response.statusCode}');
      }
    } catch (e) {
      AppLogger.e('$e');
      rethrow;
    }
  }

}