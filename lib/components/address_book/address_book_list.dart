import 'package:app/components/address_book/address_book.dart';
import 'package:app/components/address_book/address_book_service.dart';
import 'package:app/l10n/gen/app_localizations.dart';
import 'package:flutter/material.dart';

class AddressBookList extends StatefulWidget {
  const AddressBookList({super.key});

  @override
  State<AddressBookList> createState() => _AddressBookListState();
}

class _AddressBookListState extends State<AddressBookList> {
  final TextEditingController _searchController = TextEditingController();

  List<AddressBookEntry>? _entries;
  bool _isLoading = true;
  String _query = '';

  // Null means all categories. Upper and lower case are ignored.
  String? _selectedCategory;
  // Marker for addresses without a category.
  static const String _otherCategory = '\u0000other';

  @override
  void initState() {
    super.initState();
    _load();
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  Future<void> _load() async {
    final book = await AddressBookLoader().getAddressBook();
    if (!mounted) return;
    setState(() {
      _entries = book?.entries ?? [];
      _isLoading = false;
    });
  }

  String _categoryKey(String? category) => category?.toLowerCase() ?? _otherCategory;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final theme = Theme.of(context);

    if (_isLoading) {
      return const Padding(
        padding: EdgeInsets.all(24),
        child: Center(child: CircularProgressIndicator()),
      );
    }

    final entries = _entries ?? [];
    final allGroups = groupAddressBook(entries);

    final visibleGroups = allGroups
        .where((group) => _selectedCategory == null || _categoryKey(group.category) == _selectedCategory)
        .map((group) => AddressBookGroup(
              group.category,
              group.entries.where((entry) => _query.isEmpty || addressBookEntryMatches(entry, _query)).toList(),
            ))
        .where((group) => group.entries.isNotEmpty)
        .toList();

    final visibleCount = visibleGroups.fold<int>(0, (sum, group) => sum + group.entries.length);

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  l10n.addressBookListTitle,
                  style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold),
                ),
              ),
              if (entries.isNotEmpty)
                Text(
                  l10n.addressBookEntryCount(visibleCount),
                  style: theme.textTheme.bodySmall?.copyWith(color: theme.colorScheme.onSurfaceVariant),
                ),
            ],
          ),
          const SizedBox(height: 8),
          if (entries.isEmpty)
            _InfoCard(text: l10n.addressBookEmpty)
          else ...[
            TextField(
              controller: _searchController,
              decoration: InputDecoration(
                hintText: l10n.search,
                prefixIcon: const Icon(Icons.search),
                suffixIcon: _query.isEmpty
                    ? null
                    : IconButton(
                        icon: const Icon(Icons.clear),
                        onPressed: () {
                          _searchController.clear();
                          setState(() => _query = '');
                        },
                      ),
                border: const OutlineInputBorder(),
                isDense: true,
              ),
              onChanged: (value) => setState(() => _query = value.trim()),
            ),
            if (allGroups.length > 1) ...[
              const SizedBox(height: 8),
              Wrap(
                spacing: 6,
                runSpacing: 6,
                children: [
                  _categoryChip(l10n.addressBookAllCategories, null),
                  for (final group in allGroups)
                    _categoryChip(group.category ?? l10n.addressBookCategoryOther, _categoryKey(group.category)),
                ],
              ),
            ],
            const SizedBox(height: 8),
            if (visibleGroups.isEmpty)
              _InfoCard(text: l10n.addressBookNoMatches)
            else
              for (final group in visibleGroups) ...[
                Padding(
                  padding: const EdgeInsets.fromLTRB(4, 12, 4, 4),
                  child: Text(
                    '${group.category ?? l10n.addressBookCategoryOther} (${group.entries.length})',
                    style: theme.textTheme.titleSmall?.copyWith(
                      color: theme.colorScheme.primary,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
                for (final entry in group.entries) _AddressCard(entry: entry),
              ],
          ],
        ],
      ),
    );
  }

  Widget _categoryChip(String label, String? key) {
    final selected = _selectedCategory == key;
    return ChoiceChip(
      label: Text(label),
      selected: selected,
      showCheckmark: false,
      selectedColor: Colors.blueGrey,
      labelStyle: TextStyle(color: selected ? Colors.white : null),
      onSelected: (_) => setState(() => _selectedCategory = key),
    );
  }
}

class _AddressCard extends StatelessWidget {
  final AddressBookEntry entry;

  const _AddressCard({required this.entry});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final cityLine = [entry.cityLine, entry.country].whereType<String>().where((s) => s.isNotEmpty).join(', ');

    return Card(
      margin: const EdgeInsets.symmetric(vertical: 4),
      child: ListTile(
        leading: Icon(Icons.location_on_outlined, color: theme.colorScheme.onSurfaceVariant),
        title: Text(entry.name),
        subtitle: Text('${entry.streetLine}\n$cityLine'),
        isThreeLine: true,
      ),
    );
  }
}

class _InfoCard extends StatelessWidget {
  final String text;

  const _InfoCard({required this.text});

  @override
  Widget build(BuildContext context) {
    return Card(
      child: ListTile(
        leading: const Icon(Icons.info_outline),
        title: Text(text),
      ),
    );
  }
}
