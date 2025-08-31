import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:app/components/http_request.dart';
import 'package:app/src/db/database_service.dart';

class BackendTemplateSaver {
  final databaseService = DatabaseService();
  Future<List<Map<String, dynamic>>> fetchTemplates(BuildContext context) async {
    try {
      final response = await HttpRequest().sendRequest(
        method: HttpMethod.GET,
        endpoint: '/template',
        context: context,
      );

      if (response.statusCode == 200) {
        final List<dynamic> data = json.decode(response.body);
        return data.map<Map<String, dynamic>>((e) => Map<String, dynamic>.from(e)).toList();
      } else {
        throw Exception("Error getting templates from backend");
      }
    } catch (e) {
      rethrow;
    }
  }

  Future<List<Map<String, dynamic>>> fetchEditableTemplates(BuildContext context) async {
    try {
      final response = await HttpRequest().sendRequest(
        method: HttpMethod.GET,
        endpoint: '/template/editable',
        context: context,
      );

      if (response.statusCode == 200) {
        final List<dynamic> data = json.decode(response.body);
        return data.map<Map<String, dynamic>>((e) => Map<String, dynamic>.from(e)).toList();
      } else {
        throw Exception("Error getting templates from backend");
      }
    } catch (e) {
      rethrow;
    }
  }

  Future<List<Map<String, dynamic>>> fetchTemplatesForStatistics(BuildContext context) async {
    try {
      final response = await HttpRequest().sendRequest(
        method: HttpMethod.GET,
        endpoint: '/template/statistics',
        context: context,
      );

      if (response.statusCode == 200) {
        final List<dynamic> data = json.decode(response.body);
        return data.map<Map<String, dynamic>>((e) => Map<String, dynamic>.from(e)).toList();
      } else {
        throw Exception("Error getting templates from backend");
      }
    } catch (e) {
      rethrow;
    }
  }

  Future<void> deleteTemplateOnBackend(String id, BuildContext context) async {
    try {
      await HttpRequest().sendRequest(
        method: HttpMethod.DELETE,
        endpoint: '/template/$id',
        context: context,
      );
    } catch (e) {
      rethrow;
    }
  }

  Future<String> createAndSaveTemplate(BuildContext context, Map<String, dynamic> templateData,) async {
    try {
      final response = await HttpRequest().sendRequest(
        method: HttpMethod.POST,
        endpoint: '/template',
        data: templateData,
        context: context,
      );

      if (response.statusCode == 200) {
        return response.body; // Template-ID
      } else {
        throw Exception("Error while posting template");
      }
    } catch (e) {
      rethrow;
    }
  }

  Future<void> updateTemplateOnBackend({
    required BuildContext context,
    required String templateId,
    required String name,
    required String description,
    required List<Map<String, dynamic>> categories,
    required List<String> groupIds,
    required List<Map<String, dynamic>> actions,
    required List<String> nameFieldOfProtocol,
    required String language,
    required bool approvalProcess,
  }) async {
    try {
      final cleanTemplate = {
        'Name': name.trimLeft(),
        'Description': description.trimLeft(),
        'Language': language,
        'ApprovalProcess': approvalProcess,
        'NameFieldOfProtocol': nameFieldOfProtocol,
        'GroupIds': groupIds,
        'Actions': actions,
        'Schema': categories,
      };

      await HttpRequest().sendRequest(
        method: HttpMethod.PUT,
        endpoint: '/template/$templateId',
        data: cleanTemplate,
        context: context,
      );
    } catch (e) {
      throw Exception("Error: $e");
    }
  }

  Future<void> updateCategoryOnBackend({
    required String templateId,
    required int index,
    required String name,
    required nameFieldOfProtocol,
    required List<Map<String, dynamic>> elements,
  }) async {
    try {
      final coll = await DatabaseService().collection;
      final box = await coll.openSmartMapBox('protocol_templates');
      final template = await box.get(templateId);

      if (template == null) {
        throw Exception("Template not found in local db.");
      }

      final updatedCategory = {
        'Name': name.trim(),
        'Elements': elements,
      };

      final schema = template['Schema'] as List;
      if (index < schema.length) {
        schema[index] = updatedCategory;
      } else {
        schema.add(updatedCategory);
      }

      final cleanTemplate = {
        'Name': template['Name'],
        'Description': template['Description'],
        'Language': template['Language'],
        'ApprovalProcess': template['ApprovalProcess'],
        'NameFieldOfProtocol': nameFieldOfProtocol,
        'GroupIds': template['GroupIds'],
        'Actions': template['Actions'],
        'Schema': schema,
      };
      await HttpRequest().sendRequest(
          method: HttpMethod.PUT,
          endpoint: '/template/$templateId',
          data: cleanTemplate
      );
    } catch (e) {
      throw Exception("Error: $e");
    }
  }

  Future<Map<String, dynamic>> getSingleTemplateFromBackend(String templateId, int version) async {
    try {
      final response = await HttpRequest().sendRequest(
        method: HttpMethod.GET,
        endpoint: '/template/$templateId/$version',
      );

      if (response.statusCode == 200) {
        final dynamic decoded = json.decode(response.body);
        if (decoded is Map<String, dynamic>) {
          return decoded;
        } else if (decoded is List) {
          if (decoded.isNotEmpty && decoded[0] is Map<String, dynamic>) {
            return Map<String, dynamic>.from(decoded[0]);
          } else {
            throw Exception("Not correct type or format");
          }
        } else {
          throw Exception("Not correct type or format");
        }

      } else {
        throw Exception("Error getting templates from backend");
      }
    } catch (e) {
      rethrow;
    }
  }

}


