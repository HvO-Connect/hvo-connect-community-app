import 'dart:typed_data';

import 'package:app/components/address_book/address_book_list.dart';
import 'package:app/components/address_book/address_book_service.dart';
import 'package:app/components/app_logger.dart';
import 'package:app/components/base_confirmation_dialog.dart';
import 'package:app/components/base_info_dialog.dart';
import 'package:app/components/csv_downloader.dart';
import 'package:app/components/nav_bar.dart';
import 'package:app/components/notification_bar.dart';
import 'package:app/components/role_widget.dart';
import 'package:app/l10n/gen/app_localizations.dart';
import 'package:app/src/role-checker/permission_table.dart';
import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';

class AddressBookAdminPage extends StatefulWidget {
  const AddressBookAdminPage({super.key});

  @override
  State<AddressBookAdminPage> createState() => _AddressBookAdminPageState();
}

class _AddressBookAdminPageState extends State<AddressBookAdminPage> {
  final AddressBookService _service = AddressBookService();

  bool _isDownloading = false;
  bool _isUploading = false;
  List<AddressBookImportError> _errors = [];
  int _listVersion = 0;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;

    return RoleWidget(
      requiredPermission: const [Permission.manageAddressBook],
      onlyApplicationPermissions: true,
      child: Scaffold(
        extendBody: true,
        appBar: AppBar(
          title: Text(
            l10n.addressBookAdmin,
            style: Theme.of(context).textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.bold),
          ),
          actions: [
            InfoIconButton(
              dialogTitle: l10n.addressBookAdmin,
              dialogContent: l10n.addressBookHelp,
              confirmText: l10n.okOption,
            ),
          ],
        ),
        body: SingleChildScrollView(
          padding: EdgeInsets.only(
            bottom: 16 + MediaQuery.of(context).viewPadding.bottom + 100,
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Padding(
                padding: const EdgeInsets.all(16),
                child: Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    ElevatedButton.icon(
                      onPressed: _isDownloading ? null : _download,
                      icon: _isDownloading
                          ? const SizedBox(
                        width: 18,
                        height: 18,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      )
                          : const Icon(Icons.download),
                      label: _isDownloading
                          ? Text(l10n.csvIsBeingGenerated)
                          : Text(l10n.addressBookDownload),
                    ),
                    ElevatedButton.icon(
                      onPressed: _isUploading ? null : _upload,
                      icon: _isUploading
                          ? const SizedBox(
                        width: 18,
                        height: 18,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      )
                          : const Icon(Icons.upload_file),
                      label: Text(l10n.addressBookUpload),
                    ),
                  ],
                ),
              ),
              if (_errors.isNotEmpty) _buildErrorList(context),
              const SizedBox(height: 8),
              AddressBookList(key: ValueKey(_listVersion)),
            ],
          ),
        ),
        bottomNavigationBar: const NavBar(),
      ),
    );
  }

  Widget _buildErrorList(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final errorColor = Theme.of(context).colorScheme.error;

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: _errors
            .map((error) => Padding(
                  padding: const EdgeInsets.symmetric(vertical: 2),
                  child: Text(
                    '• ${addressBookErrorText(l10n, error)}',
                    style: TextStyle(color: errorColor),
                  ),
                ))
            .toList(),
      ),
    );
  }

  Future<void> _download() async {
    setState(() {
      _isDownloading = true;
    });

    try {
      await CsvDownloader().downloadAddressBook(context: context);
    } catch (error) {
      if (!mounted) return;

      ErrorNotification(
        '${AppLocalizations.of(context)!.csvGenerationFailed}: $error',
        Icons.error_outline,
      ).show(context);
    } finally {
      if (mounted) {
        setState(() {
          _isDownloading = false;
        });
      }
    }
  }

  Future<void> _upload() async {
    final l10n = AppLocalizations.of(context)!;

    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => BaseConfirmationDialog(
        title: l10n.addressBookUpload,
        content: l10n.addressBookReplaceWarning,
        confirmText: l10n.addressBookUpload,
        cancelText: l10n.cancel,
        onConfirm: () => Navigator.of(ctx).pop(true),
        onCancel: () => Navigator.of(ctx).pop(false),
      ),
    );
    if (confirmed != true || !mounted) return;

    final file = await FilePicker.pickFile(
      type: FileType.custom,
      allowedExtensions: ['csv'],
    );
    if (file == null || !mounted) return;
    final Uint8List bytes;
    try {
      bytes = await file.readAsBytes();
    } catch (e) {
      AppLogger.e('Error reading picked address book file: $e');
      return;
    }
    if (!mounted) return;

    setState(() {
      _isUploading = true;
      _errors = [];
    });

    try {
      final imported = await _service.import(bytes, file.name);
      if (!mounted) return;

      if (imported.changed) {
        setState(() => _listVersion++);
        SuccessNotification(l10n.addressBookImported(imported.count), Icons.check_circle)
            .show(context);
      } else {
        InfoNotification(l10n.addressBookUnchanged).show(context);
      }
    } on AddressBookImportException catch (e) {
      if (!mounted) return;
      setState(() {
        _errors = e.errors;
      });
    } catch (e, st) {
      AppLogger.e('Error importing address book: $e\n$st');
      if (!mounted) return;
      ErrorNotification(l10n.systemExportErrorGeneric, Icons.error_outline)
          .show(context);
    } finally {
      if (mounted) {
        setState(() {
          _isUploading = false;
        });
      }
    }
  }
}
