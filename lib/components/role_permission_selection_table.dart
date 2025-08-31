import 'package:flutter/material.dart';
import 'package:app/src/role-checker/permission_table.dart';
import 'package:flutter_gen/gen_l10n/app_localizations.dart';

class RolePermissionSelectionTable extends StatelessWidget {
  final List<Permission> rolePermissions;
  final void Function(Permission) onTogglePermission;
  final PermissionContext contextType;

  const RolePermissionSelectionTable({super.key,
    required this.rolePermissions,
    required this.onTogglePermission,
    required this.contextType,
  });

  @override
  Widget build(BuildContext context) {
    final filteredPermissions = Permission.values.where((p) {
      return p.context.contains(contextType);
    }).toList();

    return Card(
      elevation: 3,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
      ),
      child: SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 700),
          child: SingleChildScrollView(
            scrollDirection: Axis.vertical,
            child: DataTable(
              dataRowMaxHeight: double.infinity,
              headingRowColor: WidgetStateColor.resolveWith(
                      (states) => Colors.blueGrey.shade100),
              dataRowColor: WidgetStateColor.resolveWith(
                      (states) => Colors.white.withOpacity(0.5)),
              columns: [
                DataColumn(
                  label: Text(
                    AppLocalizations.of(context)!.configureGroupsAndRolesFirstColumn,
                    style: const TextStyle(fontWeight: FontWeight.bold),
                  ),
                ),
                DataColumn(
                  label: Text(
                    AppLocalizations.of(context)!.configureGroupsAndRolesThirdColumn,
                    style: const TextStyle(fontWeight: FontWeight.bold),
                  ),
                ),
                DataColumn(
                  label: Text(
                    AppLocalizations.of(context)!.configureGroupsAndRolesSecondColumn,
                    style: const TextStyle(fontWeight: FontWeight.bold),
                  ),
                ),
              ],
              rows: filteredPermissions.map((permission) {
                final bool isAssigned = rolePermissions.contains(permission);
                return DataRow(
                  cells: [
                    DataCell(
                      Text(
                        permission.label,
                        softWrap: true,
                      ),
                    ),
                    DataCell(
                      ElevatedButton(
                        style: ElevatedButton.styleFrom(
                          backgroundColor: isAssigned ? Colors.red : Colors.green,
                          padding: const EdgeInsets.symmetric(
                            horizontal: 12,
                            vertical: 8,
                          ),
                        ),
                        onPressed: () => onTogglePermission(permission),
                        child: Text(
                          isAssigned
                              ? AppLocalizations.of(context)!
                              .configureGroupsAndRolesRemoveSpecificRole
                              : AppLocalizations.of(context)!
                              .configureGroupsAndRolesAddSpecificRole,
                          style: const TextStyle(fontSize: 14),
                        ),
                      ),
                    ),
                    DataCell(
                      Text(
                        permission.localizedDescription(context),
                        softWrap: true,
                      ),
                    ),
                  ],
                );
              }).toList(),
            ),
          ),
        ),
      ),
    );
  }
}
