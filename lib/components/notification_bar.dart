import 'dart:async';
import 'package:flutter/material.dart';
import 'package:app/components/auto_hide_progress_bar.dart';

abstract class NotificationBar {
  final String message;
  final IconData? icon;

  NotificationBar(this.message, [this.icon]);

  static const _displayDuration = Duration(seconds: 3);

  static OverlayEntry? _currentEntry;
  static Timer? _timer;

  Color getBackgroundBaseColor(BuildContext context);
  double getBackgroundAlpha(BuildContext context);

  // Pass an overlay when there is no route, e.g. from the navigator.
  void show(BuildContext context, {OverlayState? overlay}) {
    overlay ??= Overlay.maybeOf(context, rootOverlay: true);
    if (overlay == null) return;

    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    final baseColor = getBackgroundBaseColor(context);
    final backgroundColor = baseColor.withValues(
      alpha: getBackgroundAlpha(context),
    );

    _timer?.cancel();
    _currentEntry?.remove();
    late final OverlayEntry entry;
    final dismissKey = UniqueKey();

    entry = OverlayEntry(
      builder: (_) {
        return SafeArea(
          child: Align(
            alignment: Alignment.topCenter,
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Dismissible(
                key: dismissKey,
                direction: DismissDirection.up,
                onDismissed: (_) {
                  _timer?.cancel();
                  _timer = null;

                  if (_currentEntry == entry) {
                    _currentEntry = null;
                  }

                  entry.remove();
                },
                child: Material(
                  color: Colors.transparent,
                  child: Container(
                    decoration: BoxDecoration(
                      color: backgroundColor,
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(
                        color: baseColor.withValues(
                          alpha: isDark ? 0.34 : 0.22,
                        ),
                      ),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withValues(
                            alpha: isDark ? 0.18 : 0.08,
                          ),
                          blurRadius: 14,
                          offset: const Offset(0, 5),
                        ),
                      ],
                    ),
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(16),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          Padding(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 14,
                              vertical: 12,
                            ),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                if (icon != null) ...[
                                  Container(
                                    width: 34,
                                    height: 34,
                                    decoration: BoxDecoration(
                                      color: Colors.white.withValues(
                                        alpha: isDark ? 0.16 : 0.12,
                                      ),
                                      shape: BoxShape.circle,
                                    ),
                                    child: Icon(
                                      icon,
                                      color: Colors.white,
                                      size: 18,
                                    ),
                                  ),
                                  const SizedBox(width: 12),
                                ],
                                Flexible(
                                  child: Text(
                                    message,
                                    style: theme.textTheme.bodyMedium?.copyWith(
                                      fontWeight: FontWeight.w600,
                                      color: Colors.white,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                          AutoHideProgressBar(
                            duration: _displayDuration,
                            color: Colors.white.withValues(alpha: isDark ? 0.28 : 0.4),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
        );
      },
    );

    _currentEntry = entry;
    overlay.insert(entry);

    _timer = Timer(_displayDuration, () {
      if (_currentEntry == entry) {
        _currentEntry = null;
      }

      entry.remove();
      _timer = null;
    });
  }
}

// Uses the default icon of the type if none is set.
class ErrorNotification extends NotificationBar {
  ErrorNotification(String message, [IconData? icon]) : super(message, icon ?? Icons.error_outline);

  @override
  Color getBackgroundBaseColor(BuildContext context) {
    return Colors.red;
  }

  @override
  double getBackgroundAlpha(BuildContext context) {
    return Theme.of(context).brightness == Brightness.dark ? 0.38 : 0.82;
  }
}

class SuccessNotification extends NotificationBar {
  SuccessNotification(String message, [IconData? icon]) : super(message, icon ?? Icons.check_circle);

  @override
  Color getBackgroundBaseColor(BuildContext context) {
    return Colors.green;
  }

  @override
  double getBackgroundAlpha(BuildContext context) {
    return Theme.of(context).brightness == Brightness.dark ? 0.38 : 0.82;
  }
}

class InfoNotification extends NotificationBar {
  InfoNotification(String message, [IconData? icon]) : super(message, icon ?? Icons.info_outline);

  @override
  Color getBackgroundBaseColor(BuildContext context) {
    return Colors.blue;
  }

  @override
  double getBackgroundAlpha(BuildContext context) {
    return Theme.of(context).brightness == Brightness.dark ? 0.68 : 0.82;
  }
}