import 'package:app/components/base_dialog.dart';
import 'package:app/l10n/gen/app_localizations.dart';
import 'package:app/components/time/local_date_time.dart';
import 'package:app/src/system_export/models/export_request.dart';
import 'package:flutter/material.dart';

// Dialog for a new export. Returns the request, or null on cancel.
class ExportStartDialog extends StatefulWidget {
  const ExportStartDialog({super.key});

  @override
  State<ExportStartDialog> createState() => _ExportStartDialogState();
}

class _ExportStartDialogState extends State<ExportStartDialog> {
  String _scope = 'all'; // "all" or "groups"
  bool _includeTemplates = true;
  bool _includeProtocols = true;
  DateTime? _dateFrom;
  DateTime? _dateTo;

  bool get _isValid {
    if (_scope.isEmpty) return false;
    if (_dateFrom != null && _dateTo != null && _dateTo!.isBefore(_dateFrom!)) {
      return false;
    }
    return true;
  }

  Future<void> _pickDate(BuildContext context,
      {required bool isFrom}) async {
    final now = DateTime.now();
    final initial = isFrom ? (_dateFrom ?? now) : (_dateTo ?? now);
    final picked = await showDatePicker(
      context: context,
      initialDate: initial,
      firstDate: DateTime(2020),
      lastDate: now,
    );
    if (picked == null) return;
    setState(() {
      if (isFrom) {
        _dateFrom = picked;
      } else {
        _dateTo = picked;
      }
    });
  }

  void _confirm() {
    if (!_isValid) return;
    Navigator.of(context).pop(
      ExportRequest(
        scope: _scope,
        dateFrom: _dateFrom,
        dateTo: _dateTo,
        includeTemplates: _includeTemplates,
        includeProtocols: _includeProtocols,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final loc = AppLocalizations.of(context)!;
    final theme = Theme.of(context);

    return BaseDialog(
      title: loc.systemExportStartDialogTitle,
      onClose: () => Navigator.of(context).pop(),
      content: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _InfoBanner(message: loc.systemExportKeyBannerInfo),
              const SizedBox(height: 16),

              Text(loc.systemExportScopeLabel,
                  style: theme.textTheme.labelLarge?.copyWith(
                      color: theme.colorScheme.onSurface,
                      fontWeight: FontWeight.w600)),
              const SizedBox(height: 8),
              SegmentedButton<String>(
                style: SegmentedButton.styleFrom(
                  foregroundColor: Colors.blueGrey,
                  selectedForegroundColor: Colors.white,
                  selectedBackgroundColor: Colors.blueGrey,
                ),
                segments: [
                  ButtonSegment(
                    value: 'all',
                    label: Text(loc.systemExportScopeAll),
                    icon: const Icon(Icons.public),
                  ),
                  ButtonSegment(
                    value: 'groups',
                    label: Text(loc.systemExportScopeGroups),
                    icon: const Icon(Icons.group),
                  ),
                ],
                selected: {_scope},
                onSelectionChanged: (s) => setState(() => _scope = s.first),
              ),
              const SizedBox(height: 16),

              Text(loc.systemExportDateRangeLabel,
                  style: theme.textTheme.labelLarge?.copyWith(
                      color: theme.colorScheme.onSurface,
                      fontWeight: FontWeight.w600)),
              const SizedBox(height: 8),
              Row(
                children: [
                  Expanded(
                    child: _DateChip(
                      label: _dateFrom != null
                          ? _formatDate(_dateFrom!)
                          : loc.systemExportDateFrom,
                      onTap: () => _pickDate(context, isFrom: true),
                      onClear: _dateFrom != null
                          ? () => setState(() => _dateFrom = null)
                          : null,
                    ),
                  ),
                  const Padding(
                    padding: EdgeInsets.symmetric(horizontal: 8),
                    child: Text('–'),
                  ),
                  Expanded(
                    child: _DateChip(
                      label: _dateTo != null
                          ? _formatDate(_dateTo!)
                          : loc.systemExportDateTo,
                      onTap: () => _pickDate(context, isFrom: false),
                      onClear: _dateTo != null
                          ? () => setState(() => _dateTo = null)
                          : null,
                    ),
                  ),
                ],
              ),
              if (_dateFrom != null &&
                  _dateTo != null &&
                  _dateTo!.isBefore(_dateFrom!))
                Padding(
                  padding: const EdgeInsets.only(top: 4),
                  child: Text(
                    loc.systemExportDateRangeError,
                    style: TextStyle(
                        color: theme.colorScheme.error, fontSize: 12),
                  ),
                ),
              const SizedBox(height: 16),

              Text(loc.systemExportContentLabel,
                  style: theme.textTheme.labelLarge?.copyWith(
                      color: theme.colorScheme.onSurface,
                      fontWeight: FontWeight.w600)),
              CheckboxListTile(
                title: Text(loc.systemExportIncludeTemplates),
                value: _includeTemplates,
                onChanged: (v) => setState(() => _includeTemplates = v!),
                controlAffinity: ListTileControlAffinity.leading,
                contentPadding: EdgeInsets.zero,
              ),
              CheckboxListTile(
                title: Text(loc.systemExportIncludeProtocols),
                value: _includeProtocols,
                onChanged: (v) => setState(() => _includeProtocols = v!),
                controlAffinity: ListTileControlAffinity.leading,
                contentPadding: EdgeInsets.zero,
              ),
              const SizedBox(height: 16),

              Align(
                alignment: Alignment.centerRight,
                child: Wrap(
                  spacing: 8,
                  children: [
                    TextButton(
                      onPressed: () => Navigator.of(context).pop(),
                      child: Text(loc.cancelButton),
                    ),
                    FilledButton.icon(
                      onPressed: _isValid ? _confirm : null,
                      icon: const Icon(Icons.file_download_outlined),
                      label: Text(loc.systemExportStartButton),
                    ),
                  ],
                ),
              ),
            ],
          ),
    );
  }

  static String _formatDate(DateTime dt) {
    return LocalDateTimeCodec.formatDate(dt);
  }
}

class _InfoBanner extends StatelessWidget {
  final String message;
  const _InfoBanner({required this.message});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.amber.shade50,
        border: Border.all(color: Colors.amber.shade300),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(Icons.info_outline, color: Colors.amber.shade800, size: 20),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              message,
              style: TextStyle(fontSize: 13, color: Colors.amber.shade900),
            ),
          ),
        ],
      ),
    );
  }
}

class _DateChip extends StatelessWidget {
  final String label;
  final VoidCallback onTap;
  final VoidCallback? onClear;

  const _DateChip({
    required this.label,
    required this.onTap,
    this.onClear,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(8),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
        decoration: BoxDecoration(
          border: Border.all(color: Colors.grey.shade400),
          borderRadius: BorderRadius.circular(8),
        ),
        child: Row(
          children: [
            const Icon(Icons.calendar_today_outlined, size: 16),
            const SizedBox(width: 6),
            Expanded(
              child: Text(label,
                  style: const TextStyle(fontSize: 13),
                  overflow: TextOverflow.ellipsis),
            ),
            if (onClear != null)
              GestureDetector(
                onTap: onClear,
                child:
                    const Icon(Icons.close, size: 14, color: Colors.grey),
              ),
          ],
        ),
      ),
    );
  }
}
