import 'package:flutter/material.dart';
import 'package:app/l10n/gen/app_localizations.dart';
import 'base_field_widget.dart';
import 'field_card_style.dart';

abstract class ReadableFieldWidget extends BaseFieldWidget{

  ReadableFieldWidget({
    required super.category,
    required super.id,
    required super.name,
    required super.mandatory,
    required super.deactivateMandatory,
    super.mandatoryDeactivatedByRuleset = false,
  });

  @override
  Widget buildFieldWidget(BuildContext context);

  Widget buildBaseFieldWidget(BuildContext context, Widget fieldContent) {
    final palette = FieldCardPalette.of(context);
    final statusBarColor = mandatoryStatusColor(palette);

    return Card(
      clipBehavior: Clip.antiAlias,
      elevation: 1,
      shadowColor: palette.shadow,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(fieldCardRadius),
      ),
      child: Container(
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
                    style: Theme.of(context)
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
                          mandatoryDeactivatedByRuleset
                              ? AppLocalizations.of(context)!.mandatoryFieldDeactivatedByRuleset
                              : AppLocalizations.of(context)!.mandatoryFieldDeactivatedTooltip,
                          style: TextStyle(color: palette.deactivatedBar, fontSize: 12.5),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            const SizedBox(height: 8),
            buildReadOnlyValueBox(context, fieldContent),
          ],
        ),
      ),
      ),
    );
  }
}
