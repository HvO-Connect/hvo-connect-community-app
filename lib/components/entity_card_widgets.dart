import 'package:flutter/material.dart';

const tealBackgroundLight = Color(0xFFE3ECEC);
const tealBackgroundDark = Color(0xFF3E525A);
const tealForegroundLight = Color(0xFF3E525A);
const tealForegroundDark = Colors.white;

const badgeAccentLight = Color(0xFF4C6E77);
const badgeAccentDark = Color(0xFF82A9B0);
const onBadgeAccentLight = Colors.white;
const onBadgeAccentDark = Color(0xFF14191B);

const mutedBadgeLight = Color(0xFFD9D9D9);
const mutedBadgeDark = Color(0xFF4A4A4A);
const onMutedBadgeLight = Colors.black54;
const onMutedBadgeDark = Colors.white70;

class EntityIconBadge extends StatelessWidget {
  final IconData icon;
  final bool muted;
  final double size;

  const EntityIconBadge({
    super.key,
    required this.icon,
    this.muted = false,
    this.size = 46,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final Color badgeColor;
    final Color onBadgeColor;
    if (muted) {
      badgeColor = isDark ? mutedBadgeDark : mutedBadgeLight;
      onBadgeColor = isDark ? onMutedBadgeDark : onMutedBadgeLight;
    } else {
      badgeColor = isDark ? badgeAccentDark : badgeAccentLight;
      onBadgeColor = isDark ? onBadgeAccentDark : onBadgeAccentLight;
    }

    return Container(
      width: size,
      height: size,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            Color.lerp(badgeColor, Colors.white, 0.22) ?? badgeColor,
            badgeColor,
          ],
        ),
        borderRadius: BorderRadius.circular(size * 0.33),
        boxShadow: [
          BoxShadow(
            color: badgeColor.withValues(alpha: 0.4),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Icon(icon, size: size * 0.54, color: onBadgeColor),
    );
  }
}

class CardActionButton extends StatelessWidget {
  final IconData icon;
  final String tooltip;
  final VoidCallback? onPressed;
  final bool danger;

  const CardActionButton({
    super.key,
    required this.icon,
    required this.tooltip,
    required this.onPressed,
    this.danger = false,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final Color background;
    final Color foreground;
    if (danger) {
      background = isDark ? const Color(0xFF4A2A26) : const Color(0xFFFBE4E1);
      foreground = isDark ? const Color(0xFFFF8A80) : const Color(0xFFC0392B);
    } else {
      background = isDark ? tealBackgroundDark : tealBackgroundLight;
      foreground = isDark ? tealForegroundDark : tealForegroundLight;
    }
    final disabledBackground = isDark ? const Color(0xFF2C2C2C) : const Color(0xFFECECEC);
    final disabledForeground = isDark ? Colors.white24 : Colors.black26;

    return Padding(
      padding: const EdgeInsets.only(right: 6),
      child: IconButton.filledTonal(
        tooltip: tooltip,
        icon: Icon(icon, size: 22),
        style: IconButton.styleFrom(
          backgroundColor: background,
          foregroundColor: foreground,
          disabledBackgroundColor: disabledBackground,
          disabledForegroundColor: disabledForeground,
          minimumSize: const Size(40, 40),
          maximumSize: const Size(40, 40),
          padding: EdgeInsets.zero,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        ),
        onPressed: onPressed,
      ),
    );
  }
}

class StatusTag extends StatelessWidget {
  final String label;
  final bool muted;

  const StatusTag(this.label, {super.key, this.muted = false});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final Color background;
    final Color foreground;
    if (muted) {
      background = isDark ? const Color(0xFF3A3A3A) : const Color(0xFFE3E3E3);
      foreground = isDark ? Colors.white70 : Colors.black54;
    } else {
      background = isDark ? tealBackgroundDark : tealBackgroundLight;
      foreground = isDark ? tealForegroundDark : tealForegroundLight;
    }

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 3),
      decoration: BoxDecoration(
        color: background,
        borderRadius: BorderRadius.circular(8),
      ),
      child: Text(
        label,
        style: theme.textTheme.labelSmall?.copyWith(
          color: foreground,
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }
}
