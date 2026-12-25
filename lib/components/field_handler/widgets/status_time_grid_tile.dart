import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:app/components/app_time_picker.dart';
import 'package:app/components/time/local_date_time.dart';
import 'package:app/components/field_handler/widgets/field_card_style.dart';
import 'package:app/l10n/gen/app_localizations.dart';

const double _kStatusTimesGridSpacing = 10;
const double _kStatusTimesMinTileWidth = 108;

Widget buildStatusTimesGrid(List<Widget> tiles) {
  return LayoutBuilder(
    builder: (context, constraints) {
      final columns =
          (((constraints.maxWidth + _kStatusTimesGridSpacing) /
                      (_kStatusTimesMinTileWidth + _kStatusTimesGridSpacing))
                  .floor())
              .clamp(2, 3);

      final tileWidth =
          (constraints.maxWidth - (columns - 1) * _kStatusTimesGridSpacing) /
          columns;

      final rows = <Widget>[];
      for (var i = 0; i < tiles.length; i += columns) {
        final rowTiles = tiles.sublist(
          i,
          i + columns > tiles.length ? tiles.length : i + columns,
        );

        rows.add(
          Padding(
            padding: EdgeInsets.only(
              bottom: i + columns < tiles.length ? _kStatusTimesGridSpacing : 0,
            ),

            child: IntrinsicHeight(
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  for (var j = 0; j < rowTiles.length; j++) ...[
                    if (j > 0) const SizedBox(width: _kStatusTimesGridSpacing),
                    SizedBox(width: tileWidth, child: rowTiles[j]),
                  ],
                ],
              ),
            ),
          ),
        );
      }

      return Column(children: rows);
    },
  );
}

class StatusTimeGridTile extends StatelessWidget {
  static const double _iconSlotSize = 32;

  final String label;
  final String rawValue;
  final bool isDate;
  final bool hasDuplicateValue;
  final VoidCallback? onQuickSet;
  final ValueChanged<String>? onManualSet;
  final VoidCallback? onClear;

  const StatusTimeGridTile({
    super.key,
    required this.label,
    required this.rawValue,
    required this.isDate,
    this.hasDuplicateValue = false,
    this.onQuickSet,
    this.onManualSet,
    this.onClear,
  });

  bool get readOnly => onQuickSet == null && onManualSet == null;

  String _readableValue() {
    if (rawValue.isEmpty) return '';
    if (!isDate) return LocalDateTimeCodec.displayTime(rawValue);

    final date = _parsedDate();
    return date == null ? rawValue : DateFormat('dd.MM.yy').format(date);
  }

  DateTime? _parsedDate() => LocalDateTimeCodec.decodeDate(rawValue);

  TimeOfDay? _parsedTime() => LocalDateTimeCodec.decodeTime(rawValue);

  Future<void> _openPicker(BuildContext context) async {
    if (isDate) {
      final selected = await showDatePicker(
        context: context,
        initialDate: _parsedDate() ?? DateTime.now(),
        firstDate: DateTime(1900),
        lastDate: DateTime(2100),
      );
      if (selected != null) {
        onManualSet?.call(LocalDateTimeCodec.encodeDate(selected));
      }
    } else {
      final selected = await showAppTimePicker(
        context,
        initialTime: _parsedTime() ?? TimeOfDay.now(),
      );
      if (selected != null) {
        onManualSet?.call(LocalDateTimeCodec.encodeTimeShort(selected.hour, selected.minute));
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final palette = FieldCardPalette.of(context);
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final hasValue = rawValue.isNotEmpty;
    final loc = AppLocalizations.of(context)!;
    final showEdit = !readOnly && onManualSet != null;
    final showClear = hasValue && onClear != null;

    return Material(
      color: hasValue
          ? palette.accent.withValues(alpha: isDark ? 0.24 : 0.14)
          : Theme.of(context).cardColor,
      borderRadius: BorderRadius.circular(18),
      child: InkWell(
        onTap: readOnly ? null : onQuickSet,
        borderRadius: BorderRadius.circular(18),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 6),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(18),
            border: Border.all(
              color: hasDuplicateValue
                  ? palette.deactivatedBar
                  : Colors.transparent,
              width: 1.6,
            ),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Row(
                children: [
                  SizedBox(
                    width: _iconSlotSize,
                    child: showClear
                        ? _tileIconButton(
                            context,
                            icon: Icons.close,
                            tooltip: loc.statusTimesClearEntryTooltip,
                            onPressed: onClear,
                          )
                        : null,
                  ),
                  Expanded(
                    child: Text(
                      label,
                      textAlign: TextAlign.center,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: Theme.of(context).textTheme.labelSmall?.copyWith(
                        fontWeight: FontWeight.w600,
                        color: hasValue
                            ? palette.accent
                            : Theme.of(context).hintColor,
                      ),
                    ),
                  ),
                  SizedBox(
                    width: _iconSlotSize,
                    child: showEdit
                        ? _tileIconButton(
                            context,
                            icon: Icons.edit_outlined,
                            tooltip: loc.statusTimesManualEntryTooltip,
                            onPressed: () => _openPicker(context),
                          )
                        : null,
                  ),
                ],
              ),
              const SizedBox(height: 6),
              Text(
                hasValue
                    ? _readableValue()
                    : (isDate ? '--.--.--' : '--:--'),
                style: Theme.of(context).textTheme.titleLarge?.copyWith(
                  fontWeight: FontWeight.bold,
                  color: hasValue ? null : Theme.of(context).hintColor,
                ),
              ),
              if (hasDuplicateValue) ...[
                const SizedBox(height: 4),
                Tooltip(
                  message: loc.statusTimesOverlapWarning,
                  child: Icon(
                    Icons.warning_amber_rounded,
                    size: 16,
                    color: palette.deactivatedBar,
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }

  Widget _tileIconButton(
    BuildContext context, {
    required IconData icon,
    required String tooltip,
    required VoidCallback? onPressed,
  }) {
    return Tooltip(
      message: tooltip,
      child: Material(
        color: Theme.of(context).cardColor,
        shape: const CircleBorder(),
        elevation: 1,
        child: InkWell(
          customBorder: const CircleBorder(),
          onTap: onPressed,
          child: Padding(
            padding: const EdgeInsets.all(6),
            child: Icon(icon, size: 18),
          ),
        ),
      ),
    );
  }
}
