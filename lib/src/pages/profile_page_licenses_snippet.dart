import 'package:flutter/material.dart';
import 'licenses_page.dart';

// List entry that opens the license page.
class LicensesListTile extends StatelessWidget {
  const LicensesListTile({super.key});

  @override
  Widget build(BuildContext context) {
    return ListTile(
      leading: const Icon(Icons.balance),
      title: const Text('Open-Source-Lizenzen'),
      subtitle: const Text('Verwendete Bibliotheken und deren Lizenzen'),
      trailing: const Icon(Icons.chevron_right),
      onTap: () => Navigator.of(context).push(
        MaterialPageRoute(builder: (_) => const LicensesPage()),
      ),
    );
  }
}
