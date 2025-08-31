import 'dart:async';

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:app/components/notifier/online_status_notifier.dart';
import 'package:flutter_gen/gen_l10n/app_localizations.dart';

class OnlineStatusBanner extends StatefulWidget {
  const OnlineStatusBanner({super.key});

  @override
  OnlineStatusBannerState createState() => OnlineStatusBannerState();
}

class OnlineStatusBannerState extends State<OnlineStatusBanner> {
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
            messenger.hideCurrentMaterialBanner();
            messenger.showMaterialBanner(
              MaterialBanner(
                backgroundColor: isOnline
                    ? Colors.green.withOpacity(0.1)
                    : Colors.orange.withOpacity(0.1),
                leading: Icon(
                  isOnline ? Icons.check_circle : Icons.warning,
                  color: isOnline ? Colors.green : Colors.orange,
                ),
                content: Text(
                  isOnline
                      ? AppLocalizations.of(context)!
                      .systemBackOnlineMessage
                      : AppLocalizations.of(context)!
                      .systemOfflineMessage,
                  style: TextStyle(
                    color: isOnline ? Colors.green : Colors.orange,
                  ),
                ),
                actions: [
                  TextButton(
                    onPressed: () {
                      messenger.hideCurrentMaterialBanner();
                      _hideTimer?.cancel();
                    },
                    child: Icon(
                      Icons.close,
                      color: isOnline ? Colors.green : Colors.orange,
                    ),
                  ),
                ],
              ),
            );
            if (isOnline) {
              _hideTimer?.cancel();
              _hideTimer = Timer(const Duration(seconds: 5), () {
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