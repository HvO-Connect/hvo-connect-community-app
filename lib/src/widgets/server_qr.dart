import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:qr_flutter/qr_flutter.dart';
import 'package:share_plus/share_plus.dart';
import 'package:app/l10n/gen/app_localizations.dart';
import 'package:app/components/notification_bar.dart';

// Opens the QR code as dialog or bottom sheet.
void showServerQrSheet(
  BuildContext context, {
  required String serverName,
  required String serverUri,
}) {
  final isMobile = !kIsWeb &&
      (defaultTargetPlatform == TargetPlatform.android ||
          defaultTargetPlatform == TargetPlatform.iOS);

  if (isMobile) {
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (_) => _ServerQrBottomSheet(
        serverName: serverName,
        serverUri: serverUri,
      ),
    );
  } else {
    showDialog<void>(
      context: context,
      builder: (_) => ServerQrDialog(
        serverName: serverName,
        serverUri: serverUri,
      ),
    );
  }
}

// Button that opens the QR code.
class ServerQrButton extends StatelessWidget {
  final String serverName;
  final String serverUri;

  // Used for the widget key.
  final String? testId;

  const ServerQrButton({
    super.key,
    required this.serverName,
    required this.serverUri,
    this.testId,
  });

  @override
  Widget build(BuildContext context) {
    final tooltip = AppLocalizations.of(context)!.serverQrShowTooltip;
    return Semantics(
      label: tooltip,
      button: true,
      child: Tooltip(
        message: tooltip,
        child: IconButton(
          key: testId != null ? Key('server-qr-button-$testId') : null,
          icon: const Icon(Icons.qr_code),
          iconSize: 22,
          onPressed: () => showServerQrSheet(
            context,
            serverName: serverName,
            serverUri: serverUri,
          ),
        ),
      ),
    );
  }
}

// QR code as dialog for desktop and web.
class ServerQrDialog extends StatelessWidget {
  final String serverName;
  final String serverUri;

  const ServerQrDialog({
    super.key,
    required this.serverName,
    required this.serverUri,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return AlertDialog(
      title: Text(serverName),
      content: _ServerQrBody(serverUri: serverUri),
      actions: [
        TextButton.icon(
          onPressed: () => _shareUri(context, serverName, serverUri),
          icon: const Icon(Icons.share, size: 18),
          label: Text(l10n.serverQrDialogShareButton),
        ),
        TextButton.icon(
          onPressed: () => _copyUri(context, serverUri),
          icon: const Icon(Icons.copy, size: 18),
          label: Text(l10n.serverQrDialogCopyButton),
        ),
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: Text(l10n.serverQrDialogCloseButton),
        ),
      ],
    );
  }
}

// QR code as bottom sheet for mobile.
class _ServerQrBottomSheet extends StatelessWidget {
  final String serverName;
  final String serverUri;

  const _ServerQrBottomSheet({
    required this.serverName,
    required this.serverUri,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 12, 16, 16),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 40,
              height: 4,
              margin: const EdgeInsets.only(bottom: 16),
              decoration: BoxDecoration(
                color: Theme.of(context).colorScheme.outlineVariant,
                borderRadius: BorderRadius.circular(2),
              ),
            ),
            Text(
              serverName,
              style: Theme.of(context).textTheme.titleLarge,
            ),
            const SizedBox(height: 16),
            _ServerQrBody(serverUri: serverUri),
            const SizedBox(height: 8),
            Row(
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                TextButton.icon(
                  onPressed: () => _shareUri(context, serverName, serverUri),
                  icon: const Icon(Icons.share, size: 18),
                  label: Text(l10n.serverQrDialogShareButton),
                ),
                TextButton.icon(
                  onPressed: () => _copyUri(context, serverUri),
                  icon: const Icon(Icons.copy, size: 18),
                  label: Text(l10n.serverQrDialogCopyButton),
                ),
                TextButton(
                  onPressed: () => Navigator.of(context).pop(),
                  child: Text(l10n.serverQrDialogCloseButton),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

// QR code with the URL below.
class _ServerQrBody extends StatelessWidget {
  final String serverUri;

  const _ServerQrBody({required this.serverUri});

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Center(
          child: Container(
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(8),
            ),
            padding: const EdgeInsets.all(8),
            child: QrImageView(
              data: serverUri,
              version: QrVersions.auto,
              size: 220,
              backgroundColor: Colors.white,
              semanticsLabel: serverUri,
              eyeStyle: const QrEyeStyle(
                eyeShape: QrEyeShape.square,
                color: Colors.black,
              ),
              dataModuleStyle: const QrDataModuleStyle(
                dataModuleShape: QrDataModuleShape.square,
                color: Colors.black,
              ),
            ),
          ),
        ),
        const SizedBox(height: 8),
        Text(
          serverUri,
          style: Theme.of(context).textTheme.bodySmall?.copyWith(
                color: scheme.onSurfaceVariant,
              ),
          textAlign: TextAlign.center,
          maxLines: 3,
          overflow: TextOverflow.ellipsis,
        ),
      ],
    );
  }
}

Future<void> _copyUri(BuildContext context, String uri) async {
  await Clipboard.setData(ClipboardData(text: uri));
  if (!context.mounted) return;
  InfoNotification(
    AppLocalizations.of(context)!.urlCopiedNotification,
    Icons.info_outline,
  ).show(context);
}

Future<void> _shareUri(
    BuildContext context, String name, String uri) async {
  try {
    await SharePlus.instance.share(ShareParams(text: uri, subject: name));
  } catch (_) {
    if (!context.mounted) return;
    ErrorNotification(
      AppLocalizations.of(context)!.urlCopiedNotificationFailed,
      Icons.error_outline,
    ).show(context);
  }
}
