import 'package:flutter/foundation.dart';

// All licenses of a package.
class PackageLicense {
  final String packageName;
  final String licenseText;

  const PackageLicense({
    required this.packageName,
    required this.licenseText,
  });
}

// Collects the licenses of all packages.
class LicenseService {
  // Loads all licenses grouped by package.
  Future<List<PackageLicense>> fetchLicenses() async {
    final Map<String, StringBuffer> accumulator = {};

    await for (final LicenseEntry entry in LicenseRegistry.licenses) {
      final packages =
          entry.packages.isNotEmpty ? entry.packages : const ['UNKNOWN'];

      final paragraphs = entry.paragraphs.map((p) => p.text).join('\n\n');

      for (final package in packages) {
        if (accumulator.containsKey(package)) {
          accumulator[package]!
            ..write('\n\n─────────────────────────────\n\n')
            ..write(paragraphs);
        } else {
          accumulator[package] = StringBuffer(paragraphs);
        }
      }
    }

    final result = accumulator.entries
        .map((e) => PackageLicense(
              packageName: e.key,
              licenseText: e.value.toString(),
            ))
        .toList()
      ..sort((a, b) =>
          a.packageName.toLowerCase().compareTo(b.packageName.toLowerCase()));

    return result;
  }
}
