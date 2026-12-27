import 'dart:ui' as ui;
import 'package:flutter/material.dart';

class GlassFloatingActionButton extends StatelessWidget {
  final VoidCallback onPressed;
  final Widget child;
  final String? tooltip;

  const GlassFloatingActionButton({
    super.key,
    required this.onPressed,
    required this.child,
    this.tooltip,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    final backgroundColor = isDark
        ? Colors.blueGrey.withValues(alpha: 0.8)
        : Colors.blueGrey.withValues(alpha: 0.7);

    final borderColor = isDark
        ? Colors.blueGrey.withValues(alpha: 0.18)
        : Colors.blueGrey.withValues(alpha: 0.28);

    final shadowColor = isDark
        ? Colors.blueGrey.withValues(alpha: 0.34)
        : Colors.blueGrey.withValues(alpha: 0.18);

    final iconColor = Colors.white;

    final button = ClipRRect(
      borderRadius: BorderRadius.circular(14),
      child: BackdropFilter(
        filter: ui.ImageFilter.blur(sigmaX: 14, sigmaY: 14),
        child: Material(
          color: Colors.transparent,
          child: InkWell(
            onTap: onPressed,
            borderRadius: BorderRadius.circular(20),
            child: Ink(
              width: 58,
              height: 58,
              decoration: BoxDecoration(
                color: backgroundColor,
                borderRadius: BorderRadius.circular(20),
                border: Border.all(color: borderColor),
                boxShadow: [
                  BoxShadow(
                    color: shadowColor,
                    blurRadius: 18,
                    offset: const Offset(0, 6),
                  ),
                ],
              ),
              child: IconTheme(
                data: IconThemeData(
                  color: iconColor,
                  size: 26,
                ),
                child: Center(child: child),
              ),
            ),
          ),
        ),
      ),
    );

    if (tooltip == null || tooltip!.trim().isEmpty) return button;

    return Tooltip(
      message: tooltip!,
      child: button,
    );
  }
}

class HomeNavFabLocation extends FloatingActionButtonLocation {
  const HomeNavFabLocation();

  double computeAdaptiveNavWidth(double availableWidth) {
    if (availableWidth >= 1600) return availableWidth * 0.50;
    if (availableWidth >= 1200) return availableWidth * 0.60;
    if (availableWidth >= 700) return availableWidth * 0.75;
    return availableWidth - 48;
  }

  @override
  Offset getOffset(ScaffoldPrelayoutGeometry scaffoldGeometry) {
    final screenWidth = scaffoldGeometry.scaffoldSize.width;
    final fabSize = scaffoldGeometry.floatingActionButtonSize;

    final navWidth = computeAdaptiveNavWidth(screenWidth)
        .clamp(0.0, screenWidth - 48);

    final navLeft = (screenWidth - navWidth) / 2;

    const double navBottomPadding = 0;

    const double fabRightOverlap = 25;
    const double fabTopOverlap = 25;

    final dx = navLeft + navWidth - fabSize.width + fabRightOverlap;

    final contentBottom = scaffoldGeometry.contentBottom;
    final bottomNavTop = contentBottom;

    final dy = bottomNavTop - fabSize.height + fabTopOverlap - navBottomPadding;

    return Offset(dx, dy);
  }
}