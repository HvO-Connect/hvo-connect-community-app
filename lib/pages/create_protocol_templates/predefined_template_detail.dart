import 'package:flutter/material.dart';
import 'package:app/components/base_dialog.dart';
import 'package:app/components/dialog_helper.dart';
import 'package:app/components/field_handler/field_type_icon_handler.dart';
import 'package:app/components/notification_bar.dart';
import 'package:app/components/notifier/user_manager_notifier.dart';
import 'package:app/components/orange_info_banner.dart';
import 'package:app/components/permissions_and_groups.dart';
import 'package:app/components/role_widget.dart';
import 'package:app/components/saver/protocol_template_creation_related/backend_template_saver.dart';
import 'package:app/components/saver/protocol_template_creation_related/local_template_saver.dart';
import 'package:app/l10n/gen/app_localizations.dart';
import 'package:app/pages/create_protocol_templates/edit_protocol_templates.dart';
import 'package:app/src/role-checker/group.dart';
import 'package:app/src/role-checker/permission_table.dart';

class PredefinedTemplateDetailPage extends StatefulWidget {
  final Map<String, dynamic> item;
  const PredefinedTemplateDetailPage({super.key, required this.item});

  @override
  State<PredefinedTemplateDetailPage> createState() => _PredefinedTemplateDetailPageState();
}

class _PredefinedTemplateDetailPageState extends State<PredefinedTemplateDetailPage> {
  final BackendTemplateSaver backendSaver = BackendTemplateSaver();
  final LocalTemplateSaver localSaver = LocalTemplateSaver();

  late final Map<String, dynamic> templateModel;
  bool isSubmitting = false;

  @override
  void initState() {
    super.initState();
    templateModel = Map<String, dynamic>.from(widget.item['templateModel'] ?? {});
  }

  Future<void> _openImportDialog() async {
    Map<String, dynamic> formState = {
      'Name': templateModel['Name'] ?? '',
      'Description': templateModel['Description'] ?? '',
      'GroupIds': <String>[],
    };

    await showUnfocusingDialog(
      context: context,
      builder: (context) {
        return BaseDialog(
          title: AppLocalizations.of(context)!.importPredefinedTemplateDialogTitle,
          content: _ImportGroupSelector(
            initialName: formState['Name'] as String,
            initialDescription: formState['Description'] as String,
            onChanged: (updated) => formState = updated,
          ),
          enableSearch: false,
          saveButtonText: AppLocalizations.of(context)!.useThisTemplateButton,
          onSave: () async {
            final groupIds = List<String>.from(formState['GroupIds'] as List? ?? []);
            if (groupIds.isEmpty) {
              ErrorNotification(
                AppLocalizations.of(context)!.templateMustHaveAtLeastOneGroup,
                Icons.error_outline,
              ).show(context);
              return;
            }
            Navigator.pop(context);
            await _submitImport(
              name: (formState['Name'] as String? ?? '').trim(),
              description: (formState['Description'] as String? ?? '').trim(),
              groupIds: groupIds,
            );
          },
          onClose: () => Navigator.pop(context),
        );
      },
    );
  }

  Future<void> _submitImport({
    required String name,
    required String description,
    required List<String> groupIds,
  }) async {
    if (!mounted) return;
    setState(() {
      isSubmitting = true;
    });

    final newTemplateModel = {
      "Name": name.isEmpty ? (templateModel['Name'] ?? '') : name,
      "Description": description,
      "Language": templateModel['Language'] ?? 'en',
      "ApprovalProcess": templateModel['ApprovalProcess'] ?? false,
      "NameFieldOfProtocol": templateModel['NameFieldOfProtocol'] ?? [],
      "GroupIds": groupIds,
      "Actions": templateModel['Actions'] ?? [],
      "Schema": templateModel['Schema'] ?? [],
      "IsPredefined": true,
      "EditInExpertMode": false,
      "Predefined": templateModel['Predefined'] ??
          {
            "Id": widget.item['id'],
            "Version": widget.item['version'],
          },
    };

    try {
      final newTemplateId = await backendSaver.createAndSaveTemplate(context, newTemplateModel);
      await localSaver.saveTemplateInitialLocally(newTemplateModel, newTemplateId);

      if (!mounted) return;
      SuccessNotification(
        AppLocalizations.of(context)!.templateImportedSuccessfully,
        Icons.check_circle,
      ).show(context);

      await Navigator.push(
        context,
        MaterialPageRoute(builder: (context) => EditProtocolTemplatesPage(templateId: newTemplateId)),
      );

      if (!mounted) return;
      Navigator.pop(context, true);
    } catch (e) {
      if (!mounted) return;
      ErrorNotification(
        AppLocalizations.of(context)!.errorImportingPredefinedTemplate,
        Icons.error_outline,
      ).show(context);
    } finally {
      if (mounted) {
        setState(() {
          isSubmitting = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final schema = (templateModel['Schema'] as List? ?? []);

    return RoleWidget(
      requiredPermission: [Permission.writeTemplates],
      child: Scaffold(
        appBar: AppBar(
          title: Text(
            AppLocalizations.of(context)!.predefinedTemplateDetailTitle,
            style: Theme.of(context).textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.bold),
          ),
        ),
        body: Padding(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                templateModel['Name'] ?? AppLocalizations.of(context)!.unnamedTemplateTag,
                style: Theme.of(context).textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.bold),
              ),
              if ((templateModel['Description'] as String?)?.isNotEmpty == true) ...[
                const SizedBox(height: 8),
                Text(
                  templateModel['Description'],
                  style: Theme.of(context).textTheme.bodyMedium,
                ),
              ],
              const SizedBox(height: 8),
              OrangeInfoBanner(
                child: Row(
                  children: [
                    Icon(Icons.bookmark_outline, size: 18, color: Colors.orange.shade700),
                    const SizedBox(width: 6),
                    Flexible(
                      child: Text(
                        widget.item['version'] != null
                            ? AppLocalizations.of(context)!.predefinedTemplateBadgeShort('${widget.item['version']}')
                            : AppLocalizations.of(context)!.predefinedTemplateGenericBadge,
                        style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                          color: Colors.orange.shade700,
                          fontWeight: FontWeight.w600,
                        ),
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 16),
              Text(
                AppLocalizations.of(context)!.protocolTemplateCategories,
                style: Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 8),
              Expanded(
                child: schema.isEmpty
                    ? Center(
                        child: Text(
                          AppLocalizations.of(context)!.noSchemaCategoriesMessage,
                          style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                            color: Colors.blueGrey,
                            fontStyle: FontStyle.italic,
                          ),
                        ),
                      )
                    : ListView.builder(
                        itemCount: schema.length,
                        itemBuilder: (context, index) {
                          final category = Map<String, dynamic>.from(schema[index] as Map);
                          final elements = (category['Elements'] as List? ?? []);

                          return Card(
                            margin: const EdgeInsets.only(bottom: 8),
                            child: ExpansionTile(
                              title: Text(category['Name'] ?? ''),
                              subtitle: Text('${AppLocalizations.of(context)!.fieldCount}: ${elements.length}'),
                              children: elements.map((elementRaw) {
                                final element = Map<String, dynamic>.from(elementRaw as Map);
                                final mandatory = element['Mandatory'] == true;
                                return ListTile(
                                  leading: FieldTypeIcon.getIconForFieldType(element['Type'] ?? ''),
                                  title: Text(element['Name'] ?? ''),
                                  trailing: mandatory
                                      ? Chip(
                                          label: Text(AppLocalizations.of(context)!.mandatory),
                                          visualDensity: VisualDensity.compact,
                                        )
                                      : null,
                                );
                              }).toList(),
                            ),
                          );
                        },
                      ),
              ),
              const SizedBox(height: 12),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton.icon(
                  style: ElevatedButton.styleFrom(backgroundColor: Colors.green),
                  icon: isSubmitting
                      ? const SizedBox(
                          width: 18,
                          height: 18,
                          child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white),
                        )
                      : const Icon(Icons.download_done),
                  label: Text(AppLocalizations.of(context)!.useThisTemplateButton),
                  onPressed: isSubmitting ? null : _openImportDialog,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _ImportGroupSelector extends StatefulWidget {
  final String initialName;
  final String initialDescription;
  final ValueChanged<Map<String, dynamic>> onChanged;

  const _ImportGroupSelector({
    required this.initialName,
    required this.initialDescription,
    required this.onChanged,
  });

  @override
  State<_ImportGroupSelector> createState() => _ImportGroupSelectorState();
}

class _ImportGroupSelectorState extends State<_ImportGroupSelector> {
  final PermissionAndGroupHandler permissionAndGroupHandler = PermissionAndGroupHandler();
  late final TextEditingController nameController;
  late final TextEditingController descriptionController;
  List<Group> groups = [];
  final Set<String> selectedGroupIds = {};
  bool isLoadingGroups = true;

  @override
  void initState() {
    super.initState();
    nameController = TextEditingController(text: widget.initialName)..addListener(_notifyChange);
    descriptionController = TextEditingController(text: widget.initialDescription)..addListener(_notifyChange);
    _loadGroups();
  }

  @override
  void dispose() {
    nameController.dispose();
    descriptionController.dispose();
    super.dispose();
  }

  Future<void> _loadGroups() async {
    try {
      final fetched = await permissionAndGroupHandler.getGroupsWithHierarchyAndWriteTemplates();
      if (!mounted) return;
      setState(() {
        groups = onlyOwnWritableGroups(fetched);
      });
    } catch (e) {
      // The group list stays empty and the dialog shows an error.
    } finally {
      if (mounted) {
        setState(() {
          isLoadingGroups = false;
        });
      }
    }
  }

  List<Group> onlyOwnWritableGroups(List<Group> fetched) {
    final user = UserManager().currentUser;
    if (user == null) return fetched;

    final hasGlobalWrite = user.applicationPermissions['global']?.contains(Permission.writeTemplates) ?? false;
    return fetched.where((g) {
      final groupPermissions = user.groupPermissions[g.id];
      return groupPermissions != null &&
          (hasGlobalWrite || groupPermissions.contains(Permission.writeTemplates));
    }).toList();
  }

  void _notifyChange() {
    widget.onChanged({
      'Name': nameController.text,
      'Description': descriptionController.text,
      'GroupIds': selectedGroupIds.toList(),
    });
  }

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          TextField(
            controller: nameController,
            decoration: InputDecoration(
              labelText: AppLocalizations.of(context)!.protocolTemplateNameLabel,
              border: const OutlineInputBorder(),
            ),
          ),
          const SizedBox(height: 12),
          TextField(
            controller: descriptionController,
            maxLines: 3,
            decoration: InputDecoration(
              labelText: AppLocalizations.of(context)!.protocolTemplateDescriptionLabel,
              border: const OutlineInputBorder(),
            ),
          ),
          const SizedBox(height: 16),
          Text(
            AppLocalizations.of(context)!.importTemplateGroupsHint,
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
              color: Colors.blueGrey,
              fontStyle: FontStyle.italic,
            ),
          ),
          const SizedBox(height: 8),
          if (isLoadingGroups)
            const Center(child: CircularProgressIndicator())
          else if (groups.isEmpty)
            Text(
              AppLocalizations.of(context)!.templateMustHaveAtLeastOneGroup,
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(color: Colors.red),
            )
          else
            ...groups.map((g) {
              return CheckboxListTile(
                title: Text(g.name),
                value: selectedGroupIds.contains(g.id),
                onChanged: (checked) {
                  setState(() {
                    if (checked == true) {
                      selectedGroupIds.add(g.id);
                    } else {
                      selectedGroupIds.remove(g.id);
                    }
                  });
                  _notifyChange();
                },
              );
            }),
        ],
      ),
    );
  }
}
