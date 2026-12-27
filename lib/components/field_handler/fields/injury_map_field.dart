import 'dart:convert';
import 'dart:typed_data';
import 'package:flutter/material.dart';
import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter_svg/flutter_svg.dart';
import 'package:image_picker/image_picker.dart';
import 'package:image/image.dart' as img;
import 'package:app/components/field_handler/widgets/protocol_template_field_widget.dart';
import 'package:app/components/field_handler/widgets/fillable_field_widget.dart';
import 'package:app/components/field_handler/widgets/readable_field_widget.dart';
import 'package:app/l10n/gen/app_localizations.dart';

// Same colors as in the PDF.
const List<Color> _kMarkerColors = [
  Color(0xFFE53935),
  Color(0xFF1E88E5),
  Color(0xFF43A047),
  Color(0xFFFB8C00),
  Color(0xFF8E24AA),
  Color(0xFF00ACC1),
];

const String _kFrontBodySvg = '''<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 100 200">
  <rect width="100" height="200" fill="transparent"/>
  <circle cx="50" cy="15" r="12" fill="none" stroke="#666" stroke-width="1.2"/>
  <rect x="44" y="27" width="12" height="8" fill="none" stroke="#666" stroke-width="1.2"/>
  <rect x="28" y="35" width="44" height="65" rx="3" fill="none" stroke="#666" stroke-width="1.2"/>
  <rect x="12" y="35" width="16" height="55" rx="5" fill="none" stroke="#666" stroke-width="1.2"/>
  <rect x="72" y="35" width="16" height="55" rx="5" fill="none" stroke="#666" stroke-width="1.2"/>
  <rect x="28" y="100" width="44" height="14" rx="2" fill="none" stroke="#666" stroke-width="1.2"/>
  <rect x="30" y="114" width="18" height="74" rx="5" fill="none" stroke="#666" stroke-width="1.2"/>
  <rect x="52" y="114" width="18" height="74" rx="5" fill="none" stroke="#666" stroke-width="1.2"/>
  <ellipse cx="39" cy="192" rx="11" ry="5" fill="none" stroke="#666" stroke-width="1.2"/>
  <ellipse cx="61" cy="192" rx="11" ry="5" fill="none" stroke="#666" stroke-width="1.2"/>
  <circle cx="46" cy="12" r="1.5" fill="#666"/>
  <circle cx="54" cy="12" r="1.5" fill="#666"/>
  <path d="M46 18 Q50 21 54 18" fill="none" stroke="#666" stroke-width="0.8"/>
</svg>''';

const String _kBackBodySvg = '''<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 100 200">
  <rect width="100" height="200" fill="transparent"/>
  <circle cx="50" cy="15" r="12" fill="none" stroke="#666" stroke-width="1.2"/>
  <rect x="44" y="27" width="12" height="8" fill="none" stroke="#666" stroke-width="1.2"/>
  <rect x="28" y="35" width="44" height="65" rx="3" fill="none" stroke="#666" stroke-width="1.2"/>
  <rect x="12" y="35" width="16" height="55" rx="5" fill="none" stroke="#666" stroke-width="1.2"/>
  <rect x="72" y="35" width="16" height="55" rx="5" fill="none" stroke="#666" stroke-width="1.2"/>
  <rect x="28" y="100" width="44" height="14" rx="2" fill="none" stroke="#666" stroke-width="1.2"/>
  <rect x="30" y="114" width="18" height="74" rx="5" fill="none" stroke="#666" stroke-width="1.2"/>
  <rect x="52" y="114" width="18" height="74" rx="5" fill="none" stroke="#666" stroke-width="1.2"/>
  <ellipse cx="39" cy="192" rx="11" ry="5" fill="none" stroke="#666" stroke-width="1.2"/>
  <ellipse cx="61" cy="192" rx="11" ry="5" fill="none" stroke="#666" stroke-width="1.2"/>
  <path d="M40 5 Q50 3 60 5 Q58 15 50 17 Q42 15 40 5" fill="#ddd" stroke="#888" stroke-width="0.6"/>
</svg>''';

class _InjuryEntry {
  final String id;
  final double x;    // Horizontal position from 0 to 1.
  final double y;    // Vertical position from 0 to 1.
  final String view; // "front" or "back"
  final String text;
  final String? image; // Image as data URL.

  const _InjuryEntry({
    required this.id,
    required this.x,
    required this.y,
    required this.view,
    required this.text,
    this.image,
  });

  Map<String, dynamic> toJson() => {
        'id': id,
        'x': x,
        'y': y,
        'view': view,
        'text': text,
        if (image != null) 'image': image,
      };

  factory _InjuryEntry.fromJson(Map<String, dynamic> json) => _InjuryEntry(
        id: json['id'] as String? ?? '${DateTime.now().microsecondsSinceEpoch}',
        x: (json['x'] as num).toDouble(),
        y: (json['y'] as num).toDouble(),
        view: json['view'] as String? ?? 'front',
        text: json['text'] as String? ?? '',
        image: json['image'] as String?,
      );
}

Uint8List _resizeToJpeg(Uint8List bytes) {
  final decoded = img.decodeImage(bytes);
  if (decoded == null) return bytes;
  final resized = img.copyResize(decoded, width: 300, maintainAspect: true);
  return Uint8List.fromList(img.encodeJpg(resized, quality: 65));
}

class _BodyView extends StatelessWidget {
  final String view;
  final List<_InjuryEntry> allEntries;
  final void Function(double x, double y, String view)? onTap;
  final void Function(String id)? onMarkerTap;

  const _BodyView({
    required this.view,
    required this.allEntries,
    this.onTap,
    this.onMarkerTap,
  });

  @override
  Widget build(BuildContext context) {
    final svgStr = view == 'front' ? _kFrontBodySvg : _kBackBodySvg;
    final viewEntries = allEntries
        .asMap()
        .entries
        .where((e) => e.value.view == view)
        .toList();

    return AspectRatio(
      aspectRatio: 0.5,
      child: LayoutBuilder(builder: (context, constraints) {
        final w = constraints.maxWidth;
        final h = constraints.maxHeight;

        Widget body = Stack(
          clipBehavior: Clip.none,
          children: [
            SvgPicture.string(
              svgStr,
              width: w,
              height: h,
              fit: BoxFit.fill,
            ),
            ...viewEntries.map((indexed) {
              final globalIdx = indexed.key;
              final entry = indexed.value;
              final color = _kMarkerColors[globalIdx % _kMarkerColors.length];
              final left = entry.x * w - 12;
              final top = entry.y * h - 12;

              return Positioned(
                left: left,
                top: top,
                child: GestureDetector(
                  behavior: HitTestBehavior.opaque,
                  onTap: onMarkerTap != null
                      ? () => onMarkerTap!(entry.id)
                      : null,
                  child: Container(
                    width: 24,
                    height: 24,
                    decoration: BoxDecoration(
                      color: color.withAlpha(230),
                      shape: BoxShape.circle,
                      border: Border.all(color: Colors.white, width: 1.5),
                    ),
                    child: Center(
                      child: Text(
                        '${globalIdx + 1}',
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 10,
                          fontWeight: FontWeight.bold,
                          height: 1,
                        ),
                      ),
                    ),
                  ),
                ),
              );
            }),
          ],
        );

        if (onTap != null) {
          body = GestureDetector(
            onTapDown: (d) {
              final rx = (d.localPosition.dx / w).clamp(0.0, 1.0);
              final ry = (d.localPosition.dy / h).clamp(0.0, 1.0);
              onTap!(rx, ry, view);
            },
            child: body,
          );
        }

        return body;
      }),
    );
  }
}

class InjuryMapFieldTemplate extends TemplateField {
  InjuryMapFieldTemplate({
    required super.name,
    required super.id,
    super.mandatory,
    super.ableToDeactivateMandatory,
  }) : super(type: 'InjuryMap');

  @override
  Map<String, dynamic> toJson() => {
        'ID': id,
        'Name': name,
        'Type': type,
        'Mandatory': mandatory,
        'AbleToDeactivateMandatory': ableToDeactivateMandatory,
      };

  @override
  Widget buildExtraFields(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Text(
        AppLocalizations.of(context)!.protocolTemplateFieldInjuryMapInfo,
        style: Theme.of(context).textTheme.bodyMedium?.copyWith(
              color: Colors.blueGrey,
              fontStyle: FontStyle.italic,
            ),
      ),
    );
  }
}

class InjuryMapFieldFillable extends FillableFieldWidget {
  List<String> value;

  InjuryMapFieldFillable({
    required super.category,
    required super.id,
    required super.name,
    required super.mandatory,
    required super.ableToDeactivateMandatory,
    super.deactivateMandatory,
    super.mandatoryDeactivatedByRuleset,
    required this.value,
  });

  @override
  Map<String, dynamic> toJson() => {
        'ID': id,
        'Value': value,
        'DeactivateMandatory': deactivateMandatory,
      };

  @override
  Widget buildFieldWidget(BuildContext context, [Function(String)? onValueChange]) {
    return _InjuryMapFillableWidget(
      parent: this,
      onValueChange: onValueChange!,
    );
  }
}

class _InjuryMapFillableWidget extends StatefulWidget {
  final InjuryMapFieldFillable parent;
  final Function(String) onValueChange;

  const _InjuryMapFillableWidget({
    required this.parent,
    required this.onValueChange,
  });

  @override
  State<_InjuryMapFillableWidget> createState() => _InjuryMapFillableWidgetState();
}

class _InjuryMapFillableWidgetState extends State<_InjuryMapFillableWidget> {
  late List<_InjuryEntry> _entries;

  @override
  void initState() {
    super.initState();
    _entries = widget.parent.value.map((v) {
      try {
        return _InjuryEntry.fromJson(Map<String, dynamic>.from(jsonDecode(v)));
      } catch (_) {
        return null;
      }
    }).whereType<_InjuryEntry>().toList();

    WidgetsBinding.instance.addPostFrameCallback((_) => _notifyParent());
  }

  void _notifyParent() {
    widget.parent.value = _entries.map((e) => jsonEncode(e.toJson())).toList();
    widget.onValueChange(widget.parent.value.join('\u241EDELIM\u241E'));
  }

  void _deleteEntry(String id) {
    setState(() {
      _entries.removeWhere((e) => e.id == id);
      _notifyParent();
    });
  }

  Future<void> _showAddInjuryDialog(double x, double y, String view) async {
    final l10n = AppLocalizations.of(context)!;
    String text = '';
    String? imageBase64;

    final result = await showDialog<Map<String, dynamic>>(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setDlg) {
          final bottomInset = MediaQuery.of(ctx).viewInsets.bottom;

          final dialog = AlertDialog(
          title: Text(l10n.injuryMapAddInjury),
          content: SingleChildScrollView(
            child: Padding(
            padding: EdgeInsets.only(bottom: kIsWeb ? bottomInset : 0),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                TextFormField(
                  decoration: InputDecoration(
                    labelText: l10n.injuryMapDescriptionLabel,
                    border: const OutlineInputBorder(),
                  ),
                  onChanged: (v) => setDlg(() => text = v),
                  autofocus: true,
                ),
                const SizedBox(height: 12),
                if (imageBase64 == null) ...[
                  Row(
                    children: [
                      Expanded(
                        child: OutlinedButton.icon(
                          icon: const Icon(Icons.camera_alt, size: 18),
                          label: Text(l10n.injuryMapPickCamera, overflow: TextOverflow.ellipsis),
                          onPressed: () async {
                            final picked = await ImagePicker().pickImage(
                              source: ImageSource.camera,
                              maxWidth: 800,
                              maxHeight: 800,
                              imageQuality: 80,
                            );
                            if (picked != null) {
                              final bytes = await picked.readAsBytes();
                              final resized = _resizeToJpeg(bytes);
                              setDlg(() => imageBase64 =
                                  'data:image/jpeg;base64,${base64Encode(resized)}');
                            }
                          },
                        ),
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: OutlinedButton.icon(
                          icon: const Icon(Icons.photo_library, size: 18),
                          label: Text(l10n.injuryMapPickGallery, overflow: TextOverflow.ellipsis),
                          onPressed: () async {
                            final picked = await ImagePicker().pickImage(
                              source: ImageSource.gallery,
                              maxWidth: 800,
                              maxHeight: 800,
                              imageQuality: 80,
                            );
                            if (picked != null) {
                              final bytes = await picked.readAsBytes();
                              final resized = _resizeToJpeg(bytes);
                              setDlg(() => imageBase64 =
                                  'data:image/jpeg;base64,${base64Encode(resized)}');
                            }
                          },
                        ),
                      ),
                    ],
                  ),
                ] else ...[
                  Stack(
                    children: [
                      ClipRRect(
                        borderRadius: BorderRadius.circular(4),
                        child: Image.memory(
                          base64Decode(imageBase64!.split(',').last),
                          height: 100,
                          fit: BoxFit.cover,
                        ),
                      ),
                      Positioned(
                        top: 0,
                        right: 0,
                        child: GestureDetector(
                          onTap: () => setDlg(() => imageBase64 = null),
                          child: Container(
                            decoration: const BoxDecoration(
                              color: Colors.black54,
                              shape: BoxShape.circle,
                            ),
                            child: const Icon(Icons.close, color: Colors.white, size: 18),
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ],
            ),
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(ctx),
              child: Text(l10n.cancel),
            ),
            ElevatedButton(
              onPressed: text.trim().isNotEmpty
                  ? () => Navigator.pop(ctx, {'text': text.trim(), 'image': imageBase64})
                  : null,
              child: Text(l10n.confirm),
            ),
          ],
          );

          return kIsWeb
              ? MediaQuery(
                  data: MediaQuery.of(ctx).copyWith(viewInsets: EdgeInsets.zero),
                  child: dialog,
                )
              : dialog;
        },
      ),
    );

    if (result != null) {
      setState(() {
        _entries.add(_InjuryEntry(
          id: '${DateTime.now().microsecondsSinceEpoch}',
          x: x,
          y: y,
          view: view,
          text: result['text'] as String,
          image: result['image'] as String?,
        ));
        _notifyParent();
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;

    final fieldContent = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.only(bottom: 8),
          child: Text(
            l10n.injuryMapTapToAdd,
            style: Theme.of(context).textTheme.bodySmall?.copyWith(
                  color: Colors.blueGrey,
                  fontStyle: FontStyle.italic,
                ),
          ),
        ),

        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              child: Column(
                children: [
                  Text(l10n.injuryMapFrontView,
                      style: Theme.of(context)
                          .textTheme
                          .bodySmall
                          ?.copyWith(fontWeight: FontWeight.bold)),
                  const SizedBox(height: 4),
                  Container(
                    decoration: BoxDecoration(
                      border: Border.all(color: Colors.grey.shade300),
                      borderRadius: BorderRadius.circular(4),
                    ),
                    child: _BodyView(
                      view: 'front',
                      allEntries: _entries,
                      onTap: _showAddInjuryDialog,
                      onMarkerTap: (id) => _showDeleteConfirm(id),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                children: [
                  Text(l10n.injuryMapBackView,
                      style: Theme.of(context)
                          .textTheme
                          .bodySmall
                          ?.copyWith(fontWeight: FontWeight.bold)),
                  const SizedBox(height: 4),
                  Container(
                    decoration: BoxDecoration(
                      border: Border.all(color: Colors.grey.shade300),
                      borderRadius: BorderRadius.circular(4),
                    ),
                    child: _BodyView(
                      view: 'back',
                      allEntries: _entries,
                      onTap: _showAddInjuryDialog,
                      onMarkerTap: (id) => _showDeleteConfirm(id),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),

        const SizedBox(height: 12),

        if (_entries.isEmpty)
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 8),
            child: Text(
              l10n.injuryMapNoEntries,
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    color: Colors.blueGrey,
                    fontStyle: FontStyle.italic,
                  ),
            ),
          )
        else
          ..._entries.asMap().entries.map((indexed) {
            final i = indexed.key;
            final entry = indexed.value;
            final color = _kMarkerColors[i % _kMarkerColors.length];

            return Padding(
              padding: const EdgeInsets.symmetric(vertical: 3),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    width: 24,
                    height: 24,
                    decoration: BoxDecoration(
                      color: color,
                      shape: BoxShape.circle,
                    ),
                    child: Center(
                      child: Text(
                        '${i + 1}',
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 10,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(entry.text,
                            style: Theme.of(context).textTheme.bodyMedium),
                        if (entry.image != null) ...[
                          const SizedBox(height: 4),
                          ClipRRect(
                            borderRadius: BorderRadius.circular(4),
                            child: Image.memory(
                              base64Decode(entry.image!.split(',').last),
                              height: 70,
                              fit: BoxFit.cover,
                            ),
                          ),
                        ],
                      ],
                    ),
                  ),
                  IconButton(
                    icon: const Icon(Icons.delete,
                        color: Colors.deepOrangeAccent, size: 20),
                    padding: EdgeInsets.zero,
                    constraints: const BoxConstraints(),
                    tooltip: l10n.injuryMapDeleteTooltip,
                    onPressed: () => _deleteEntry(entry.id),
                  ),
                ],
              ),
            );
          }),
      ],
    );

    return widget.parent.buildBaseFieldWidget(context, fieldContent);
  }

  Future<void> _showDeleteConfirm(String id) async {
    final l10n = AppLocalizations.of(context)!;
    final idx = _entries.indexWhere((e) => e.id == id);
    if (idx < 0) return;

    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(l10n.injuryMapDeleteTooltip),
        content: Text(l10n.injuryMapDeleteConfirm),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: Text(l10n.cancel),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
                backgroundColor: Colors.deepOrangeAccent),
            onPressed: () => Navigator.pop(ctx, true),
            child: Text(l10n.injuryMapDeleteConfirmButton,
                style: const TextStyle(color: Colors.white)),
          ),
        ],
      ),
    );
    if (confirmed == true) _deleteEntry(id);
  }
}

class InjuryMapFieldReadable extends ReadableFieldWidget {
  final List<String> value;

  InjuryMapFieldReadable({
    required super.category,
    required super.id,
    required super.name,
    required super.mandatory,
    required super.deactivateMandatory,
    required super.mandatoryDeactivatedByRuleset,
    required this.value,
  });

  @override
  Widget buildFieldWidget(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;

    final entries = value.map((v) {
      try {
        return _InjuryEntry.fromJson(Map<String, dynamic>.from(jsonDecode(v)));
      } catch (_) {
        return null;
      }
    }).whereType<_InjuryEntry>().toList();

    if (entries.isEmpty) {
      return buildBaseFieldWidget(
        context,
        Text(
          l10n.injuryMapNoEntries,
          style: Theme.of(context)
              .textTheme
              .bodyMedium
              ?.copyWith(color: Colors.blueGrey, fontStyle: FontStyle.italic),
        ),
      );
    }

    final fieldContent = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              child: Column(
                children: [
                  Text(l10n.injuryMapFrontView,
                      style: Theme.of(context)
                          .textTheme
                          .bodySmall
                          ?.copyWith(fontWeight: FontWeight.bold)),
                  const SizedBox(height: 4),
                  Container(
                    decoration: BoxDecoration(
                      border: Border.all(color: Colors.grey.shade300),
                      borderRadius: BorderRadius.circular(4),
                    ),
                    child: _BodyView(view: 'front', allEntries: entries),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                children: [
                  Text(l10n.injuryMapBackView,
                      style: Theme.of(context)
                          .textTheme
                          .bodySmall
                          ?.copyWith(fontWeight: FontWeight.bold)),
                  const SizedBox(height: 4),
                  Container(
                    decoration: BoxDecoration(
                      border: Border.all(color: Colors.grey.shade300),
                      borderRadius: BorderRadius.circular(4),
                    ),
                    child: _BodyView(view: 'back', allEntries: entries),
                  ),
                ],
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),
        ...entries.asMap().entries.map((indexed) {
          final i = indexed.key;
          final entry = indexed.value;
          final color = _kMarkerColors[i % _kMarkerColors.length];

          return Padding(
            padding: const EdgeInsets.symmetric(vertical: 3),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  width: 24,
                  height: 24,
                  decoration: BoxDecoration(color: color, shape: BoxShape.circle),
                  child: Center(
                    child: Text(
                      '${i + 1}',
                      style: const TextStyle(
                          color: Colors.white,
                          fontSize: 10,
                          fontWeight: FontWeight.bold),
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(entry.text,
                          style: Theme.of(context).textTheme.bodyMedium),
                      if (entry.image != null) ...[
                        const SizedBox(height: 4),
                        ClipRRect(
                          borderRadius: BorderRadius.circular(4),
                          child: Image.memory(
                            base64Decode(entry.image!.split(',').last),
                            height: 70,
                            fit: BoxFit.cover,
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
              ],
            ),
          );
        }),
      ],
    );

    return buildBaseFieldWidget(context, fieldContent);
  }
}
