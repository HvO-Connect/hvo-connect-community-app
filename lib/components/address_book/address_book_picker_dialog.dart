import 'package:app/components/address_book/address_book.dart';
import 'package:app/components/address_book/protocol_address.dart';
import 'package:app/components/base_dialog.dart';
import 'package:app/l10n/gen/app_localizations.dart';
import 'package:flutter/material.dart';

// Lets the user pick an address from the protocol or the address book.
Future<PickedAddress?> showAddressPicker(
  BuildContext context, {
  required List<ProtocolAddressSource> protocolAddresses,
  required List<AddressBookEntry> addressBook,
}) {
  return showDialog<PickedAddress>(
    context: context,
    builder: (dialogContext) {
      final l10n = AppLocalizations.of(dialogContext)!;
      final isEmpty = protocolAddresses.isEmpty && addressBook.isEmpty;

      return BaseDialog(
        title: l10n.addressTakeOver,
        content: [
          if (isEmpty)
            Padding(
              padding: const EdgeInsets.all(8),
              child: Text(l10n.addressTakeOverEmptyHint),
            ),
          if (protocolAddresses.isNotEmpty) ...[
            _AddressHeading(
              label: l10n.addressTakeOverProtocolGroup,
              matches: (query) => protocolAddresses.any((s) => _protocolSourceMatches(s, query)),
            ),
            for (final source in protocolAddresses)
              _ProtocolAddressTile(
                source: source,
                onTap: () => Navigator.of(dialogContext).pop(source.address),
              ),
          ],
          for (final group in groupAddressBook(addressBook)) ...[
            _AddressHeading(
              label: group.category ?? l10n.addressBookCategoryOther,
              matches: (query) => group.entries.any((e) => addressBookEntryMatches(e, query)),
            ),
            for (final entry in group.entries)
              _AddressBookTile(
                entry: entry,
                onTap: () => Navigator.of(dialogContext).pop(PickedAddress.fromBookEntry(entry)),
              ),
          ],
        ],
        enableSearch: !isEmpty,
        searchCriteria: (widget, query) => switch (widget) {
          _AddressBookTile(:final entry) => addressBookEntryMatches(entry, query),
          _ProtocolAddressTile(:final source) => _protocolSourceMatches(source, query),
          _AddressHeading(:final matches) => matches(query),
          _ => false,
        },
        onClose: () => Navigator.of(dialogContext).pop(),
      );
    },
  );
}

bool _protocolSourceMatches(ProtocolAddressSource source, String query) {
  final haystack = '${source.label} ${source.address.oneLine}'.toLowerCase();
  return query.toLowerCase().split(RegExp(r'\s+')).where((w) => w.isNotEmpty).every(haystack.contains);
}

class _AddressHeading extends StatelessWidget {
  final String label;
  final bool Function(String query) matches;

  const _AddressHeading({required this.label, required this.matches});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Padding(
      padding: const EdgeInsets.fromLTRB(4, 12, 4, 4),
      child: Text(
        label,
        style: theme.textTheme.titleSmall?.copyWith(
          color: theme.colorScheme.primary,
          fontWeight: FontWeight.bold,
        ),
      ),
    );
  }
}

class _ProtocolAddressTile extends StatelessWidget {
  final ProtocolAddressSource source;
  final VoidCallback onTap;

  const _ProtocolAddressTile({required this.source, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return ListTile(
      dense: true,
      title: Text(source.label),
      subtitle: Text(source.address.oneLine),
      onTap: onTap,
    );
  }
}

class _AddressBookTile extends StatelessWidget {
  final AddressBookEntry entry;
  final VoidCallback onTap;

  const _AddressBookTile({required this.entry, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return ListTile(
      dense: true,
      title: Text(entry.name),
      subtitle: Text('${entry.streetLine}, ${entry.cityLine}'),
      onTap: onTap,
    );
  }
}
