import 'package:flutter/material.dart';
import '../../l10n/gen/app_localizations.dart';

// Shows the name of the subgroup, or a general hint if it is unknown.
Widget subgroupInfoPill(BuildContext context, {String? groupName}) {
  return Container(
    padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 12),
    decoration: BoxDecoration(
      color: Colors.grey.withValues(alpha: 0.25),
      borderRadius: BorderRadius.circular(10),
    ),
    child: Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        const Icon(Icons.info_outline, size: 18, color: Colors.blueGrey),
        const SizedBox(width: 8),
        Flexible(
          child: Text(
            groupName != null
                ? AppLocalizations.of(context)!.protocolSubgroupInfoNamed(groupName)
                : AppLocalizations.of(context)!.protocolSubgroupInfo,
            style: const TextStyle(fontSize: 13, color: Colors.blueGrey),
            overflow: TextOverflow.ellipsis,
            maxLines: 1,
          ),
        ),

      ],
    ),
  );
}