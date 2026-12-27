import 'package:app/components/app_logger.dart';
import 'package:flutter/material.dart';
import 'package:app/l10n/gen/app_localizations.dart';
import 'package:provider/provider.dart';
import 'package:app/components/notifier/category_change_notifier.dart';
import 'base_field_widget.dart';
import 'field_card_style.dart';
import 'field_header_row.dart';

// Button in the header row of a field, e.g. a scan.
@immutable
class FieldHeaderAction {
  final Key? key;
  final String label;
  final IconData icon;
  final VoidCallback onPressed;

  // Shows a spinner instead of the icon and disables the button.
  final bool busy;

  const FieldHeaderAction({
    this.key,
    required this.label,
    required this.icon,
    required this.onPressed,
    this.busy = false,
  });
}

// Base class of all fillable fields.
// Every field has to redraw itself after a change, because the page
// is only rebuilt when the mandatory status of the category changes.
abstract class FillableFieldWidget extends BaseFieldWidget{
  bool ableToDeactivateMandatory;

  FillableFieldWidget({
    required super.id,
    required super.name,
    required super.mandatory,
    required this.ableToDeactivateMandatory,
    super.deactivateMandatory = false,
    super.mandatoryDeactivatedByRuleset = false,
    required super.category,
  });

  Map<String, dynamic> toJson();

  @override
  Widget buildFieldWidget(BuildContext context, [Function(String)? onValueChange]);

  // Lets a field replace the notice shown when mandatory is deactivated.
  // Null keeps the default text.
  String? deactivatedMandatoryNoticeOverride(BuildContext context) => null;

  Widget buildBaseFieldWidget(
    BuildContext context,
    Widget fieldContent, {
    Function(String)? onValueChange,
    FieldHeaderAction? action,
    Widget? textAction,
  }) {
    final notifier = Provider.of<MandatoryStatusNotifier>(context);

    final palette = FieldCardPalette.of(context);

    return Card(
      clipBehavior: Clip.antiAlias,
      elevation: 1,
      shadowColor: palette.shadow,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(fieldCardRadius),
      ),
      child: StatefulBuilder(builder: (context, setState) {
        final statusBarColor = mandatoryStatusColor(palette);
        return Container(
        decoration: statusBarColor != null
            ? BoxDecoration(
                border: Border(
                  left: BorderSide(color: statusBarColor, width: 4),
                ),
              )
            : null,
        child: Padding(
        padding: fieldCardPadding,
        child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Expanded(
                    child: Text(
                      name,
                      style: Theme
                          .of(context)
                          .textTheme
                          .bodyLarge
                          ?.copyWith(fontWeight: FontWeight.w600),
                      softWrap: true,
                      overflow: TextOverflow.visible,
                    ),
                  ),
                  if (mandatory && !effectiveDeactivateMandatory)
                    Tooltip(
                      message: AppLocalizations.of(context)!.mandatoryFieldIconTooltip,
                      child: Padding(
                        padding: const EdgeInsets.only(left: 8.0, top: 6),
                        child: buildMandatoryDot(context, palette),
                      ),
                    ),
                ],
              ),
              if (mandatory && effectiveDeactivateMandatory)
                Padding(
                  padding: const EdgeInsets.only(top: 8),
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                    decoration: BoxDecoration(
                      color: palette.deactivatedBackground,
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(Icons.info_outline, size: 14, color: palette.deactivatedBar),
                        const SizedBox(width: 6),
                        Flexible(
                          child: Text(
                            deactivatedMandatoryNoticeOverride(context) ??
                                (mandatoryDeactivatedByRuleset
                                    ? AppLocalizations.of(context)!.mandatoryFieldDeactivatedByRuleset
                                    : AppLocalizations.of(context)!.mandatoryFieldDeactivatedTooltip),
                            style: TextStyle(color: palette.deactivatedBar, fontSize: 12.5),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              if (ableToDeactivateMandatory)
                Row(
                  children: [
                    if (ableToDeactivateMandatory)
                      Tooltip(
                        message: deactivateMandatory
                            ? AppLocalizations.of(context)!.activateMandatory
                            : AppLocalizations.of(context)!.deactivateMandatory,
                        child: Transform.scale(
                          scale: 1,
                          child: Switch(
                            value: mandatoryDeactivatedByRuleset
                                ? false
                                : !deactivateMandatory,
                            activeThumbColor: palette.mandatoryDot,
                            inactiveThumbColor: Colors.grey,
                            onChanged: mandatoryDeactivatedByRuleset
                                ? null
                                : (value) async {
                              setState(() {
                                  deactivateMandatory = !deactivateMandatory;
                                  final field = category.elements.firstWhere((field) => field.id == id);
                                  field.deactivateMandatory = deactivateMandatory;
                                  notifier.updateOneStatuses(category);
                                  AppLogger.d("Updated field deactivateMandatory with value: ${field.deactivateMandatory}");
                                });
                              },
                          ),
                        ),
                      ),
                    if (ableToDeactivateMandatory)
                      const SizedBox(width: 4),
                    if (action != null)
                      Expanded(
                        child: Align(
                          alignment: Alignment.centerRight,
                          child: _buildHeaderAction(action),
                        ),
                      ),
                  ],
                ),
              if (ableToDeactivateMandatory && textAction != null) textAction,
              if (!ableToDeactivateMandatory && (action != null || textAction != null))
                FieldHeaderRow(
                  leading: textAction,
                  trailing: action == null ? null : _buildHeaderAction(action),
                ),
              const SizedBox(height: 8),
              fieldContent,
            ],
          ),
        ),
        );
      }),
    );
  }

  Widget _buildHeaderAction(FieldHeaderAction action) {
    return OutlinedButton.icon(
      key: action.key,
      onPressed: action.busy ? null : action.onPressed,
      icon: action.busy
          ? const SizedBox(width: 18, height: 18, child: CircularProgressIndicator(strokeWidth: 2))
          : Icon(action.icon, size: 18),
      label: Text(action.label, maxLines: 1, overflow: TextOverflow.ellipsis),
    );
  }
}