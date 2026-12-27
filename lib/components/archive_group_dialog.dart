import 'package:app/components/permissions_and_groups.dart';
import 'package:flutter/material.dart';
import 'package:app/l10n/gen/app_localizations.dart';
import 'package:app/components/base_confirmation_dialog.dart';
import 'package:app/components/notification_bar.dart';

class ArchiveGroupDialog {
  static Future<bool> confirmAndArchiveGroup({
    required BuildContext context,
    required PermissionAndGroupHandler handler,
    required String groupId,
    required String title,
    required String content,
  }) async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (context) => BaseConfirmationDialog(
        title: title,
        content: content,
        confirmText: AppLocalizations.of(context)!.confirm,
        cancelText: AppLocalizations.of(context)!.cancel,
        onConfirm: () => Navigator.pop(context, true),
        onCancel: () => Navigator.pop(context, false),
      ),
    );

    if (confirm != true) return false;

    final success = await handler.archiveGroup(context, groupId);

    if (!success) {
      ErrorNotification(
        AppLocalizations.of(context)!.archiveGroupError,
        Icons.error_outline,
      ).show(context);
    }

    return success;
  }
}