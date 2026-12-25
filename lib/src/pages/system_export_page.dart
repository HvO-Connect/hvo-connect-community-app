import 'package:app/components/notification_bar.dart';
import 'package:app/components/role_widget.dart';
import 'package:app/l10n/gen/app_localizations.dart';
import 'package:app/src/role-checker/permission_table.dart';
import 'package:app/src/system_export/models/export_request.dart';
import 'package:app/src/system_export/system_export_service.dart';
import 'package:app/src/widgets/export_list.dart';
import 'package:app/src/widgets/export_start_dialog.dart';
import 'package:app/src/widgets/import_dialog.dart';
import 'package:flutter/material.dart';

class _BetaBanner extends StatelessWidget {
  final String message;
  const _BetaBanner({required this.message});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      color: Colors.amber.shade100,
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(Icons.warning_amber_rounded,
              color: Colors.amber.shade800, size: 20),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              message,
              style: TextStyle(
                  fontSize: 13, color: Colors.amber.shade900),
            ),
          ),
        ],
      ),
    );
  }
}

// Page for the system export and import. Requires the matching permission.
class SystemExportPage extends StatefulWidget {
  const SystemExportPage({super.key});

  @override
  State<SystemExportPage> createState() => _SystemExportPageState();
}

class _SystemExportPageState extends State<SystemExportPage> {
  final SystemExportService _service = SystemExportService();

  // Used to reload the list after a new export.
  final GlobalKey<ExportListState> _listKey = GlobalKey<ExportListState>();

  @override
  Widget build(BuildContext context) {
    final loc = AppLocalizations.of(context)!;

    return RoleWidget(
      requiredPermission: const [Permission.systemExport],
      onlyApplicationPermissions: true,
      child: Scaffold(
        appBar: AppBar(
          title: Text(
            loc.systemExportPageTitle,
            style: Theme.of(context).textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.bold),
          ),
          actions: [
            IconButton(
              icon: const Icon(Icons.file_upload_outlined),
              tooltip: loc.systemExportImportButton,
              onPressed: _openImportDialog,
            ),
          ],
        ),
        body: Column(
          children: [
            _BetaBanner(message: loc.systemExportBetaWarning),
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
              child: Align(
                alignment: Alignment.centerRight,
                child: ElevatedButton.icon(
                  onPressed: _openStartDialog,
                  icon: const Icon(Icons.file_download_outlined),
                  label: Text(loc.systemExportStartButton),
                ),
              ),
            ),
            Expanded(child: ExportList(key: _listKey, service: _service)),
          ],
        ),
      ),
    );
  }

  Future<void> _openStartDialog() async {
    final loc = AppLocalizations.of(context)!;

    final ExportRequest? req = await showDialog<ExportRequest>(
      context: context,
      barrierDismissible: false,
      builder: (_) => const ExportStartDialog(),
    );

    if (req == null || !mounted) return;

    try {
      await _service.startExport(req, context: context);
      if (!mounted) return;
      SuccessNotification(loc.systemExportStartedSuccess, Icons.check_circle)
          .show(context);
      _listKey.currentState?.reload();
    } on SystemExportException catch (e) {
      if (!mounted) return;
      ErrorNotification(e.message, Icons.error_outline).show(context);
    } catch (e) {
      if (!mounted) return;
      ErrorNotification(loc.systemExportErrorGeneric, Icons.error_outline)
          .show(context);
    }
  }

  Future<void> _openImportDialog() async {
    if (!mounted) return;
    await showDialog<void>(
      context: context,
      barrierDismissible: false,
      builder: (_) => ImportDialog(service: _service),
    );
  }
}
