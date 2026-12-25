import 'package:app/l10n/gen/app_localizations.dart';
import 'package:flutter/material.dart';

class ErrorReportDialogResult {
  final String? phoneNumber;
  final String? comment;

  const ErrorReportDialogResult({this.phoneNumber, this.comment});
}

// Asks whether the collected errors may be sent. Null on "Not now".
// Phone number and comment are only available after the login.
class ErrorReportDialog extends StatefulWidget {
  final int count;
  final bool loggedIn;

  const ErrorReportDialog({super.key, required this.count, required this.loggedIn});

  @override
  State<ErrorReportDialog> createState() => _ErrorReportDialogState();
}

class _ErrorReportDialogState extends State<ErrorReportDialog> {
  static final _phonePattern = RegExp(r'^[0-9+()/\-\s]*$');

  final _formKey = GlobalKey<FormState>();
  final _phoneController = TextEditingController();
  final _commentController = TextEditingController();

  @override
  void dispose() {
    _phoneController.dispose();
    _commentController.dispose();
    super.dispose();
  }

  void _send() {
    if (!(_formKey.currentState?.validate() ?? true)) return;
    Navigator.of(context).pop(ErrorReportDialogResult(
      phoneNumber: _phoneController.text,
      comment: _commentController.text,
    ));
  }

  InputDecoration _fieldDecoration(ColorScheme scheme, String label, {String? helper}) => InputDecoration(
        labelText: label,
        helperText: helper,
        helperMaxLines: 2,
        filled: true,
        fillColor: scheme.primary.withValues(alpha: 0.06),
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide.none),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(color: scheme.primary, width: 1.5),
        ),
      );

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final textTheme = theme.textTheme;

    return Dialog(
      insetPadding: const EdgeInsets.all(16),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 480),
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(24, 24, 24, 16),
          child: Form(
            key: _formKey,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(10),
                      decoration: BoxDecoration(
                        color: scheme.primary.withValues(alpha: 0.12),
                        shape: BoxShape.circle,
                      ),
                      child: Icon(Icons.bug_report_outlined, color: scheme.primary),
                    ),
                    const SizedBox(width: 14),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            l10n.errorReportDialogTitle,
                            style: textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w600),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            l10n.errorReportDialogIntro(widget.count),
                            style: textTheme.bodyMedium?.copyWith(color: scheme.onSurface.withValues(alpha: 0.7)),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 20),
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: scheme.primary.withValues(alpha: 0.06),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Icon(Icons.info_outline, size: 18, color: scheme.primary),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Text(
                          widget.loggedIn ? l10n.errorReportDialogDataApp : l10n.errorReportDialogDataLogin,
                          style: textTheme.bodySmall,
                        ),
                      ),
                    ],
                  ),
                ),
                if (widget.loggedIn) ...[
                  const SizedBox(height: 16),
                  TextFormField(
                    controller: _phoneController,
                    keyboardType: TextInputType.phone,
                    maxLength: 32,
                    decoration: _fieldDecoration(scheme, l10n.errorReportPhoneLabel, helper: l10n.errorReportPhoneHint),
                    validator: (value) =>
                        _phonePattern.hasMatch(value ?? '') ? null : l10n.errorReportPhoneInvalid,
                  ),
                  const SizedBox(height: 8),
                  TextFormField(
                    controller: _commentController,
                    maxLength: 2000,
                    minLines: 2,
                    maxLines: 5,
                    decoration: _fieldDecoration(scheme, l10n.errorReportCommentLabel),
                  ),
                ],
                const SizedBox(height: 12),
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Icon(Icons.privacy_tip_outlined, size: 16, color: scheme.error),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        l10n.errorReportDialogConsent,
                        style: textTheme.bodySmall?.copyWith(color: scheme.error, fontWeight: FontWeight.w500),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 20),
                Wrap(
                  alignment: WrapAlignment.end,
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    TextButton(
                      onPressed: () => Navigator.of(context).pop(),
                      child: Text(l10n.errorReportLater),
                    ),
                    ElevatedButton.icon(
                      onPressed: _send,
                      icon: const Icon(Icons.send_rounded, size: 18),
                      label: Text(l10n.errorReportSend),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
