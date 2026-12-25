import 'package:flutter/material.dart';

// Shared style of the fillable and readable field cards.
const double fieldCardRadius = 16.0;
const EdgeInsets fieldCardPadding = EdgeInsets.all(16);

class FieldCardPalette {
  final Color accent;
  final Color mandatoryDot;
  final Color deactivatedBar;
  final Color deactivatedBackground;
  final Color missingBar;
  final Color filledBar;
  final Color shadow;

  const FieldCardPalette({
    required this.accent,
    required this.mandatoryDot,
    required this.deactivatedBar,
    required this.deactivatedBackground,
    required this.missingBar,
    required this.filledBar,
    required this.shadow,
  });

  static const _light = FieldCardPalette(
    accent: Color(0xFF4C6E77),
    mandatoryDot: Color(0xFFC0413F),
    deactivatedBar: Color(0xFFB98A3E),
    deactivatedBackground: Color(0x14B98A3E),
    missingBar: Color(0xFFC0413F),
    filledBar: Color(0xFF4B8B63),
    shadow: Color(0x1F1E373C),
  );

  static const _dark = FieldCardPalette(
    accent: Color(0xFF82A9B0),
    mandatoryDot: Color(0xFFE1746F),
    deactivatedBar: Color(0xFFD7A659),
    deactivatedBackground: Color(0x1AD7A659),
    missingBar: Color(0xFFE1746F),
    filledBar: Color(0xFF7FBF98),
    shadow: Color(0x66000000),
  );

  factory FieldCardPalette.of(BuildContext context) {
    return Theme.of(context).brightness == Brightness.dark ? _dark : _light;
  }
}

// Muted box for read-only content.
// Uses Material, so the tap effect of list tiles stays visible.
Widget buildReadOnlyValueBox(BuildContext context, Widget child) {
  final isDark = Theme.of(context).brightness == Brightness.dark;
  return Material(
    color: isDark
        ? Colors.white.withValues(alpha: 0.05)
        : Colors.black.withValues(alpha: 0.035),
    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
    child: Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 11),
      child: child,
    ),
  );
}

// Marks a mandatory field.
Widget buildMandatoryDot(BuildContext context, FieldCardPalette palette) {
  return Container(
    width: 11,
    height: 11,
    decoration: BoxDecoration(
      color: palette.mandatoryDot,
      shape: BoxShape.circle,
      border: Border.all(color: Theme.of(context).cardColor, width: 1.5),
      boxShadow: [
        BoxShadow(
          color: palette.mandatoryDot.withValues(alpha: 0.45),
          blurRadius: 5,
        ),
      ],
    ),
  );
}
