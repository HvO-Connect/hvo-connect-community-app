import 'package:app/components/app_logger.dart';
import 'package:app/src/db/database_service.dart';
import 'package:app/components/local_db_deleter.dart';
import 'package:app/components/saver/protocol_template_creation_related/backend_template_saver.dart';

class FillableTemplateSaver {
  final _databaseService  = DatabaseService();
  final BackendTemplateSaver backendSaver = BackendTemplateSaver();
  final LocalDatabaseDeleter _deleter = LocalDatabaseDeleter();

  Future<dynamic>? _boxFuture;

  Future<dynamic> _getBox() {
    return _boxFuture ??= _openBox();
  }

  Future<dynamic> _openBox() async {
    final coll = await _databaseService.collection;
    return coll.openSmartMapBox('fillable_protocol_templates');
  }

  Future<void> saveAllTemplatesLocally(List<Map<String, dynamic>> templates) async {
    try {
      final box = await _getBox();

      for (var template in templates) {
        final templateId = template['id'] ?? template['ID'];
        if (templateId != null) {
          await box.put(templateId, template);
        }
      }
      AppLogger.d('Templates gespeichert: ${templates.length}');
    } catch (e) {
      rethrow;
    }
  }

  Future<List<Map<String, dynamic>>> loadAllTemplatesLocally() async {
    try {
      final box = await _getBox();
      final keys = await box.getAllKeys();

      final templates = <Map<String, dynamic>>[];
      for (var key in keys) {
        final template = await box.get(key);
        if (template != null) {
          templates.add(Map<String, dynamic>.from(template));
        }
      }

      AppLogger.d('Templates geladen: ${templates.length}');
      return templates;
    } catch (e) {
      AppLogger.e('Fehler beim Laden der Templates: $e');
      rethrow;
    }
  }

  Future<Map<String, dynamic>?> getTemplateById(String templateId, {int? version}) async {
    try {
      if (version != null){
        final template = await backendSaver.getSingleTemplateFromBackend(templateId, version);
        return Map<String, dynamic>.from(template);
      }else {
        final box = await _getBox();
        final template = await box.get(templateId);

        AppLogger.d('ANOTHER TEST: $template');
        return template == null ? null : Map<String, dynamic>.from(template);
      }
    } catch (e) {
      rethrow;
    }
  }

  Future<void> clearAllTemplatesLocally() async {
    await _deleter.clearBoxContents('fillable_protocol_templates');
    _boxFuture = null;
  }

}
