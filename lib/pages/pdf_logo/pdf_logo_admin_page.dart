import 'dart:typed_data';

import 'package:app/components/app_logger.dart';
import 'package:app/components/base_confirmation_dialog.dart';
import 'package:app/components/base_info_dialog.dart';
import 'package:app/components/nav_bar.dart';
import 'package:app/components/notification_bar.dart';
import 'package:app/components/pdf_logo/pdf_logo_service.dart';
import 'package:app/components/role_widget.dart';
import 'package:app/l10n/gen/app_localizations.dart';
import 'package:app/src/role-checker/permission_table.dart';
import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';

class PdfLogoAdminPage extends StatefulWidget {
  const PdfLogoAdminPage({super.key});

  @override
  State<PdfLogoAdminPage> createState() => _PdfLogoAdminPageState();
}

class _PdfLogoAdminPageState extends State<PdfLogoAdminPage> {
  final PdfLogoService _service = PdfLogoService();

  Uint8List? _logo;
  bool _isLoading = true;
  bool _loadFailed = false;
  bool _isBusy = false;
  String? _error;

  @override
  void initState() {
    super.initState();
    _load();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;

    return RoleWidget(
      requiredPermission: const [Permission.manageBranding],
      onlyApplicationPermissions: true,
      child: Scaffold(
        extendBody: true,
        appBar: AppBar(
          title: Text(
            l10n.pdfLogoAdmin,
            style: Theme.of(context).textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.bold),
          ),
          actions: [
            InfoIconButton(
              dialogTitle: l10n.pdfLogoAdmin,
              dialogContent: l10n.pdfLogoHelp,
              confirmText: l10n.okOption,
            ),
          ],
        ),
        body: SingleChildScrollView(
          padding: EdgeInsets.fromLTRB(16, 16, 16, 16 + MediaQuery.of(context).viewPadding.bottom + 100),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _buildPreview(context),
              const SizedBox(height: 16),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  ElevatedButton.icon(
                    onPressed: _isBusy || _isLoading ? null : _upload,
                    icon: _isBusy
                        ? const SizedBox(width: 18, height: 18, child: CircularProgressIndicator(strokeWidth: 2))
                        : const Icon(Icons.upload_file),
                    label: Text(_logo == null ? l10n.pdfLogoUpload : l10n.pdfLogoReplace),
                  ),
                  if (_logo != null)
                    OutlinedButton.icon(
                      onPressed: _isBusy ? null : _delete,
                      icon: const Icon(Icons.delete_outline),
                      label: Text(l10n.pdfLogoRemove),
                    ),
                ],
              ),
              const SizedBox(height: 8),
              Text(l10n.pdfLogoRequirements, style: Theme.of(context).textTheme.bodySmall),
              if (_error != null) ...[
                const SizedBox(height: 8),
                Text('• $_error', style: TextStyle(color: Theme.of(context).colorScheme.error)),
              ],
            ],
          ),
        ),
        bottomNavigationBar: const NavBar(),
      ),
    );
  }

  Widget _buildPreview(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final theme = Theme.of(context);

    final Widget content;
    if (_isLoading) {
      content = const CircularProgressIndicator();
    } else if (_loadFailed) {
      content = Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(l10n.pdfLogoLoadFailed, style: TextStyle(color: theme.colorScheme.error)),
          TextButton.icon(onPressed: _load, icon: const Icon(Icons.refresh), label: Text(l10n.pdfLogoRetry)),
        ],
      );
    } else if (_logo == null) {
      content = Text(
        l10n.pdfLogoNone,
        textAlign: TextAlign.center,
        style: const TextStyle(color: Colors.black54),
      );
    } else {
      content = Image.memory(_logo!, fit: BoxFit.contain, gaplessPlayback: true);
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          width: double.infinity,
          height: 160,
          padding: const EdgeInsets.all(16),
          alignment: Alignment.center,
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: theme.colorScheme.outlineVariant),
          ),
          child: content,
        ),
        const SizedBox(height: 4),
        Text(l10n.pdfLogoPreviewCaption, style: theme.textTheme.bodySmall),
      ],
    );
  }

  Future<void> _load() async {
    setState(() {
      _isLoading = true;
      _loadFailed = false;
    });

    try {
      final logo = await _service.fetch();
      if (!mounted) return;
      setState(() => _logo = logo);
    } catch (e, st) {
      AppLogger.e('Error loading PDF logo: $e\n$st');
      if (!mounted) return;
      setState(() => _loadFailed = true);
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  Future<void> _upload() async {
    final l10n = AppLocalizations.of(context)!;

    final file = await FilePicker.pickFile(
      type: FileType.custom,
      allowedExtensions: PdfLogoService.allowedExtensions,
    );
    if (file == null || !mounted) return;
    final Uint8List bytes;
    try {
      bytes = await file.readAsBytes();
    } catch (e) {
      AppLogger.e('Error reading picked PDF logo file: $e');
      return;
    }
    if (!mounted) return;

    setState(() {
      _isBusy = true;
      _error = null;
    });

    try {
      await _service.upload(bytes, file.name);
      final stored = await _service.fetch();
      if (!mounted) return;
      setState(() {
        _logo = stored;
        _loadFailed = false;
      });
      SuccessNotification(l10n.pdfLogoUploaded, Icons.check_circle).show(context);
    } on PdfLogoUploadException catch (e) {
      if (!mounted) return;
      setState(() => _error = pdfLogoErrorText(l10n, e));
    } catch (e, st) {
      AppLogger.e('Error uploading PDF logo: $e\n$st');
      if (!mounted) return;
      ErrorNotification(l10n.systemExportErrorGeneric, Icons.error_outline).show(context);
    } finally {
      if (mounted) setState(() => _isBusy = false);
    }
  }

  Future<void> _delete() async {
    final l10n = AppLocalizations.of(context)!;

    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => BaseConfirmationDialog(
        title: l10n.pdfLogoRemove,
        content: l10n.pdfLogoRemoveConfirm,
        confirmText: l10n.pdfLogoRemove,
        cancelText: l10n.cancel,
        onConfirm: () => Navigator.of(ctx).pop(true),
        onCancel: () => Navigator.of(ctx).pop(false),
      ),
    );
    if (confirmed != true || !mounted) return;

    setState(() {
      _isBusy = true;
      _error = null;
    });

    try {
      await _service.delete();
      if (!mounted) return;
      setState(() => _logo = null);
      SuccessNotification(l10n.pdfLogoRemoved, Icons.check_circle).show(context);
    } catch (e, st) {
      AppLogger.e('Error removing PDF logo: $e\n$st');
      if (!mounted) return;
      ErrorNotification(l10n.systemExportErrorGeneric, Icons.error_outline).show(context);
    } finally {
      if (mounted) setState(() => _isBusy = false);
    }
  }
}
