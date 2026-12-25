import 'dart:convert';
import 'package:app/components/app_logger.dart';
import 'package:app/components/http_request.dart';
import 'package:flutter/material.dart';

import '../../notification_bar.dart';

class UserNotificationSettingsDto {
  final String? email;
  final bool sentEmailIfProtocolWasDeclined;
  final bool sentEmailIfProtocolWasAccepted;
  final bool sentEmailIfProtocolIsTooLongInStateDraft;
  final String? language;
  final String? diveraKey;

  UserNotificationSettingsDto({
    this.email,
    this.sentEmailIfProtocolWasDeclined = false,
    this.sentEmailIfProtocolWasAccepted = false,
    this.sentEmailIfProtocolIsTooLongInStateDraft = false,
    this.language,
    this.diveraKey,
  });

  factory UserNotificationSettingsDto.fromJson(Map<String, dynamic> json) {
    return UserNotificationSettingsDto(
      email: json['email'] as String?,
      sentEmailIfProtocolWasDeclined: json['sentEmailIfProtocolWasDeclined'] == true,
      sentEmailIfProtocolWasAccepted: json['sentEmailIfProtocolWasAccepted'] == true,
      sentEmailIfProtocolIsTooLongInStateDraft: json['sentEmailIfProtocolIsTooLongInStateDraft'] == true,
      language: json['language'] as String?,
      diveraKey: json['diveraKey'] as String?,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'email': email,
      'sentEmailIfProtocolWasDeclined': sentEmailIfProtocolWasDeclined,
      'sentEmailIfProtocolWasAccepted': sentEmailIfProtocolWasAccepted,
      'sentEmailIfProtocolIsTooLongInStateDraft': sentEmailIfProtocolIsTooLongInStateDraft,
      'language': language,
      'diveraKey': diveraKey,
    };
  }

  @override
  String toString() => jsonEncode(toJson());
}

class UserNotificationSaver {
  final HttpRequest _http;

  UserNotificationSaver({HttpRequest? http}) : _http = http ?? HttpRequest();

  Future<UserNotificationSettingsDto> fetchNotificationSettings({dynamic context, bool Function()? isStillNeeded}) async {
    try {
      final response = await _http.sendRequest(
        method: HttpMethod.GET,
        endpoint: 'user/notification-settings',
        context: context,
        isStillNeeded: isStillNeeded,
      );

      final body = response.body;
      if (body.trim().isEmpty) {
        return UserNotificationSettingsDto();
      }

      final jsonMap = jsonDecode(body) as Map<String, dynamic>;
      return UserNotificationSettingsDto.fromJson(jsonMap);
    } on RequestCancelledException {
      rethrow;
    } catch (e) {
      return UserNotificationSettingsDto();
    }
  }

  Future<String> fetchDiveraKey({dynamic context}) async {
    try {
      final response = await _http.sendRequest(
        method: HttpMethod.GET,
        endpoint: 'user/notification-settings/divera-key',
        context: context,
      );

      final body = response.body;
      if (body.trim().isEmpty || body.trim() == 'null') {
        return '';
      }

      return body.trim();
    } catch (e) {
      return '';
    }
  }

  // Sends a test email.
  // Returns null on success, otherwise an error code.
  Future<String?> sendTestEmail({dynamic context}) async {
    try {
      await _http.sendRequest(
        method: HttpMethod.POST,
        endpoint: 'user/notification-settings/test-email',
        context: context,
      );
      AppLogger.d('Test-E-Mail erfolgreich gesendet', tag: 'TestEmail');
      return null;
    } on HttpException catch (e) {
      if (e.statusCode == 422) {
        try {
          final map = jsonDecode(e.body) as Map<String, dynamic>;
          final code = map['code'] as String? ?? 'unknown';
          AppLogger.w('Test-E-Mail nicht gesendet: $code (HTTP 422)', tag: 'TestEmail');
          return code;
        } catch (_) {
          AppLogger.w('Test-E-Mail nicht gesendet: unbekannter 422-Fehler', tag: 'TestEmail');
          return 'unknown';
        }
      }
      if (e.statusCode == 502) {
        AppLogger.e('Test-E-Mail nicht gesendet: SMTP-Fehler (HTTP 502)', tag: 'TestEmail', error: e);
        return 'smtp_error';
      }
      AppLogger.e('Test-E-Mail nicht gesendet: HTTP ${e.statusCode}', tag: 'TestEmail', error: e);
      return 'unknown';
    } catch (e) {
      AppLogger.e('Test-E-Mail nicht gesendet: unbekannter Fehler', tag: 'TestEmail', error: e);
      return 'unknown';
    }
  }

  Future<void> saveNotificationSettings(UserNotificationSettingsDto dto, {dynamic context}) async {
    final Map<String, dynamic> data = Map<String, dynamic>.from(dto.toJson());
    try {
      if (context is BuildContext) {
        final locale = Localizations.maybeLocaleOf(context);
        if (locale != null) {
          data['language'] = locale.languageCode;
        } else {
          final platformLocale = WidgetsBinding.instance.platformDispatcher.locale;
          data['language'] = platformLocale.languageCode;
        }
      }
    } catch (_) {
      // Keep the language unchanged.
    }

    final response = await _http.sendRequest(
      method: HttpMethod.PUT,
      endpoint: 'user/notification-settings',
      data: data,
      context: context,
    );

    if(response.statusCode == 204) {
      InfoNotification('Benachrichtigungseinstellungen gespeichert', Icons.check_circle_outline).show(context);
      return;
    } else {
      throw Exception('Failed to save notification settings. Status code: ${response.statusCode}');
    }
  }
}
