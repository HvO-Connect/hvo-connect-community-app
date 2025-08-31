import 'package:flutter/cupertino.dart';
import 'package:flutter_gen/gen_l10n/app_localizations.dart';

enum PermissionContext {
  group,
  applicationWide
}

extension PermissionInclusions on Permission {
  List<Permission> get includes {
    switch (this) {
      case Permission.fullAccessProtocols:
        return [
          Permission.readProtocols,
          Permission.writeProtocols,
        ];
      case Permission.fullAccessGroupProtocols:
        return [
          Permission.readGroupProtocols,
          Permission.writeGroupProtocols,
        ];
      case Permission.fullAccessTemplates:
        return [
          Permission.readTemplates,
          Permission.writeTemplates,
        ];
      default:
        return [];
    }
  }

  Set<Permission> expandAll() {
    final result = <Permission>{};

    void recurse(Permission p) {
      if (result.contains(p)) return;
      result.add(p);
      for (final included in p.includes) {
        recurse(included);
      }
    }

    recurse(this);
    return result;
  }
}

extension LocalizedPermission on Permission {
  String localizedDescription(BuildContext context) {
    final loc = AppLocalizations.of(context)!;
    switch (this) {
      case Permission.readProtocols:
        return loc.permissionReadProtocolsDescription;
      case Permission.writeProtocols:
        return loc.permissionWriteProtocolsDescription;
      case Permission.fullAccessProtocols:
        return loc.permissionFullAccessProtocolsDescription;
      case Permission.readGroupProtocols:
        return loc.permissionReadGroupProtocolsDescription;
      case Permission.writeGroupProtocols:
        return loc.permissionWriteGroupProtocolsDescription;
      case Permission.fullAccessGroupProtocols:
        return loc.permissionFullAccessGroupProtocolsDescription;
      case Permission.manageProtocols:
        return loc.permissionManageProtocolsDescription;
      case Permission.writeTemplates:
        return loc.permissionWriteTemplatesDescription;
      case Permission.readTemplates:
        return loc.permissionReadTemplatesDescription;
      case Permission.fullAccessTemplates:
        return loc.permissionFullAccessTemplatesDescription;
      case Permission.manageTemplates:
        return loc.permissionManageTemplatesDescription;
      case Permission.createRole:
        return loc.permissionCreateRoleDescription;
      case Permission.manageGroup:
        return loc.permissionManageGroupDescription;
      case Permission.createGroup:
        return loc.permissionCreateGroupDescription;
      case Permission.readStatistics:
        return loc.permissionReadStatisticsDescription;
      default:
        return description;
    }
  }
}

enum Permission implements Comparable<Permission>{
  readProtocols(
    label: 'read_protocols',
    description: 'Erlaubt das Auslesen von Protokollen',
    context: {PermissionContext.applicationWide, PermissionContext.group},
  ),
  writeProtocols(
    label: 'write_protocols',
    description: 'Erlaubt die Bearbeitung und Erstellung von neuen Protokollen',
    context: {PermissionContext.applicationWide, PermissionContext.group},
  ),
  fullAccessProtocols(
    label: 'full_access_protocols',
    description: 'Beinhaltet read_protocols und write_protocols',
    context: {PermissionContext.applicationWide, PermissionContext.group},
  ),
  readGroupProtocols(
    label: 'read_group_protocols',
    description: 'Erlaubt das Auslesen von Protokollen von Gruppenmitgliedern',
    context: {PermissionContext.applicationWide, PermissionContext.group},
  ),
  writeGroupProtocols(
    label: 'write_group_protocols',
    description: 'Erlaubt das bearbeiten von Protokollen von Gruppenmitgliedern',
    context: {PermissionContext.applicationWide, PermissionContext.group},
  ),
  fullAccessGroupProtocols(
    label: 'full_access_group_protocols',
    description: 'Beinhaltet read_group_protocols und write_group_protocols',
    context: {PermissionContext.applicationWide, PermissionContext.group},
  ),
  manageProtocols(
    label: 'manage_protocols',
    description: 'Erlaubt das Management von Protokollen und das Approval-System',
    context: {PermissionContext.applicationWide, PermissionContext.group},
  ),
  writeTemplates(
    label: 'write_templates',
    description: 'Erlaubt die Bearbeitung und Erstellung von Protokollvorlagen',
    context: {PermissionContext.applicationWide, PermissionContext.group},
  ),
  readTemplates(
    label: 'read_templates',
    description: 'Erlaubt das Auslesen von Protokollvorlagen',
    context: {PermissionContext.applicationWide, PermissionContext.group},
  ),
  fullAccessTemplates(
    label: 'full_access_templates',
    description: 'Beinhalte read_templates und write_templates',
    context: {PermissionContext.applicationWide, PermissionContext.group},
  ),
  manageTemplates(
    label: 'manage_templates',
    description: 'Erlaubt die Löschung von Templates',
    context: {PermissionContext.applicationWide, PermissionContext.group},
  ),
  createRole(
    label: 'create_role',
    description: 'Erlaubt es Rollen zu erstellen und Berechtigungen zu zuweisen (nur Berechtigungen, welche der Nutzer selbst hat)',
    context: {PermissionContext.applicationWide, PermissionContext.group},
  ),
  manageGroup(
    label: 'manage_group',
    description: 'Erlaubt es allgemeine Anpassung an der Gruppe vorzunehmen bspw.: Namensänderung',
    context: {PermissionContext.applicationWide, PermissionContext.group},
  ),
  createGroup(
    label: 'create_group',
    description: 'Erlaubt es Gruppen zu erstellen',
    context: {PermissionContext.applicationWide},
  ),
  readStatistics(
    label: 'read_statistics',
    description: 'Erlaubt es Statistiken zu sehen',
    context: {PermissionContext.applicationWide, PermissionContext.group},
  );

  final String label;
  final String description;
  final Set<PermissionContext> context;

  const Permission({
    required this.label,
    required this.description,
    required this.context,
  });

  @override
  int compareTo(Permission other) {
    return index.compareTo(other.index);
  }

}