import 'dart:convert';
import 'package:app/components/address_book/address_take_over_button.dart';
import 'package:app/components/address_book/protocol_address.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:app/components/address_book/address_book.dart';
import 'package:app/components/category_handler/personal_data.dart';
import 'package:app/components/time/local_date_time.dart';
import 'package:app/components/field_handler/widgets/protocol_template_field_widget.dart';
import 'package:app/components/insurance_card/egk_chip_read_dialog.dart';
import 'package:app/components/insurance_card/egk_chip_reader.dart';
import 'package:app/components/insurance_card/insurance_card_scan_result.dart';
import 'package:app/components/insurance_card/insurance_card_scanner_page.dart';
import 'package:app/components/regex_loader.dart';
import 'package:app/l10n/gen/app_localizations.dart';
import 'package:app/components/field_handler/widgets/fillable_field_widget.dart';
import 'package:provider/provider.dart';

import '../widgets/readable_field_widget.dart';

// Gender selection: selected part in blue grey, like the side in VascularAccess.
final ButtonStyle _kGenderSegmentStyle = SegmentedButton.styleFrom(
  selectedBackgroundColor: Colors.blueGrey,
  selectedForegroundColor: Colors.white,
);

Map<String, String> personalDataDefaultNames(AppLocalizations l10n) => {
  kPersonalFirstname: l10n.protocolTemplateFieldsFirstname,
  kPersonalLastname: l10n.protocolTemplateFieldsLastname,
  kPersonalBirthday: l10n.protocolTemplateFieldsBirthday,
  kPersonalGender: l10n.protocolTemplateFieldsGender,
  kPersonalStreet: l10n.protocolTemplateFieldsStreet,
  kPersonalHouseNumber: l10n.protocolTemplateFieldsNumber,
  kPersonalZipCode: l10n.protocolTemplateFieldsZipCode,
  kPersonalCity: l10n.protocolTemplateFieldsCity,
  kPersonalInsuranceName: l10n.protocolTemplateFieldsInsuranceName,
  kPersonalInsuranceIk: l10n.protocolTemplateFieldsInsuranceIk,
  kPersonalInsuranceNumber: l10n.protocolTemplateFieldsInsuranceNumber,
  kPersonalSelfPayer: l10n.protocolTemplateFieldsSelfPayer,
};

// Services used by the field. Tests replace them with a subclass.
class PersonalDataServices {
  const PersonalDataServices();

  // Regex list for the format check.
  Future<Map<String, String>> loadRegexes() => RegexLoader().getAllRegexes();

  // Whether the card scanner is available on this device.
  bool get cardScanSupported => insuranceCardScanSupported();

  // Opens the card scanner, null on cancel.
  Future<InsuranceCardScanResult?> scanCard(BuildContext context, InsuranceCardScannerPage page) =>
      Navigator.of(context).push<InsuranceCardScanResult>(
        MaterialPageRoute(builder: (_) => page, fullscreenDialog: true),
      );

  // Whether the card chip can be read with a USB reader on this device.
  bool get chipReadSupported => egkChipReadSupported();

  // Waits for reader and card and reads the chip, null on cancel.
  Future<InsuranceCardScanResult?> readChip(BuildContext context) => showDialog<InsuranceCardScanResult>(
        context: context,
        barrierDismissible: false,
        builder: (_) => const EgkChipReadDialog(),
      );
}

enum _OverwriteChoice { overwrite, onlyEmpty }

enum _CardSource { camera, reader }

String personalDataGenderLabel(AppLocalizations l10n, String value) {
  switch (value) {
    case kGenderMale:
      return l10n.personalDataGenderMale;
    case kGenderFemale:
      return l10n.personalDataGenderFemale;
  }
  return value;
}

class PersonalDataFieldTemplate extends TemplateField {
  List<String> options;

  PersonalDataFieldTemplate({
    required super.name,
    required super.id,
    super.mandatory,
    super.ableToDeactivateMandatory,
    this.options = const [
      "{\"Name\":\"\",\"Type\":\"Firstname\"}",
      "{\"Name\":\"\",\"Type\":\"Lastname\"}",
      "{\"Name\":\"\",\"Type\":\"Birthday\"}",
      "{\"Name\":\"\",\"Type\":\"Gender\"}"
    ],
  }) : super(
    type: 'Personaldata',
  );

  @override
  Map<String, dynamic> toJson() {
    return {
      'ID': id,
      'Name': name,
      'Type': type,
      'Mandatory': mandatory,
      'AbleToDeactivateMandatory': ableToDeactivateMandatory,
      'Options': options,
    };
  }

  @override
  Widget buildExtraFields(BuildContext context) {
    final defaultNames = personalDataDefaultNames(AppLocalizations.of(context)!);

    options = personalDataWithGender(options).map((option) {
      Map<String, String> optionMap = Map<String, String>.from(json.decode(option));
      if (optionMap['Name']?.isEmpty ?? true) {
        optionMap['Name'] = defaultNames[optionMap['Type']] ?? '';
      }
      return json.encode(optionMap);
    }).toList();

    return StatefulBuilder(
      builder: (context, setState) {
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              AppLocalizations.of(context)!.protocolTemplateFieldsPersonalData,
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                color: Colors.blueGrey,
                fontStyle: FontStyle.italic,
              ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 4),
            Text(
              AppLocalizations.of(context)!.protocolTemplateFieldExtraInfo,
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                color: Colors.red,
                fontStyle: FontStyle.italic,
              ),
              textAlign: TextAlign.center,
            ),
            SwitchListTile(
              key: const ValueKey('personalDataInsuranceSwitch'),
              contentPadding: EdgeInsets.zero,
              title: Text(AppLocalizations.of(context)!.protocolTemplateFieldsInsuranceSwitch),
              value: personalDataHasInsurance(options),
              onChanged: (enabled) => setState(() {
                options = personalDataSetInsurance(options, enabled, names: defaultNames);
              }),
            ),
            SwitchListTile(
              key: const ValueKey('personalDataAddressSwitch'),
              contentPadding: EdgeInsets.zero,
              title: Text(AppLocalizations.of(context)!.protocolTemplateFieldsAddressSwitch),
              value: personalDataHasAddress(options),
              onChanged: (enabled) => setState(() {
                options = personalDataSetAddress(options, enabled, names: defaultNames);
              }),
            ),
            const SizedBox(height: 8),
            ..._buildPersonalDataFields(context, defaultNames),
          ],
        );
      },
    );
  }


  List<Widget> _buildPersonalDataFields(BuildContext context, Map<String, String> defaultNames) {
    return options.map((option) {
      final value = Map<String, String>.from(json.decode(option));
      final type = value['Type'] ?? '';
      final fieldLabel = defaultNames[type] ?? type;

      return Padding(
        key: ValueKey('personalDataOption_$type'),
        padding: const EdgeInsets.symmetric(vertical: 4.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              fieldLabel,
              style: Theme.of(context).textTheme.bodyMedium,
            ),
            const SizedBox(height: 4),
            TextFormField(
              initialValue: value['Name'],
              decoration: InputDecoration(
                labelText: AppLocalizations.of(context)!.protocolTemplateIndividualNameField,
                border: const OutlineInputBorder(),
              ),
              onChanged: (newName) {
                final index = options.indexWhere((o) => personalDataType(o) == type);
                if (index == -1) return;
                options = personalDataRenameOption(options, index, newName.isNotEmpty ? newName : fieldLabel);
              },
            ),
          ],
        ),
      );
    }).toList();
  }
}

class PersonalDataFieldFillable extends FillableFieldWidget {
  final List<String> options;
  List<String> value;

  PersonalDataFieldFillable({
    required super.category,
    required super.id,
    required super.name,
    required super.mandatory,
    required super.ableToDeactivateMandatory,
    super.deactivateMandatory,
    super.mandatoryDeactivatedByRuleset,
    required this.options,
    required this.value,
  });

  @override
  Map<String, dynamic> toJson() {
    return {
      'ID': id,
      'Value': value,
      'DeactivateMandatory': deactivateMandatory,
    };
  }

  @override
  Widget buildFieldWidget(BuildContext context, [Function(String)? onValueChange]) {
    return PersonalDataFieldFillableWidget(
      parent: this,
      onValueChange: onValueChange!,
    );
  }
}

class PersonalDataFieldFillableWidget extends StatefulWidget {
  final PersonalDataFieldFillable parent;
  final Function(String) onValueChange;

  const PersonalDataFieldFillableWidget({
    super.key,
    required this.parent,
    required this.onValueChange,
  });

  @override
  State<PersonalDataFieldFillableWidget> createState() => _PersonalDataFieldFillableWidgetState();
}

class InsuranceNumberInputFormatter extends TextInputFormatter {
  @override
  TextEditingValue formatEditUpdate(TextEditingValue oldValue, TextEditingValue newValue) {
    final text = normalizeInsuranceNumber(newValue.text);
    final cursor = newValue.selection.end.clamp(0, newValue.text.length);
    final offset = normalizeInsuranceNumber(newValue.text.substring(0, cursor)).length;
    return TextEditingValue(text: text, selection: TextSelection.collapsed(offset: offset));
  }
}

class _PersonalDataFieldFillableWidgetState extends State<PersonalDataFieldFillableWidget> {
  static const String safeDelimiter = "\u241EDELIM\u241E";
  late List<Map<String, String>> parsedOptions;
  late Map<String, TextEditingController> controllers;
  Map<String, String> _regexes = {};

  @override
  void initState() {
    super.initState();
    widget.parent.value = personalDataValuesFromOptions(widget.parent.options, widget.parent.value);
    parsedOptions = widget.parent.value.map((v) => Map<String, String>.from(json.decode(v))).toList();
    _initializeControllers();
    _loadRegexes();

    WidgetsBinding.instance.addPostFrameCallback((_) {
      widget.onValueChange(widget.parent.value.join(safeDelimiter));
    });
  }

  Future<void> _loadRegexes() async {
    final regexes = await _services.loadRegexes();
    if (!mounted) return;
    setState(() => _regexes = regexes);
  }

  void _initializeControllers() {
    controllers = {
      for (var option in parsedOptions)
        option['Type']!: TextEditingController(text: option['Value'] ?? ''),
    };
  }

  @override
  void dispose() {
    for (var controller in controllers.values) {
      controller.dispose();
    }
    super.dispose();
  }

  void updateValue(String key, String newValue) => _setValues({key: newValue});

  // Stores the values. Set updateControllers when they were not typed in.
  void _setValues(Map<String, String> values, {bool updateControllers = false}) {
    for (var option in parsedOptions) {
      final newValue = values[option['Type']];
      if (newValue == null) continue;
      option['Value'] = newValue;
      if (updateControllers) controllers[option['Type']]?.text = newValue;
    }
    setState(() {
      widget.parent.value = parsedOptions.map((option) => json.encode(option)).toList();
    });
    widget.onValueChange(widget.parent.value.join(safeDelimiter));
  }

  PersonalDataServices get _services => context.read<PersonalDataServices>();

  bool get _canScanCard =>
      personalDataHasInsurance(widget.parent.options) && (_services.cardScanSupported || _services.chipReadSupported);

  Future<void> _scanCard() async {
    final camera = _services.cardScanSupported;
    final reader = _services.chipReadSupported;
    final source = camera && reader ? await _askSource() : (reader ? _CardSource.reader : _CardSource.camera);
    if (source == null || !mounted) return;

    final names = {for (final o in parsedOptions) o['Type'] ?? '': o['Name'] ?? ''};
    final result = source == _CardSource.reader
        ? await _services.readChip(context)
        : await _services.scanCard(
            context,
            InsuranceCardScannerPage(
              regexes: _regexes,
              labels: names,
              requiredFields: kInsuranceCardRequiredFields
                  .where((f) => names.containsKey(kInsuranceCardPersonalTypes[f]))
                  .toList(),
            ),
          );
    if (result == null || !mounted) return;

    final current = {for (final o in parsedOptions) o['Type'] ?? '': o['Value'] ?? ''};
    final plan = insuranceCardApplyPlan(result, widget.parent.options, current);
    var changes = plan.changes;
    if (plan.overwrites.isNotEmpty) {
      final choice = await _askOverwrite(plan, names);
      if (choice == null || !mounted) return;
      if (choice == _OverwriteChoice.onlyEmpty) changes = plan.onlyEmpty;
    }
    if (_selfPayer && changes.keys.any(kPersonalInsuranceTypes.contains)) {
      changes = {...changes, kPersonalSelfPayer: kSelfPayerFalse};
    }
    if (changes.isNotEmpty) _setValues(changes, updateControllers: true);
  }

  // Lets the user choose between camera and USB card reader.
  Future<_CardSource?> _askSource() {
    final l10n = AppLocalizations.of(context)!;
    return showModalBottomSheet<_CardSource>(
      context: context,
      builder: (context) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(title: Text(l10n.insuranceCardSourceTitle, style: Theme.of(context).textTheme.titleMedium)),
            ListTile(
              key: const ValueKey('insuranceCardSourceCamera'),
              leading: const Icon(Icons.photo_camera_outlined),
              title: Text(l10n.insuranceCardSourceCamera),
              subtitle: Text(l10n.insuranceCardSourceCameraHint),
              onTap: () => Navigator.of(context).pop(_CardSource.camera),
            ),
            ListTile(
              key: const ValueKey('insuranceCardSourceReader'),
              leading: const Icon(Icons.sim_card_outlined),
              title: Text(l10n.insuranceCardSourceReader),
              subtitle: Text(l10n.insuranceCardSourceReaderHint),
              onTap: () => Navigator.of(context).pop(_CardSource.reader),
            ),
          ],
        ),
      ),
    );
  }

  Future<_OverwriteChoice?> _askOverwrite(InsuranceCardApplyPlan plan, Map<String, String> names) {
    final l10n = AppLocalizations.of(context)!;
    final fields = parsedOptions
        .map((o) => o['Type'] ?? '')
        .where(plan.overwrites.contains)
        .map((type) => names[type]?.isNotEmpty == true ? names[type]! : type)
        .join(', ');
    return showDialog<_OverwriteChoice>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(l10n.insuranceCardOverwriteTitle),
        content: Text(l10n.insuranceCardOverwriteBody(fields)),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: Text(l10n.cancel),
          ),
          if (plan.onlyEmpty.isNotEmpty)
            TextButton(
              onPressed: () => Navigator.of(context).pop(_OverwriteChoice.onlyEmpty),
              child: Text(l10n.insuranceCardOverwriteOnlyEmpty),
            ),
          FilledButton(
            onPressed: () => Navigator.of(context).pop(_OverwriteChoice.overwrite),
            child: Text(l10n.insuranceCardOverwriteAll),
          ),
        ],
      ),
    );
  }

  String? _formatError(String fieldType, String value) {
    return personalDataValueValid(fieldType, value, _regexes)
        ? null
        : AppLocalizations.of(context)!.protocolRegexNotMatchedError;
  }

  String _valueOf(String type) =>
      parsedOptions.firstWhere((o) => o['Type'] == type, orElse: () => const {})['Value'] ?? '';

  // Shown once the insurance name is filled in or values are stored.
  bool get _showInsuranceDetails => [kPersonalInsuranceName, kPersonalInsuranceIk, kPersonalInsuranceNumber]
      .any((type) => _valueOf(type).trim().isNotEmpty);

  bool get _selfPayer => _valueOf(kPersonalSelfPayer) == kSelfPayerTrue;

  // Hides and clears the insurance fields for self-payers.
  void _setSelfPayer(bool selfPayer) => _setValues({
        kPersonalSelfPayer: selfPayer ? kSelfPayerTrue : kSelfPayerFalse,
        if (selfPayer) for (final type in kPersonalInsuranceTypes) type: '',
      }, updateControllers: true);

  // Insurance name and self-payer switch share one row.
  Widget _buildInsuranceNameRow(Map<String, String> insurance) {
    final selfPayer = _selfPayer;
    final selfPayerSwitch = MergeSemantics(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            AppLocalizations.of(context)!.protocolTemplateFieldsSelfPayer,
            style: Theme.of(context).textTheme.labelSmall,
          ),
          SizedBox(
            height: 28,
            child: FittedBox(
              child: Switch(
                key: const ValueKey('personalDataSelfPayer'),
                value: selfPayer,
                materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
                onChanged: _setSelfPayer,
              ),
            ),
          ),
        ],
      ),
    );
    return Row(
      children: [
        if (selfPayer)
          const Spacer()
        else ...[
          Expanded(child: _buildTextField(kPersonalInsuranceName, insurance['Name'] ?? '', insurance['Value'] ?? '')),
          const SizedBox(width: 8),
        ],
        selfPayerSwitch,
      ],
    );
  }

  // Birthday and gender share one row.
  Widget _buildBirthdayAndGender(Map<String, String>? birthday, Map<String, String>? gender) {
    final l10n = AppLocalizations.of(context)!;
    final genderValue = gender?['Value'] ?? '';
    final genderError = gender == null ? null : _formatError(kPersonalGender, genderValue);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            if (birthday != null) Expanded(child: _buildBirthday(birthday['Name'] ?? '', birthday['Value'] ?? '')),
            if (birthday != null && gender != null) const SizedBox(width: 12),
            if (gender != null)
              Semantics(
                label: gender['Name'],
                child: SegmentedButton<String>(
                  segments: [
                    ButtonSegment(
                      value: kGenderMale,
                      label: Text(l10n.personalDataGenderMaleShort),
                      tooltip: l10n.personalDataGenderMale,
                    ),
                    ButtonSegment(
                      value: kGenderFemale,
                      label: Text(l10n.personalDataGenderFemaleShort),
                      tooltip: l10n.personalDataGenderFemale,
                    ),
                  ],
                  selected: {if (genderValue == kGenderMale || genderValue == kGenderFemale) genderValue},
                  emptySelectionAllowed: true,
                  showSelectedIcon: false,
                  style: _kGenderSegmentStyle,
                  onSelectionChanged: (s) => updateValue(kPersonalGender, s.isEmpty ? '' : s.first),
                ),
              ),
          ],
        ),
        if (genderError != null)
          Padding(
            padding: const EdgeInsets.only(top: 4),
            child: Text(
              '$genderError (${personalDataGenderLabel(l10n, genderValue)})',
              style: TextStyle(color: Theme.of(context).colorScheme.error),
            ),
          ),
      ],
    );
  }

  // Looks like a text field, a tap opens the date picker.
  Widget _buildBirthday(String fieldName, String value) {
    return InkWell(
      key: const ValueKey('personalDataBirthday'),
      borderRadius: BorderRadius.circular(4),
      onTap: () async {
        final selectedDate = await showDatePicker(
          context: context,
          initialEntryMode: DatePickerEntryMode.input,
          initialDate: LocalDateTimeCodec.decodeDate(value) ?? DateTime.now(),
          firstDate: DateTime(1900),
          lastDate: DateTime(2100),
        );
        if (selectedDate != null) {
          updateValue(kPersonalBirthday, LocalDateTimeCodec.encodeDate(selectedDate));
        }
      },
      child: InputDecorator(
        isEmpty: value.isEmpty,
        decoration: InputDecoration(
          labelText: fieldName,
          border: const OutlineInputBorder(),
          suffixIcon: const Icon(Icons.calendar_today_outlined),
        ),
        child: Text(LocalDateTimeCodec.displayDate(value)),
      ),
    );
  }

  Widget _buildTextField(String fieldType, String fieldName, String value) {
    final List<TextInputFormatter> formatters;
    TextInputType? keyboardType;
    TextCapitalization capitalization = TextCapitalization.none;
    switch (fieldType) {
      case kPersonalInsuranceIk:
        formatters = [FilteringTextInputFormatter.digitsOnly, LengthLimitingTextInputFormatter(9)];
        keyboardType = TextInputType.number;
        break;
      case kPersonalInsuranceNumber:
        formatters = [InsuranceNumberInputFormatter(), LengthLimitingTextInputFormatter(10)];
        capitalization = TextCapitalization.characters;
        break;
      case kPersonalStreet:
      case kPersonalCity:
        formatters = const [];
        capitalization = TextCapitalization.words;
        break;
      default:
        formatters = const [];
    }

    return TextFormField(
      controller: controllers[fieldType],
      keyboardType: keyboardType,
      textCapitalization: capitalization,
      inputFormatters: formatters,
      decoration: InputDecoration(
        labelText: fieldName,
        border: const OutlineInputBorder(),
        errorText: _formatError(fieldType, value),
      ),
      onChanged: (newValue) {
        updateValue(fieldType, newValue.trim());
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final fieldContent = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: _buildOptionRows(),
    );

    return widget.parent.buildBaseFieldWidget(
      context,
      fieldContent,
      textAction: personalDataHasAddress(widget.parent.options)
          ? AddressTakeOverButton(
              key: const ValueKey('personalDataAddressTakeOver'),
              fieldId: widget.parent.id,
              onPicked: (address) => _setValues(personalDataAddressValues(address), updateControllers: true),
            )
          : null,
      action: _canScanCard
          ? FieldHeaderAction(
              key: const ValueKey('personalDataScanCard'),
              label: AppLocalizations.of(context)!.insuranceCardScanButton,
              icon: Icons.document_scanner_outlined,
              onPressed: _scanCard,
            )
          : null,
    );
  }

  // Two text fields in one row.
  Widget _buildTextFieldPair(Map<String, String>? first, int firstFlex, Map<String, String>? second, int secondFlex) {
    Widget field(Map<String, String> o) => _buildTextField(o['Type']!, o['Name'] ?? '', o['Value'] ?? '');
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (first != null) Expanded(flex: firstFlex, child: field(first)),
        if (first != null && second != null) const SizedBox(width: 12),
        if (second != null) Expanded(flex: secondFlex, child: field(second)),
      ],
    );
  }

  // Options in template order. Related options share one row.
  List<Widget> _buildOptionRows() {
    Map<String, String>? ofType(String type) => parsedOptions.where((o) => o['Type'] == type).firstOrNull;
    final hasSelfPayer = ofType(kPersonalSelfPayer) != null;
    final showInsuranceDetails = _showInsuranceDetails && !_selfPayer;
    final rows = <Widget>[];
    var birthdayAndGenderDone = false;
    var streetAndHouseNumberDone = false;
    var zipCodeAndCityDone = false;
    for (final field in parsedOptions) {
      final fieldType = field['Type'] ?? '';
      final Widget row;
      switch (fieldType) {
        case kPersonalBirthday:
        case kPersonalGender:
          if (birthdayAndGenderDone) continue;
          birthdayAndGenderDone = true;
          row = _buildBirthdayAndGender(ofType(kPersonalBirthday), ofType(kPersonalGender));
        case kPersonalInsuranceName when hasSelfPayer:
          row = _buildInsuranceNameRow(field);
        case kPersonalSelfPayer:
          continue;
        case kPersonalZipCode:
        case kPersonalCity:
          if (zipCodeAndCityDone) continue;
          zipCodeAndCityDone = true;
          row = _buildTextFieldPair(ofType(kPersonalZipCode), 2, ofType(kPersonalCity), 3);
        case kPersonalStreet:
        case kPersonalHouseNumber:
          if (streetAndHouseNumberDone) continue;
          streetAndHouseNumberDone = true;
          row = _buildTextFieldPair(ofType(kPersonalStreet), 3, ofType(kPersonalHouseNumber), 1);
        case kPersonalInsuranceIk:
        case kPersonalInsuranceNumber:
          if (!showInsuranceDetails) continue;
          row = _buildTextField(fieldType, field['Name'] ?? '', field['Value'] ?? '');
        default:
          row = _buildTextField(fieldType, field['Name'] ?? '', field['Value'] ?? '');
      }
      rows.add(Padding(key: ValueKey(fieldType), padding: const EdgeInsets.symmetric(vertical: 4), child: row));
    }
    return rows;
  }
}

class PersonalDataFieldReadable extends ReadableFieldWidget {
  final List<String> options;
  final List<String> value;
  // For address fields the name is shown without a label.
  final bool isAddress;
  // For alarm fields the alarm time is shown as date and time.
  final bool isAlarm;

  PersonalDataFieldReadable({
    required super.category,
    required super.id,
    required super.name,
    required super.mandatory,
    required super.deactivateMandatory,
    required super.mandatoryDeactivatedByRuleset,
    required this.options,
    required this.value,
    this.isAddress = false,
    this.isAlarm = false,
  });

  // Insurance rows are left out for self-payers.
  @override
  Widget buildFieldWidget(BuildContext context) {

    if (value.isEmpty || (value.length == 1 && value.first.isEmpty)) {
      return buildBaseFieldWidget(
        context,
        Text(
          value[0],
          style: Theme.of(context).textTheme.bodyMedium,
        ),
      );
    }

    final isPersonalData = !isAddress && !isAlarm;
    final selfPayer = isPersonalData && personalDataValuesByType(value)[kPersonalSelfPayer] == kSelfPayerTrue;
    final l10n = AppLocalizations.of(context)!;

    final List<Map<String, String>> parsedOptions = value
        .map((v) => Map<String, String>.from(json.decode(v)))
        .where((decoded) => !(selfPayer && kPersonalInsuranceTypes.contains(decoded['Type'])))
        .map((decoded) {
      if (isPersonalData && decoded['Type'] == kPersonalSelfPayer) {
        return {
          'Name': decoded['Name'] ?? '',
          'Value': decoded['Value'] == kSelfPayerTrue ? l10n.yesOption : l10n.noOption,
        };
      }
      return {
        'Name': isAddress && decoded['Type'] == addressNameType
            ? AppLocalizations.of(context)!.addressBookNameLabel
            : decoded['Name'] ?? '',
        'Value': decoded['Type'] == 'Birthday' && (decoded['Value']?.isNotEmpty ?? false)
            ? LocalDateTimeCodec.displayDate(decoded['Value'])
            : !isAddress && decoded['Type'] == kPersonalGender
                ? personalDataGenderLabel(AppLocalizations.of(context)!, decoded['Value'] ?? '')
                : isAlarm && decoded['Type'] == 'Alarmzeit'
                    ? LocalDateTimeCodec.displayDateTime(decoded['Value'])
                    : decoded['Value'] ?? '',
      };
    }).toList();

    final fieldContent = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: parsedOptions.map((field) {
        final fieldName = field['Name']!;
        final fieldValue = field['Value']!;

        return Padding(
          padding: const EdgeInsets.symmetric(vertical: 4.0),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Expanded(
                flex: 2,
                child: Text(
                  fieldName,
                  style: Theme.of(context).textTheme.bodyMedium,
                ),
              ),
              Expanded(
                flex: 3,
                child: Text(
                  fieldValue,
                  style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    color: fieldValue.isEmpty ? Colors.grey[600] : null,
                  ),
                ),
              ),
            ],
          ),
        );
      }).toList(),
    );

    return buildBaseFieldWidget(context, fieldContent);
  }

}


