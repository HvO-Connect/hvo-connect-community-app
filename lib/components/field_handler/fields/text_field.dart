import 'package:app/components/field_handler/widgets/readable_field_widget.dart';
import 'package:flutter/material.dart';
import 'package:app/components/field_handler/widgets/protocol_template_field_widget.dart';
import 'package:app/components/regex_selector.dart';
import 'package:flutter/services.dart';
import 'package:flutter_gen/gen_l10n/app_localizations.dart';
import 'package:app/components/field_handler/widgets/fillable_field_widget.dart';

class TextFieldTemplate extends TemplateField {
  String regex;

  TextFieldTemplate({
    required super.name,
    required super.id,
    super.mandatory,
    super.ableToDeactivateMandatory,
    this.regex = '',
  }) : super(
    type: 'Text',
  );

  @override
  Map<String, dynamic> toJson() {
    return {
      'ID': id,
      'Name': nameController.text,
      'Type': type,
      'Mandatory': mandatory,
      'AbleToDeactivateMandatory': ableToDeactivateMandatory,
      'Regex': regex,
    };
  }

  @override
  Widget buildExtraFields(BuildContext context) {
    final regexController = TextEditingController(text: regex);
    final predefinedRegexes = RegexSelector.getPredefinedRegexes(context);
    final customOptionLabel = AppLocalizations.of(context)!.regexCustomLabel;

    String selectedRegexLabel = predefinedRegexes.entries
        .firstWhere(
          (entry) => entry.value == regex,
      orElse: () => MapEntry(customOptionLabel, ''),
    )
        .key;

    return StatefulBuilder(
      builder: (context, setState) {
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              AppLocalizations.of(context)!.protocolTemplateFieldTextInfo,
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                color: Colors.blueGrey,
                fontStyle: FontStyle.italic,
              ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 16),
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 4.0),
              child: RegexSelector.regexDropdown(
                context: context,
                selectedLabel: selectedRegexLabel,
                customRegexController: regexController,
                onRegexSelected: (newRegex) {
                  regex = newRegex;
                  setState(() {
                    selectedRegexLabel = predefinedRegexes.entries
                        .firstWhere(
                          (entry) => entry.value == regex,
                      orElse: () => MapEntry(customOptionLabel, ''),
                    )
                        .key;
                  });
                },
                onLabelChange: (label) {
                  setState(() {
                    selectedRegexLabel = label;
                  });
                },
                updateFields: () {},
              ),
            ),
          ],
        );
      },
    );
  }
}


class TextFieldFillable extends FillableFieldWidget {
  final String regex;
  String value;
  String? errorMessage;

  TextFieldFillable({
    required super.category,
    required super.id,
    required super.name,
    required super.mandatory,
    required super.ableToDeactivateMandatory,
    required this.regex,
    super.deactivateMandatory,
    required this.value,
  });

  @override
  Map<String, dynamic> toJson() {
    return {
      'ID': id,
      'Value': value.isNotEmpty ? [value] : [],
      'DeactivateMandatory': deactivateMandatory,
    };
  }

  @override
  Widget buildFieldWidget(BuildContext context, [Function(String)? onValueChange]) {
    return TextFieldFillableWidget(
      parent: this,
      onValueChange: onValueChange!,
    );
  }
}

class TextFieldFillableWidget extends StatefulWidget {
  final TextFieldFillable parent;
  final Function(String) onValueChange;

  const TextFieldFillableWidget({
    super.key,
    required this.parent,
    required this.onValueChange,
  });
  @override
  State<TextFieldFillableWidget> createState() =>
      _TextFieldFillableWidgetState();
}

class _TextFieldFillableWidgetState
    extends State<TextFieldFillableWidget> {
  late TextEditingController _controller;
  late FocusNode _focusNode;
  String? _errorMessage;

  @override
  void initState() {
    super.initState();
    _controller = TextEditingController(text: widget.parent.value);
    _focusNode = FocusNode();
    _focusNode.addListener(_onFocusChange);
  }

  @override
  void dispose() {
    _controller.dispose();
    _focusNode.dispose();
    super.dispose();
  }

  void _onFocusChange() {
    if (!_focusNode.hasFocus) {
      final error = _validateRegex(_controller.text);
      setState(() {
        _errorMessage = error;
        if (error == null) {
          widget.parent.value = _controller.text.trim();
          widget.onValueChange(widget.parent.value);
        }
      });
    }
  }

  String? _validateRegex(String inputValue) {
    if (inputValue.isEmpty) {
      return null;
    }
    if (widget.parent.regex.isNotEmpty) {
      final regExp = RegExp(widget.parent.regex);
      if (!regExp.hasMatch(inputValue)) {
        return AppLocalizations.of(context)!.protocolRegexNotMatchedError;
      }
    }
    return null;
  }

  @override
  Widget build(BuildContext context) {
    final fieldContent = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const SizedBox(height: 8),
        TextFormField(
          controller: _controller,
          focusNode: _focusNode,
          keyboardType: _getKeyboardType(),
          decoration: InputDecoration(
            border: const OutlineInputBorder(),
            labelText: AppLocalizations.of(context)!.protocolFillableFieldInput,
            errorText: _errorMessage,
          ),
          maxLines: null,
        ),
      ],
    );
    return widget.parent.buildBaseFieldWidget(context, fieldContent);
  }

  TextInputType _getKeyboardType() {
    if (widget.parent.regex == r'^[0-9]*$') {
      return TextInputType.number;
    }
    return TextInputType.text;
  }
}

class TextFieldReadable extends ReadableFieldWidget {
  final String value;

  TextFieldReadable({
    required super.category,
    required super.id,
    required super.name,
    required super.mandatory,
    required super.deactivateMandatory,
    required this.value,
  });

  @override
  Widget buildFieldWidget(BuildContext context) {
    return buildBaseFieldWidget(
      context,
      Text(
        value,
        style: Theme.of(context).textTheme.bodyLarge,
      ),
    );
  }
}



