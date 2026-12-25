import 'package:app/components/category_handler/vascular_access.dart';
import 'package:app/components/field_catalog_loader.dart';

// Version of a catalog, null if it is not valid.
String? vascularAccessCatalogVersion(String json) {
  final catalog = VascularAccessCatalog.tryParse(json);
  return catalog == null || catalog.types.isEmpty ? null : catalog.version;
}

class VascularAccessCatalogLoader {
  final FieldCatalogLoader _loader = FieldCatalogLoader(
    endpoint: '/vascular-access/catalog',
    boxName: 'vascular_access_catalog',
    lastFetchKey: 'vascular_access_catalog_last_fetch_ms',
    parseVersion: vascularAccessCatalogVersion,
  );

  Future<void> loadCatalogIfNeeded({
    Duration maxAge = const Duration(minutes: 30),
    bool forceRefresh = false,
  }) {
    return _loader.loadCatalogIfNeeded(maxAge: maxAge, forceRefresh: forceRefresh);
  }

  Future<VascularAccessCatalog?> getCatalog() async {
    final json = await _loader.getCatalogJson();
    return json == null ? null : VascularAccessCatalog.tryParse(json);
  }
}
