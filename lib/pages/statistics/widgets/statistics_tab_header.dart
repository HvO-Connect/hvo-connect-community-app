import 'package:flutter/material.dart';
import 'package:app/l10n/gen/app_localizations.dart';
import 'package:app/components/base_info_dialog.dart';

class StatisticsTabHeader extends StatelessWidget {
  final String title;
  final String subtitle;
  final List<String> infoParagraphs;
  final bool csvComingSoon;

  const StatisticsTabHeader({
    super.key,
    required this.title,
    required this.subtitle,
    required this.infoParagraphs,
    this.csvComingSoon = false,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final theme = Theme.of(context);

    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Wrap(
                spacing: 8,
                runSpacing: 4,
                crossAxisAlignment: WrapCrossAlignment.center,
                children: [
                  Text(
                    title,
                    style: theme.textTheme.titleLarge?.copyWith(fontWeight: FontWeight.bold),
                  ),
                  if (csvComingSoon)
                    Tooltip(
                      message: l10n.statisticsCsvExtendedComingSoon,
                      child: Container(
                        padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                        decoration: BoxDecoration(
                          color: Colors.orange.shade50,
                          borderRadius: BorderRadius.circular(8),
                          border: Border.all(color: Colors.orange.shade200),
                        ),
                        child: Text(
                          l10n.statisticsCsvComingSoonChip,
                          style: TextStyle(
                            fontSize: 11,
                            fontWeight: FontWeight.w600,
                            color: Colors.orange.shade800,
                          ),
                        ),
                      ),
                    ),
                ],
              ),
              const SizedBox(height: 4),
              Text(
                subtitle,
                style: theme.textTheme.bodyMedium?.copyWith(color: theme.colorScheme.onSurfaceVariant),
              ),
            ],
          ),
        ),
        InfoIconButton(
          dialogTitle: title,
          dialogContent: infoParagraphs.join('\n\n'),
          confirmText: l10n.okOption,
        ),
      ],
    );
  }
}
