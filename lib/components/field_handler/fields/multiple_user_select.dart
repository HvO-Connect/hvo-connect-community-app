import 'package:app/components/user_group_loader.dart';
import 'package:flutter/material.dart';
import 'package:app/components/field_handler/widgets/protocol_template_field_widget.dart';
import 'package:flutter_gen/gen_l10n/app_localizations.dart';
import 'package:app/components/base_dialog.dart';
import 'package:app/components/field_handler/widgets/fillable_field_widget.dart';

class MultipleUserSelectFieldTemplate extends TemplateField {
  MultipleUserSelectFieldTemplate({
    required super.name,
    required super.id,
    super.mandatory,
    super.ableToDeactivateMandatory,
  }) : super(type: 'MultipleUser');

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
        const SizedBox(height: 8),
        Text(
          AppLocalizations.of(context)!.protocolTemplateMultipleUserSelectInfoMessage,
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


class MultipleUserSelectFillable extends FillableFieldWidget {
  List<String> value = [];

  MultipleUserSelectFillable({
    required super.category,
    required super.id,
    required super.name,
    required super.mandatory,
    required super.ableToDeactivateMandatory,
    super.deactivateMandatory,
    required this.value,
  });

  @override
  Map<String, dynamic> toJson() {
    return {
      'ID': id,
      'SelectedUsers': value,
      'DeactivateMandatory': deactivateMandatory,
    };
  }

  @override
  Widget buildFieldWidget(BuildContext context, [Function(String)? onValueChange]) {
    return StatefulBuilder(
      builder: (context, setState) {
        void toggleUserSelection(String fullName) {
          setState(() {
            if (value.contains(fullName)) {
              value.remove(fullName);
            } else {
              value.add(fullName);
            }
            onValueChange!(value.join("\u241EDELIM\u241E"));
          });
        }

        void clearSelections() {
          setState(() {
            value.clear();
            onValueChange!('');
          });
        }

        final fieldContent = Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              value.isEmpty
                  ? AppLocalizations.of(context)!.protocolFillableFieldPlaceholder
                  : value.join(', '),
              style: Theme.of(context).textTheme.bodyLarge,
              softWrap: true,
              overflow: TextOverflow.visible,
            ),
            const SizedBox(height: 8),
            Wrap(
              spacing: 12,
              runSpacing: 8,
              alignment: WrapAlignment.spaceBetween,
              children: [
                ElevatedButton(
                  onPressed: () async {
                    await showDialog(
                      context: context,
                      builder: (BuildContext context) {
                        return FutureBuilder<List<Map<String, String>>>(
                          future: UserGroupLoader().fetchUsers(),
                          builder: (context, snapshot) {
                            if (snapshot.connectionState == ConnectionState.waiting) {
                              return const Center(
                                child: CircularProgressIndicator(),
                              );
                            } else if (snapshot.hasError || !snapshot.hasData || snapshot.data!.isEmpty) {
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
                                onSave: () => Navigator.of(context).pop(),
                              );
                            } else {
                              final users = snapshot.data!;
                              return StatefulBuilder(
                                builder: (dialogContext, setDialogState) {
                                  return BaseDialog(
                                    title: AppLocalizations.of(context)!.protocolFillableFieldSingleUserDialogTitle,
                                    content: users.map((user) {
                                      final isSelected = value.contains(user['username']!);
                                      return ListTile(
                                        leading: Icon(
                                          isSelected ? Icons.check_box : Icons.check_box_outline_blank,
                                          color: isSelected ? Colors.blueGrey : null,
                                        ),
                                        title: Text(user['username']!),
                                        onTap: () {
                                          setDialogState(() {
                                            toggleUserSelection(user['username']!);
                                          });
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
                                    onSave: () => Navigator.of(context).pop(),
                                  );
                                },
                              );
                            }
                          },
                        );
                      },
                    );
                  },
                  child: Text(AppLocalizations.of(context)!.protocolFillableEmployeeSetButton),
                ),
                ElevatedButton(
                  onPressed: clearSelections,
                  child: Text(AppLocalizations.of(context)!.protocolFillableFieldClearSelection),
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
