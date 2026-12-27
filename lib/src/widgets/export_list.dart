import 'dart:async';

import 'package:app/components/app_logger.dart';
import 'package:app/components/base_confirmation_dialog.dart';
import 'package:app/components/notification_bar.dart';
import 'package:app/components/time/local_date_time.dart';
import 'package:app/l10n/gen/app_localizations.dart';
import 'package:app/src/system_export/models/export_metadata.dart';
import 'package:app/src/system_export/system_export_service.dart';
import 'package:file_picker/file_picker.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:universal_html/html.dart' as html;

// List of all exports. Reloads while an export is pending.
class ExportList extends StatefulWidget {
  final SystemExportService service;

  const ExportList({super.key, required this.service});

  @override
  State<ExportList> createState() => ExportListState();
}

class ExportListState extends State<ExportList> {
  List<ExportMetadata> _exports = [];
  bool _loading = true;
  String? _error;
  Timer? _pollTimer;

  @override
  void initState() {
    super.initState();
    _load();
  }

  @override
  void dispose() {
    _pollTimer?.cancel();
    super.dispose();
  }

  // Reloads the list.
  void reload() => _load();

  Future<void> _load() async {
    if (!mounted) return;
    setState(() {
      _loading = true;
      _error = null;
    });

    try {
      final exports = await widget.service.listExports(
        context: mounted ? context : null,
      );

      if (!mounted) return;
      setState(() {
        _exports = exports;
        _loading = false;
      });

      _managePollTimer();
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _error = e.toString();
        _loading = false;
      });
    }
  }

  void _managePollTimer() {
    final hasPending = _exports.any((e) => e.isPending);

    if (hasPending && _pollTimer == null) {
      _pollTimer =
          Timer.periodic(const Duration(seconds: 10), (_) => _load());
    } else if (!hasPending) {
      _pollTimer?.cancel();
      _pollTimer = null;
    }
  }

  Future<void> _download(ExportMetadata meta) async {
    final loc = AppLocalizations.of(context)!;

    try {
      final zipBytes =
          await widget.service.downloadExportEncrypted(meta.id, context: context);

      final fileName = meta.objectName.endsWith('.zip')
          ? meta.objectName
          : '${meta.objectName.replaceAll(RegExp(r'\.(7z|hvoe)$'), '')}.zip';

      if (kIsWeb) {
        final blob = html.Blob([zipBytes]);
        final url = html.Url.createObjectUrlFromBlob(blob);
        html.AnchorElement(href: url)
          ..setAttribute('download', fileName)
          ..click();
        html.Url.revokeObjectUrl(url);
      } else {
        final savedUri = await FilePicker.saveFile(
          dialogTitle: loc.systemExportSaveDialogTitle,
          fileName: fileName,
          bytes: zipBytes,
        );

        if (savedUri == null) return;
      }

      if (!mounted) return;
      SuccessNotification(loc.systemExportDownloadSuccess, Icons.download_done)
          .show(context);
    } on SystemExportException catch (e) {
      if (!mounted) return;
      ErrorNotification(e.message, Icons.error_outline).show(context);
    } catch (e) {
      AppLogger.e('[ExportList] Download error: $e');
      if (!mounted) return;
      ErrorNotification(loc.systemExportErrorGeneric, Icons.error_outline)
          .show(context);
    }
  }

  Future<void> _delete(ExportMetadata meta) async {
    final loc = AppLocalizations.of(context)!;

    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => BaseConfirmationDialog(
        title: loc.systemExportDeleteTitle,
        content: loc.systemExportDeleteConfirmation(meta.objectName),
        confirmText: loc.deleteButton,
        cancelText: loc.cancelButton,
        onConfirm: () => Navigator.pop(ctx, true),
        onCancel: () => Navigator.pop(ctx, false),
      ),
    );

    if (confirmed != true || !mounted) return;

    try {
      await widget.service.deleteExport(meta.id, context: context);
      if (!mounted) return;
      SuccessNotification(loc.systemExportDeletedSuccess, Icons.check)
          .show(context);
      _load();
    } on SystemExportException catch (e) {
      if (!mounted) return;
      ErrorNotification(e.message, Icons.error_outline).show(context);
    } catch (e) {
      if (!mounted) return;
      ErrorNotification(loc.systemExportErrorGeneric, Icons.error_outline)
          .show(context);
    }
  }

  @override
  Widget build(BuildContext context) {
    final loc = AppLocalizations.of(context)!;

    if (_loading) {
      return const Center(child: CircularProgressIndicator());
    }

    if (_error != null) {
      return Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.wifi_off, size: 48, color: Colors.grey),
            const SizedBox(height: 8),
            Text(loc.systemExportLoadError,
                style: const TextStyle(color: Colors.grey)),
            const SizedBox(height: 12),
            ElevatedButton.icon(
              onPressed: _load,
              icon: const Icon(Icons.refresh),
              label: Text(loc.retryButton),
            ),
          ],
        ),
      );
    }

    if (_exports.isEmpty) {
      return Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.inbox_outlined, size: 64, color: Colors.grey),
            const SizedBox(height: 12),
            Text(loc.systemExportEmpty,
                style: const TextStyle(color: Colors.grey, fontSize: 16)),
          ],
        ),
      );
    }

    return RefreshIndicator(
      onRefresh: _load,
      child: ListView.separated(
        padding: const EdgeInsets.all(16),
        itemCount: _exports.length,
        separatorBuilder: (_, _) => const SizedBox(height: 8),
        itemBuilder: (_, index) => _ExportCard(
          meta: _exports[index],
          onDownload: () => _download(_exports[index]),
          onDelete: () => _delete(_exports[index]),
        ),
      ),
    );
  }
}

class _ExportCard extends StatelessWidget {
  final ExportMetadata meta;
  final VoidCallback onDownload;
  final VoidCallback onDelete;

  const _ExportCard({
    required this.meta,
    required this.onDownload,
    required this.onDelete,
  });

  @override
  Widget build(BuildContext context) {
    final loc = AppLocalizations.of(context)!;
    final dateStr = LocalDateTimeCodec.formatServerInstant(meta.createdAt);
    final sizeStr = meta.size != null ? _formatBytes(meta.size!) : '–';

    return Card(
      elevation: 2,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _StatusIcon(status: meta.status),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    meta.objectName,
                    style: const TextStyle(
                        fontWeight: FontWeight.w600, fontSize: 14),
                    overflow: TextOverflow.ellipsis,
                  ),
                  const SizedBox(height: 4),
                  Text(
                    '$dateStr  ·  ${_localizedScope(loc, meta.scope)}  ·  $sizeStr',
                    style: TextStyle(fontSize: 12, color: Colors.grey[600]),
                  ),
                  const SizedBox(height: 4),
                  _StatusChip(status: meta.status, loc: loc),
                ],
              ),
            ),
            if (meta.isCompleted) ...[
              const SizedBox(width: 8),
              IconButton(
                icon: const Icon(Icons.download),
                tooltip: loc.systemExportDownloadButton,
                onPressed: onDownload,
              ),
            ],
            IconButton(
              icon: const Icon(Icons.delete, color: Colors.deepOrangeAccent),
              tooltip: loc.deleteButton,
              onPressed: meta.isPending ? null : onDelete,
            ),
          ],
        ),
      ),
    );
  }

  String _localizedScope(AppLocalizations loc, String scope) {
    switch (scope) {
      case 'all':
        return loc.systemExportScopeAll;
      case 'groups':
        return loc.systemExportScopeGroups;
      default:
        return scope;
    }
  }

  String _formatBytes(int bytes) {
    if (bytes < 1024) return '$bytes B';
    if (bytes < 1024 * 1024) return '${(bytes / 1024).toStringAsFixed(1)} KB';
    if (bytes < 1024 * 1024 * 1024) {
      return '${(bytes / (1024 * 1024)).toStringAsFixed(1)} MB';
    }
    return '${(bytes / (1024 * 1024 * 1024)).toStringAsFixed(2)} GB';
  }
}

class _StatusIcon extends StatelessWidget {
  final String status;
  const _StatusIcon({required this.status});

  @override
  Widget build(BuildContext context) {
    switch (status) {
      case 'pending':
        return const SizedBox(
          width: 24,
          height: 24,
          child: CircularProgressIndicator(strokeWidth: 2),
        );
      case 'completed':
        return const Icon(Icons.check_circle_outline, color: Colors.green);
      case 'failed':
        return const Icon(Icons.error_outline, color: Colors.red);
      default:
        return const Icon(Icons.help_outline, color: Colors.grey);
    }
  }
}

class _StatusChip extends StatelessWidget {
  final String status;
  final AppLocalizations loc;
  const _StatusChip({required this.status, required this.loc});

  @override
  Widget build(BuildContext context) {
    Color color;
    String label;
    switch (status) {
      case 'pending':
        color = Colors.orange;
        label = loc.systemExportStatusPending;
        break;
      case 'completed':
        color = Colors.green;
        label = loc.systemExportStatusCompleted;
        break;
      case 'failed':
        color = Colors.red;
        label = loc.systemExportStatusFailed;
        break;
      default:
        color = Colors.grey;
        label = status;
    }
    return Chip(
      label: Text(label,
          style: const TextStyle(fontSize: 11, color: Colors.white)),
      backgroundColor: color,
      padding: EdgeInsets.zero,
      materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
    );
  }
}
