import 'package:app/pages/home_page.dart';
import 'package:flutter/material.dart';
import 'package:app/components/notifier/user_manager_notifier.dart';
import 'package:app/l10n/gen/app_localizations.dart';
import 'package:provider/provider.dart';
import 'package:app/src/role-checker/permission_table.dart';

class RoleWidget extends StatelessWidget {
  final List<Permission> requiredPermission;
  final bool allPermissionsRequired;
  final Widget child;
  final bool blockContent;
  final Widget? fallback;
  final bool onlyApplicationPermissions;

  const RoleWidget({
    super.key,
    required this.requiredPermission,
    this.allPermissionsRequired = true,
    required this.child,
    this.blockContent = false,
    this.fallback,
    this.onlyApplicationPermissions = false,
  });

  @override
  Widget build(BuildContext context) {
    final userManager = context.watch<UserManager>();
    bool hasPermission;
    if (allPermissionsRequired) {
      hasPermission = requiredPermission.every(
            (perm) => userManager.hasPermission(
              perm,
              checkApplication: true,
              checkGroups: !onlyApplicationPermissions,
        ),
      );
    } else {
      hasPermission = requiredPermission.any(
            (perm) => userManager.hasPermission(
              perm,
              checkApplication: true,
              checkGroups: !onlyApplicationPermissions,
        ),
      );
    }

    if (hasPermission) {
      return child;
    }

    if (fallback != null) {
      return fallback!;
    }

      if (blockContent) {
        return const SizedBox.shrink();
      }

      return Center(
        child: Card(
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
          elevation: 2,
          color: Colors.red.shade50,
          margin: const EdgeInsets.symmetric(horizontal: 24),
          child: Padding(
            padding: const EdgeInsets.all(24.0),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(Icons.error_outline, color: Colors.red.shade700, size: 60),
                const SizedBox(height: 12),
                Text(
                  AppLocalizations.of(context)!.notEnoughPermissions,
                  style: TextStyle(
                    fontSize: 18,
                    color: Colors.red.shade800,
                    fontWeight: FontWeight.w600,
                  ),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 16),
                ElevatedButton.icon(
                  onPressed: () {
                    if (Navigator.canPop(context)) {
                      Navigator.pop(context);
                    } else {
                      Navigator.of(context).pushAndRemoveUntil(
                          MaterialPageRoute(builder: (context) => const HomePage()), (route) => false,);
                    }
                  },
                  icon: const Icon(Icons.arrow_back),
                  label: Text(AppLocalizations.of(context)!.previousCategory),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.red.shade600,
                    foregroundColor: Colors.white,
                  ),
                ),
              ],
            ),
          ),
        ),
      );
    }
}
