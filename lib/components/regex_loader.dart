import 'dart:convert';
import 'package:app/components/app_logger.dart';
import 'package:app/components/http_request.dart';
import 'package:app/src/db/database_service.dart';
import 'package:app/src/secure_store.dart';

class RegexLoader {
  final HttpRequest _apiService = HttpRequest();
  final databaseService = DatabaseService();

  static const String _lastFetchKey = 'regexes_last_fetch_ms';
  Future<void>? _inFlightLoad;

  Future<void> loadRegexesIfNeeded({
    Duration maxAge = const Duration(minutes: 30),
    bool forceRefresh = false,
  }) async {
    if (_inFlightLoad != null) {
      await _inFlightLoad!;
      return;
    }

    _inFlightLoad = _loadRegexesInternal(
      maxAge: maxAge,
      forceRefresh: forceRefresh,
    );

    try {
      await _inFlightLoad!;
    } finally {
      _inFlightLoad = null;
    }
  }

  Future<void> _loadRegexesInternal({
    required Duration maxAge,
    required bool forceRefresh,
  }) async {
    final coll = await DatabaseService().collection;
    final box = await coll.openSmartMapBox('regexes');

    final keys = await box.getAllKeys();
    final hasLocalData = keys.isNotEmpty;

    final lastFetchRaw = await SecureStore.read(key: _lastFetchKey);
    final lastFetchMs = int.tryParse(lastFetchRaw ?? '');

    final isFresh = lastFetchMs != null &&
        DateTime.now()
            .difference(DateTime.fromMillisecondsSinceEpoch(lastFetchMs)) <
            maxAge;

    if (!forceRefresh && hasLocalData && isFresh) {
      AppLogger.d('RegexLoader: verwende lokalen Cache');
      return;
    }

    AppLogger.d('RegexLoader: lade Regexe vom Backend');

    final fetchedRegexes = await fetchRegexes();

    if (fetchedRegexes.isEmpty) {
      if (hasLocalData) {
        AppLogger.w('RegexLoader: Backend leer, behalte lokale Regexe');
        return;
      }
      throw Exception('Keine Regexe verfügbar.');
    }

    await box.clear();
    for (final regex in fetchedRegexes) {
      await box.put(regex['name'], regex);
    }

    await SecureStore.write(
      key: _lastFetchKey,
      value: DateTime.now().millisecondsSinceEpoch.toString(),
    );
  }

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
      AppLogger.e("Error loading regexes: $e");
    }
    return regexes;
  }

  // Like getAllRegexes, but with the complete entries.
  Future<Map<String, Map<String, dynamic>>> getAllRegexData() async {
    final regexes = <String, Map<String, dynamic>>{};
    try {
      final coll = await DatabaseService().collection;
      final box = await coll.openSmartMapBox('regexes');
      final keys = await box.getAllKeys();
      for (final key in keys) {
        final regexData = await box.get(key);
        if (regexData != null) {
          regexes[key.toString()] = Map<String, dynamic>.from(regexData);
        }
      }
    } catch (e) {
      AppLogger.e("Error loading regexes: $e");
    }
    return regexes;
  }
}
