import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:share_plus/share_plus.dart';
import 'package:app/l10n/gen/app_localizations.dart';
import 'package:app/components/notification_bar.dart';

import '../services/license_service.dart';

const int _kPreviewLines = 3;

// Entry of a single license.
class LicenseTile extends StatelessWidget {
  final PackageLicense license;

  const LicenseTile({super.key, required this.license});

  String get _preview {
    final lines = license.licenseText.split('\n');
    return lines.take(_kPreviewLines).join('\n');
  }

  // Uses SelectionArea, because SelectableText fails in an ExpansionTile.
  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    return Card(
      margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
      child: ExpansionTile(
        tilePadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
        childrenPadding:
            const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        key: PageStorageKey(license.packageName),
        title: Text(
          license.packageName,
          style: Theme.of(context)
              .textTheme
              .titleMedium
              ?.copyWith(fontWeight: FontWeight.w600),
        ),
        subtitle: Text(
          _preview,
          maxLines: _kPreviewLines,
          overflow: TextOverflow.ellipsis,
          style: Theme.of(context).textTheme.bodySmall?.copyWith(
                color: colorScheme.onSurfaceVariant,
              ),
        ),
        children: [
          SelectionArea(
            key: ValueKey('selection_${license.packageName}'),
            child: Text(
              license.licenseText,
              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                    fontFamily: 'monospace',
                    height: 1.5,
                  ),
            ),
          ),
          const SizedBox(height: 12),
          _ActionBar(license: license),
          const SizedBox(height: 4),
        ],
      ),
    );
  }
}

class _ActionBar extends StatelessWidget {
  final PackageLicense license;

  const _ActionBar({required this.license});

  Future<void> _copy(BuildContext context) async {
    await Clipboard.setData(ClipboardData(text: license.licenseText));
    if (context.mounted) {
      final l10n = AppLocalizations.of(context)!;
      SuccessNotification(l10n.licensesCopiedSnackbar(license.packageName), Icons.content_copy).show(context);
    }
  }

  Future<void> _share(BuildContext context) async {
    final l10n = AppLocalizations.of(context)!;
    await SharePlus.instance.share(ShareParams(
      text: '${l10n.licensesShareSubject(license.packageName)}\n\n${license.licenseText}',
      subject: l10n.licensesShareSubject(license.packageName),
    ));
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return Row(
      mainAxisAlignment: MainAxisAlignment.end,
      children: [
        TextButton.icon(
          onPressed: () => _copy(context),
          icon: const Icon(Icons.copy, size: 18),
          label: Text(l10n.licensesCopyButton),
          style: TextButton.styleFrom(visualDensity: VisualDensity.compact),
        ),
        const SizedBox(width: 8),
        TextButton.icon(
          onPressed: () => _share(context),
          icon: const Icon(Icons.share, size: 18),
          label: Text(l10n.licensesShareButton),
          style: TextButton.styleFrom(visualDensity: VisualDensity.compact),
        ),
      ],
    );
  }
}
