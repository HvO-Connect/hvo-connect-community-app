import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter/material.dart';
import 'package:app/components/app_time_picker.dart';
import 'package:app/components/time/local_date_time.dart';
import 'package:app/components/base_dialog.dart';
import 'package:app/components/base_confirmation_dialog.dart';
import 'package:app/components/category_handler/vascular_access.dart';
import 'package:app/components/vascular_access_catalog_loader.dart';
import 'package:app/l10n/gen/app_localizations.dart';
import 'package:app/components/field_handler/fields/handler/vascular_access_labels.dart';
import 'package:app/components/field_handler/widgets/fillable_field_widget.dart';
import 'package:app/components/field_handler/widgets/protocol_template_field_widget.dart';
import 'package:app/components/field_handler/widgets/readable_field_widget.dart';

// Style of the side and unit selection.
final ButtonStyle _kSegmentStyle = SegmentedButton.styleFrom(
  selectedBackgroundColor: Colors.blueGrey,
  selectedForegroundColor: Colors.white,
);

const Map<String, List<String>> _kQuickSizesByUnit = {
  'G': ['14', '16', '17', '18', '20', '22', '24', '26'],
  'Fr': ['1', '1,9', '3,5', '4', '5', '7', '8,5', '11,5', '12', '14'],
  'mm': ['15', '25', '45'],
};

const Map<String, Map<String, List<String>>> _kQuickSizesByType = {
  'arterial': {'G': ['18', '20', '22', '24']},
  'port': {'G': ['19', '20', '22']},
  'picc': {'G': ['24', '26', '28']},
  'midline': {'G': ['18', '20', '22']},
};

// Badge "A" for arterial and "V" for venous types, otherwise none.
Widget? _typeBadge(String typeKey) {
  final String letter;
  final Color color;
  if (vascularAccessIsArterial(typeKey)) {
    letter = 'A';
    color = Colors.red.shade700;
  } else if (vascularAccessIsVenous(typeKey)) {
    letter = 'V';
    color = Colors.blue.shade600;
  } else {
    return null;
  }

  const radius = 9.0;
  return CircleAvatar(
    radius: radius,
    backgroundColor: color,
    foregroundColor: Colors.white,
    child: Text(letter, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: radius)),
  );
}

List<String> _quickSizes(VascularAccessType type, VascularAccessSizeUnit unit) {
  final values = _kQuickSizesByType[type.key]?[unit.unit] ?? _kQuickSizesByUnit[unit.unit] ?? const [];
  return values.where((v) => vascularAccessMatches(unit.regex, v)).toList();
}

String _flagLabel(AppLocalizations l10n, String flag) {
  switch (flag) {
    case kVascFlagCatecholamines:
      return l10n.vascularAccessNoteCatecholamines;
    case kVascFlagIbp:
      return l10n.vascularAccessNoteIbp;
    case kVascFlagPortNeedle:
      return l10n.vascularAccessNotePortNeedle;
    case kVascFlagPositionVerified:
      return l10n.vascularAccessNotePositionVerified;
    case kVascFlagLimitedAsepsis:
      return l10n.vascularAccessNoteLimitedAsepsis;
    case kVascFlagMalfunction:
      return l10n.vascularAccessNoteMalfunction;
    case kVascFlagRemoved:
      return l10n.vascularAccessNoteRemoved;
  }
  return flag;
}

String _sideLabel(AppLocalizations l10n, String side) {
  switch (side.toLowerCase()) {
    case kVascSideLeft:
      return l10n.vascularAccessSideLeft;
    case kVascSideRight:
      return l10n.vascularAccessSideRight;
  }
  return side;
}

String _typeLabel(AppLocalizations l10n, VascularAccessCatalog? catalog, String key) {
  return vascularAccessLabel(l10n, catalog?.findType(key)?.labelKey) ??
      '${l10n.vascularAccessUnknownType} ($key)';
}

String _locationLabel(AppLocalizations l10n, VascularAccessType? type, String key) {
  return vascularAccessLabel(l10n, type?.findLocation(key)?.labelKey) ??
      '${l10n.vascularAccessUnknownLocation} ($key)';
}

bool _isOffered(AppLocalizations l10n, String labelKey, bool deprecated) {
  return !deprecated && vascularAccessLabel(l10n, labelKey) != null;
}

String vascularAccessSummary(AppLocalizations l10n, VascularAccessCatalog? catalog, VascularAccessEntry entry) {
  final type = catalog?.findType(entry.type);
  var location = _locationLabel(l10n, type, entry.location);
  if (entry.side.isNotEmpty) location = '$location ${_sideLabel(l10n, entry.side)}';

  final parts = <String>[_typeLabel(l10n, catalog, entry.type), location];
  if (entry.size.isNotEmpty) {
    final unit = entry.sizeUnit.isNotEmpty
        ? entry.sizeUnit
        : (type != null && type.sizeUnits.length == 1 ? type.sizeUnits.first.unit : '');
    parts.add(unit.isEmpty ? entry.size : '${entry.size} $unit');
  }
  if (entry.lumens.isNotEmpty) {
    parts.add(entry.functioningLumens.isEmpty
        ? '${entry.lumens} ${l10n.vascularAccessColumnLumens}'
        : '${entry.lumens} ${l10n.vascularAccessColumnLumens} (${entry.functioningLumens} ${l10n.vascularAccessFunctioning})');
  }
  return parts.join(' · ');
}

String _details(AppLocalizations l10n, VascularAccessEntry entry) {
  final parts = <String>[];
  final placedAt = entry.placedAtDateTime;
  if (placedAt != null) parts.add('${l10n.vascularAccessColumnPlaced} ${LocalDateTimeCodec.formatDateTime(placedAt)}');
  if (entry.insertionDepth.isNotEmpty) parts.add('${l10n.vascularAccessColumnDepth} ${entry.insertionDepth} cm');
  parts.addAll(kVascFlags.where(entry.flags.contains).map((f) => _flagLabel(l10n, f)));
  return parts.join(' · ');
}

class _VascularAccessEntryCard extends StatelessWidget {
  final VascularAccessEntry entry;
  final VascularAccessCatalog? catalog;
  final bool isValid;
  final Color defaultColor;
  final VoidCallback? onTap;
  final VoidCallback? onDelete;

  const _VascularAccessEntryCard({
    required this.entry,
    required this.catalog,
    required this.isValid,
    required this.defaultColor,
    this.onTap,
    this.onDelete,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final details = _details(l10n, entry);

    final Color color;
    if (!isValid) {
      color = Colors.orange.shade100;
    } else if (entry.isArterial) {
      color = Colors.red.shade100;
    } else {
      color = defaultColor;
    }

    return Card(
      color: color,
      child: ListTile(
        textColor: Colors.black,
        leading: entry.isArterial
            ? Icon(Icons.vaccines, color: Colors.red.shade700)
            : Icon(Icons.vaccines, color: Colors.blue.shade700),
        title: Text(vascularAccessSummary(l10n, catalog, entry)),
        subtitle: details.isEmpty && isValid
            ? null
            : Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  if (details.isNotEmpty) Text(details),
                  if (!isValid)
                    Row(
                      children: [
                        Icon(Icons.warning_amber_rounded, size: 16, color: Colors.orange.shade900),
                        const SizedBox(width: 6),
                        Expanded(
                          child: Text(l10n.vascularAccessInvalidEntry, style: TextStyle(color: Colors.red.shade800)),
                        ),
                      ],
                    ),
                ],
              ),
        onTap: onTap,
        trailing: onDelete == null
            ? null
            : IconButton(
                icon: const Icon(Icons.delete, color: Colors.deepOrangeAccent),
                onPressed: onDelete,
              ),
      ),
    );
  }
}

bool _entryValid(String raw, VascularAccessCatalog? catalog, Set<String>? allowedTypes) {
  return catalog != null
      ? vascularAccessEntryValid(raw, catalog, allowedTypes)
      : vascularAccessEntryStructureValid(raw, allowedTypes);
}

Widget _catalogMissingHint(BuildContext context) {
  return Padding(
    padding: const EdgeInsets.symmetric(vertical: 8),
    child: Text(
      AppLocalizations.of(context)!.vascularAccessCatalogMissing,
      style: TextStyle(color: Colors.orange.shade800, fontStyle: FontStyle.italic),
    ),
  );
}

Widget _groupTitle(BuildContext context, String text) {
  return Padding(
    padding: const EdgeInsets.only(top: 12, bottom: 6),
    child: Text(
      text,
      style: Theme.of(context).textTheme.labelLarge?.copyWith(color: Colors.blueGrey, fontWeight: FontWeight.w600),
    ),
  );
}

class VascularAccessFieldTemplate extends TemplateField {
  List<String> options;

  VascularAccessFieldTemplate({
    required super.name,
    required super.id,
    super.mandatory,
    super.ableToDeactivateMandatory,
    this.options = const [],
  }) : super(type: 'VascularAccess');

  @override
  Map<String, dynamic> toJson() => {
        'ID': id,
        'Name': name,
        'Type': type,
        'Mandatory': mandatory,
        'AbleToDeactivateMandatory': ableToDeactivateMandatory,
        'Options': options,
      };

  @override
  Widget buildExtraFields(BuildContext context) {
    return _VascularAccessTypesEditor(template: this);
  }
}

class _VascularAccessTypesEditor extends StatefulWidget {
  final VascularAccessFieldTemplate template;

  const _VascularAccessTypesEditor({required this.template});

  @override
  State<_VascularAccessTypesEditor> createState() => _VascularAccessTypesEditorState();
}

class _VascularAccessTypesEditorState extends State<_VascularAccessTypesEditor> {
  VascularAccessCatalog? _catalog;
  bool _loading = true;
  late final Set<String> _selected;
  // When on, there is no restriction. The selection is kept for switching back.
  late bool _allTypes;

  @override
  void initState() {
    super.initState();
    _selected = {...?parseVascularAccessAllowedTypes(widget.template.options)};
    _allTypes = _selected.isEmpty;
    _loadCatalog();
  }

  Future<void> _loadCatalog() async {
    final catalog = await VascularAccessCatalogLoader().getCatalog();
    if (!mounted) return;
    setState(() {
      _catalog = catalog;
      _loading = false;
    });
  }

  void _toggle(String key, bool selected) {
    setState(() {
      selected ? _selected.add(key) : _selected.remove(key);
      _writeOptions();
    });
  }

  void _setAllTypes(bool value) {
    setState(() {
      _allTypes = value;
      _writeOptions();
    });
  }

  void _writeOptions() {
    final catalog = _catalog!;
    final ordered = _allTypes
        ? const <String>[]
        : [
            ...catalog.types.map((t) => t.key).where(_selected.contains),
            ..._selected.where((k) => catalog.findType(k) == null),
          ];
    widget.template.options = ordered.map(vascularAccessTypeOption).toList();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final infoStyle = Theme.of(context).textTheme.bodyMedium?.copyWith(
          color: Colors.blueGrey,
          fontStyle: FontStyle.italic,
        );
    final catalog = _catalog;

    final children = <Widget>[
      Text(l10n.protocolTemplateFieldVascularAccessInfo, style: infoStyle, textAlign: TextAlign.center),
      const SizedBox(height: 16),
      Text(l10n.vascularAccessAllowedTypesTitle, style: Theme.of(context).textTheme.titleSmall),
    ];

    if (_loading) {
      children.add(const Center(child: CircularProgressIndicator()));
    } else if (catalog == null) {
      children.add(_catalogMissingHint(context));
    } else {
      children.add(SwitchListTile(
        contentPadding: EdgeInsets.zero,
        title: Text(l10n.vascularAccessAllowAllTypes),
        value: _allTypes,
        onChanged: _setAllTypes,
      ));

      if (!_allTypes) {
        children.add(Text(l10n.vascularAccessAllowedTypesHint, style: infoStyle));
        final keys = [
          ...catalog.types
              .where((t) => _isOffered(l10n, t.labelKey, t.deprecated) || _selected.contains(t.key))
              .map((t) => t.key),
          ..._selected.where((k) => catalog.findType(k) == null),
        ];
        final groups = {
          l10n.vascularAccessGroupVenous: keys.where(vascularAccessIsVenous).toList(),
          l10n.vascularAccessGroupArterial: keys.where(vascularAccessIsArterial).toList(),
          l10n.vascularAccessGroupOther:
              keys.where((k) => !vascularAccessIsVenous(k) && !vascularAccessIsArterial(k)).toList(),
        };
        for (final group in groups.entries.where((g) => g.value.isNotEmpty)) {
          children.add(_groupTitle(context, group.key));
          children.add(Wrap(
            spacing: 6,
            runSpacing: 6,
            children: group.value.map((key) {
              return FilterChip(
                avatar: _typeBadge(key),
                label: Text(_typeLabel(l10n, catalog, key)),
                selected: _selected.contains(key),
                onSelected: (value) => _toggle(key, value),
              );
            }).toList(),
          ));
        }
      }
    }

    return Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: children);
  }
}

class VascularAccessFieldFillable extends FillableFieldWidget {
  final List<String> options;
  List<String> value;

  VascularAccessFieldFillable({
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
    return VascularAccessFieldFillableWidget(
      parent: this,
      onValueChange: onValueChange!,
    );
  }
}

class VascularAccessFieldFillableWidget extends StatefulWidget {
  final VascularAccessFieldFillable parent;
  final Function(String) onValueChange;

  const VascularAccessFieldFillableWidget({
    super.key,
    required this.parent,
    required this.onValueChange,
  });

  @override
  State<VascularAccessFieldFillableWidget> createState() => _VascularAccessFieldFillableWidgetState();
}

class _VascularAccessFieldFillableWidgetState extends State<VascularAccessFieldFillableWidget> {
  static const String _delimiter = "\u241EDELIM\u241E";

  late List<String> _values;
  late final Set<String>? _allowedTypes;
  VascularAccessCatalog? _catalog;
  bool _catalogLoaded = false;
  List<VascularAccessEntry> _entries = [];
  List<bool> _valid = [];

  @override
  void initState() {
    super.initState();
    _values = widget.parent.value.map((e) => e.trim()).where((e) => e.isNotEmpty).toList();
    _allowedTypes = parseVascularAccessAllowedTypes(widget.parent.options);
    _recompute();
    _loadCatalog();

    WidgetsBinding.instance.addPostFrameCallback((_) {
      widget.onValueChange(widget.parent.value.join(_delimiter));
    });
  }

  Future<void> _loadCatalog() async {
    final catalog = await VascularAccessCatalogLoader().getCatalog();
    if (!mounted) return;
    setState(() {
      _catalog = catalog;
      _catalogLoaded = true;
      _recompute();
    });
  }

  void _recompute() {
    _entries = _values.map(VascularAccessEntry.fromJsonString).toList();
    _valid = _values.map((raw) => _entryValid(raw, _catalog, _allowedTypes)).toList();
  }

  void _updateParent() {
    widget.parent.value
      ..clear()
      ..addAll(_values);
    widget.onValueChange(widget.parent.value.join(_delimiter));
    setState(_recompute);
  }

  Future<void> _openEditDialog(BuildContext context, {int? index}) async {
    final catalog = _catalog;
    if (catalog == null) return;
    final isEdit = index != null && index >= 0 && index < _entries.length;

    final result = await showDialog<VascularAccessEntry>(
      context: context,
      builder: (_) => _VascularAccessDialog(
        catalog: catalog,
        allowedTypes: _allowedTypes,
        initial: isEdit ? _entries[index] : null,
      ),
    );

    if (result == null) return;
    if (isEdit) {
      _values[index] = result.toJsonString();
    } else {
      _values.add(result.toJsonString());
    }
    _updateParent();
  }

  Future<void> _confirmDelete(BuildContext context, int index) async {
    await showDialog(
      context: context,
      builder: (ctx) {
        return BaseConfirmationDialog(
          title: AppLocalizations.of(context)!.deleteFieldTitle,
          content: AppLocalizations.of(context)!.deleteFieldContent,
          confirmText: AppLocalizations.of(context)!.confirm,
          cancelText: AppLocalizations.of(context)!.cancel,
          onConfirm: () {
            if (index >= 0 && index < _values.length) {
              _values.removeAt(index);
            }
            _updateParent();
            Navigator.of(ctx).pop();
          },
          onCancel: () => Navigator.of(ctx).pop(),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final canEdit = _catalog != null;
    final List<Widget> children = [];

    if (_catalogLoaded && _catalog == null) {
      children.add(_catalogMissingHint(context));
    }

    for (var i = 0; i < _entries.length; i++) {
      children.add(_VascularAccessEntryCard(
        entry: _entries[i],
        catalog: _catalog,
        isValid: _valid[i],
        defaultColor: Colors.blue.shade100,
        onTap: canEdit ? () => _openEditDialog(context, index: i) : null,
        onDelete: () => _confirmDelete(context, i),
      ));
    }

    final addButton = Tooltip(
      message: l10n.vascularAccessAdd,
      child: InkWell(
        onTap: canEdit ? () => _openEditDialog(context) : null,
        child: Container(
          constraints: const BoxConstraints(minHeight: 50),
          decoration: BoxDecoration(
            border: Border.all(color: Colors.blueGrey.shade200),
            borderRadius: BorderRadius.circular(8),
          ),
          child: Center(
            child: Icon(Icons.add, size: 36, color: canEdit ? Colors.blueGrey : Colors.grey.shade400),
          ),
        ),
      ),
    );

    children.add(const SizedBox(height: 8));
    children.add(addButton);

    return widget.parent.buildBaseFieldWidget(
      context,
      Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: children),
    );
  }
}

class _VascularAccessDialog extends StatefulWidget {
  final VascularAccessCatalog catalog;
  final Set<String>? allowedTypes;
  final VascularAccessEntry? initial;

  const _VascularAccessDialog({
    required this.catalog,
    required this.allowedTypes,
    required this.initial,
  });

  @override
  State<_VascularAccessDialog> createState() => _VascularAccessDialogState();
}

class _VascularAccessDialogState extends State<_VascularAccessDialog> {
  VascularAccessType? _type;
  VascularAccessLocation? _location;
  String _side = '';
  VascularAccessSizeUnit? _unit;
  final TextEditingController _size = TextEditingController();
  final TextEditingController _lumens = TextEditingController();
  final TextEditingController _functioning = TextEditingController();
  final TextEditingController _depth = TextEditingController();
  final Set<String> _flags = {};
  DateTime? _placedAt;
  String? _unknownType;
  String? _errorMessage;
  // After a selection only the chosen option is shown until the list is opened again.
  bool _showAllTypes = false;
  bool _showAllLocations = false;

  VascularAccessCatalog get _catalog => widget.catalog;

  @override
  void initState() {
    super.initState();
    final initial = widget.initial;
    if (initial == null) return;

    _type = _catalog.findType(initial.type);
    _unknownType = _type == null ? initial.type : null;
    _location = _type?.findLocation(initial.location);
    final side = initial.side.toLowerCase();
    _side = side == kVascSideLeft || side == kVascSideRight ? side : '';
    _unit = _type?.findSizeUnit(initial.sizeUnit) ?? _defaultUnit(_type);
    _size.text = initial.size;
    _lumens.text = initial.lumens;
    _functioning.text = initial.functioningLumens;
    _depth.text = initial.insertionDepth;
    _flags.addAll(initial.flags);
    _placedAt = initial.placedAtDateTime;
  }

  @override
  void dispose() {
    _size.dispose();
    _lumens.dispose();
    _functioning.dispose();
    _depth.dispose();
    super.dispose();
  }

  VascularAccessSizeUnit? _defaultUnit(VascularAccessType? type) {
    return type == null || type.sizeUnits.isEmpty ? null : type.sizeUnits.first;
  }

  // Changing the type resets all values that depend on it.
  void _selectType(VascularAccessType type) {
    if (identical(type, _type)) {
      setState(() => _showAllTypes = false);
      return;
    }
    setState(() {
      _showAllTypes = false;
      _showAllLocations = false;
      _type = type;
      _unknownType = null;
      _location = null;
      _side = '';
      _unit = _defaultUnit(type);
      _size.clear();
      _lumens.clear();
      _functioning.clear();
      _depth.clear();
      _flags.retainWhere(kVascUniversalFlags.contains);
      _errorMessage = null;

      final l10n = AppLocalizations.of(context)!;
      final offered = type.locations.where((l) => _isOffered(l10n, l.labelKey, l.deprecated)).toList();
      if (offered.length == 1) _location = offered.single;
    });
  }

  void _selectLocation(VascularAccessLocation location) {
    setState(() {
      _showAllLocations = false;
      _location = location;
      if (!location.hasSide) _side = '';
      _errorMessage = null;
    });
  }

  void _selectUnit(VascularAccessSizeUnit unit) {
    if (identical(unit, _unit)) return;
    setState(() {
      _unit = unit;
      _size.clear();
    });
  }

  String? _sizeError(AppLocalizations l10n) {
    final value = _size.text.trim();
    final unit = _unit;
    if (value.isEmpty || unit == null || vascularAccessMatches(unit.regex, value)) return null;
    return l10n.protocolRegexNotMatchedError;
  }

  String? _lumensError(AppLocalizations l10n) {
    final value = _lumens.text.trim();
    if (value.isEmpty || vascularAccessMatches(_catalog.regexFor(kVascLumensKey), value)) return null;
    return l10n.protocolRegexNotMatchedError;
  }

  String? _functioningError(AppLocalizations l10n) {
    final value = _functioning.text.trim();
    if (value.isEmpty) return null;
    if (!vascularAccessMatches(_catalog.regexFor(kVascFunctioningLumensKey), value)) {
      return l10n.protocolRegexNotMatchedError;
    }
    if (functioningLumensExceedTotal(_lumens.text, value)) return l10n.vascularAccessFunctioningTooHigh;
    return null;
  }

  String? _depthError(AppLocalizations l10n) {
    final value = _depth.text.trim();
    if (value.isEmpty || vascularAccessMatches(_catalog.regexFor(kVascInsertionDepthKey), value)) return null;
    return l10n.protocolRegexNotMatchedError;
  }

  Future<void> _pickPlacedAt() async {
    final initial = _placedAt ?? DateTime.now();
    final d = await showDatePicker(
      context: context,
      initialDate: initial,
      firstDate: DateTime(1900),
      lastDate: DateTime(2100),
    );
    if (d == null || !mounted) return;
    final t = await showAppTimePicker(context, initialTime: TimeOfDay.fromDateTime(initial));
    if (t == null || !mounted) return;
    setState(() => _placedAt = DateTime(d.year, d.month, d.day, t.hour, t.minute));
  }

  void _submit() {
    final l10n = AppLocalizations.of(context)!;
    final type = _type;
    final location = _location;
    if (type == null || location == null) {
      setState(() => _errorMessage = l10n.vascularAccessTypeLocationRequired);
      return;
    }
    final hasErrors = _sizeError(l10n) != null ||
        (type.hasLumens && (_lumensError(l10n) != null || _functioningError(l10n) != null)) ||
        (type.hasInsertionDepth && _depthError(l10n) != null);
    if (hasErrors) {
      setState(() => _errorMessage = l10n.vascularAccessInvalidValues);
      return;
    }

    final size = type.sizeUnits.isEmpty ? '' : _size.text.trim();
    Navigator.pop(
      context,
      VascularAccessEntry(
        type: type.key,
        location: location.key,
        side: location.hasSide ? _side : '',
        size: size,
        sizeUnit: size.isEmpty ? '' : (_unit?.unit ?? ''),
        lumens: type.hasLumens ? _lumens.text.trim() : '',
        functioningLumens: type.hasLumens && _lumens.text.trim().isNotEmpty ? _functioning.text.trim() : '',
        insertionDepth: type.hasInsertionDepth ? _depth.text.trim() : '',
        placedAt: _placedAt == null ? '' : LocalDateTimeCodec.encodeDateTimeSeconds(_placedAt!),
        flags: _flags.where(type.allowsFlag).toSet(),
      ),
    );
  }

  TextInputType _numberKeyboard({required bool decimal}) {
    if (kIsWeb) return TextInputType.text;
    return TextInputType.numberWithOptions(decimal: decimal);
  }

  Widget _title(String text) {
    return Padding(
      padding: const EdgeInsets.only(top: 12, bottom: 6),
      child: Text(text, style: Theme.of(context).textTheme.titleSmall?.copyWith(fontWeight: FontWeight.bold)),
    );
  }

  // Once something is selected, only that chip is shown.
  Widget _collapsibleChoices<T extends Object>({
    required List<T> offered,
    required T? current,
    required bool expanded,
    required VoidCallback onExpand,
    required ValueChanged<T> onSelect,
    required String Function(T) label,
    Widget? Function(T)? avatar,
  }) {
    final collapsed = current != null && !expanded && offered.length > 1;
    return Wrap(
      spacing: 6,
      runSpacing: 6,
      crossAxisAlignment: WrapCrossAlignment.center,
      children: [
        for (final item in collapsed ? [current] : offered)
          ChoiceChip(
            avatar: avatar?.call(item),
            label: Text(label(item)),
            selected: identical(item, current),
            onSelected: (_) => collapsed ? onExpand() : onSelect(item),
          ),
        if (collapsed)
          TextButton.icon(
            icon: const Icon(Icons.edit, size: 18),
            label: Text(AppLocalizations.of(context)!.vascularAccessChange),
            onPressed: onExpand,
          ),
      ],
    );
  }

  // A stored type that is no longer offered is still shown.
  List<Widget> _buildTypeSection(AppLocalizations l10n) {
    final current = _type;
    final offered = _catalog.types
        .where((t) => _isOffered(l10n, t.labelKey, t.deprecated) && vascularAccessTypeAllowed(widget.allowedTypes, t.key))
        .toList();
    if (current != null && !offered.contains(current)) offered.insert(0, current);

    return [
      _title(l10n.vascularAccessColumnType),
      _collapsibleChoices<VascularAccessType>(
        offered: offered,
        current: current,
        expanded: _showAllTypes,
        onExpand: () => setState(() => _showAllTypes = true),
        onSelect: _selectType,
        label: (type) => _typeLabel(l10n, _catalog, type.key),
        avatar: (type) => _typeBadge(type.key),
      ),
      if (_unknownType != null)
        Padding(
          padding: const EdgeInsets.only(top: 6),
          child: Text(
            '${l10n.vascularAccessUnknownType} ($_unknownType)',
            style: TextStyle(color: Colors.orange.shade800),
          ),
        ),
    ];
  }

  List<Widget> _buildLocationSection(AppLocalizations l10n, VascularAccessType type) {
    final current = _location;
    final offered = type.locations.where((l) => _isOffered(l10n, l.labelKey, l.deprecated)).toList();
    if (current != null && !offered.contains(current)) offered.insert(0, current);
    final hint = vascularAccessLabel(l10n, current?.hintKey);

    return [
      _title(l10n.vascularAccessColumnLocation),
      _collapsibleChoices<VascularAccessLocation>(
        offered: offered,
        current: current,
        expanded: _showAllLocations,
        onExpand: () => setState(() => _showAllLocations = true),
        onSelect: _selectLocation,
        label: (location) => _locationLabel(l10n, type, location.key),
      ),
      if (hint != null)
        Padding(
          padding: const EdgeInsets.only(top: 6),
          child: Row(
            children: [
              Icon(Icons.info_outline, size: 16, color: Colors.orange.shade800),
              const SizedBox(width: 6),
              Expanded(child: Text(hint, style: TextStyle(color: Colors.orange.shade800))),
            ],
          ),
        ),
      if (current != null && current.hasSide) ...[
        _title(l10n.vascularAccessSide),
        Align(
          alignment: Alignment.centerLeft,
          child: SegmentedButton<String>(
            segments: [
              for (final side in [kVascSideLeft, kVascSideRight])
                ButtonSegment(value: side, label: Text(_sideLabel(l10n, side))),
            ],
            selected: {if (_side.isNotEmpty) _side},
            emptySelectionAllowed: true,
            style: _kSegmentStyle,
            onSelectionChanged: (s) => setState(() => _side = s.isEmpty ? '' : s.first),
          ),
        ),
      ],
    ];
  }

  List<Widget> _buildSizeSection(AppLocalizations l10n, VascularAccessType type) {
    final unit = _unit;
    if (unit == null) return const [];
    final current = _size.text.trim();

    return [
      _title(l10n.vascularAccessColumnSize),
      if (type.sizeUnits.length > 1)
        Padding(
          padding: const EdgeInsets.only(bottom: 8),
          child: Align(
            alignment: Alignment.centerLeft,
            child: SegmentedButton<VascularAccessSizeUnit>(
              segments: [
                for (final u in type.sizeUnits) ButtonSegment(value: u, label: Text(u.unit)),
              ],
              selected: {unit},
              style: _kSegmentStyle,
              onSelectionChanged: (s) => _selectUnit(s.first),
            ),
          ),
        ),
      Wrap(
        spacing: 6,
        runSpacing: 6,
        children: _quickSizes(type, unit).map((value) {
          return ChoiceChip(
            label: Text(value),
            selected: current == value,
            onSelected: (_) => setState(() => _size.text = value),
          );
        }).toList(),
      ),
      const SizedBox(height: 8),
      TextField(
        controller: _size,
        keyboardType: _numberKeyboard(decimal: true),
        decoration: InputDecoration(
          labelText: l10n.vascularAccessColumnSize,
          suffixText: unit.unit,
          errorText: _sizeError(l10n),
          border: const OutlineInputBorder(),
        ),
        onChanged: (_) => setState(() => _errorMessage = null),
      ),
    ];
  }

  List<Widget> _buildDetailsSection(AppLocalizations l10n, VascularAccessType type) {
    return [
      if (type.hasLumens) ...[
        _title(l10n.vascularAccessColumnLumens),
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              child: TextField(
                controller: _lumens,
                keyboardType: _numberKeyboard(decimal: false),
                decoration: InputDecoration(
                  labelText: l10n.vascularAccessColumnLumens,
                  errorText: _lumensError(l10n),
                  border: const OutlineInputBorder(),
                ),
                onChanged: (value) => setState(() {
                  if (value.trim().isEmpty) _functioning.clear();
                  _errorMessage = null;
                }),
              ),
            ),
            const SizedBox(width: 8),
            Expanded(
              child: TextField(
                controller: _functioning,
                enabled: _lumens.text.trim().isNotEmpty,
                keyboardType: _numberKeyboard(decimal: false),
                decoration: InputDecoration(
                  labelText: l10n.vascularAccessFunctioningLumens,
                  errorText: _functioningError(l10n),
                  errorMaxLines: 2,
                  border: const OutlineInputBorder(),
                ),
                onChanged: (_) => setState(() => _errorMessage = null),
              ),
            ),
          ],
        ),
      ],
      if (type.hasInsertionDepth) ...[
        _title(l10n.vascularAccessColumnDepth),
        TextField(
          controller: _depth,
          keyboardType: _numberKeyboard(decimal: true),
          decoration: InputDecoration(
            labelText: l10n.vascularAccessColumnDepth,
            suffixText: 'cm',
            errorText: _depthError(l10n),
            border: const OutlineInputBorder(),
          ),
          onChanged: (_) => setState(() => _errorMessage = null),
        ),
      ],
      _title(l10n.vascularAccessColumnNotes),
      Wrap(
        spacing: 6,
        runSpacing: 6,
        children: [
          for (final flag in kVascFlags.where(type.allowsFlag))
            FilterChip(
              label: Text(_flagLabel(l10n, flag)),
              selected: _flags.contains(flag),
              onSelected: (value) => setState(() => value ? _flags.add(flag) : _flags.remove(flag)),
            ),
        ],
      ),
    ];
  }

  List<Widget> _buildPlacedAtSection(AppLocalizations l10n) {
    final placedAt = _placedAt;
    return [
      _title(l10n.vascularAccessColumnPlaced),
      Row(
        children: [
          Expanded(
            child: Text(placedAt == null ? l10n.vascularAccessPlacedNotSet : LocalDateTimeCodec.formatDateTime(placedAt)),
          ),
          TextButton(
            onPressed: () => setState(() => _placedAt = DateTime.now()),
            child: Text(l10n.vascularAccessNow),
          ),
          IconButton(icon: const Icon(Icons.edit_calendar), onPressed: _pickPlacedAt),
          if (placedAt != null)
            IconButton(icon: const Icon(Icons.clear), onPressed: () => setState(() => _placedAt = null)),
        ],
      ),
    ];
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final type = _type;
    final hintStyle = Theme.of(context).textTheme.bodyMedium?.copyWith(
          color: Colors.blueGrey,
          fontStyle: FontStyle.italic,
        );

    return BaseDialog(
      title: l10n.vascularAccessDialogTitle,
      saveButtonText: l10n.vascularAccessApply,
      content: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          ..._buildTypeSection(l10n),
          if (type == null)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 12),
              child: Text(l10n.vascularAccessSelectTypeHint, style: hintStyle),
            )
          else ...[
            ..._buildLocationSection(l10n, type),
            ..._buildSizeSection(l10n, type),
            ..._buildDetailsSection(l10n, type),
            ..._buildPlacedAtSection(l10n),
          ],
          if (_errorMessage != null)
            Padding(
              padding: const EdgeInsets.only(top: 8),
              child: Text(_errorMessage!, style: const TextStyle(color: Colors.red)),
            ),
          const SizedBox(height: 8),
        ],
      ),
      onClose: () => Navigator.of(context).pop(),
      onSave: _submit,
    );
  }
}

class VascularAccessFieldReadable extends ReadableFieldWidget {
  final List<String> options;
  final List<String> value;

  VascularAccessFieldReadable({
    required super.category,
    required super.id,
    required super.name,
    required super.mandatory,
    required super.deactivateMandatory,
    required super.mandatoryDeactivatedByRuleset,
    required this.options,
    required this.value,
  });

  @override
  Widget buildFieldWidget(BuildContext context) {
    return buildBaseFieldWidget(
      context,
      _VascularAccessReadableList(
        values: value.map((e) => e.trim()).where((e) => e.isNotEmpty).toList(),
        allowedTypes: parseVascularAccessAllowedTypes(options),
      ),
    );
  }
}

class _VascularAccessReadableList extends StatefulWidget {
  final List<String> values;
  final Set<String>? allowedTypes;

  const _VascularAccessReadableList({required this.values, required this.allowedTypes});

  @override
  State<_VascularAccessReadableList> createState() => _VascularAccessReadableListState();
}

class _VascularAccessReadableListState extends State<_VascularAccessReadableList> {
  VascularAccessCatalog? _catalog;
  bool _catalogLoaded = false;

  @override
  void initState() {
    super.initState();
    _loadCatalog();
  }

  Future<void> _loadCatalog() async {
    final catalog = await VascularAccessCatalogLoader().getCatalog();
    if (!mounted) return;
    setState(() {
      _catalog = catalog;
      _catalogLoaded = true;
    });
  }

  @override
  Widget build(BuildContext context) {
    if (widget.values.isEmpty) {
      return Text(
        AppLocalizations.of(context)!.vascularAccessNone,
        style: Theme.of(context).textTheme.bodyMedium?.copyWith(
              color: Colors.blueGrey,
              fontStyle: FontStyle.italic,
            ),
      );
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (_catalogLoaded && _catalog == null) _catalogMissingHint(context),
        ...widget.values.map((raw) => _VascularAccessEntryCard(
              entry: VascularAccessEntry.fromJsonString(raw),
              catalog: _catalog,
              isValid: _entryValid(raw, _catalog, widget.allowedTypes),
              defaultColor: Colors.blueGrey.shade100,
            )),
      ],
    );
  }
}
