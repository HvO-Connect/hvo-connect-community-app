import 'package:flutter/material.dart';
import 'package:app/l10n/gen/app_localizations.dart';

class GroupSelectionDialog extends StatefulWidget {
  final List<Map<String, dynamic>> groups;
  final String? initiallySelectedId;

  const GroupSelectionDialog({
    super.key,
    required this.groups,
    this.initiallySelectedId,
  });

  @override
  State<GroupSelectionDialog> createState() => _GroupSelectionDialogState();
}

class _GroupSelectionDialogState extends State<GroupSelectionDialog> {
  String? selectedGroupId;

  @override
  void initState() {
    super.initState();
    selectedGroupId = widget.initiallySelectedId;
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: Text(AppLocalizations.of(context)!.protocolGroupSelector),
      content: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 800),
        child: SizedBox(
          width: double.maxFinite,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                AppLocalizations.of(context)!.selectGroupExplanation,
                style: Theme.of(context).textTheme.bodyMedium,
              ),
              const SizedBox(height: 12),
              Flexible(
                child: ListView.builder(
                  shrinkWrap: true,
                  itemCount: widget.groups.length,
                  itemBuilder: (context, index) {
                    final group = widget.groups[index];
                    final isSelected = group['id'] == selectedGroupId;

                    return ListTile(
                      title: Text(group['name']),
                      leading: Icon(
                        isSelected
                            ? Icons.radio_button_checked
                            : Icons.radio_button_off,
                        color: isSelected ? Colors.blueGrey : Colors.grey,
                      ),
                      onTap: () {
                        setState(() {
                          selectedGroupId = group['id'];
                        });
                      },
                    );
                  },
                ),
              ),
            ],
          ),
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(null),
          child: Text(AppLocalizations.of(context)!.cancel),
        ),
        ElevatedButton(
          onPressed: selectedGroupId == null
              ? null
              : () => Navigator.of(context).pop(selectedGroupId),
          child: Text(AppLocalizations.of(context)!.okOption),
        ),
      ],
    );
  }
}
