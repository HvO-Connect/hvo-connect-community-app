import 'package:app/components/category_handler/blood_gas.dart';
import 'package:app/components/field_catalog_loader.dart';

String? bloodGasCatalogVersion(String json) {
  final catalog = BloodGasCatalog.tryParse(json);
  return catalog == null || catalog.parameters.isEmpty ? null : catalog.version;
}

class BloodGasCatalogLoader {
  final FieldCatalogLoader _loader = FieldCatalogLoader(
    endpoint: '/blood-gas/catalog',
    boxName: 'blood_gas_catalog',
    lastFetchKey: 'blood_gas_catalog_last_fetch_ms',
    parseVersion: bloodGasCatalogVersion,
  );

  Future<void> loadCatalogIfNeeded({
    Duration maxAge = const Duration(minutes: 30),
    bool forceRefresh = false,
  }) {
    return _loader.loadCatalogIfNeeded(maxAge: maxAge, forceRefresh: forceRefresh);
  }

  Future<BloodGasCatalog?> getCatalog() async {
    final json = await _loader.getCatalogJson();
    return json == null ? null : BloodGasCatalog.tryParse(json);
  }
}
