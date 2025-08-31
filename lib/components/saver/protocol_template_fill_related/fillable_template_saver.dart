import 'package:app/src/db/database_service.dart';
import 'package:app/components/local_db_deleter.dart';
import 'package:app/components/saver/protocol_template_creation_related/backend_template_saver.dart';

class FillableTemplateSaver {
  final databaseService = DatabaseService();
  final BackendTemplateSaver backendSaver = BackendTemplateSaver();
  Future<void> saveAllTemplatesLocally(List<Map<String, dynamic>> templates) async {
    try {
      final coll = await DatabaseService().collection;
      final box = await coll.openSmartMapBox('fillable_protocol_templates');

      for (var template in templates) {
        final templateId = template['id'] ?? template['ID'];
        if (templateId != null) {
          await box.put(templateId, template);
        }
      }

    } catch (e) {
      rethrow;
    }
  }

  Future<List<Map<String, dynamic>>> loadAllTemplatesLocally() async {
    try {
      final coll = await DatabaseService().collection;
      final box = await coll.openSmartMapBox('fillable_protocol_templates');
      final keys = await box.getAllKeys();

      final templates = <Map<String, dynamic>>[];
      for (var key in keys) {
        final template = await box.get(key);
        if (template != null) {
          templates.add(Map<String, dynamic>.from(template));
        }
      }


      return templates;
    } catch (e) {
      rethrow;
    }
  }

  Future<Map<String, dynamic>?> getTemplateById(String templateId, {int? version}) async {
    try {
      Map<dynamic, dynamic>? template;
      if (version != null){
        template = await backendSaver.getSingleTemplateFromBackend(templateId, version);
      }else {
        final coll = await DatabaseService().collection;
        final box = await coll.openSmartMapBox('fillable_protocol_templates');
        template = await box.get(templateId);
      }

      if (template != null) {
        return Map<String, dynamic>.from(template);
      }

      return null;
    } catch (e) {
      rethrow;
    }
  }

  Future<void> clearAllTemplatesLocally() async {
    final LocalDatabaseDeleter deleter = LocalDatabaseDeleter();
    await deleter.clearBoxContents('fillable_protocol_templates');
  }

}
