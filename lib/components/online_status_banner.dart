import 'dart:async';

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:app/components/notifier/online_status_notifier.dart';
import 'package:app/components/auto_hide_progress_bar.dart';
import 'package:app/l10n/gen/app_localizations.dart';

class OnlineStatusBanner extends StatefulWidget {
  const OnlineStatusBanner({super.key});

  @override
  OnlineStatusBannerState createState() => OnlineStatusBannerState();
}

class OnlineStatusBannerState extends State<OnlineStatusBanner> {
  static const _backOnlineHideDuration = Duration(seconds: 2);

  bool? _lastStatus;
  Timer? _hideTimer;

  @override
  void dispose() {
    _hideTimer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Consumer<OnlineStatusNotifier>(
      builder: (context, notifier, child) {
        final isOnline = notifier.isOnline;

        if (_lastStatus == null) {
          _lastStatus = isOnline;
        }
        else if (_lastStatus != isOnline) {
          WidgetsBinding.instance.addPostFrameCallback((_) {
            final messenger = ScaffoldMessenger.of(context);

            final bgColor = isOnline
                ? Colors.green.shade50
                : Colors.orange.shade50;

            final accentColor = isOnline
                ? Colors.green.shade700
                : Colors.orange.shade800;

            final borderColor = isOnline
                ? Colors.green.shade200
                : Colors.orange.shade200;

            messenger.hideCurrentMaterialBanner();
            messenger.showMaterialBanner(
              MaterialBanner(
                backgroundColor: bgColor,
                elevation: 0,
                dividerColor: Colors.transparent,
                padding: const EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 12,
                ),
                leadingPadding: const EdgeInsets.only(right: 12),
                forceActionsBelow: false,
                leading: Container(
                  width: 36,
                  height: 36,
                  decoration: BoxDecoration(
                    color: accentColor.withValues(alpha: 0.12),
                    shape: BoxShape.circle,
                    border: Border.all(
                      color: borderColor,
                    ),
                  ),
                  child: Icon(
                    isOnline ? Icons.check_circle_rounded : Icons.wifi_off_rounded,
                    color: accentColor,
                    size: 20,
                  ),
                ),
                content: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      isOnline
                          ? AppLocalizations.of(context)!.systemBackOnlineMessage
                          : AppLocalizations.of(context)!.systemOfflineMessage,
                      style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                        color: accentColor,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    if (isOnline) ...[
                      const SizedBox(height: 8),
                      AutoHideProgressBar(
                        duration: _backOnlineHideDuration,
                        color: accentColor.withValues(alpha: 0.35),
                      ),
                    ],
                  ],
                ),
                actions: [
                  TextButton(
                    style: TextButton.styleFrom(
                      foregroundColor: accentColor,
                      padding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 8,
                      ),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(10),
                        side: BorderSide(color: borderColor),
                      ),
                    ),
                    onPressed: () {
                      messenger.hideCurrentMaterialBanner();
                      _hideTimer?.cancel();
                    },
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Icon(Icons.close_rounded, size: 18),
                      ],
                    ),
                  ),
                ],
              ),
            );
            if (isOnline) {
              _hideTimer?.cancel();
              _hideTimer = Timer(_backOnlineHideDuration, () {
                messenger.hideCurrentMaterialBanner();
              });
            }
          });
          _lastStatus = isOnline;
        }

        return const SizedBox.shrink();
      },
    );
  }
}