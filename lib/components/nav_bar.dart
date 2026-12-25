import 'dart:ui' as ui;
import 'package:flutter/material.dart';
import 'package:app/pages/home_page.dart';
import 'package:app/l10n/gen/app_localizations.dart';
import 'package:provider/provider.dart';
import 'notifier/navbar_notifier.dart';
import 'options_menu.dart';

class NavBar extends StatelessWidget {

  const NavBar({
    super.key,
  });

  void onDestinationSelected(BuildContext context, int index, BottomNavNotifier navNotifier) {
    navNotifier.setIndex(index);

    void pushWithoutAnimation(Widget page) {
      Navigator.of(context).pushReplacement(PageRouteBuilder(
        pageBuilder: (_, _, _) => page,
        transitionDuration: Duration.zero,
        reverseTransitionDuration: Duration.zero,
        transitionsBuilder: (_, _, _, child) => child,
      ));
    }

    switch (index) {
      case 0:
        pushWithoutAnimation(const HomePage());
        break;
      case 1:
        MoreOptionsMenu.show(context);
        break;
    }
  }

  double computeAdaptiveNavWidth(double availableWidth) {
    if (availableWidth >= 1600) return availableWidth * 0.50;
    if (availableWidth >= 1200) return availableWidth * 0.60;
    if (availableWidth >= 700) return availableWidth * 0.75;
    return availableWidth - 48;
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final navNotifier = context.watch<BottomNavNotifier>();
    final selectedIndex = navNotifier.currentIndex.clamp(0, 1);

    final backgroundColor = isDark
        ? Colors.white.withValues(alpha: 0.22)
        : Colors.white.withValues(alpha: 0.72);

    final borderColor = isDark
        ? Colors.white.withValues(alpha: 0.10)
        : Colors.white.withValues(alpha: 0.72);

    final shadowColor = isDark
        ? Colors.black.withValues(alpha: 0.35)
        : Colors.black.withValues(alpha: 0.08);

    return SafeArea(
      top: false,
      bottom: false,
      child: LayoutBuilder(
        builder: (context, constraints) {
          final availableWidth = constraints.maxWidth;
          final navWidth = computeAdaptiveNavWidth(availableWidth);
          final clampedWidth = navWidth.clamp(0.0, availableWidth - 48);

          return Padding(
            padding: const EdgeInsets.fromLTRB(24, 0, 24, 24),
            child: Align(
              alignment: Alignment.bottomCenter,
              heightFactor: 1,
              child: SizedBox(
                width: clampedWidth,
                child: Stack(
                  clipBehavior: Clip.none,
                  children: [
                    ClipRRect(
                      borderRadius: BorderRadius.circular(24),
                      child: BackdropFilter(
                        filter: ui.ImageFilter.blur(sigmaX: 14, sigmaY: 14),
                        child: Container(
                          decoration: BoxDecoration(
                            color: backgroundColor,
                            borderRadius: BorderRadius.circular(24),
                            border: Border.all(color: borderColor),
                            boxShadow: [
                              BoxShadow(
                                color: shadowColor,
                                blurRadius: 18,
                                offset: const Offset(0, 6),
                              ),
                            ],
                          ),
                          child: Padding(
                            padding: const EdgeInsets.symmetric(
                                horizontal: 8, vertical: 6),
                            child: Row(
                              children: [
                                Expanded(
                                  child: _NavPillButton(
                                    selected: selectedIndex == 0,
                                    icon: Icons.description_rounded,
                                    label: AppLocalizations.of(context)!
                                        .navBarItemHome,
                                    onTap: () =>
                                        onDestinationSelected(
                                            context, 0, navNotifier),
                                  ),
                                ),
                                const SizedBox(width: 10),
                                Expanded(
                                  child: _NavPillButton(
                                    selected: selectedIndex == 1,
                                    icon: Icons.grid_view_rounded,
                                    label: AppLocalizations.of(context)!
                                        .settingsButton,
                                    onTap: () =>
                                        onDestinationSelected(
                                            context, 1, navNotifier),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}

class _NavPillButton extends StatelessWidget {
  final bool selected;
  final IconData icon;
  final String label;
  final VoidCallback onTap;

  const _NavPillButton({
    required this.selected,
    required this.icon,
    required this.label,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    final activeBg = isDark ? Colors.blueGrey.shade100.withValues(alpha: 0.2) : theme.colorScheme.primary.withValues(alpha: 0.16);
    final activeIcon =  isDark ? Colors.blueGrey.shade200 : theme.colorScheme.primary;
    final activeText = theme.colorScheme.onSurface;

    final inactiveIcon = theme.colorScheme.onSurfaceVariant;
    final inactiveText = theme.colorScheme.onSurfaceVariant.withValues(alpha: 0.95);

    return Material(
      color: Colors.transparent,
      child: InkWell(
        borderRadius: BorderRadius.circular(18),
        onTap: onTap,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 180),
          curve: Curves.easeOut,
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
          decoration: BoxDecoration(
            color: selected ? activeBg : Colors.transparent,
            borderRadius: BorderRadius.circular(18),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              AnimatedContainer(
                duration: const Duration(milliseconds: 180),
                curve: Curves.easeOut,
                width: 22,
                height: 8,
                decoration: BoxDecoration(
                  color: selected
                      ? theme.colorScheme.primary.withValues(alpha: 0.12)
                      : Colors.transparent,
                  shape: BoxShape.circle,
                ),
                child: Icon(
                  icon,
                  size: 24,
                  color: selected ? activeIcon : inactiveIcon,
                ),
              ),
              const SizedBox(height: 14),
              Text(
                label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                textAlign: TextAlign.center,
                style: theme.textTheme.labelMedium?.copyWith(
                  fontWeight: selected ? FontWeight.w700 : FontWeight.w600,
                  color: selected ? activeText : inactiveText,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}