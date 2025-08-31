import 'package:flutter/material.dart';
import 'package:flutter_gen/gen_l10n/app_localizations.dart';

class NameFieldOfProtocolEditor extends StatefulWidget {
  final List<Map<String, dynamic>> categories;
  final List<String> initialSelection;
  final ValueChanged<List<String>> onChanged;

  const NameFieldOfProtocolEditor({
    super.key,
    required this.categories,
    required this.initialSelection,
    required this.onChanged,
  });

  @override
  State<NameFieldOfProtocolEditor> createState() => _NameFieldOfProtocolEditorState();
}

class _NameFieldOfProtocolEditorState extends State<NameFieldOfProtocolEditor> {
  late List<String> _selectedFields;
  late Map<String, String> _idToNameMap;

  @override
  void initState() {
    super.initState();
    _selectedFields = List.from(widget.initialSelection);
    final allPossibleFields = getAllMandatoryFieldsFromSchema(widget.categories);
    _idToNameMap = {
      for (var e in allPossibleFields)
        (e['ID'] as String): (e['Name'] as String? ?? ''),
    };
  }

  @override
  Widget build(BuildContext context) {
    final allPossibleFields = getAllMandatoryFieldsFromSchema(widget.categories);

    return SingleChildScrollView(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            AppLocalizations.of(context)!.defineProtocolNameInfo,
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
              color: Colors.blueGrey,
              fontStyle: FontStyle.italic,
            ),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 8),

          ReorderableListView(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            onReorder: (oldIndex, newIndex) {
              setState(() {
                if (newIndex > oldIndex) newIndex--;
                final item = _selectedFields.removeAt(oldIndex);
                _selectedFields.insert(newIndex, item);
              });
              widget.onChanged(_selectedFields);
            },
            children: [
              for (int i = 0; i < _selectedFields.length; i++)
                Card(
                  key: ValueKey(_selectedFields[i]),
                  margin: const EdgeInsets.symmetric(vertical: 4, horizontal: 0),
                  child: ListTile(

                    title: Text(
                      _idToNameMap[_selectedFields[i]] ?? '[Unknown]',
                    ),
                    trailing: IconButton(
                      icon: const Icon(Icons.delete, color: Colors.red),
                      onPressed: () {
                        setState(() {
                          _selectedFields.removeAt(i);
                        });
                        widget.onChanged(_selectedFields);
                      },
                    ),
                  ),
                ),
            ],
          ),
          const SizedBox(height: 16),

          Wrap(
            spacing: 8,
            runSpacing: 4,
            children: allPossibleFields.map((element) {
              final fieldId = element['ID'] as String;
              final fieldLabel = element['Name'] as String? ?? fieldId;

              final isAlreadyChosen = _selectedFields.contains(fieldId);
              final isDisabled = _selectedFields.length >= 3 && !isAlreadyChosen;
              return FilterChip(
                label: Text(fieldLabel),
                selected: isAlreadyChosen,
                onSelected: isDisabled
                    ? null
                    : (bool selected) {
                  setState(() {
                    if (selected) {
                      _selectedFields.add(fieldId);
                    } else {
                      _selectedFields.remove(fieldId);
                    }
                  });
                  widget.onChanged(_selectedFields);
                },
              );
            }).toList(),
          ),
        ],
      ),
    );
  }
}

List<Map<String, dynamic>> getAllMandatoryFieldsFromSchema(
    List<Map<String, dynamic>> categories,
    ) {
  final result = <Map<String, dynamic>>[];
  for (final cat in categories) {
    final elements = cat['Elements'] ?? [];
    for (final element in elements) {
      if (element['Mandatory'] == true && element['Options'] == null) {
        result.add(Map<String, dynamic>.from(element));
      }
    }
  }
  return result;
}
