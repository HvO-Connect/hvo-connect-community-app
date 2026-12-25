import 'package:app/components/app_logger.dart';
import 'package:app/components/category_handler/condition_editor_model.dart';
import 'package:app/src/db/database_service.dart';

class LocalTemplateSaver {
  final databaseService = DatabaseService();
  Future<void> saveTemplateInitialLocally(Map<String, dynamic> template, String? templateId) async {
    try {
      try {
        final coll = await DatabaseService().collection;
        final box = await coll.openSmartMapBox('protocol_templates');
        if (templateId != null){
          await box.put(templateId, template);
        }else{
          await box.put(template['id'], template);
        }
        AppLogger.d('Template FOR LOCAL DB (EDIT OR NEW): $template');
      } catch (e) {
        rethrow;
      }

    } catch (e) {
      rethrow;
    }
  }

  Future<void> updateTemplateLocally({
    required String templateId,
    required String name,
    required String description,
    required List<Map<String, dynamic>> categories,
    required List<String> nameFieldOfProtocol,
    required String language,
    required bool approvalProcess,
    required List<String> groupIds,
    bool allowSharing = false,
    bool? editInExpertMode,
  }) async {
    try {
      final coll = await DatabaseService().collection;
      final box = await coll.openSmartMapBox('protocol_templates');
      final template = await box.get(templateId);

      if (template == null) {
        throw Exception("Template mit der ID $templateId wurde nicht gefunden.");
      }

      template['Name'] = name.trimLeft();
      template['Description'] = description.trimLeft();
      template['NameFieldOfProtocol'] = nameFieldOfProtocol;
      template['Schema'] = categories;
      template['Language'] = language;
      template['ApprovalProcess'] = approvalProcess;
      template['AllowSharing'] = allowSharing;
      template['GroupIds'] = groupIds;
      if (editInExpertMode != null) {
        template['EditInExpertMode'] = editInExpertMode;
      }
      template['ConversionWarnings'] = openConversionWarningsJson(template['ConversionWarnings'], categories);

      AppLogger.d('Template FOR LOCAL DB: $template');
      await box.put(templateId, template);
    } catch (e) {
      throw Exception("Fehler beim Aktualisieren des lokalen Templates: $e");
    }
  }

  Future<void> updateCategoryInTemplate({required String templateId, required int index, required Map<String, dynamic> updatedCategory,}) async {
    try {
      final coll = await DatabaseService().collection;
      final box = await coll.openSmartMapBox('protocol_templates');
      final template = await box.get(templateId);

      if (template != null) {
        final updatedTemplate = Map<String, dynamic>.from(template);
        final schema = template['Schema'] as List;
        if (index < schema.length) {
          schema[index] = updatedCategory;
        } else {
          schema.add(updatedCategory);
        }
        updatedTemplate['Schema'] = schema;
        updatedTemplate['ConversionWarnings'] = openConversionWarningsJson(template['ConversionWarnings'], schema);
        AppLogger.d('SAVED TO LOCAL DB: $updatedTemplate');
        await box.put(templateId, updatedTemplate);
      }
    } catch (e) {
      rethrow;
    }
  }

  // Removes the conditions on the given fields from the stored template.
  Future<void> removeConditionsOnFieldsLocally(String templateId, Set<String> fieldIds) async {
    final coll = await DatabaseService().collection;
    final box = await coll.openSmartMapBox('protocol_templates');
    final template = await box.get(templateId);
    if (template == null) return;

    if (removeConditionsOnFields(template['Schema'] as List, fieldIds) > 0) {
      await box.put(templateId, template);
    }
  }

  // Removes finished conversion warnings from the stored template.
  Future<void> removeConversionWarningsLocally(String templateId, Set<ConversionWarning> done) async {
    final coll = await DatabaseService().collection;
    final box = await coll.openSmartMapBox('protocol_templates');
    final template = await box.get(templateId);
    if (template == null) return;

    template['ConversionWarnings'] = [
      for (final warning in openConversionWarnings(template['ConversionWarnings'], template['Schema'] as List))
        if (!done.contains(warning)) warning.toJson(),
    ];
    await box.put(templateId, template);
  }

  Future<void> deleteTemplateLocally(String id, String database) async {
    try {
      try {
        final coll = await DatabaseService().collection;
        final box = await coll.openSmartMapBox(database);
        await box.delete(id);
      } catch (e) {
        rethrow;
      }

    } catch (e) {
      rethrow;
    }
  }
}
