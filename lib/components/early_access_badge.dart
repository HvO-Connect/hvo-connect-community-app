import 'package:app/config/app_config.dart';
import 'package:app/components/app_version.dart';
import 'package:app/components/help_links.dart';
import 'package:app/l10n/gen/app_localizations.dart';
import 'package:flutter/material.dart';

// Early access marker, as icon only or as chip.
class EarlyAccessBadge extends StatelessWidget {
  const EarlyAccessBadge({super.key, this.compact = false});
  final bool compact;

  @override
  Widget build(BuildContext context) {
    if (!AppVersion.instance.earlyAccess) return const SizedBox.shrink();
    final l10n = AppLocalizations.of(context)!;
    final color = Theme.of(context).colorScheme.primary;

    if (compact) {
      return IconButton(
        icon: Icon(Icons.rocket_launch_outlined, size: 20, color: color),
        tooltip: l10n.earlyAccessSheetTitle,
        visualDensity: VisualDensity.compact,
        onPressed: () => _showSheet(context),
      );
    }
    return InkWell(
      borderRadius: BorderRadius.circular(10),
      onTap: () => _showSheet(context),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
        decoration: BoxDecoration(
          color: color.withValues(alpha: 0.12),
          borderRadius: BorderRadius.circular(10),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.rocket_launch_outlined, size: 14, color: color),
            const SizedBox(width: 4),
            Text(
              l10n.earlyAccessBadgeLabel,
              style: Theme.of(context).textTheme.labelSmall?.copyWith(color: color, fontWeight: FontWeight.w600),
            ),
          ],
        ),
      ),
    );
  }

  void _showSheet(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final downloadUrl = AppVersion.instance.earlyAccessUrl;
    showModalBottomSheet<void>(
      context: context,
      showDragHandle: true,
      builder: (sheetContext) => SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(24, 0, 24, 16),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(l10n.earlyAccessSheetTitle, style: Theme.of(context).textTheme.titleLarge),
              const SizedBox(height: 12),
              Text(l10n.earlyAccessSheetMessage),
              const SizedBox(height: 24),
              ElevatedButton(
                onPressed: () => openHelpLink(sheetContext, earlyAccessGuideUrl()),
                child: Text(l10n.earlyAccessGuideButton),
              ),
              if (downloadUrl != null)
                TextButton(
                  onPressed: () => openHelpLink(sheetContext, downloadUrl),
                  child: Text(l10n.earlyAccessDownloadLatest),
                ),
              TextButton(
                onPressed: () => openHelpLink(sheetContext, AppConfig.earlyAccessUrl),
                child: Text(l10n.earlyAccessMoreInfo),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
