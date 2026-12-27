import 'package:app/components/dialog_helper.dart';
import 'package:app/components/notification_bar.dart';
import 'package:app/l10n/gen/app_localizations.dart';
import 'package:app/src/error_reports/error_report_dialog.dart';
import 'package:app/src/error_reports/error_report_sender.dart';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

class ErrorReportPrompt {
  ErrorReportPrompt._();

  static const int initialThreshold = 5;

  // Highest number of errors before the user is asked again.
  static const int maxThreshold = 80;
  static const String _appThresholdKey = 'error_reports_prompt_app';
  static const String _loginThresholdKey = 'error_reports_prompt_login';

  static bool _showing = false;

  // Prompt for logged in users.
  static Future<void> maybePromptApp(BuildContext context) =>
      _maybePrompt(context, loggedIn: true);

  // Prompt on the login page.
  static Future<void> maybePromptLogin(BuildContext context) =>
      _maybePrompt(context, loggedIn: false);

  // Sends the report on request of the user.
  static Future<void> sendManually(BuildContext context) async {
    try {
      final l10n = AppLocalizations.of(context)!;
      final count = await ErrorReportSender.countApp();
      if (!context.mounted) return;
      if (count == 0) {
        InfoNotification(l10n.errorReportNothingToSend).show(context);
        return;
      }
      await _askAndSend(context, count: count, loggedIn: true);
    } catch (_) {
      // The report must never disturb the page.
    }
  }

  static Future<void> _maybePrompt(BuildContext context, {required bool loggedIn}) async {
    if (_showing) return;
    try {
      final count = loggedIn ? await ErrorReportSender.countApp() : await ErrorReportSender.countLogin();
      final threshold = await _threshold(loggedIn);
      if (count < threshold || !context.mounted) return;

      final sent = await _askAndSend(context, count: count, loggedIn: loggedIn);
      if (!sent) await _setThreshold(loggedIn, nextThreshold(count: count, threshold: threshold));
    } catch (_) {
      // The prompt must never disturb the page.
    }
  }

  // Next threshold: twice as many errors, up to the maximum.
  @visibleForTesting
  static int nextThreshold({required int count, required int threshold}) =>
      ((count > threshold ? count : threshold) * 2).clamp(initialThreshold, maxThreshold);

  // Returns true if the report was sent.
  // A failed attempt counts as "Not now".
  static Future<bool> _askAndSend(BuildContext context, {required int count, required bool loggedIn}) async {
    if (_showing) return false;
    _showing = true;
    try {
      final result = await showUnfocusingDialog<ErrorReportDialogResult>(
        context: context,
        builder: (_) => ErrorReportDialog(count: count, loggedIn: loggedIn),
      );
      if (result == null || !context.mounted) return false;

      final l10n = AppLocalizations.of(context)!;
      final locale = Localizations.localeOf(context).toLanguageTag();
      final ok = loggedIn
          ? await ErrorReportSender.sendApp(
              phoneNumber: result.phoneNumber,
              comment: result.comment,
              locale: locale,
            )
          : await ErrorReportSender.sendLogin(locale: locale);

      if (ok) await _setThreshold(loggedIn, initialThreshold);
      if (context.mounted) {
        if (ok) {
          SuccessNotification(l10n.errorReportSent).show(context);
        } else {
          ErrorNotification(l10n.errorReportSendFailed).show(context);
        }
      }
      return ok;
    } finally {
      _showing = false;
    }
  }

  static Future<int> _threshold(bool loggedIn) async {
    final prefs = await SharedPreferences.getInstance();
    final stored = prefs.getInt(loggedIn ? _appThresholdKey : _loginThresholdKey) ?? initialThreshold;
    return stored.clamp(initialThreshold, maxThreshold);
  }

  static Future<void> _setThreshold(bool loggedIn, int value) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setInt(loggedIn ? _appThresholdKey : _loginThresholdKey, value);
  }
}
