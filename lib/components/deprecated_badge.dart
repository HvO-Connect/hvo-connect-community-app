import 'package:flutter/material.dart';
import 'package:app/l10n/gen/app_localizations.dart';

class DeprecatedBadge extends StatelessWidget {
  final String? tooltip;

  const DeprecatedBadge({super.key, this.tooltip});

  @override
  Widget build(BuildContext context) {
    final badge = Container(
      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
      decoration: BoxDecoration(
        color: Colors.orange.shade100,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: Colors.orange.shade300),
      ),
      child: Text(
        AppLocalizations.of(context)!.deprecatedFieldBadge,
        style: TextStyle(
          fontSize: 11,
          fontWeight: FontWeight.w600,
          color: Colors.orange.shade900,
        ),
      ),
    );

    if (tooltip == null) return badge;
    return Tooltip(message: tooltip!, child: badge);
  }
}

class NewBadge extends StatelessWidget {
  final String? tooltip;

  const NewBadge({super.key, this.tooltip});

  @override
  Widget build(BuildContext context) {
    final badge = Container(
      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
      decoration: BoxDecoration(
        color: Colors.green.shade100,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: Colors.green.shade300),
      ),
      child: Text(
        AppLocalizations.of(context)!.newFieldBadge,
        style: TextStyle(
          fontSize: 11,
          fontWeight: FontWeight.w600,
          color: Colors.green.shade900,
        ),
      ),
    );

    if (tooltip == null) return badge;
    return Tooltip(message: tooltip!, child: badge);
  }
}
