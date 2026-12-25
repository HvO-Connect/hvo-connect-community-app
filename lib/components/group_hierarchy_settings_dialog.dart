import 'package:app/components/base_confirmation_dialog.dart';
import 'package:app/components/base_dialog.dart';
import 'package:app/components/permissions_and_groups.dart';
import 'package:app/components/template_info.dart';
import 'package:flutter/material.dart';
import '../src/role-checker/group.dart';
import 'package:app/l10n/gen/app_localizations.dart';

class GroupHierarchySettingsDialog extends StatefulWidget {
  final Group parent;
  final String currentGroupId;
  final List<Group> allGroups;

  const GroupHierarchySettingsDialog({
    super.key,
    required this.parent,
    required this.currentGroupId,
    required this.allGroups,
  });

  @override
  State<GroupHierarchySettingsDialog> createState() => _GroupHierarchySettingsDialogState();
}

class _GroupHierarchySettingsDialogState extends State<GroupHierarchySettingsDialog> {
  final PermissionAndGroupHandler permissionAndGroupHandler = PermissionAndGroupHandler();
  List<TemplateInfo> allowedTemplatesToView = [];
  List<TemplateInfo> allowedTemplatesToEvaluate = [];
  Set<String> allowedToView = {};
  Set<String> allowedToEvaluate = {};
  bool loading = true;
  bool working = false;

  @override
  void initState() {
    super.initState();
    load();
  }

  Future<void> getTemplatesCatalog(String parentId) async {

  }

  int _countDescendants(String groupId) {
    final byId = {for (final g in widget.allGroups) g.id: g};
    final visited = <String>{};
    final queue = <String>[groupId];
    while (queue.isNotEmpty) {
      final current = byId[queue.removeLast()];
      if (current == null) continue;
      for (final childId in current.childIds) {
        if (visited.add(childId)) queue.add(childId);
      }
    }
    return visited.length;
  }

  Future<bool> _confirmBranchRemoval(int descendantCount) async {
    final l10n = AppLocalizations.of(context)!;
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => BaseConfirmationDialog(
        title: l10n.hierarchyTemplatesRemoveBranchConfirmTitle,
        content: l10n.hierarchyTemplatesRemoveBranchConfirmContent(descendantCount),
        confirmText: l10n.yesOption,
        cancelText: l10n.cancel,
        onConfirm: () => Navigator.of(dialogContext).pop(true),
        onCancel: () => Navigator.of(dialogContext).pop(false),
      ),
    );
    return confirmed ?? false;
  }

  Future<void> load() async {
    try {
      final allowedLists = await permissionAndGroupHandler.getTempatesForCurrentAndRootParentGroup(widget.currentGroupId);
      final alreadyAllowedLists = await permissionAndGroupHandler.getAllowedTempatesForChildGroup(widget.parent.id, widget.currentGroupId);
      setState(() {
        allowedTemplatesToView = allowedLists.view;
        allowedTemplatesToEvaluate = allowedLists.evaluate;
        allowedToView = alreadyAllowedLists.view.map((e) => e.id).toSet();
        allowedToEvaluate = alreadyAllowedLists.evaluate.map((e) => e.id).toSet();
        loading = false;
      });
    } catch (e) {
      setState(() {
        loading = false;
      });
    }
  }

  Future<void> toggle(TemplateInfo templateInfo, String list, {bool branch = false}) async {
    setState(() => working = true);

    try {
      final isCurrentlyAllowed = (list == 'view')
          ? allowedToView.contains(templateInfo.id)
          : allowedToEvaluate.contains(templateInfo.id);
      final action = isCurrentlyAllowed ? 'remove' : 'add';

      if (branch && action == 'remove') {
        final descendantCount = _countDescendants(widget.currentGroupId);
        if (descendantCount > 0 && !await _confirmBranchRemoval(descendantCount)) {
          return;
        }
      }

      final results = await permissionAndGroupHandler.putAllowedTempatesForChildGroup(
        widget.parent.id, widget.currentGroupId, templateInfo.id, list, action,
        scope: branch ? 'branch' : null,
      );

      final current = results.firstWhere(
        (r) => r.childId == widget.currentGroupId,
        orElse: () => results.first,
      );
      setState(() {
        allowedToView = current.allowedTemplateIdsToView.toSet();
        allowedToEvaluate = current.allowedTemplateIdsToEvaluate.toSet();
      });
    } finally {
      setState(() => working = false);
    }
  }

  Widget _buildSectionHeader({
    required BuildContext context,
    required IconData icon,
    required String title,
    required String description,
  }) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final tint = isDark ? const Color(0xFF3E525A) : const Color(0xFFE3ECEC);
    final onTint = isDark ? Colors.white : const Color(0xFF3E525A);

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: tint.withValues(alpha: isDark ? 0.35 : 0.6),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, color: onTint, size: 20),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w600, color: onTint),
                ),
                const SizedBox(height: 2),
                Text(
                  description,
                  style: theme.textTheme.bodySmall?.copyWith(color: onTint.withValues(alpha: 0.85)),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildEmptyState(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 10),
      child: Text(
        AppLocalizations.of(context)!.hierarchyTemplatesNoneAvailable,
        style: Theme.of(context).textTheme.bodySmall?.copyWith(
              color: Theme.of(context).disabledColor,
              fontStyle: FontStyle.italic,
            ),
      ),
    );
  }

  Widget _buildToggleButton(BuildContext context, {required bool isOn, required VoidCallback? onPressed}) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final background = isOn
        ? (isDark ? const Color(0xFF4A2A26) : const Color(0xFFFBE4E1))
        : (isDark ? const Color(0xFF3E525A) : const Color(0xFFE3ECEC));
    final foreground = isOn
        ? (isDark ? const Color(0xFFFF8A80) : const Color(0xFFC0392B))
        : (isDark ? Colors.white : const Color(0xFF3E525A));

    return IconButton.filledTonal(
      tooltip: isOn
          ? AppLocalizations.of(context)!.hierarchyTemplateRemoveButton
          : AppLocalizations.of(context)!.hierarchyTemplateAddButton,
      icon: Icon(isOn ? Icons.remove_circle_outline : Icons.add_circle_outline, size: 20),
      style: IconButton.styleFrom(
        backgroundColor: background,
        foregroundColor: foreground,
        minimumSize: const Size(36, 36),
        maximumSize: const Size(36, 36),
        padding: EdgeInsets.zero,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
      ),
      onPressed: onPressed,
    );
  }

  Widget _buildBranchButton(BuildContext context, {required VoidCallback? onPressed}) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final background = isDark ? const Color(0xFF1C3A4D) : const Color(0xFFDCEBF7);
    final foreground = isDark ? const Color(0xFF7FC1EE) : const Color(0xFF1B6CA8);

    return IconButton.filledTonal(
      tooltip: AppLocalizations.of(context)!.hierarchyTemplatesApplyToBranchTooltip,
      icon: const RotatedBox(
        quarterTurns: 2,
        child: Icon(Icons.call_split, size: 18),
      ),
      style: IconButton.styleFrom(
        backgroundColor: background,
        foregroundColor: foreground,
        minimumSize: const Size(36, 36),
        maximumSize: const Size(36, 36),
        padding: EdgeInsets.zero,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
      ),
      onPressed: onPressed,
    );
  }

  Widget _buildTemplateTile(BuildContext context, TemplateInfo t, String list, {required bool hasDescendants}) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final isOn = (list == 'view') ? allowedToView.contains(t.id) : allowedToEvaluate.contains(t.id);

    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      decoration: BoxDecoration(
        color: theme.cardColor,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: theme.dividerColor.withValues(alpha: 0.4)),
      ),
      child: Row(
        children: [
          Icon(
            isOn ? Icons.check_circle : Icons.radio_button_unchecked,
            size: 20,
            color: isOn ? (isDark ? const Color(0xFF82A9B0) : const Color(0xFF4C6E77)) : theme.disabledColor,
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Text(t.name!, style: theme.textTheme.bodyMedium),
          ),
          _buildToggleButton(context, isOn: isOn, onPressed: working ? null : () => toggle(t, list)),
          if (hasDescendants) ...[
            const SizedBox(width: 6),
            _buildBranchButton(context, onPressed: working ? null : () => toggle(t, list, branch: true)),
          ],
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    if (loading) {
      return const Dialog(
        child: SizedBox(
          height: 120,
          child: Center(child: CircularProgressIndicator()),
        ),
      );
    }

    final hasDescendants = _countDescendants(widget.currentGroupId) > 0;
    final l10n = AppLocalizations.of(context)!;

    final content = [
      _buildSectionHeader(
        context: context,
        icon: Icons.visibility_outlined,
        title: l10n.hierarchyTemplatesViewTitle,
        description: l10n.hierarchyTemplatesViewContent,
      ),
      const SizedBox(height: 10),
      if (allowedTemplatesToView.isEmpty)
        _buildEmptyState(context)
      else
        ...allowedTemplatesToView.map((t) => _buildTemplateTile(context, t, 'view', hasDescendants: hasDescendants)),

      const SizedBox(height: 14),

      _buildSectionHeader(
        context: context,
        icon: Icons.fact_check_outlined,
        title: l10n.hierarchyTemplatesEvaluateTitle,
        description: l10n.hierarchyTemplatesEvaluateContent,
      ),
      const SizedBox(height: 10),
      if (allowedTemplatesToEvaluate.isEmpty)
        _buildEmptyState(context)
      else
        ...allowedTemplatesToEvaluate.map((t) => _buildTemplateTile(context, t, 'evaluate', hasDescendants: hasDescendants)),
    ];

    return BaseDialog(
      title: widget.parent.name,
      content: content,
      onClose: () => Navigator.pop(context),
      onSave: () => Navigator.pop(context),
      saveButtonText: l10n.okOption,
    );
  }
}
