import 'package:flutter/material.dart';
import 'package:app/components/alarm_import_template_selection_dialog.dart';
import 'package:app/components/alarm_data_importer.dart';
import 'package:app/components/notifier/user_manager_notifier.dart';
import 'package:app/components/notification_bar.dart';
import 'package:app/components/group_selection_dialog.dart';
import 'package:app/components/dialog_helper.dart';
import 'package:app/components/user_group_loader.dart';
import 'package:app/components/saver/protocol_template_fill_related/fillable_template_saver.dart';
import 'package:provider/provider.dart';
import 'package:app/l10n/gen/app_localizations.dart';
import '../pages/fill_protocol_templates/overview_fillable_templates.dart';

// Currently not in use.
class AlarmImportService {
  static Future<void> handleAlarmImport(
    BuildContext context,
    Map<String, String> alarmData,
    String importSource,
  ) async {
    try {
      if (alarmData.isEmpty) {
        _showError(context, AppLocalizations.of(context)!.autoimportNoAlarmDataFound);
        return;
      }
      await Future.delayed(const Duration(milliseconds: 100));

      if (!context.mounted) {
        return;
      }

      UserManager? userManager;
      try {
        userManager = context.read<UserManager>();
      } catch (e) {
        return;
      }

      final currentUser = userManager.currentUser;

      if (currentUser == null) {
        _showError(context, AppLocalizations.of(context)!.autoimportNotLoggedIn);
        return;
      }

      if (currentUser.groupPermissions.isEmpty) {
        _showError(context, AppLocalizations.of(context)!.autoimportNoProtocolWritePermissions);
        return;
      }

      if (!context.mounted) return;

      final selectedTemplateId = await showDialog<String>(
        context: context,
        barrierDismissible: false,
        builder: (context) => AlarmImportTemplateSelectionDialog(
          alarmData: alarmData,
          importSource: importSource,
        ),
      );

      if (selectedTemplateId == null) {
        return;
      }

      if (!context.mounted) return;

      final template = await FillableTemplateSaver().getTemplateById(selectedTemplateId)
          ?? <String, dynamic>{'id': selectedTemplateId};
      final selectableGroups = await UserGroupLoader().loadSelectableGroupsForTemplate(template);

      if (selectableGroups.isEmpty) {
        _showError(context, AppLocalizations.of(context)!.autoimportNoGroupsAvailableForTemplate);
        return;
      }

      String? groupId;
      if (selectableGroups.length > 1) {
        if (!context.mounted) return;

        groupId = await showUnfocusingDialog<String>(
          context: context,
          builder: (context) => GroupSelectionDialog(groups: selectableGroups),
        );

        if (groupId == null) {
          return;
        }
      } else {
        groupId = selectableGroups.first['id'] as String?;
      }

      if (groupId == null) {
        _showError(context, AppLocalizations.of(context)!.autoimportGroupSelectionError);
        return;
      }

      if (!context.mounted) return;

      await AlarmDataImporter.createDraftWithAlarmData(
        context: context,
        templateId: selectedTemplateId,
        groupId: groupId,
        alarmData: alarmData,
        importSource: importSource,
      );

      if (!context.mounted) return;
      _showSuccess(context, AppLocalizations.of(context)!.autoimportAlarmDataImportedSuccessfully);

      if (context.mounted) {
        await Future.delayed(const Duration(milliseconds: 100));
        navigateTo(context);
      }
    } catch (e) {
      if (context.mounted) {
        _showError(context, AppLocalizations.of(context)!.autoimportAlarmDataImportError);
      }
    }
  }

  static void _showError(BuildContext context, String message) {
    ErrorNotification(message, Icons.error_outline).show(context);
  }

  static void _showSuccess(BuildContext context, String message) {
    SuccessNotification(message, Icons.check_circle_outline).show(context);
  }

  static void navigateTo(BuildContext context) {
    Navigator.of(context).pushAndRemoveUntil(
      MaterialPageRoute(builder: (context) => const OverviewFillableTemplatePage()), (route) => false,);
  }
}

