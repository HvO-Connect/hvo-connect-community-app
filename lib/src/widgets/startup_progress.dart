import 'dart:math' as math;

import 'package:app/l10n/gen/app_localizations.dart';
import 'package:flutter/material.dart';

// Steps that are loaded after the login.
enum StartupStep { userData, templates, vehicles, groupMembers, addressBook, groupNames }

class StartupProgress extends StatefulWidget {
  final StartupStep step;

  const StartupProgress({super.key, required this.step});

  @override
  State<StartupProgress> createState() => _StartupProgressState();
}

class _StartupProgressState extends State<StartupProgress> with SingleTickerProviderStateMixin {
  late final AnimationController _shimmer = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 1600),
  )..repeat();

  @override
  void dispose() {
    _shimmer.dispose();
    super.dispose();
  }

  String _label(AppLocalizations l10n, StartupStep step) => switch (step) {
        StartupStep.userData => l10n.startupStepUserData,
        StartupStep.templates => l10n.startupStepTemplates,
        StartupStep.vehicles => l10n.startupStepVehicles,
        StartupStep.groupMembers => l10n.startupStepGroupMembers,
        StartupStep.addressBook => l10n.startupStepAddressBook,
        StartupStep.groupNames => l10n.startupStepGroupNames,
      };

  IconData _icon(StartupStep step) => switch (step) {
        StartupStep.userData => Icons.verified_user_outlined,
        StartupStep.templates => Icons.description_outlined,
        StartupStep.vehicles => Icons.directions_car_outlined,
        StartupStep.groupMembers => Icons.groups_outlined,
        StartupStep.addressBook => Icons.contacts_outlined,
        StartupStep.groupNames => Icons.account_tree_outlined,
      };

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final scheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;
    final total = StartupStep.values.length;
    final current = widget.step.index + 1;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      mainAxisSize: MainAxisSize.min,
      children: [
        ClipRRect(
          borderRadius: BorderRadius.circular(16),
          child: SizedBox(
            height: 72,
            child: Stack(
              fit: StackFit.expand,
              children: [
                ColoredBox(color: scheme.primary),
                TweenAnimationBuilder<double>(
                  tween: Tween(end: current / total),
                  duration: const Duration(milliseconds: 600),
                  curve: Curves.easeOutCubic,
                  builder: (context, value, _) => FractionallySizedBox(
                    alignment: Alignment.centerLeft,
                    widthFactor: value,
                    child: ColoredBox(color: scheme.onPrimary.withValues(alpha: 0.16)),
                  ),
                ),
                AnimatedBuilder(
                  animation: _shimmer,
                  builder: (context, _) => FractionallySizedBox(
                    alignment: Alignment(-1.6 + 3.2 * _shimmer.value, 0),
                    widthFactor: 0.35,
                    child: DecoratedBox(
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          colors: [
                            scheme.onPrimary.withValues(alpha: 0),
                            scheme.onPrimary.withValues(alpha: 0.14),
                            scheme.onPrimary.withValues(alpha: 0),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  child: Row(
                    children: [
                      AnimatedSwitcher(
                        duration: const Duration(milliseconds: 300),
                        transitionBuilder: (child, animation) => ScaleTransition(
                          scale: animation,
                          child: FadeTransition(opacity: animation, child: child),
                        ),
                        child: Icon(_icon(widget.step), key: ValueKey(widget.step), color: scheme.onPrimary, size: 28),
                      ),
                      const SizedBox(width: 14),
                      Expanded(
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            AnimatedSwitcher(
                              duration: const Duration(milliseconds: 300),
                              layoutBuilder: (currentChild, previousChildren) => Stack(
                                alignment: Alignment.centerLeft,
                                children: [...previousChildren, ?currentChild],
                              ),
                              transitionBuilder: (child, animation) => FadeTransition(
                                opacity: animation,
                                child: SlideTransition(
                                  position: Tween(begin: const Offset(0, 0.4), end: Offset.zero).animate(animation),
                                  child: child,
                                ),
                              ),
                              child: Text(
                                '${_label(l10n, widget.step)} …',
                                key: ValueKey(widget.step),
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: textTheme.titleMedium?.copyWith(
                                  color: scheme.onPrimary,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ),
                            const SizedBox(height: 2),
                            Text(
                              l10n.startupStepProgress(current, total),
                              style: textTheme.labelMedium?.copyWith(
                                color: scheme.onPrimary.withValues(alpha: 0.8),
                              ),
                            ),
                          ],
                        ),
                      ),
                      SizedBox(
                        height: 20,
                        width: 20,
                        child: CircularProgressIndicator(
                          strokeWidth: 2.2,
                          valueColor: AlwaysStoppedAnimation(scheme.onPrimary),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 12),
        Center(
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
            decoration: BoxDecoration(
              color: scheme.primary.withValues(alpha: 0.10),
              borderRadius: BorderRadius.circular(20),
              border: Border.all(color: scheme.primary.withValues(alpha: 0.25)),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                AnimatedBuilder(
                  animation: _shimmer,
                  builder: (context, child) => Transform.rotate(
                    angle: math.sin(_shimmer.value * 2 * math.pi) * 0.35,
                    child: child,
                  ),
                  child: Icon(Icons.hourglass_top_rounded, size: 18, color: scheme.primary),
                ),
                const SizedBox(width: 8),
                Flexible(
                  child: Text(
                    l10n.startupLoadingTitle,
                    textAlign: TextAlign.center,
                    style: textTheme.labelLarge?.copyWith(
                      color: scheme.primary,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}
