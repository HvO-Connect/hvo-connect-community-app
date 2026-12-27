import 'package:app/l10n/gen/app_localizations.dart';
import 'package:flutter/material.dart';

class InheritedVehicleBadge extends StatelessWidget {
  const InheritedVehicleBadge({super.key});

  @override
  Widget build(BuildContext context) {
    final loc = AppLocalizations.of(context)!;
    final color = Colors.redAccent;
    return Tooltip(
      message: loc.vehicleInheritedTooltip,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 1),
        decoration: BoxDecoration(
          color: color.withValues(alpha: 0.12),
          borderRadius: BorderRadius.circular(6),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.subdirectory_arrow_right, size: 11, color: color),
            const SizedBox(width: 2),
            Text(
              loc.vehicleInheritedBadge,
              style: TextStyle(fontSize: 10, fontWeight: FontWeight.w600, color: color),
            ),
          ],
        ),
      ),
    );
  }
}
