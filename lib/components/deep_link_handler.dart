import 'package:app/components/app_logger.dart';
import 'package:app_links/app_links.dart';
import 'package:flutter/cupertino.dart';

class DeepLinkHandler {
  static String? pendingApiUrl;
  static Map<String, String>? pendingAlarmData;
  static String? pendingAlarmSource;

  static void Function(Map<String, String> alarmData, String source)? onAlarmImport;

  final AppLinks _appLinks = AppLinks();

  Stream<Uri> get uriStream => _appLinks.uriLinkStream;

  void init(BuildContext context) {
    _appLinks.uriLinkStream.listen(_handleUri);
    _appLinks.getInitialLink().then((uri) {
      if (uri != null) _handleUri(uri);
    });
  }

  Future<void> handleInitialUri() async {
    try {
      final uri = await _appLinks.getInitialLink();
      if (uri != null) {
        _handleUri(uri);
      }
    } catch (e) {
      AppLogger.e('Fehler bei initialem Link: $e');
    }
  }

  void _handleUri(Uri uri) {
    final autoImport = uri.queryParameters['autoimport'];
    if (autoImport != null) {
      final alarmData = <String, String>{};
      final parameterKeys = [
        'id',
        'alarmtext',
        'shorttext',
        'alarmtime',
        'street',
        'number',
        'postcode',
        'city',
        'patient',
        'vehicles',
      ];

      for (var key in parameterKeys) {
        final value = uri.queryParameters[key];
        if (value != null && value.isNotEmpty) {
          alarmData[key] = value;
        }
      }

      if (alarmData.isNotEmpty) {
        pendingAlarmData = alarmData;
        pendingAlarmSource = autoImport;

        if (onAlarmImport != null) {
          onAlarmImport!(alarmData, autoImport);
        }
      }
      return;
    }

    final encodedApiUrl = uri.queryParameters['apiUrl'];
    if (encodedApiUrl != null) {
      try {
        final decodedApiUrl = Uri.decodeComponent(encodedApiUrl);
        pendingApiUrl = decodedApiUrl;
      } catch (e) {
        AppLogger.e('Fehler beim Decodieren der apiUrl: $e');
      }
    }
  }

}
