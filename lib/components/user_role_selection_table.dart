import 'package:flutter/material.dart';
import 'package:app/src/role-checker/role.dart';
import 'package:flutter_gen/gen_l10n/app_localizations.dart';

class UserRoleSelectionTable extends StatelessWidget {
  final List<Role> roles;
  final bool Function(Role role) isUserInRole;
  final void Function(Role role) onToggleRole;
  final String headerLabel;

  const UserRoleSelectionTable({
    super.key,
    required this.roles,
    required this.isUserInRole,
    required this.onToggleRole,
    required this.headerLabel,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      elevation: 3,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
      ),
      child: SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 700),
          child: DataTable(
            headingRowColor: WidgetStateColor.resolveWith(
                    (states) => Colors.blueGrey.shade100),
            dataRowColor: WidgetStateColor.resolveWith(
                    (states) => Colors.white.withOpacity(0.5)),
            columns: [
              DataColumn(
                label: Text(
                  headerLabel,
                  style: const TextStyle(fontWeight: FontWeight.bold),
                ),
              ),
              const DataColumn(label: SizedBox()),
            ],
            rows: roles.map((role) {
              final bool assigned = isUserInRole(role);
              return DataRow(
                cells: [
                  DataCell(
                    Text(
                      role.name,
                      style: const TextStyle(fontSize: 16),
                    ),
                  ),
                  DataCell(
                    ElevatedButton(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: assigned ? Colors.red : Colors.green,
                        padding: const EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 8,
                        ),
                      ),
                      onPressed: () => onToggleRole(role),
                      child: Text(
                        assigned
                            ? AppLocalizations.of(context)!
                            .configureGroupsAndRolesRemoveSpecificRole
                            : AppLocalizations.of(context)!
                            .configureGroupsAndRolesAddSpecificRole,
                        style: const TextStyle(fontSize: 14),
                      ),
                    ),
                  ),
                ],
              );
            }).toList(),
          ),
        ),
      ),
    );
  }
}
