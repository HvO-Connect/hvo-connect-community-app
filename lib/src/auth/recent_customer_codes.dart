import 'package:shared_preferences/shared_preferences.dart';

// Stores the last used customer codes for the login page.
// They are not secret and are kept after a logout.
class RecentCustomerCodes {
  static const _key = 'recent_customer_codes';
  static const maxEntries = 3;

  static Future<List<String>> getAll() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getStringList(_key) ?? const [];
  }

  static Future<void> add(String code) async {
    final trimmed = code.trim();
    if (trimmed.isEmpty) return;

    final prefs = await SharedPreferences.getInstance();
    final current = prefs.getStringList(_key) ?? <String>[];

    current.removeWhere((c) => c.toLowerCase() == trimmed.toLowerCase());
    current.insert(0, trimmed);

    final trimmedList = current.take(maxEntries).toList();
    await prefs.setStringList(_key, trimmedList);
  }
}
