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
      template['GroupIds'] = groupIds;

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
        await box.put(templateId, updatedTemplate);
      }
    } catch (e) {
      rethrow;
    }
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
