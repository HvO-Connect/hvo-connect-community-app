import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:app/components/time/local_date_time.dart';
import 'package:app/components/app_time_picker.dart';
import 'package:app/components/base_dialog.dart';
import 'package:app/components/base_confirmation_dialog.dart';
import 'package:app/components/user_group_loader.dart';
import 'package:app/l10n/gen/app_localizations.dart';
import 'package:app/components/field_handler/widgets/fillable_field_widget.dart';
import 'package:app/components/field_handler/widgets/protocol_template_field_widget.dart';
import 'package:app/components/field_handler/widgets/readable_field_widget.dart';

class HelperHourEntry {
  String userId;
  String userName;
  String start;
  String end;

  HelperHourEntry({
    this.userId = '',
    this.userName = '',
    this.start = '',
    this.end = '',
  });

  bool get isEmpty => userId.isEmpty && userName.isEmpty && start.isEmpty && end.isEmpty;
  bool get isComplete => userName.isNotEmpty && start.isNotEmpty && end.isNotEmpty;

  factory HelperHourEntry.fromJsonString(String raw) {
    try {
      final decoded = jsonDecode(raw);
      if (decoded is Map<String, dynamic>) {
        return HelperHourEntry(
          userId: (decoded['UserId'] ?? '').toString().trim(),
          userName: (decoded['UserName'] ?? '').toString().trim(),
          start: (decoded['Start'] ?? '').toString().trim(),
          end: (decoded['End'] ?? '').toString().trim(),
        );
      }
    } catch (_) {}
    return HelperHourEntry();
  }

  // Local time without a zone, e.g. "2026-02-07T14:32:00.000".
  static String localIsoFrom(DateTime date, TimeOfDay time) {
    return LocalDateTimeCodec.encodeDateTime(DateTime(date.year, date.month, date.day, time.hour, time.minute));
  }

  // Converts old values with a zone to local time without a zone.
  static String toLocalIso(String iso) {
    final parsed = DateTime.tryParse(iso);
    if (parsed == null || !parsed.isUtc) return iso;
    final local = LocalDateTimeCodec.decodeDateTime(iso);
    return local == null ? iso : LocalDateTimeCodec.encodeDateTime(local);
  }

  String toJsonString() {
    final map = <String, dynamic>{
      'UserName': userName,
      'Start': start,
      'End': end,
    };
    if (userId.isNotEmpty) map['UserId'] = userId;
    return jsonEncode(map);
  }
}

class MultipleHelperHoursFieldTemplate extends TemplateField {
  MultipleHelperHoursFieldTemplate({
    required super.name,
    required super.id,
    super.mandatory,
    super.ableToDeactivateMandatory,
  }) : super(type: 'MultipleHelperHours');

  @override
  Map<String, dynamic> toJson() {
    return {
      'ID': id,
      'Name': name,
      'Type': type,
      'Mandatory': mandatory,
      'AbleToDeactivateMandatory': ableToDeactivateMandatory,
      'Options': const [],
    };
  }

  @override
  Widget buildExtraFields(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          AppLocalizations.of(context)!.protocolTemplateFieldMultipleHelperHoursInfo,
          style: Theme.of(context).textTheme.bodyMedium?.copyWith(
            color: Colors.blueGrey,
            fontStyle: FontStyle.italic,
          ),
          textAlign: TextAlign.center,
        ),
      ],
    );
  }
}

class MultipleHelperHoursFieldFillable extends FillableFieldWidget {
  List<String> value;

  MultipleHelperHoursFieldFillable({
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
  Map<String, dynamic> toJson() {
    return {
      'ID': id,
      'Value': value,
      'DeactivateMandatory': deactivateMandatory,
    };
  }

  @override
  Widget buildFieldWidget(BuildContext context, [Function(String)? onValueChange]) {
    return MultipleHelperHoursFieldFillableWidget(
      parent: this,
      onValueChange: onValueChange!,
    );
  }
}

class _HelperPersonPickerResult {
  final String name;
  final String? userId;
  const _HelperPersonPickerResult({required this.name, this.userId});
}

Future<_HelperPersonPickerResult?> _showHelperPersonPickerDialog(BuildContext context) {
  final freeTextController = TextEditingController();
  final l10n = AppLocalizations.of(context)!;

  return showDialog<_HelperPersonPickerResult>(
    context: context,
    builder: (dialogContext) {
      return FutureBuilder<List<Map<String, String>>>(
        future: UserGroupLoader().fetchUsers(),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }

          final users = snapshot.data ?? [];

          final freeTextRow = Padding(
            padding: const EdgeInsets.only(top: 8),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Divider(),
                const SizedBox(height: 8),
                Text(
                  l10n.vehicleTripPersonPickerFreeTextLabel,
                  style: Theme.of(dialogContext).textTheme.labelLarge,
                ),
                const SizedBox(height: 8),
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(
                      child: TextField(
                        controller: freeTextController,
                        decoration: const InputDecoration(border: OutlineInputBorder()),
                      ),
                    ),
                    const SizedBox(width: 8),
                    ElevatedButton(
                      onPressed: () {
                        final name = freeTextController.text.trim();
                        if (name.isEmpty) return;
                        Navigator.of(dialogContext).pop(_HelperPersonPickerResult(name: name));
                      },
                      child: Text(l10n.vehicleTripUseFreeTextNameButton),
                    ),
                  ],
                ),
              ],
            ),
          );

          return BaseDialog(
            title: l10n.helperHoursSelectPersonDialogTitle,
            content: <Widget>[
              Padding(
                padding: const EdgeInsets.only(bottom: 8),
                child: Text(
                  l10n.vehicleTripPersonPickerInfo,
                  style: Theme.of(dialogContext).textTheme.bodyMedium?.copyWith(
                    color: Colors.blueGrey,
                    fontStyle: FontStyle.italic,
                  ),
                  textAlign: TextAlign.center,
                ),
              ),
              ...users.map((user) {
                final username = user['username'] ?? '';
                return ListTile(
                  leading: const Icon(Icons.person),
                  title: Text(username),
                  onTap: () => Navigator.of(dialogContext).pop(
                    _HelperPersonPickerResult(name: username, userId: user['id']),
                  ),
                );
              }),
              freeTextRow,
            ],
            enableSearch: users.isNotEmpty,
            searchCriteria: (widget, query) {
              if (widget is ListTile && widget.title != null) {
                final userTitle = (widget.title as Text).data ?? '';
                return userTitle.toLowerCase().contains(query.toLowerCase());
              }
              return true;
            },
            onClose: () => Navigator.of(dialogContext).pop(),
          );
        },
      );
    },
  );
}

class MultipleHelperHoursFieldFillableWidget extends StatefulWidget {
  final MultipleHelperHoursFieldFillable parent;
  final Function(String) onValueChange;

  const MultipleHelperHoursFieldFillableWidget({
    super.key,
    required this.parent,
    required this.onValueChange,
  });

  @override
  State<MultipleHelperHoursFieldFillableWidget> createState() => _MultipleHelperHoursFieldFillableWidgetState();
}

class _MultipleHelperHoursFieldFillableWidgetState extends State<MultipleHelperHoursFieldFillableWidget> {
  static const String _delimiter = "\u241EDELIM\u241E";
  late List<HelperHourEntry> _entries;

  @override
  void initState() {
    super.initState();
    _entries = widget.parent.value.map(HelperHourEntry.fromJsonString).toList();

    WidgetsBinding.instance.addPostFrameCallback((_) {
      widget.onValueChange(widget.parent.value.join(_delimiter));
    });
  }

  void _updateParentFromEntries() {
    widget.parent.value
      ..clear()
      ..addAll(_entries.map((e) => e.toJsonString()));
    widget.onValueChange(widget.parent.value.join(_delimiter));
    setState(() {});
  }

  // An empty row is not added, and clearing an entry removes it.
  Future<void> _openEditDialog(BuildContext context, {int? index}) async {
    final l10n = AppLocalizations.of(context)!;
    final existing = (index != null && index >= 0 && index < _entries.length) ? _entries[index] : HelperHourEntry();

    String userId = existing.userId;
    String userName = existing.userName;
    String start = existing.start;
    String end = existing.end;
    String? errorMessage;

    await showDialog(
      context: context,
      builder: (ctx) {
        return StatefulBuilder(
          builder: (dialogContext, setDialogState) {
            String formatDateTime(String iso) {
              if (iso.isEmpty) return l10n.protocolFillableFieldDateTimePlaceholder;
              final parsed = LocalDateTimeCodec.decodeDateTime(iso);
              if (parsed == null) return l10n.protocolFillableFieldDateTimePlaceholder;
              return LocalDateTimeCodec.formatDateTime(parsed);
            }

            Future<void> pickDateTime({required bool isEnd}) async {
              final currentIso = isEnd ? end : start;
              final initialDateTime = currentIso.isNotEmpty
                  ? (LocalDateTimeCodec.decodeDateTime(currentIso) ?? DateTime.now())
                  : DateTime.now();

              final selectedDate = await showDatePicker(
                context: dialogContext,
                initialDate: initialDateTime,
                firstDate: DateTime(2000),
                lastDate: DateTime(2100),
              );
              if (selectedDate == null) return;

              if (!dialogContext.mounted) return;
              final selectedTime = await showAppTimePicker(
                dialogContext,
                initialTime: TimeOfDay.fromDateTime(initialDateTime),
              );
              if (selectedTime == null) return;

              final combined = HelperHourEntry.localIsoFrom(selectedDate, selectedTime);

              setDialogState(() {
                if (isEnd) {
                  end = combined;
                } else {
                  start = combined;
                }
                errorMessage = null;
              });
            }

            Future<void> pickPerson() async {
              final result = await _showHelperPersonPickerDialog(dialogContext);
              if (result == null) return;
              setDialogState(() {
                userName = result.name;
                userId = result.userId ?? '';
                errorMessage = null;
              });
            }

            return BaseDialog(
              title: l10n.helperHoursEntryDialogTitle,
              content: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(l10n.helperHoursHelperNameLabel, style: Theme.of(dialogContext).textTheme.labelLarge),
                  const SizedBox(height: 6),
                  if (userName.isEmpty)
                    Align(
                      alignment: Alignment.centerLeft,
                      child: OutlinedButton.icon(
                        icon: const Icon(Icons.person_add),
                        label: Text(l10n.helperHoursSelectPersonButton),
                        onPressed: pickPerson,
                      ),
                    )
                  else
                    Wrap(
                      spacing: 8,
                      crossAxisAlignment: WrapCrossAlignment.center,
                      children: [
                        Chip(
                          avatar: CircleAvatar(
                            child: Text(userName[0].toUpperCase()),
                          ),
                          label: Text(userName),
                          onDeleted: () => setDialogState(() {
                            userName = '';
                            userId = '';
                          }),
                        ),
                        TextButton(
                          onPressed: pickPerson,
                          child: Text(l10n.changeSelectedUserFromSystem),
                        ),
                      ],
                    ),
                  const SizedBox(height: 16),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Expanded(
                        child: Text('${l10n.helperHoursStartLabel}: ${formatDateTime(start)}'),
                      ),
                      const SizedBox(width: 6),
                      ElevatedButton(
                        onPressed: () => pickDateTime(isEnd: false),
                        child: Text(l10n.protocolFillableFieldDateTimeSetButton),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Expanded(
                        child: Text('${l10n.helperHoursEndLabel}: ${formatDateTime(end)}'),
                      ),
                      const SizedBox(width: 6),
                      ElevatedButton(
                        onPressed: () => pickDateTime(isEnd: true),
                        child: Text(l10n.protocolFillableFieldDateTimeSetButton),
                      ),
                    ],
                  ),
                  if (errorMessage != null)
                    Padding(
                      padding: const EdgeInsets.only(top: 12),
                      child: Text(errorMessage!, style: const TextStyle(color: Colors.red)),
                    ),
                ],
              ),
              onClose: () => Navigator.of(ctx).pop(),
              onSave: () {
                final trimmedName = userName.trim();
                final entryIsEmpty = trimmedName.isEmpty && start.isEmpty && end.isEmpty;

                if (entryIsEmpty) {
                  if (index != null && index >= 0 && index < _entries.length) {
                    _entries.removeAt(index);
                    _updateParentFromEntries();
                  }
                  Navigator.of(ctx).pop();
                  return;
                }

                if (trimmedName.isEmpty || start.isEmpty || end.isEmpty) {
                  setDialogState(() => errorMessage = l10n.helperHoursIncompleteEntryError);
                  return;
                }

                final startDate = LocalDateTimeCodec.decodeDateTime(start);
                final endDate = LocalDateTimeCodec.decodeDateTime(end);
                if (startDate != null && endDate != null && endDate.isBefore(startDate)) {
                  setDialogState(() => errorMessage = l10n.helperHoursEndBeforeStartError);
                  return;
                }

                final newEntry = HelperHourEntry(
                  userId: userId,
                  userName: trimmedName,
                  start: HelperHourEntry.toLocalIso(start),
                  end: HelperHourEntry.toLocalIso(end),
                );

                if (index != null && index >= 0 && index < _entries.length) {
                  _entries[index] = newEntry;
                } else {
                  _entries.add(newEntry);
                }

                _updateParentFromEntries();
                Navigator.of(ctx).pop();
              },
            );
          },
        );
      },
    );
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
            if (index >= 0 && index < _entries.length) {
              _entries.removeAt(index);
            }
            _updateParentFromEntries();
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

    String formatRange(HelperHourEntry entry) {
      final start = LocalDateTimeCodec.decodeDateTime(entry.start);
      final end = LocalDateTimeCodec.decodeDateTime(entry.end);
      if (start == null || end == null) return '';
      return '${LocalDateTimeCodec.formatDateTime(start)} - ${LocalDateTimeCodec.formatDateTime(end)}';
    }

    final List<Widget> children = [];

    for (var i = 0; i < _entries.length; i++) {
      final entry = _entries[i];
      final incomplete = widget.parent.mandatory && !entry.isComplete;

      children.add(
        Card(
          color: incomplete && !widget.parent.deactivateMandatory ? Colors.red.shade50 : Colors.blue.shade100,
          child: ListTile(
            textColor: Colors.black,
            title: Text(entry.userName.isNotEmpty ? entry.userName : l10n.helperHoursHelperNameLabel),
            subtitle: Text(formatRange(entry)),
            onTap: () async {
              await _openEditDialog(context, index: i);
            },
            trailing: IconButton(
              icon: const Icon(Icons.delete, color: Colors.deepOrangeAccent),
              onPressed: () async {
                await _confirmDelete(context, i);
              },
            ),
          ),
        ),
      );
    }

    final addButton = InkWell(
      onTap: () async {
        await _openEditDialog(context);
      },
      child: Container(
        constraints: const BoxConstraints(minHeight: 50),
        decoration: BoxDecoration(
          border: Border.all(color: Colors.blueGrey.shade200),
          borderRadius: BorderRadius.circular(8),
        ),
        child: const Center(
          child: Icon(Icons.add, size: 36, color: Colors.blueGrey),
        ),
      ),
    );

    children.add(const SizedBox(height: 8));
    children.add(addButton);

    final fieldContent = Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: children,
    );

    return widget.parent.buildBaseFieldWidget(context, fieldContent);
  }
}

class MultipleHelperHoursFieldReadable extends ReadableFieldWidget {
  final List<String> value;

  MultipleHelperHoursFieldReadable({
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

    final cards = value.map((raw) {
      final entry = HelperHourEntry.fromJsonString(raw);
      if (!entry.isComplete) return const SizedBox.shrink();

      final start = LocalDateTimeCodec.decodeDateTime(entry.start);
      final end = LocalDateTimeCodec.decodeDateTime(entry.end);
      final range = (start != null && end != null)
          ? '${LocalDateTimeCodec.formatDateTime(start)} - ${LocalDateTimeCodec.formatDateTime(end)}'
          : '';

      return Card(
        color: Colors.blueGrey.shade100,
        child: Padding(
          padding: const EdgeInsets.all(8.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                entry.userName,
                style: Theme.of(context).textTheme.titleMedium?.copyWith(color: Colors.black),
              ),
              if (range.isNotEmpty) ...[
                const SizedBox(height: 6),
                Text(range, style: Theme.of(context).textTheme.bodyMedium?.copyWith(color: Colors.black)),
              ],
            ],
          ),
        ),
      );
    }).toList();

    final content = Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: cards,
    );

    return buildBaseFieldWidget(context, content);
  }
}
