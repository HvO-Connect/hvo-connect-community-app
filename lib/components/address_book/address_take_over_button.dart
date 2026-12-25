import 'package:app/components/address_book/address_book.dart';
import 'package:app/components/address_book/address_book_picker_dialog.dart';
import 'package:app/components/address_book/address_book_service.dart';
import 'package:app/components/address_book/protocol_address.dart';
import 'package:app/l10n/gen/app_localizations.dart';
import 'package:flutter/material.dart';

// Gives the fields access to the addresses already filled in.
// Read on tap, so it never triggers a rebuild.
class ProtocolAddressScope extends InheritedWidget {
  final List<ProtocolAddressSource> Function(String excludeFieldId) sources;

  const ProtocolAddressScope({super.key, required this.sources, required super.child});

  static List<ProtocolAddressSource> Function(String excludeFieldId)? maybeOf(BuildContext context) =>
      context.getInheritedWidgetOfExactType<ProtocolAddressScope>()?.sources;

  @override
  bool updateShouldNotify(ProtocolAddressScope oldWidget) => false;
}

// Opens the address picker and reports the choice.
class AddressTakeOverButton extends StatelessWidget {
  final String fieldId;
  final ValueChanged<PickedAddress> onPicked;

  const AddressTakeOverButton({super.key, required this.fieldId, required this.onPicked});

  @visibleForTesting
  static Future<List<AddressBookEntry>> Function() loadAddressBook = _loadAddressBook;

  static Future<List<AddressBookEntry>> _loadAddressBook() async =>
      (await AddressBookLoader().getAddressBook())?.entries ?? const [];

  Future<void> _pick(BuildContext context) async {
    final protocolAddresses = ProtocolAddressScope.maybeOf(context)?.call(fieldId) ?? const [];
    List<AddressBookEntry> book;
    try {
      book = await loadAddressBook();
    } catch (_) {
      book = const [];
    }
    if (!context.mounted) return;

    final picked = await showAddressPicker(context, protocolAddresses: protocolAddresses, addressBook: book);
    if (picked != null && context.mounted) onPicked(picked);
  }

  @override
  Widget build(BuildContext context) {
    return TextButton.icon(
      onPressed: () => _pick(context),
      icon: const Icon(Icons.menu_book_outlined),
      label: Text(AppLocalizations.of(context)!.addressTakeOver),
    );
  }
}
