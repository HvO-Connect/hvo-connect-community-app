import 'dart:convert';

import 'package:app/components/app_logger.dart';
import 'package:app/components/category_handler/category.dart';
import 'package:app/components/category_handler/template_conditions.dart';
import 'package:app/components/http_request.dart';
import 'package:app/src/db/database_service.dart';

// Template copies of local protocols, so they can be opened offline.
const String _localProtocolTemplatesBox = 'local_protocol_templates';

// Loads the template of a protocol.
// For local protocols the stored copy is used first.
Future<Map<String, dynamic>?> loadProtocolTemplate(
  String templateId,
  Object? protocolVersion, {
  String localId = '',
  bool allowOtherVersion = false,
}) async {
  final coll = await DatabaseService().collection;
  final templateBox = await coll.openSmartMapBox('fillable_protocol_templates');

  Map<dynamic, dynamic>? localProtocolTemplate;
  if (localId.isNotEmpty) {
    try {
      final localBox = await coll.openSmartMapBox(_localProtocolTemplatesBox);
      localProtocolTemplate = await localBox.get(localId);
    } catch (e) {
      AppLogger.w('Template copy of local protocol $localId could not be read: $e');
    }
  }

  return resolveProtocolTemplate(
    localProtocolTemplate: localProtocolTemplate,
    cached: await templateBox.get(templateId),
    protocolVersion: protocolVersion,
    allowOtherVersion: allowOtherVersion,
    fetchVersion: () async {
      final response = await HttpRequest(timeout: const Duration(seconds: 15)).sendRequest(
        method: HttpMethod.GET,
        endpoint: '/template/$templateId/$protocolVersion',
        fastFailIfOffline: true,
      );

      final decoded = jsonDecode(response.body);
      return decoded is List && decoded.isNotEmpty ? Map<String, dynamic>.from(decoded.first) : null;
    },
  );
}

// Stores the template of a local protocol. Never throws.
Future<void> saveLocalProtocolTemplate(String localId, Map<String, dynamic> template, Object? protocolVersion) async {
  if (template['version'] != protocolVersion || !hasCurrentConditionFormat(template)) return;
  try {
    final coll = await DatabaseService().collection;
    final localBox = await coll.openSmartMapBox(_localProtocolTemplatesBox);
    await localBox.put(localId, template);
  } catch (e) {
    AppLogger.w('Template copy of local protocol $localId could not be stored: $e');
  }
}

Future<void> deleteLocalProtocolTemplate(String localId) async {
  if (localId.isEmpty) return;
  try {
    final coll = await DatabaseService().collection;
    final localBox = await coll.openSmartMapBox(_localProtocolTemplatesBox);
    await localBox.delete(localId);
  } catch (e) {
    AppLogger.w('Template copy of local protocol $localId could not be deleted: $e');
  }
}

// Finds the template in the version of the protocol.
// Another version is only used if allowed.
Future<Map<String, dynamic>?> resolveProtocolTemplate({
  Map<dynamic, dynamic>? localProtocolTemplate,
  required Map<dynamic, dynamic>? cached,
  required Object? protocolVersion,
  required Future<Map<String, dynamic>?> Function() fetchVersion,
  bool allowOtherVersion = false,
}) async {
  if (localProtocolTemplate != null &&
      localProtocolTemplate['version'] == protocolVersion &&
      hasCurrentConditionFormat(localProtocolTemplate)) {
    return Map<String, dynamic>.from(localProtocolTemplate);
  }

  if (cached != null &&
      (protocolVersion == null || cached['version'] == protocolVersion) &&
      hasCurrentConditionFormat(cached)) {
    return Map<String, dynamic>.from(cached);
  }

  try {
    final fetched = await fetchVersion();
    if (fetched != null) return fetched;
  } catch (e) {
    AppLogger.w('Template version $protocolVersion could not be loaded: $e');
  }

  if (cached == null) return null;
  if (!allowOtherVersion && protocolVersion != null && cached['version'] != protocolVersion) return null;
  return Map<String, dynamic>.from(cached);
}

List<Category> buildProtocolCategories(List<dynamic> protocolSchema, List<dynamic> templateSchema) {
  final Map<String, FieldMeta> fieldMetaMap = {};

  for (final cat in templateSchema) {
    final elements = cat['Elements'] as List<dynamic>;

    for (final element in elements) {
      final id = element['ID']?.toString();
      if (id == null || id.isEmpty) continue;

      final isMandatory = element['Mandatory'] ?? false;
      final type = element['Type']?.toString() ?? '';

      final rawOptions = (element['Options'] as List<dynamic>?) ?? const [];
      final options = rawOptions.map((e) => e.toString()).toList();

      fieldMetaMap[id] = FieldMeta(
        isMandatory: isMandatory,
        type: type,
        options: options,
      );
    }
  }

  final categories = protocolSchema
      .map((categoryJson) => Category.fromJson(Map<String, dynamic>.from(categoryJson), fieldMetaMap))
      .toList();

  TemplateConditions.fromSchema(templateSchema).apply(categories);
  return categories;
}
