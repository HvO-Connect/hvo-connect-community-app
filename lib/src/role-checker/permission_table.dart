import 'package:flutter/cupertino.dart';
import 'package:app/l10n/gen/app_localizations.dart';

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
      case Permission.readChildGroupProtocols:
        return loc.permissionReadChildGroupProtocolsDescription;
      case Permission.manageProtocols:
        return loc.permissionManageProtocolsDescription;
      case Permission.manageChildGroupProtocols:
        return loc.permissionManageChildGroupProtocolsDescription;
      case Permission.downloadOwnProtocols:
        return loc.permissionDownloadOwnProtocolsDescription;
      case Permission.writeTemplates:
        return loc.permissionWriteTemplatesDescription;
      case Permission.readTemplates:
        return loc.permissionReadTemplatesDescription;
      case Permission.fullAccessTemplates:
        return loc.permissionFullAccessTemplatesDescription;
      case Permission.manageTemplates:
        return loc.permissionManageTemplatesDescription;
      case Permission.deleteRole:
        return loc.permissionDeleteRoleDescription;
      case Permission.createRole:
        return loc.permissionCreateRoleDescription;
      case Permission.manageGroup:
        return loc.permissionManageGroupDescription;
      case Permission.deleteGroup:
        return loc.permissionDeleteGroupDescription;
      case Permission.createGroup:
        return loc.permissionCreateGroupDescription;
      case Permission.readStatistics:
        return loc.permissionReadStatisticsDescription;
      case Permission.readChildGroupStatistics:
        return loc.permissionReadChildGroupStatisticsDescription;
      case Permission.manageVehicles:
        return loc.permissionManageVehiclesDescription;
      case Permission.systemExport:
        return loc.permissionSystemExportDescription;
      case Permission.manageAddressBook:
        return loc.permissionManageAddressBookDescription;
      case Permission.manageBranding:
        return loc.permissionManageBrandingDescription;
      default:
        return description;
    }
  }
}

enum Permission implements Comparable<Permission>{
  readProtocols(
    label: 'read_protocols',
    description: 'Erlaubt das Lesen von Protokollen',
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
    context: {},
  ),
  readGroupProtocols(
    label: 'read_group_protocols',
    description: 'Erlaubt das Lesen von Protokollen von Gruppenmitgliedern',
    context: {PermissionContext.applicationWide, PermissionContext.group},
  ),
  writeGroupProtocols(
    label: 'write_group_protocols',
    description: 'Erlaubt das Bearbeiten von Protokollen von Gruppenmitgliedern',
    context: {},
  ),
  fullAccessGroupProtocols(
    label: 'full_access_group_protocols',
    description: 'Beinhaltet read_group_protocols und write_group_protocols',
    context: {},
  ),
  readChildGroupProtocols(
    label: 'read_child_group_protocols',
    description: 'Erlaubt das Lesen von Protokollen aller Subgruppen',
    context: {PermissionContext.applicationWide, PermissionContext.group},
  ),
  manageProtocols(
    label: 'manage_protocols',
    description: 'Erlaubt Zugriff auf das Approval-System',
    context: {PermissionContext.applicationWide, PermissionContext.group},
  ),
  manageChildGroupProtocols(
    label: 'manage_child_group_protocols',
    description: 'Erlaubt Zugriff auf das Approval-System für Subgruppen',
    context: {PermissionContext.applicationWide, PermissionContext.group},
  ),
  downloadOwnProtocols(
    label: 'download_own_protocols',
    description: 'Erlaubt das downloaden von eigenen Protokollen',
    context: {PermissionContext.group},
  ),
  writeTemplates(
    label: 'write_templates',
    description: 'Erlaubt die Bearbeitung und Erstellung von Protokollvorlagen',
    context: {PermissionContext.applicationWide, PermissionContext.group},
  ),
  readTemplates(
    label: 'read_templates',
    description: 'Erlaubt das Auslesen von Protokollvorlagen (für jeden Nutzer notwendig!)',
    context: {PermissionContext.applicationWide, PermissionContext.group},
  ),
  fullAccessTemplates(
    label: 'full_access_templates',
    description: 'Beinhalte read_templates und write_templates',
    context: {},
  ),
  manageTemplates(
    label: 'manage_templates',
    description: 'Erlaubt das Löschen von Vorlagen',
    context: {PermissionContext.applicationWide, PermissionContext.group},
  ),
  deleteRole(
    label: 'delete_role',
    description: 'Erlaubt es Rollen einer Gruppe zu löschen',
    context: {PermissionContext.applicationWide, PermissionContext.group},
  ),
  createRole(
    label: 'create_role',
    description: 'Erlaubt es Rollen zu erstellen und Berechtigungen zuzuweisen',
    context: {PermissionContext.applicationWide, PermissionContext.group},
  ),
  manageGroup(
    label: 'manage_group',
    description: 'Erlaubt es allgemeine Anpassung an der Gruppe vorzunehmen, bspw. das hinzufügen/entfernen von Mitgliedern',
    context: {PermissionContext.applicationWide, PermissionContext.group},
  ),
  deleteGroup(
    label: 'delete_group',
    description: 'Erlaubt es Gruppen zu archivieren',
    context: {PermissionContext.applicationWide, PermissionContext.group},
  ),
  createGroup(
    label: 'create_group',
    description: 'Erlaubt es Gruppen zu erstellen',
    context: {PermissionContext.applicationWide, PermissionContext.group},
  ),
  readStatistics(
    label: 'read_statistics',
    description: 'Erlaubt es Statistiken einzusehen',
    context: {PermissionContext.applicationWide, PermissionContext.group},
  ),
  readChildGroupStatistics(
    label: 'read_child_group_statistics',
    description: 'Erlaubt es, Statistiken aller Subgruppen einzusehen (zusätzlich zu read_statistics)',
    context: {PermissionContext.applicationWide, PermissionContext.group},
  ),
  editHierarchy(
    label: 'edit_hierarchy',
    description: 'Es erlaubt das Anlegen und Bearbeiten von Untergruppen.',
    context: {PermissionContext.applicationWide, PermissionContext.group},
  ),
  manageVehicles(
    label: 'manage_vehicles',
    description: 'Erlaubt es Fahrzeuge einer Gruppe anzulegen, zu bearbeiten und zu archivieren.',
    context: {PermissionContext.applicationWide, PermissionContext.group},
  ),
  systemExport(
    label: 'system:export',
    description: 'Erlaubt den Export und Import von Systemdaten (verschlüsselt).',
    context: {PermissionContext.applicationWide},
  ),
  manageAddressBook(
    label: 'system:manage_address_book',
    description: 'Erlaubt es, die Adressliste herunterzuladen und zu ersetzen.',
    context: {PermissionContext.applicationWide},
  ),
  manageBranding(
    label: 'system:manage_branding',
    description: 'Erlaubt es, das Logo für PDFs hochzuladen und zu entfernen.',
    context: {PermissionContext.applicationWide},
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