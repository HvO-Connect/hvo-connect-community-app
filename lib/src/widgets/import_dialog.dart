import 'dart:typed_data';

import 'package:app/components/app_logger.dart';
import 'package:app/components/base_dialog.dart';
import 'package:app/components/notification_bar.dart';
import 'package:app/l10n/gen/app_localizations.dart';
import 'package:app/src/system_export/system_export_service.dart';
import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';

// Dialog for a system import, from the server or from a local file.
class ImportDialog extends StatefulWidget {
  final SystemExportService service;

  const ImportDialog({super.key, required this.service});

  @override
  State<ImportDialog> createState() => _ImportDialogState();
}

class _ImportDialogState extends State<ImportDialog> {
  final _passwordController = TextEditingController();
  final _objectNameController = TextEditingController();
  final _formKey = GlobalKey<FormState>();

  bool _obscureKey = true;
  bool _useFileUpload = false;
  bool _isLoading = false;

  Uint8List? _pickedFileBytes;
  String? _pickedFileName;

  @override
  void dispose() {
    _passwordController.dispose();
    _objectNameController.dispose();
    super.dispose();
  }

  String? _validatePassword(String? value) {
    final loc = AppLocalizations.of(context)!;
    if (value == null || value.trim().isEmpty) {
      return loc.systemImportKeyRequired;
    }
    final hex = value.trim();
    if (hex.length != 40) {
      return loc.systemImportKeyLengthError;
    }
    if (!RegExp(r'^[0-9a-fA-F]+$').hasMatch(hex)) {
      return loc.systemImportKeyFormatError;
    }
    return null;
  }

  String? _validateObjectName(String? value) {
    final loc = AppLocalizations.of(context)!;
    if (!_useFileUpload && (value == null || value.trim().isEmpty)) {
      return loc.systemImportObjectNameRequired;
    }
    return null;
  }

  bool get _canSubmit {
    if (_isLoading) return false;
    final keyValid = _validatePassword(_passwordController.text) == null;
    if (_useFileUpload) {
      return keyValid && _pickedFileBytes != null;
    } else {
      return keyValid &&
          _validateObjectName(_objectNameController.text) == null;
    }
  }

  Future<void> _pickFile() async {
    final file = await FilePicker.pickFile(
      type: FileType.custom,
      allowedExtensions: const ['zip'],
    );

    if (file == null) return;
    final Uint8List bytes;
    try {
      bytes = await file.readAsBytes();
    } catch (e) {
      AppLogger.e('Error reading picked import file: $e');
      return;
    }
    if (!mounted) return;

    setState(() {
      _pickedFileBytes = bytes;
      _pickedFileName = file.name;
    });
  }

  // The password is cleared after the import.
  Future<void> _submit() async {
    if (!(_formKey.currentState?.validate() ?? false)) return;
    if (!_canSubmit) return;

    final loc = AppLocalizations.of(context)!;
    setState(() => _isLoading = true);

    var password = _passwordController.text.trim();

    try {
      if (_useFileUpload) {
        await widget.service.importByFile(
          fileBytes: _pickedFileBytes!,
          password: password,
          context: context,
        );
      } else {
        await widget.service.importByObjectName(
          password: password,
          exportObjectName: _objectNameController.text.trim(),
          context: context,
        );
      }

      if (!mounted) return;
      SuccessNotification(loc.systemImportSuccess, Icons.check_circle)
          .show(context);
      Navigator.of(context).pop();
    } on SystemExportException catch (e) {
      if (!mounted) return;
      ErrorNotification(e.message, Icons.error_outline).show(context);
    } catch (e) {
      AppLogger.e('[ImportDialog] Import error: $e');
      if (!mounted) return;
      ErrorNotification(loc.systemExportErrorGeneric, Icons.error_outline)
          .show(context);
    } finally {
      password = '';
      if (mounted) setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final loc = AppLocalizations.of(context)!;

    return Stack(
      children: [
        BaseDialog(
          title: loc.systemImportDialogTitle,
          onClose: _isLoading ? null : () => Navigator.of(context).pop(),
          content: Form(
              key: _formKey,
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    SwitchListTile(
                      title: Text(loc.systemImportUseFileUpload),
                      value: _useFileUpload,
                      onChanged: (v) => setState(() => _useFileUpload = v),
                      contentPadding: EdgeInsets.zero,
                    ),
                    const SizedBox(height: 8),

                    if (_useFileUpload) ...[
                      _FilePicker(
                        fileName: _pickedFileName,
                        onPick: _pickFile,
                        loc: loc,
                      ),
                    ] else ...[
                      TextFormField(
                        controller: _objectNameController,
                        decoration: InputDecoration(
                          labelText: loc.systemImportObjectNameLabel,
                          hintText: 'export-…-abc123.zip',
                          border: const OutlineInputBorder(),
                          prefixIcon: const Icon(Icons.link),
                        ),
                        validator: _validateObjectName,
                        enabled: !_isLoading,
                        onChanged: (_) => setState(() {}),
                      ),
                    ],
                    const SizedBox(height: 16),

                    TextFormField(
                      controller: _passwordController,
                      obscureText: _obscureKey,
                      decoration: InputDecoration(
                        labelText: loc.systemImportKeyLabel,
                        hintText: 'a1b2c3… (40 hex chars)',
                        border: const OutlineInputBorder(),
                        prefixIcon: const Icon(Icons.key),
                        suffixIcon: IconButton(
                          icon: Icon(_obscureKey
                              ? Icons.visibility_outlined
                              : Icons.visibility_off_outlined),
                          onPressed: () =>
                              setState(() => _obscureKey = !_obscureKey),
                        ),
                      ),
                      validator: _validatePassword,
                      enabled: !_isLoading,
                      onChanged: (_) => setState(() {}),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      loc.systemImportKeyHint,
                      style: const TextStyle(fontSize: 11, color: Colors.grey),
                    ),
                    const SizedBox(height: 16),

                    Align(
                      alignment: Alignment.centerRight,
                      child: Wrap(
                        spacing: 8,
                        children: [
                          TextButton(
                            onPressed: _isLoading ? null : () => Navigator.of(context).pop(),
                            child: Text(loc.cancelButton),
                          ),
                          FilledButton.icon(
                            onPressed: _canSubmit ? _submit : null,
                            icon: const Icon(Icons.file_upload_outlined),
                            label: Text(loc.systemImportStartButton),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
          ),
        ),

        if (_isLoading)
          Positioned.fill(
            child: Container(
              color: Colors.black38,
              child: Center(
                child: Card(
                  shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(16)),
                  child: Padding(
                    padding: const EdgeInsets.all(32),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const CircularProgressIndicator(),
                        const SizedBox(height: 16),
                        Text(loc.systemImportInProgress),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
      ],
    );
  }
}

class _FilePicker extends StatelessWidget {
  final String? fileName;
  final VoidCallback onPick;
  final AppLocalizations loc;

  const _FilePicker({
    required this.fileName,
    required this.onPick,
    required this.loc,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onPick,
      borderRadius: BorderRadius.circular(8),
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          border: Border.all(
            color: fileName != null ? Colors.green : Colors.grey.shade400,
            width: 1.5,
          ),
          borderRadius: BorderRadius.circular(8),
          color: fileName != null
              ? Colors.green.shade50
              : Colors.grey.shade50,
        ),
        child: Column(
          children: [
            Icon(
              fileName != null ? Icons.check_circle_outline : Icons.upload_file,
              size: 36,
              color: fileName != null ? Colors.green : Colors.grey,
            ),
            const SizedBox(height: 8),
            Text(
              fileName ?? loc.systemImportDropzoneHint,
              style: TextStyle(
                color:
                    fileName != null ? Colors.green.shade800 : Colors.grey,
                fontWeight: fileName != null
                    ? FontWeight.w600
                    : FontWeight.normal,
              ),
              textAlign: TextAlign.center,
            ),
            if (fileName == null)
              Text(
                loc.systemImportDropzoneSubHint,
                style: const TextStyle(fontSize: 11, color: Colors.grey),
              ),
          ],
        ),
      ),
    );
  }
}
