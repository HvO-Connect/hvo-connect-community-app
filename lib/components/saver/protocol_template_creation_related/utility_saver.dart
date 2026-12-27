import 'package:app/components/base_confirmation_dialog.dart';
import 'package:app/components/notification_bar.dart';
import 'package:flutter/material.dart';
import 'package:app/pages/profile_page.dart';
import 'package:app/l10n/gen/app_localizations.dart';
import 'package:app/components/notifier/online_status_notifier.dart';

Future<void> executeWriteOperations({
  required BuildContext context,
  Future<void> Function()? firstFunction,
  Future<void> Function()? secondFunction,
  required String title,
  String? errorMessage,
  String? successMessage,
  required bool showDialogPopup
}) async {
  try {
    if (firstFunction != null) {
      await firstFunction();
    }
    if (secondFunction != null) {
      await secondFunction();
    }

    if (successMessage != null && context.mounted) {
      SuccessNotification(
        successMessage,
        Icons.check_circle,
      ).show(context);
    }
  } catch (e) {
    if (!context.mounted) return;

    final isOnline = OnlineStatusNotifier().isOnline;

    if (showDialogPopup && !isOnline){
      await showDialog(
        context: context,
        builder: (context) {
          return BaseConfirmationDialog(
            title: title,
            content: '${errorMessage ?? ''} ${AppLocalizations.of(context)!.contentSaveToBackendAndLocalDbFailed}',
            confirmText: AppLocalizations.of(context)!.confirmTextSaveToBackendAndLocalDbFailed,
            cancelText: AppLocalizations.of(context)!.cancleTextSaveToBackendAndLocalDbFailed,
            onConfirm: () {
              Navigator.of(context).pushAndRemoveUntil(
                MaterialPageRoute(builder: (_) => const ProfilePage()),
                    (route) => false,
              );
            },
            onCancel: () {
              Navigator.pop(context);
            },
          );
        },
      );
    }else{
      if (errorMessage != null) {
        ErrorNotification(
          errorMessage,
          Icons.error_outline,
        ).show(context);
      }
    }

  }
}
