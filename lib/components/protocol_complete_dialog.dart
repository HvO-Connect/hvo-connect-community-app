import 'package:flutter/material.dart';
import 'package:app/l10n/gen/app_localizations.dart';

enum ProtocolCompleteChoice { send, draft }

// Last confirmation before a complete protocol is sent. Null on cancel.
class ProtocolCompleteDialog extends StatefulWidget {
  // Shows a hint for protocols with several patients.
  final bool hasMultipleAidServices;

  const ProtocolCompleteDialog({super.key, this.hasMultipleAidServices = false});

  @override
  State<ProtocolCompleteDialog> createState() => _ProtocolCompleteDialogState();
}

class _ProtocolCompleteDialogState extends State<ProtocolCompleteDialog> {
  bool _complete = false;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final textTheme = Theme.of(context).textTheme;

    return Dialog(
      insetPadding: const EdgeInsets.all(16.0),
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 600),
        child: Padding(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                l10n.protocolCompleteTitle,
                style: textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 16),
              Text(l10n.protocolCompleteContent, style: textTheme.bodyMedium),
              if (widget.hasMultipleAidServices) ...[
                const SizedBox(height: 8),
                Text(
                  l10n.protocolMultipleAidServicesContent,
                  style: textTheme.bodyMedium?.copyWith(color: Colors.orange.shade800),
                ),
              ],
              const SizedBox(height: 8),
              SwitchListTile(
                key: const ValueKey('protocolCompleteSwitch'),
                contentPadding: EdgeInsets.zero,
                title: Text(l10n.protocolCompleteSwitch, style: const TextStyle(fontWeight: FontWeight.w600)),
                value: _complete,
                onChanged: (value) => setState(() => _complete = value),
              ),
              const SizedBox(height: 16),
              Wrap(
                alignment: WrapAlignment.end,
                spacing: 12,
                runSpacing: 8,
                children: [
                  TextButton(
                    onPressed: () => Navigator.of(context).pop(),
                    style: TextButton.styleFrom(backgroundColor: Colors.red, foregroundColor: Colors.white),
                    child: Text(l10n.cancel),
                  ),
                  ElevatedButton.icon(
                    onPressed: () => Navigator.of(context).pop(ProtocolCompleteChoice.draft),
                    icon: const Icon(Icons.save_as),
                    label: Text(l10n.saveAsDraft),
                    style: ElevatedButton.styleFrom(backgroundColor: Colors.orange),
                  ),
                  ElevatedButton.icon(
                    key: const ValueKey('protocolCompleteSend'),
                    onPressed: _complete ? () => Navigator.of(context).pop(ProtocolCompleteChoice.send) : null,
                    icon: const Icon(Icons.send),
                    label: Text(l10n.protocolCompleteSend),
                    style: ElevatedButton.styleFrom(backgroundColor: Colors.green),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
