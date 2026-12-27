import 'dart:convert';
import 'dart:io' as io;
import 'package:app/l10n/gen/app_localizations.dart';
import 'package:app/components/app_logger.dart';
import 'package:app/components/duration_statistic_selection.dart';
import 'package:app/components/http_request.dart';
import 'package:app/components/time/local_date_time.dart';
import 'package:file_picker/file_picker.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:universal_html/html.dart' as html;

class CsvDownloader {
  Future<bool> downloadBasicStatistic({
    required BuildContext context,
    required String templateId,
    required DateTime startDate,
    required DateTime endDate,
    required bool onlyOwnGroups,
  }) async {
    final localizations = AppLocalizations.of(context)!;
    try {
      final response = await HttpRequest(timeout: const Duration(seconds: 30)).sendRequest(
        method: HttpMethod.POST,
        endpoint: '/statistic/csv/basic',
        data: jsonEncode({
          'templateId': templateId,
          'startTime': LocalDateTimeCodec.encodeDateTime(startDate),
          'endTime': LocalDateTimeCodec.encodeDateTime(endDate),
          'onlyOwnGroup': onlyOwnGroups,
        }),
      );

      if (response.statusCode != 200) {
        throw Exception(
          'Fehler beim CSV-Export: ${response.statusCode} ${response.body}',
        );
      }

      final Uint8List fileBytes = response.bodyBytes;

      final String fileName = _resolveFileName(
       contentDisposition: response.headers['content-disposition'],
        fallbackName: localizations.basisStatisticsTitle,
      );

      if (kIsWeb) {
        _downloadInBrowser(
          fileBytes: fileBytes,
          fileName: fileName,
        );

        return true;
      }

      if (io.Platform.isAndroid ||
          io.Platform.isIOS ||
          io.Platform.isWindows ||
          io.Platform.isMacOS ||
          io.Platform.isLinux) {
        return await _saveWithDialog(
          fileBytes: fileBytes,
          fileName: fileName,
          localizations: localizations
        );
      }

      throw UnsupportedError(
        'Der CSV-Download wird auf dieser Plattform nicht unterstützt.',
      );
    } catch (error, stackTrace) {
      AppLogger.e(
        'Fehler beim Download der Basisstatistik: '
            '$error\n$stackTrace',
      );

      rethrow;
    }
  }

  Future<bool> downloadFieldAnalysisStatistic({
    required BuildContext context,
    required String templateId,
    required String fieldId,
    required DateTime startDate,
    required DateTime endDate,
    required bool onlyOwnGroups,
  }) async {
    final localizations = AppLocalizations.of(context)!;

    try {
      final response = await HttpRequest(timeout: const Duration(seconds: 30)).sendRequest(
        method: HttpMethod.POST,
        endpoint: '/statistic/csv/field-analysis',
        data: jsonEncode({
          'templateId': templateId,
          'fieldId': fieldId,
          'startTime': LocalDateTimeCodec.encodeDateTime(startDate),
          'endTime': LocalDateTimeCodec.encodeDateTime(endDate),
          'onlyOwnGroup': onlyOwnGroups,
        }),
      );

      if (response.statusCode != 200) {
        throw Exception(
          'Fehler beim CSV-Export: '
              '${response.statusCode} ${response.body}',
        );
      }

      final Uint8List fileBytes = response.bodyBytes;

      final String fileName = _resolveFileName(
        contentDisposition:
        response.headers['content-disposition'],
        fallbackName: 'Feldanalyse',
      );

      if (kIsWeb) {
        _downloadInBrowser(
          fileBytes: fileBytes,
          fileName: fileName,
        );

        return true;
      }

      if (io.Platform.isAndroid ||
          io.Platform.isIOS ||
          io.Platform.isWindows ||
          io.Platform.isMacOS ||
          io.Platform.isLinux) {
        return await _saveWithDialog(
          fileBytes: fileBytes,
          fileName: fileName,
          localizations: localizations,
        );
      }

      throw UnsupportedError(
        'Der CSV-Download wird auf dieser Plattform '
            'nicht unterstützt.',
      );
    } catch (error, stackTrace) {
      AppLogger.e(
        'Fehler beim Download der Feldanalyse: '
            '$error\n$stackTrace',
      );

      rethrow;
    }
  }

  Future<bool> downloadFieldSumStatistic({
    required BuildContext context,
    required String templateId,
    required String fieldId,
    required DateTime startDate,
    required DateTime endDate,
    required bool onlyOwnGroups,
  }) async {
    final localizations = AppLocalizations.of(context)!;

    try {
      final response = await HttpRequest(timeout: const Duration(seconds: 30)).sendRequest(
        method: HttpMethod.POST,
        endpoint: '/statistic/csv/field-sum',
        data: jsonEncode({
          'templateId': templateId,
          'fieldId': fieldId,
          'startTime': LocalDateTimeCodec.encodeDateTime(startDate),
          'endTime': LocalDateTimeCodec.encodeDateTime(endDate),
          'onlyOwnGroup': onlyOwnGroups,
        }),
      );

      if (response.statusCode != 200) {
        throw Exception(
          'Fehler beim CSV-Export: '
              '${response.statusCode} ${response.body}',
        );
      }

      final Uint8List fileBytes = response.bodyBytes;

      final String fileName = _resolveFileName(
        contentDisposition:
        response.headers['content-disposition'],
        fallbackName: localizations.fieldSumCsvExportTab,
      );

      if (kIsWeb) {
        _downloadInBrowser(
          fileBytes: fileBytes,
          fileName: fileName,
        );

        return true;
      }

      if (io.Platform.isAndroid ||
          io.Platform.isIOS ||
          io.Platform.isWindows ||
          io.Platform.isMacOS ||
          io.Platform.isLinux) {
        return await _saveWithDialog(
          fileBytes: fileBytes,
          fileName: fileName,
          localizations: localizations,
        );
      }

      throw UnsupportedError(
        'Der CSV-Download wird auf dieser Plattform '
            'nicht unterstützt.',
      );
    } catch (error, stackTrace) {
      AppLogger.e(
        'Fehler beim Download der Summenstatistik: '
            '$error\n$stackTrace',
      );

      rethrow;
    }
  }

  Future<bool> downloadHelperHoursStatistic({
    required BuildContext context,
    required String templateId,
    required String fieldId,
    required DateTime startDate,
    required DateTime endDate,
    required bool onlyOwnGroups,
  }) async {
    final localizations = AppLocalizations.of(context)!;

    try {
      final response = await HttpRequest(timeout: const Duration(seconds: 30)).sendRequest(
        method: HttpMethod.POST,
        endpoint: '/statistic/csv/helper-hours',
        data: jsonEncode({
          'templateId': templateId,
          'fieldId': fieldId,
          'startTime': LocalDateTimeCodec.encodeDateTime(startDate),
          'endTime': LocalDateTimeCodec.encodeDateTime(endDate),
          'onlyOwnGroup': onlyOwnGroups,
        }),
      );

      if (response.statusCode != 200) {
        throw Exception(
          'Fehler beim CSV-Export: '
              '${response.statusCode} ${response.body}',
        );
      }

      final Uint8List fileBytes = response.bodyBytes;

      final String fileName = _resolveFileName(
        contentDisposition:
        response.headers['content-disposition'],
        fallbackName: localizations.helperHoursCsvExportTab,
      );

      if (kIsWeb) {
        _downloadInBrowser(
          fileBytes: fileBytes,
          fileName: fileName,
        );

        return true;
      }

      if (io.Platform.isAndroid ||
          io.Platform.isIOS ||
          io.Platform.isWindows ||
          io.Platform.isMacOS ||
          io.Platform.isLinux) {
        return await _saveWithDialog(
          fileBytes: fileBytes,
          fileName: fileName,
          localizations: localizations,
        );
      }

      throw UnsupportedError(
        'Der CSV-Download wird auf dieser Plattform '
            'nicht unterstützt.',
      );
    } catch (error, stackTrace) {
      AppLogger.e(
        'Fehler beim Download der Helferstunden-Statistik: '
            '$error\n$stackTrace',
      );

      rethrow;
    }
  }

  static Map<String, dynamic> durationStatisticRequestBody({
    required String templateId,
    required DateTime startDate,
    required DateTime endDate,
    required bool onlyOwnGroups,
    required DurationStatisticSelection selection,
  }) {
    return {
      'templateId': templateId,
      'startTime': LocalDateTimeCodec.encodeDateTime(startDate),
      'endTime': LocalDateTimeCodec.encodeDateTime(endDate),
      'onlyOwnGroup': onlyOwnGroups,
      ...selection.toJson(),
    };
  }

  // A 400 is allowed, so the message of the backend reaches the user.
  Future<bool> downloadDurationStatistic({
    required BuildContext context,
    required String templateId,
    required DateTime startDate,
    required DateTime endDate,
    required bool onlyOwnGroups,
    required DurationStatisticSelection selection,
  }) async {
    final localizations = AppLocalizations.of(context)!;

    try {
      final response = await HttpRequest(timeout: const Duration(seconds: 30)).sendRequest(
        method: HttpMethod.POST,
        endpoint: '/statistic/csv/duration',
        data: jsonEncode(durationStatisticRequestBody(
          templateId: templateId,
          startDate: startDate,
          endDate: endDate,
          onlyOwnGroups: onlyOwnGroups,
          selection: selection,
        )),
        allowedStatusCodes: const {400},
      );

      if (response.statusCode == 400) {
        final message = _extractErrorMessage(response.body);
        if (message.isNotEmpty) throw StatisticRequestException(message);
      }

      if (response.statusCode != 200) {
        throw Exception(
          'Fehler beim CSV-Export: '
              '${response.statusCode} ${response.body}',
        );
      }

      final Uint8List fileBytes = response.bodyBytes;

      final String fileName = _resolveFileName(
        contentDisposition:
        response.headers['content-disposition'],
        fallbackName: localizations.durationCsvExportTab,
      );

      if (kIsWeb) {
        _downloadInBrowser(
          fileBytes: fileBytes,
          fileName: fileName,
        );

        return true;
      }

      if (io.Platform.isAndroid ||
          io.Platform.isIOS ||
          io.Platform.isWindows ||
          io.Platform.isMacOS ||
          io.Platform.isLinux) {
        return await _saveWithDialog(
          fileBytes: fileBytes,
          fileName: fileName,
          localizations: localizations,
        );
      }

      throw UnsupportedError(
        'Der CSV-Download wird auf dieser Plattform '
            'nicht unterstützt.',
      );
    } catch (error, stackTrace) {
      AppLogger.e(
        'Fehler beim Download der Zeitspannenstatistik: '
            '$error\n$stackTrace',
      );

      rethrow;
    }
  }

  // Reads the message from a plain text or JSON error.
  static String _extractErrorMessage(String body) {
    final trimmed = body.trim();
    try {
      final decoded = jsonDecode(trimmed);
      if (decoded is String && decoded.trim().isNotEmpty) return decoded.trim();
      if (decoded is Map) {
        for (final key in const ['error', 'detail', 'title']) {
          final value = decoded[key];
          if (value is String && value.trim().isNotEmpty) return value.trim();
        }
      }
    } catch (_) {
      // Ignored on purpose.
    }
    return trimmed;
  }

  Future<bool> downloadVehicleTripStatistic({
    required BuildContext context,
    required String groupId,
    required DateTime startDate,
    required DateTime endDate,
    required bool onlyOwnGroups,
  }) async {
    final localizations = AppLocalizations.of(context)!;

    try {
      final response = await HttpRequest(timeout: const Duration(seconds: 30)).sendRequest(
        method: HttpMethod.POST,
        endpoint: '/statistic/csv/vehicle-trip',
        data: jsonEncode({
          'groupId': groupId,
          'startTime': LocalDateTimeCodec.encodeDateTime(startDate),
          'endTime': LocalDateTimeCodec.encodeDateTime(endDate),
          'onlyOwnGroup': onlyOwnGroups,
        }),
      );

      if (response.statusCode != 200) {
        throw Exception(
          'Fehler beim CSV-Export: '
              '${response.statusCode} ${response.body}',
        );
      }

      final Uint8List fileBytes = response.bodyBytes;

      final String fileName = _resolveFileName(
        contentDisposition:
        response.headers['content-disposition'],
        fallbackName: localizations.vehicleTripCsvExportTab,
      );

      if (kIsWeb) {
        _downloadInBrowser(
          fileBytes: fileBytes,
          fileName: fileName,
        );

        return true;
      }

      if (io.Platform.isAndroid ||
          io.Platform.isIOS ||
          io.Platform.isWindows ||
          io.Platform.isMacOS ||
          io.Platform.isLinux) {
        return await _saveWithDialog(
          fileBytes: fileBytes,
          fileName: fileName,
          localizations: localizations,
        );
      }

      throw UnsupportedError(
        'Der CSV-Download wird auf dieser Plattform '
            'nicht unterstützt.',
      );
    } catch (error, stackTrace) {
      AppLogger.e(
        'Fehler beim Download des Fahrtenbuch-Exports: '
            '$error\n$stackTrace',
      );

      rethrow;
    }
  }

  // Downloads the address book as CSV. Without entries it is the empty template.
  Future<bool> downloadAddressBook({
    required BuildContext context,
  }) async {
    final localizations = AppLocalizations.of(context)!;

    try {
      final response = await HttpRequest(timeout: const Duration(seconds: 30)).sendRequest(
        method: HttpMethod.GET,
        endpoint: '/address-book/export',
      );

      final Uint8List fileBytes = response.bodyBytes;

      final String fileName = _resolveFileName(
        contentDisposition:
        response.headers['content-disposition'],
        fallbackName: 'address-book',
        extension: 'csv',
      );

      if (kIsWeb) {
        _downloadInBrowser(
          fileBytes: fileBytes,
          fileName: fileName,
          mimeType: 'text/csv',
        );

        return true;
      }

      if (io.Platform.isAndroid ||
          io.Platform.isIOS ||
          io.Platform.isWindows ||
          io.Platform.isMacOS ||
          io.Platform.isLinux) {
        return await _saveWithDialog(
          fileBytes: fileBytes,
          fileName: fileName,
          localizations: localizations,
          extension: 'csv',
        );
      }

      throw UnsupportedError(
        'Der CSV-Download wird auf dieser Plattform '
            'nicht unterstützt.',
      );
    } catch (error, stackTrace) {
      AppLogger.e(
        'Fehler beim Download der Adressliste: '
            '$error\n$stackTrace',
      );

      rethrow;
    }
  }

  void _downloadInBrowser({
    required Uint8List fileBytes,
    required String fileName,
    String mimeType = 'application/zip',
  }) {
    final blob = html.Blob(
      [fileBytes],
      mimeType,
    );

    final url = html.Url.createObjectUrlFromBlob(blob);

    final anchor = html.AnchorElement(href: url)
      ..setAttribute('download', fileName)
      ..style.display = 'none';

    html.document.body?.children.add(anchor);
    anchor.click();
    anchor.remove();

    html.Url.revokeObjectUrl(url);
  }

  Future<bool> _saveWithDialog({
    required Uint8List fileBytes,
    required String fileName,
    required AppLocalizations localizations,
    String extension = 'zip',
  }) async {
    final Uri? savedPath = await FilePicker.saveFile(
      dialogTitle: localizations.safeCsvButton,
      fileName: fileName,
      bytes: fileBytes,
    );

    if (savedPath == null) {
      AppLogger.d(
        'Speichern der Basisstatistik wurde abgebrochen.',
      );

      return false;
    }

    AppLogger.d(
      'Basisstatistik wurde gespeichert: $savedPath',
    );

    return true;
  }

  String _resolveFileName({
    required String? contentDisposition,
    required String fallbackName,
    String extension = 'zip',
  }) {
    if (contentDisposition != null) {
      final utf8Match = RegExp(
        r"filename\*=UTF-8''([^;]+)",
        caseSensitive: false,
      ).firstMatch(contentDisposition);

      if (utf8Match != null) {
        return Uri.decodeComponent(utf8Match.group(1)!);
      }

      final regularMatch = RegExp(
        r'filename="?([^";]+)"?',
        caseSensitive: false,
      ).firstMatch(contentDisposition);

      if (regularMatch != null) {
        return regularMatch.group(1)!;
      }
    }

    final timestamp = DateTime.now()
        .toIso8601String()
        .replaceAll(':', '-')
        .split('.')
        .first;

    return '${fallbackName}_$timestamp.$extension';
  }
}
// The backend rejected the request with a message for the user.
class StatisticRequestException implements Exception {
  final String message;

  StatisticRequestException(this.message);

  @override
  String toString() => message;
}
