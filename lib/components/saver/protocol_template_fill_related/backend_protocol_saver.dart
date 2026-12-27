import 'dart:convert';
import 'package:app/components/app_logger.dart';
import 'package:app/components/notification_bar.dart';
import 'package:flutter/material.dart';
import 'package:app/src/db/database_service.dart';
import 'package:app/l10n/gen/app_localizations.dart';
import 'package:app/components/http_request.dart';
import 'package:app/components/protocol_status_updater.dart';

import '../../../pages/fill_protocol_templates/overview_fillable_templates.dart';
import '../../base_confirmation_dialog.dart';
import '../../protocol_complete_dialog.dart';
import '../../protocol_template_resolver.dart';
import '../../category_handler/category.dart';
import '../../time/local_date_time.dart';

class BackendProtocolSaver {
  final databaseService = DatabaseService();
  // Uses the locally stored ID if none is passed, so a draft is updated
  // and not created twice.
  Future<bool> sendProtocol(BuildContext context, String templateId, String? publishedProtocolId, String status, {bool markAsDraft = false}) async {
    try {
      final coll = await DatabaseService().collection;
      final box = await coll.openSmartMapBox('protocols');
      final protocol = await box.get(templateId);

      if (protocol == null) {
        throw Exception('Protokoll nicht gefunden.');
      }
      final schema = protocol['Schema'] as List<dynamic>;
      if (!markAsDraft) {
        for (var category in schema) {
          final elements = category['Elements'] as List<dynamic>;
          for (var element in elements) {
            if (element['Value'] == null ||
                (element['Value'] as List).isEmpty) {
              element['Value'] = [""];
            }
          }
        }
      }

      final allMandatoryFilled = schema.every((category) {
        final elements = category['Elements'] as List<dynamic>;
        return elements.every((element) =>
        element['DeactivateMandatory'] == true ||
            (element['Value'] != null && element['Value'].isNotEmpty));
      });

      if (!allMandatoryFilled && !markAsDraft) {
        ErrorNotification(
          AppLocalizations.of(context)!.protocolSaveFailedDueToNotFilledMandatoryFields,
          Icons.error_outline,
        ).show(context);
        return false;
      }

      String? localOwnerId = protocol['protocolOwnerId'] as String?;
      if (publishedProtocolId != null && publishedProtocolId != localOwnerId) {
        localOwnerId = publishedProtocolId;
        protocol['protocolOwnerId'] = localOwnerId;
      }
      final String? effectiveId = publishedProtocolId ?? localOwnerId;

      protocol['markAsDraft'] = markAsDraft;
      if (effectiveId == null){
        protocol['date'] = LocalDateTimeCodec.encodeDateTime(DateTime.now());
      }

      final String endpoint = effectiveId != null
      ? '/protocol/$effectiveId'
          : '/protocol';

      final HttpMethod method = effectiveId != null
      ? HttpMethod.PUT
          : HttpMethod.POST;

      final response = await HttpRequest().sendRequest(
        method: method,
        endpoint: endpoint,
        data: Map<String, dynamic>.from(protocol),
      );

      if (response.statusCode == 200) {
        if (effectiveId == null) {
          final newId = _tryDecodeProtocolId(response.body) ??
              protocol['clientProtocolId'] as String?;
          if (newId != null) {
            protocol['protocolOwnerId'] = newId;
          }
        }
        await box.put(templateId, protocol);

        SuccessNotification(
          AppLocalizations.of(context)!.protocolSuccessfullySaved,
        ).show(context);
        return true;
      }
      return false;

    } catch (e) {
      ErrorNotification(
        AppLocalizations.of(context)!.protocolSaveFailed,
        Icons.error_outline,
      ).show(context);
      return false;
    }
  }

  // Reads the protocol ID from the response.
  String? _tryDecodeProtocolId(String body) {
    if (body.trim().isEmpty) return null;
    try {
      final decoded = json.decode(body);
      if (decoded is String && decoded.isNotEmpty) return decoded;
    } catch (_) {}
    return null;
  }

  Future<List<Map<String, dynamic>>> getProtocolOnBackend(String id, BuildContext context) async {
    try {
      final response = await HttpRequest().sendRequest(
        method: HttpMethod.GET,
        endpoint: '/protocol/$id',
        context: context,
      );
      if (response.statusCode == 200) {
        final List<dynamic> data = json.decode(response.body);
        return data.map<Map<String, dynamic>>((e) => Map<String, dynamic>.from(e)).toList();
      } else {
        throw Exception("Error getting protocol with id from backend");
      }

    } catch (e) {
      ErrorNotification(
        AppLocalizations.of(context)!.protocolLoadError,
        Icons.error_outline,
      ).show(context);
      rethrow;
    }
  }

  Future<void> deleteProtocolOnBackend(String id, BuildContext context) async {
    try {
      await HttpRequest().sendRequest(
        method: HttpMethod.DELETE,
        endpoint: '/protocol/$id',
        context: context,
      );
    } catch (e) {
      ErrorNotification(
        AppLocalizations.of(context)!.protocolDeletionFailed,
        Icons.error_outline,
      ).show(context);
      rethrow;
    }
  }

  // A complete protocol has to be confirmed before it is sent.
  Future<void> performProtocolSend(BuildContext context ,String templateId, String? publishedProtocolId,  List<Category> categories, {bool sendAsDraftOnly = false, String localTemplateId = '', required String groupId}) async {
    final coll = await DatabaseService().collection;
    final localBox = await coll.openSmartMapBox('unsafed_protocols');
    final box = await coll.openSmartMapBox('protocols');
    final protocolData = await box.get(templateId);

    if (protocolData != null) {
      final updatedSchema = categories.map((category) => category.toJson()).toList();
      protocolData['Schema'] = updatedSchema;
      protocolData['groupIds'] = [groupId];

      await box.put(templateId, protocolData);

      AppLogger.d("Local database updated with current categories for template $templateId: $protocolData");
    } else {
      AppLogger.e("Protocol $templateId not found in local database");
    }

    final allMandatoryFilled = categories.every((category) => category.allMandatoryFilled);

    bool markAsDraft = false;
    if (sendAsDraftOnly){
      markAsDraft = true;
    }else{
      if (!allMandatoryFilled) {
        final confirm = await showDialog<bool>(
          context: context,
          builder: (context) => BaseConfirmationDialog(
            title: AppLocalizations.of(context)!.protocolNotAllMandatoryFilledTitle,
            content: AppLocalizations.of(context)!.protocolNotAllMandatoryFilledContent,
            confirmText: AppLocalizations.of(context)!.yesOption,
            cancelText: AppLocalizations.of(context)!.noOption,
            onConfirm: () => Navigator.of(context).pop(true),
            onCancel: () => Navigator.of(context).pop(false),
          ),
        );

        if (confirm == true) {
          markAsDraft = true;
        } else {
          throw Exception("User canceled sending protocol.");
        }
      }

      if (!markAsDraft) {
        final containsMultipleAidServices = categories.any((category) =>
            category.elements.any((field) => field.type == 'MultipleAidServices'));

        final choice = await showDialog<ProtocolCompleteChoice>(
          context: context,
          builder: (context) => ProtocolCompleteDialog(hasMultipleAidServices: containsMultipleAidServices),
        );

        if (choice == ProtocolCompleteChoice.draft) {
          markAsDraft = true;
        } else if (choice != ProtocolCompleteChoice.send) {
          throw Exception("User canceled sending protocol.");
        }
      }
    }


    final success = await sendProtocol(context, templateId, publishedProtocolId, '1', markAsDraft: markAsDraft);

    if (success) {
      await box.delete(templateId);
      await localBox.delete(localTemplateId);
      await deleteLocalProtocolTemplate(localTemplateId);

      Navigator.pushAndRemoveUntil(
        context,
        MaterialPageRoute(builder: (context) => const OverviewFillableTemplatePage()),
            (route) => false,
      );
    } else {
      throw Exception("Failed to send protocol.");
    }
  }

  Future<bool> sendProtocolWithComments(BuildContext context, String publishedProtocolId, List<Category> categories, String status) async {
    try {
      final comments = <Map<String, dynamic>>[];
      for (var i = 0; i < categories.length; i++) {
        comments.add({
          'categoryIndex': i,
          'text': (categories[i].comment).trim(),
        });
      }

      final response = await HttpRequest().sendRequest(
        method: HttpMethod.POST,
        endpoint: '/protocol/$publishedProtocolId/comments',
        data: {'comments': comments},
      );

      if (response.statusCode == 200) {
        await ProtocolStatusUpdater().updateStatusOfProtocol(publishedProtocolId, status);
        SuccessNotification(
          AppLocalizations.of(context)!.protocolSuccessfullySaved,
        ).show(context);
        return true;
      }
      return false;

    } catch (e) {
      ErrorNotification(
        AppLocalizations.of(context)!.protocolSaveFailed,
        Icons.error_outline,
      ).show(context);
      return false;
    }
  }

}


