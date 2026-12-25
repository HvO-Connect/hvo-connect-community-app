import 'package:flutter/material.dart';
import 'package:app/components/role_widget.dart';
import 'package:app/pages/statistics/statistic_page.dart';
import 'package:app/pages/profile_page.dart';
import 'package:app/pages/create_protocol_templates/overview_protocol_templates.dart';
import 'package:app/pages/evaluate_protocols/overview_evaluate_protocols.dart';
import 'package:app/pages/configure_roles_and_groups/configure_roles_and_groups.dart';
import 'package:app/pages/address_book/address_book_admin_page.dart';
import 'package:app/pages/pdf_logo/pdf_logo_admin_page.dart';
import 'package:app/l10n/gen/app_localizations.dart';
import 'package:app/src/role-checker/permission_table.dart';
import 'package:provider/provider.dart';

import 'notifier/online_status_notifier.dart';

class MoreOptionsMenu extends StatelessWidget {
  const MoreOptionsMenu({super.key});

  static void show(BuildContext context) {
    final theme = Theme.of(context);

    showModalBottomSheet(
      context: context,
      showDragHandle: false,
      backgroundColor: Colors.transparent,
      isScrollControlled: true,
      builder: (_) => SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(12, 0, 12, 24),
          child: Container(
            decoration: BoxDecoration(
              color: theme.colorScheme.surfaceContainerHigh,
              borderRadius: const BorderRadius.vertical(top: Radius.circular(24), bottom: Radius.circular(24)),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withValues(alpha: 0.18),
                  blurRadius: 24,
                  offset: const Offset(0, 8),
                ),
              ],
            ),
            child: const MoreOptionsMenu(),
          ),
        ),
      ),
    );
  }

  void pushWithoutAnimation(BuildContext context, Widget page) {
    Navigator.of(context).pushReplacement(PageRouteBuilder(
      pageBuilder: (_, _, _) => page,
      transitionDuration: Duration.zero,
      reverseTransitionDuration: Duration.zero,
      transitionsBuilder: (_, _, _, child) => child,
    ));
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final theme = Theme.of(context);
    final isOnline = context.watch<OnlineStatusNotifier>().isOnline;

    return Padding(
      padding: const EdgeInsets.fromLTRB(12, 10, 12, 16),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 42,
            height: 4,
            decoration: BoxDecoration(
              color: theme.colorScheme.outlineVariant,
              borderRadius: BorderRadius.circular(999),
            ),
          ),
          const SizedBox(height: 20),
          Flexible(
            child: ListView(
              shrinkWrap: true,
              children: [
                if (isOnline) ...[
                  RoleWidget(
                    requiredPermission: [Permission.readStatistics],
                    allPermissionsRequired: false,
                    blockContent: true,
                    child: _MenuTile(
                      icon: Icons.account_tree_rounded,
                      title: l10n.navBarItemStats,
                      onTap: () {
                        Navigator.of(context).pop();
                        pushWithoutAnimation(context, const StatisticPage());
                      },
                    ),
                  ),
                  RoleWidget(
                    requiredPermission: [
                      Permission.manageTemplates,
                      Permission.writeTemplates,
                    ],
                    allPermissionsRequired: false,
                    blockContent: true,
                    child: _MenuTile(
                      icon: Icons.edit_note_rounded,
                      title: l10n.profileCreateProtocolTemplateButton,
                      onTap: () {
                        Navigator.of(context).pop();
                        pushWithoutAnimation(context, const OverviewProtocolTemplatesPage());
                      },
                    ),
                  ),
                  RoleWidget(
                    requiredPermission: [Permission.manageProtocols, Permission.manageChildGroupProtocols],
                    allPermissionsRequired: false,
                    blockContent: true,
                    child: _MenuTile(
                      icon: Icons.check_circle_rounded,
                      title: l10n.profileEvaluateProtocolTemplateButton,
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
                      Permission.createGroup,
                    ],
                    allPermissionsRequired: false,
                    blockContent: true,
                    child: _MenuTile(
                      icon: Icons.settings_rounded,
                      title: l10n.profileConfigureGroupsAndRolesButton,
                      onTap: () {
                        Navigator.of(context).pop();
                        pushWithoutAnimation(context, const ConfigureRolesAndGroupsPage());
                      },
                    ),
                  ),
                  RoleWidget(
                    requiredPermission: [Permission.manageAddressBook],
                    onlyApplicationPermissions: true,
                    blockContent: true,
                    child: _MenuTile(
                      icon: Icons.menu_book_rounded,
                      title: l10n.addressBookAdmin,
                      onTap: () {
                        Navigator.of(context).pop();
                        pushWithoutAnimation(context, const AddressBookAdminPage());
                      },
                    ),
                  ),
                  RoleWidget(
                    requiredPermission: [Permission.manageBranding],
                    onlyApplicationPermissions: true,
                    blockContent: true,
                    child: _MenuTile(
                      icon: Icons.image_rounded,
                      title: l10n.pdfLogoAdmin,
                      onTap: () {
                        Navigator.of(context).pop();
                        pushWithoutAnimation(context, const PdfLogoAdminPage());
                      },
                    ),
                  ),
                  Padding(
                    padding: const EdgeInsets.symmetric(vertical: 8),
                    child: Divider(
                      height: 1,
                      color: theme.colorScheme.outlineVariant.withValues(alpha: 0.5),
                    ),
                  ),
                ],
                _MenuTile(
                  icon: Icons.person_rounded,
                  title: l10n.profileTitle,
                  onTap: () {
                    Navigator.of(context).pop();
                    pushWithoutAnimation(context, const ProfilePage());
                  },
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _MenuTile extends StatelessWidget {
  final IconData icon;
  final String title;
  final VoidCallback onTap;

  const _MenuTile({
    required this.icon,
    required this.title,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Padding(
      padding: const EdgeInsets.only(bottom: 0),
      child: Material(
        color: theme.colorScheme.surfaceContainerLowest,
        borderRadius: BorderRadius.circular(16),
        child: InkWell(
          borderRadius: BorderRadius.circular(16),
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
            child: Row(
              children: [
                Container(
                  width: 38,
                  height: 38,
                  decoration: BoxDecoration(
                    color: theme.colorScheme.primary.withValues(alpha: 0.10),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Icon(
                    icon,
                    size: 24,
                    color: theme.colorScheme.primary,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    title,
                    style: theme.textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
                Icon(
                  Icons.chevron_right_rounded,
                  color: theme.colorScheme.onSurfaceVariant,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
