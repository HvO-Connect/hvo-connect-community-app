import 'package:flutter/material.dart';
import 'package:app/components/notification_bar.dart';
import 'package:app/components/role_widget.dart';
import 'package:app/components/saver/protocol_template_creation_related/backend_template_saver.dart';
import 'package:app/l10n/gen/app_localizations.dart';
import 'package:app/pages/create_protocol_templates/predefined_template_detail.dart';
import 'package:app/src/role-checker/permission_table.dart';

class PredefinedTemplateLibraryPage extends StatefulWidget {
  const PredefinedTemplateLibraryPage({super.key});

  @override
  State<PredefinedTemplateLibraryPage> createState() => _PredefinedTemplateLibraryPageState();
}

class _PredefinedTemplateLibraryPageState extends State<PredefinedTemplateLibraryPage> {
  final BackendTemplateSaver backendSaver = BackendTemplateSaver();
  List<Map<String, dynamic>> predefinedTemplates = [];
  bool isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadPredefinedTemplates();
  }

  Future<void> _loadPredefinedTemplates() async {
    setState(() {
      isLoading = true;
    });
    try {
      final fetched = await backendSaver.fetchPredefinedTemplates(context);
      if (!mounted) return;
      setState(() {
        predefinedTemplates = fetched;
      });
    } catch (e) {
      if (!mounted) return;
      ErrorNotification(
        AppLocalizations.of(context)!.predefinedTemplatesFetchError,
        Icons.error_outline,
      ).show(context);
    } finally {
      if (mounted) {
        setState(() {
          isLoading = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return RoleWidget(
      requiredPermission: [Permission.writeTemplates],
      child: Scaffold(
        appBar: AppBar(
          title: Text(
            AppLocalizations.of(context)!.predefinedTemplateLibraryTitle,
            style: Theme.of(context).textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.bold),
          ),
        ),
        body: RefreshIndicator(
          onRefresh: _loadPredefinedTemplates,
          child: isLoading
              ? const Center(child: CircularProgressIndicator())
              : predefinedTemplates.isEmpty
                  ? ListView(
                      children: [
                        SizedBox(height: MediaQuery.of(context).size.height * 0.3),
                        Center(
                          child: Text(
                            AppLocalizations.of(context)!.noPredefinedTemplatesMessage,
                            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                              color: Colors.blueGrey,
                              fontStyle: FontStyle.italic,
                            ),
                          ),
                        ),
                      ],
                    )
                  : ListView.builder(
                      padding: const EdgeInsets.fromLTRB(16, 16, 16, 32),
                      itemCount: predefinedTemplates.length,
                      itemBuilder: (context, index) {
                        final item = predefinedTemplates[index];
                        final templateModel = Map<String, dynamic>.from(item['templateModel'] ?? {});
                        final schema = (templateModel['Schema'] as List? ?? []);
                        final categoryCount = schema.length;
                        final fieldCount = schema.fold<int>(
                          0,
                          (sum, category) => sum + ((category is Map ? category['Elements'] as List? : null)?.length ?? 0),
                        );

                        return Card(
                          margin: const EdgeInsets.only(bottom: 12),
                          child: ListTile(
                            contentPadding: const EdgeInsets.all(12),
                            title: Text(
                              templateModel['Name'] ?? AppLocalizations.of(context)!.unnamedTemplateTag,
                              style: Theme.of(context).textTheme.titleMedium,
                            ),
                            subtitle: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                if ((templateModel['Description'] as String?)?.isNotEmpty == true) ...[
                                  const SizedBox(height: 4),
                                  Text(templateModel['Description']),
                                ],
                                const SizedBox(height: 8),
                                Wrap(
                                  spacing: 8,
                                  children: [
                                    Chip(
                                      avatar: const Icon(Icons.category_outlined, size: 16),
                                      label: Text('${AppLocalizations.of(context)!.categoryCount}: $categoryCount'),
                                      visualDensity: VisualDensity.compact,
                                    ),
                                    Chip(
                                      avatar: const Icon(Icons.list_alt, size: 16),
                                      label: Text('${AppLocalizations.of(context)!.fieldCount}: $fieldCount'),
                                      visualDensity: VisualDensity.compact,
                                    ),
                                    if (item['version'] != null)
                                      Chip(
                                        avatar: const Icon(Icons.bookmark_outline, size: 16),
                                        label: Text('${AppLocalizations.of(context)!.version}: ${item['version']}'),
                                        visualDensity: VisualDensity.compact,
                                      ),
                                  ],
                                ),
                              ],
                            ),
                            trailing: const Icon(Icons.chevron_right),
                            onTap: () async {
                              final imported = await Navigator.push<bool>(
                                context,
                                MaterialPageRoute(
                                  builder: (context) => PredefinedTemplateDetailPage(item: item),
                                ),
                              );
                              if (mounted && imported == true) {
                                Navigator.pop(context, true);
                              }
                            },
                          ),
                        );
                      },
                    ),
        ),
      ),
    );
  }
}
