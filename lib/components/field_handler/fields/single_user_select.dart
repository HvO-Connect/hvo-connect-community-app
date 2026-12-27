import 'package:flutter/material.dart';
import 'package:app/components/field_handler/widgets/protocol_template_field_widget.dart';
import 'package:app/src/secure_store.dart';
import 'package:app/l10n/gen/app_localizations.dart';
import 'package:app/components/field_handler/widgets/fillable_field_widget.dart';
import 'package:app/components/base_dialog.dart';
import 'package:app/components/user_group_loader.dart';

class SingleUserSelectFieldTemplate extends TemplateField {
  SingleUserSelectFieldTemplate({
    required super.name,
    required super.id,
    super.mandatory,
    super.ableToDeactivateMandatory,
  }) : super(type: 'SingleUser');

  @override
  Map<String, dynamic> toJson() {
    return {
      'ID': id,
      'Name': name,
      'Type': type,
      'Mandatory': mandatory,
      'AbleToDeactivateMandatory': ableToDeactivateMandatory,
    };
  }

  @override
  Widget buildExtraFields(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          AppLocalizations.of(context)!.protocolTemplateSingleUserSelectInfoMessage,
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

class SingleUserSelectFillable extends FillableFieldWidget {
  String value;
  final TextEditingController customTextController = TextEditingController();
  final List<String> customEntries = [];

  SingleUserSelectFillable({
    required super.category,
    required super.id,
    required super.name,
    required super.mandatory,
    required super.ableToDeactivateMandatory,
    super.deactivateMandatory,
    super.mandatoryDeactivatedByRuleset,
    this.value = "",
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
    return StatefulBuilder(
      builder: (context, setState) {
        void selectUser(String fullName) {
          setState(() {
            value = fullName == AppLocalizations.of(context)!.protocolFillableFieldClearSelection ? '' : fullName;
            onValueChange!(value);
          });
        }

        void clearSelections() {
          setState(() {
            value = '';
            onValueChange!(value);
          });
        }

        Future<void> openUserDialog() async {
          final authProviderId = await SecureStore.read(key: "authProviderId");
          if (!context.mounted) return;

          await showDialog(
            context: context,
            builder: (BuildContext context) {
              return FutureBuilder<List<Map<String, String>>>(
                future: UserGroupLoader().fetchUsers(),
                builder: (context, snapshot) {
                  if (snapshot.connectionState ==
                      ConnectionState.waiting) {
                    return const Center(
                      child: CircularProgressIndicator(),
                    );
                  } else if (snapshot.hasError ||
                      !snapshot.hasData ||
                      snapshot.data!.isEmpty) {
                    return BaseDialog(
                      title: AppLocalizations.of(context)!.protocolFillableFieldSingleUserDialogTitle,
                      content: [
                        Padding(
                          padding: const EdgeInsets.all(16.0),
                          child: Text(
                            AppLocalizations.of(context)!.protocolFillableFieldNoUsersAvailableOrError,
                            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                              fontStyle: FontStyle.italic,
                              color: Colors.blueGrey,
                            ),
                            textAlign: TextAlign.center,
                          ),
                        ),
                      ],
                      onClose: () => Navigator.of(context).pop(),
                    );
                  } else {
                    final fetched = snapshot.data!;
                    final merged = List<Map<String, String>>.from(fetched);
                    for (final c in customEntries) {
                      if (!merged.any((u) => (u['username'] ?? '') == c)) {
                        merged.add({'username': c});
                      }
                    }
                    merged.sort((a, b) => (a['username'] ?? '').toLowerCase().compareTo(
                      (b['username'] ?? '').toLowerCase(),
                    ));

                    return BaseDialog(
                      title: AppLocalizations.of(context)!.protocolFillableFieldSingleUserDialogTitle,
                      message: AppLocalizations.of(context)!.protocolFillableFieldSingleUserDialogHiOrgInfoMessage,
                      authProviderId: authProviderId,
                      content: merged.map((user) {
                        return ListTile(
                          leading: const Icon(Icons.person),
                          title: Text(user['username']!),
                          onTap: () {
                            selectUser(user['username']!);
                            Navigator.of(context).pop();
                          },
                        );
                      }).toList(),
                      enableSearch: true,
                      searchCriteria: (widget, query) {
                        if (widget is ListTile && widget.title != null) {
                          final userTitle = (widget.title as Text).data ?? '';
                          return userTitle.toLowerCase().contains(query.toLowerCase());
                        }
                        return false;
                      },
                      onClose: () => Navigator.of(context).pop(),
                    );
                  }
                },
              );
            },
          );
        }

        final fieldContent = Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (value.isEmpty)
              Text(
                AppLocalizations.of(context)!.protocolFillableFieldPlaceholder,
                style: Theme.of(context).textTheme.bodyLarge,
              )
            else
              Wrap(
                spacing: 8,
                crossAxisAlignment: WrapCrossAlignment.center,
                children: [
                  Chip(
                    avatar: CircleAvatar(
                      child: Text(value[0].toUpperCase()),
                    ),
                    label: Text(value),
                    onDeleted: clearSelections,
                  ),
                  TextButton(
                    onPressed: openUserDialog,
                    child: Text(AppLocalizations.of(context)!.changeSelectedUserFromSystem),
                  ),
                ],
              ),
            const SizedBox(height: 8),
            Wrap(
              spacing: 12,
              runSpacing: 8,
              alignment: WrapAlignment.spaceBetween,
              children: [
                if (value.isEmpty)
                  ElevatedButton(
                    onPressed: openUserDialog,
                    child: Text(AppLocalizations.of(context)!.protocolFillableEmployeeSetButton),
                  ),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const SizedBox(height: 8),
                    TextField(
                      controller: customTextController,
                      decoration: InputDecoration(
                        labelText: AppLocalizations.of(context)!.protocolFillableFieldSingleSelectCustomInput,
                        border: const OutlineInputBorder(),
                      ),
                      onSubmitted: (text) {
                        final custom = text.trim();
                        if (custom.isNotEmpty) {
                          setState(() {
                            value = custom;
                            if (!customEntries.contains(custom)) customEntries.add(custom);
                            onValueChange?.call(value);
                            customTextController.clear();
                          });
                        }
                      },
                    ),
                    const SizedBox(height: 8),
                    ElevatedButton(
                      onPressed: () {
                        final custom = customTextController.text.trim();
                        if (custom.isNotEmpty) {
                          setState(() {
                            value = custom;
                            if (!customEntries.contains(custom)) customEntries.add(custom);
                            onValueChange?.call(value);
                            customTextController.clear();
                          });
                        }
                      },
                      child: Text(AppLocalizations.of(context)!.protocolFillableFieldMultiSelectAddCustom),
                    ),
                  ],
                ),
              ],
            ),
          ],
        );

        return buildBaseFieldWidget(context, fieldContent);
      },
    );
  }
}
