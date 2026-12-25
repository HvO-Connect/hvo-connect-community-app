import 'package:app/l10n/gen/app_localizations.dart';
import 'package:flutter/material.dart';

// Trims the options and removes empty and duplicate entries.
List<String> cleanTemplateOptions(Iterable<String> options) {
  final seen = <String>{};
  return [
    for (final option in options.map((o) => o.trim()))
      if (option.isNotEmpty && seen.add(option)) option,
  ];
}

// Editable list of template options.
class OptionsListEditor extends StatefulWidget {
  final List<String> options;
  final ValueChanged<List<String>> onChanged;

  // Shows empty and duplicate entries as errors.
  final bool markInvalid;

  const OptionsListEditor({
    super.key,
    required this.options,
    required this.onChanged,
    this.markInvalid = false,
  });

  @override
  State<OptionsListEditor> createState() => _OptionsListEditorState();
}

class _OptionsListEditorState extends State<OptionsListEditor> {
  late final List<TextEditingController> _controllers =
      widget.options.map((option) => TextEditingController(text: option)).toList();

  @override
  void dispose() {
    for (final controller in _controllers) {
      controller.dispose();
    }
    super.dispose();
  }

  void _update() {
    setState(() {});
    widget.onChanged(_controllers.map((controller) => controller.text).toList());
  }

  String? _error(AppLocalizations l10n, int index) {
    if (!widget.markInvalid) return null;
    final value = _controllers[index].text.trim();
    if (value.isEmpty) return l10n.protocolTemplateFieldsOptionEmptyError;
    final firstIndex = _controllers.indexWhere((c) => c.text.trim() == value);
    return firstIndex < index ? l10n.protocolTemplateFieldsOptionDuplicateError : null;
  }

  // Removed controllers are disposed after the next frame.
  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(l10n.protocolTemplateFieldsOptions),
        const SizedBox(height: 4),
        for (var index = 0; index < _controllers.length; index++)
          Padding(
            key: ObjectKey(_controllers[index]),
            padding: const EdgeInsets.symmetric(vertical: 4.0),
            child: Row(
              crossAxisAlignment: widget.markInvalid ? CrossAxisAlignment.start : CrossAxisAlignment.center,
              children: [
                Expanded(
                  child: TextField(
                    decoration: InputDecoration(
                      labelText: '${l10n.protocolTemplateFieldsOption} ${index + 1}',
                      border: const OutlineInputBorder(),
                      errorText: _error(l10n, index),
                    ),
                    controller: _controllers[index],
                    onChanged: (_) => _update(),
                  ),
                ),
                const SizedBox(width: 4),
                IconButton(
                  icon: const Icon(Icons.delete),
                  onPressed: () {
                    final removed = _controllers.removeAt(index);
                    _update();
                    WidgetsBinding.instance.addPostFrameCallback((_) => removed.dispose());
                  },
                ),
              ],
            ),
          ),
        const SizedBox(height: 4),
        ElevatedButton(
          onPressed: () {
            _controllers.add(TextEditingController());
            _update();
          },
          child: Text(l10n.protocolTemplateFieldsAddOptions),
        ),
      ],
    );
  }
}
