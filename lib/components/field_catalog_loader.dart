import 'package:app/components/app_logger.dart';
import 'package:app/components/http_request.dart';
import 'package:app/src/db/database_service.dart';
import 'package:app/src/secure_store.dart';

class StoredCatalog {
  final String version;
  final String json;

  const StoredCatalog({required this.version, required this.json});

  static StoredCatalog? fromMap(Map? stored) {
    final version = stored?['version'];
    final json = stored?['json'];
    if (version is! String || json is! String) return null;
    return StoredCatalog(version: version, json: json);
  }

  Map<String, dynamic> toMap() => {'version': version, 'json': json};
}

StoredCatalog? catalogUpdate({
  required StoredCatalog? stored,
  required String body,
  required String? Function(String json) parseVersion,
}) {
  final version = parseVersion(body);
  if (version == null) throw Exception('Katalog unlesbar.');
  if (stored?.version == version) return null;
  return StoredCatalog(version: version, json: body);
}

class FieldCatalogLoader {
  final String endpoint;
  final String boxName;
  final String lastFetchKey;

  final String? Function(String json) parseVersion;

  final HttpRequest _apiService = HttpRequest();

  static const String _catalogKey = 'catalog';
  static final Map<String, Future<void>> _inFlightLoads = {};

  FieldCatalogLoader({
    required this.endpoint,
    required this.boxName,
    required this.lastFetchKey,
    required this.parseVersion,
  });

  // If the backend is not reachable, the local copy stays valid.
  Future<void> loadCatalogIfNeeded({
    Duration maxAge = const Duration(minutes: 30),
    bool forceRefresh = false,
  }) async {
    final running = _inFlightLoads[boxName];
    if (running != null) {
      await running;
      return;
    }

    final load = _loadCatalogInternal(maxAge: maxAge, forceRefresh: forceRefresh);
    _inFlightLoads[boxName] = load;

    try {
      await load;
    } catch (e) {
      AppLogger.w('FieldCatalogLoader($endpoint): $e');
    } finally {
      _inFlightLoads.remove(boxName);
    }
  }

  Future<void> _loadCatalogInternal({
    required Duration maxAge,
    required bool forceRefresh,
  }) async {
    final coll = await DatabaseService().collection;
    final box = await coll.openSmartMapBox(boxName);
    final stored = StoredCatalog.fromMap(await box.get(_catalogKey));

    final lastFetchMs = int.tryParse(await SecureStore.read(key: lastFetchKey) ?? '');
    final isFresh = lastFetchMs != null &&
        DateTime.now().difference(DateTime.fromMillisecondsSinceEpoch(lastFetchMs)) < maxAge;

    if (!forceRefresh && stored != null && isFresh) return;

    final response = await _apiService.sendRequest(
      method: HttpMethod.GET,
      endpoint: endpoint,
    );

    final update = catalogUpdate(stored: stored, body: response.body, parseVersion: parseVersion);
    if (update != null) {
      await box.put(_catalogKey, update.toMap());
    }

    await SecureStore.write(
      key: lastFetchKey,
      value: DateTime.now().millisecondsSinceEpoch.toString(),
    );
  }

  Future<String?> getCatalogJson() async {
    try {
      final coll = await DatabaseService().collection;
      final box = await coll.openSmartMapBox(boxName);
      return StoredCatalog.fromMap(await box.get(_catalogKey))?.json;
    } catch (e) {
      AppLogger.e('Error loading catalog $boxName: $e');
      return null;
    }
  }
}
