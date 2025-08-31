import 'dart:convert';
import 'package:app/components/http_request.dart';
import 'package:app/src/db/database_service.dart';

class RegexLoader {
  final HttpRequest _apiService = HttpRequest();
  final databaseService = DatabaseService();

  Future<void> loadRegexes() async {
    try {
      final fetchedRegexes = await fetchRegexes();

      if (fetchedRegexes.isNotEmpty) {
        final coll = await DatabaseService().collection;
        final box = await coll.openSmartMapBox('regexes');
        await box.clear();
        for (final regex in fetchedRegexes) {
          await box.put(regex['name'], regex);
        }
      }
    } catch (e) {
      rethrow;
    }
  }

  Future<List<Map<String, dynamic>>> fetchRegexes() async {
    try {
      final response = await _apiService.sendRequest(
        method: HttpMethod.GET,
        endpoint: '/regex',
      );

      if (response.statusCode == 200) {
        final List<dynamic> data = jsonDecode(response.body);
        return data.map<Map<String, dynamic>>((e) => Map<String, dynamic>.from(e)).toList();
      } else {
        throw Exception("Error fetching regexes.");
      }
    } catch (e) {
      rethrow;
    }
  }

  Future<String?> getRegexForType(String type) async {
    try {
      final coll = await DatabaseService().collection;
      final box = await coll.openSmartMapBox('regexes');
      final regexData = await box.get(type);
      if (regexData != null) {
        return regexData['regex'];
      }
      return null;
    } catch (e) {
      return null;
    }
  }

  Future<Map<String, String>> getAllRegexes() async {
    final regexes = <String, String>{};
    try {
      final coll = await DatabaseService().collection;
      final box = await coll.openSmartMapBox('regexes');
      final keys = await box.getAllKeys();
      for (final key in keys) {
        final regexData = await box.get(key);
        if (regexData != null) {
          regexes[key.toString()] = regexData['regex'] ?? '';
        }
      }
    } catch (e) {
      print("Error loading regexes: $e");
    }
    return regexes;
  }




}
