import 'package:app/pages/fill_protocol_templates/overview_fillable_templates.dart';
import 'package:flutter/material.dart';
import 'package:app/src/db/database_service.dart';
import 'base_info_dialog.dart';
import 'category_handler/category.dart';
import 'notification_bar.dart';
import 'package:flutter_gen/gen_l10n/app_localizations.dart';

class OfflineProtocolSaver {
  final databaseService = DatabaseService();
  Future<void> saveProtocolOffline(BuildContext context, bool sendAsDraftOnly, List<Category> categories, String templateId, {String localTemplateId = '',  required String groupId}) async {
    try {
      final coll = await DatabaseService().collection;
      final box = await coll.openSmartMapBox('protocols');
      final unsafedBox = await coll.openSmartMapBox('unsafed_protocols');

      final Map? protocol;
      if (localTemplateId != ''){
        protocol = await unsafedBox.get(localTemplateId);
      }else{
        protocol = await box.get(templateId);
      }

      if (protocol != null) {
        final localId = protocol['localId'];
        final String uniqueId;

        if (localId == null){
          uniqueId = '$templateId\u241EDELIM\u241E${DateTime.now().millisecondsSinceEpoch}';
          protocol['localId'] = uniqueId;
        }else{
          uniqueId = protocol['localId'];
        }
        protocol['Schema'] = categories.map((category) => category.toJson()).toList();
        protocol['markAsDraft'] = true;
        protocol['groupIds'] = [groupId];

        await unsafedBox.put(uniqueId, protocol);

        if (context.mounted) {
          showDialog(
            context: context,
            barrierDismissible: false,
            builder: (context) => BaseInfoDialog(
              title: AppLocalizations.of(context)!.offlineNoticeTitle,
              content: AppLocalizations.of(context)!.offlineNoticeMessage,
              confirmText: AppLocalizations.of(context)!.okOption,
              onConfirm: () {
                if (localTemplateId == ''){
                  Navigator.pushAndRemoveUntil(
                    context,
                    MaterialPageRoute(builder: (context) => const OverviewFillableTemplatePage()),
                        (route) => false,
                  );
                }else{
                  Navigator.of(context).pop();
                }
              },
            ),
          );

          box.delete(templateId);

          SuccessNotification(
            AppLocalizations.of(context)!.protocolSavedOffline,
            Icons.check_circle,
          ).show(context);
        }

      } else {
        debugPrint("Protocol not in db");
      }
    } catch (e) {
      debugPrint("Error saving protocol offline: $e");
    }
  }
}