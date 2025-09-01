import 'package:flutter/material.dart';
import 'package:app/components/role_widget.dart';
import 'package:app/pages/statistics/statistic_page.dart';
import 'package:app/pages/profile_page.dart';
import 'package:app/pages/create_protocol_templates/overview_protocol_templates.dart';
import 'package:app/pages/evaluate_protocols/overview_evaluate_protocols.dart';
import 'package:app/pages/configure_roles_and_groups/configure_roles_and_groups.dart';
import 'package:flutter_gen/gen_l10n/app_localizations.dart';
import 'package:app/src/role-checker/permission_table.dart';
import 'package:provider/provider.dart';

import 'notifier/online_status_notifier.dart';

class MoreOptionsMenu extends StatelessWidget {
  const MoreOptionsMenu({super.key});

  static void show(BuildContext context) {
    showModalBottomSheet(
      context: context,
      showDragHandle: true,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
      ),
      builder: (_) => const MoreOptionsMenu(),
    );
  }

  void pushWithoutAnimation(BuildContext context, Widget page) {
    Navigator.of(context).pushReplacement(PageRouteBuilder(
      pageBuilder: (_, __, ___) => page,
      transitionDuration: Duration.zero,
      reverseTransitionDuration: Duration.zero,
      transitionsBuilder: (_, __, ___, child) => child,
    ));
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;

    final isOnline = context.watch<OnlineStatusNotifier>().isOnline;

    return ListView(
      shrinkWrap: true,
      children: [
        if (isOnline) ...[
          RoleWidget(
            requiredPermission: [
              Permission.readStatistics,
            ],
            allPermissionsRequired: false,
            blockContent: true,
            child: ListTile(
              leading: Icon(Icons.account_tree),
              title: Text(l10n.navBarItemStats),
              onTap: () {
                Navigator.of(context).pop();
                pushWithoutAnimation(context, const StatisticPage());
              },
            ),
          ),
          RoleWidget(
            requiredPermission: [
              Permission.manageTemplates,
              Permission.writeTemplates
            ],
            allPermissionsRequired: false,
            blockContent: true,
            child: ListTile(
              leading: Icon(Icons.create),
              title: Text(l10n.profileCreateProtocolTemplateButton),
              onTap: () {
                Navigator.of(context).pop();
                pushWithoutAnimation(context, const OverviewProtocolTemplatesPage());
              },
            ),
          ),
          RoleWidget(
            requiredPermission: [Permission.manageProtocols],
            blockContent: true,
            child: ListTile(
              leading: Icon(Icons.check_circle),
              title: Text(l10n.profileEvaluateProtocolTemplateButton),
              onTap: () {
                Navigator.of(context).pop();
                pushWithoutAnimation(context, const OverviewEvaluateProtocolsPage());
              },
            ),
          ),
          RoleWidget(
            requiredPermission: [
              Permission.createRole,
              Permission.manageGroup,
              Permission.createGroup
            ],
            allPermissionsRequired: false,
            blockContent: true,
            child: ListTile(
              leading: Icon(Icons.settings),
              title: Text(l10n.profileConfigureGroupsAndRolesButton),
              onTap: () {
                Navigator.of(context).pop();
                pushWithoutAnimation(context, const ConfigureRolesAndGroupsPage());
              },
            ),
          ),
        ],
        const Divider(),
        ListTile(
          leading: Icon(Icons.person),
          title: Text(l10n.profileTitle),
          onTap: () {
            Navigator.of(context).pop();
            pushWithoutAnimation(context, const ProfilePage());
          },
        ),
      ],
    );
  }
}
