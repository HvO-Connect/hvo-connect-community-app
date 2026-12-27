import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:app/components/app_logger.dart';
import 'package:app/components/help_links.dart';
import 'package:app/components/http_request.dart';
import 'package:app/l10n/gen/app_localizations.dart';
import 'package:app/src/secure_store.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:package_info_plus/package_info_plus.dart';
import 'package:url_launcher/url_launcher.dart';

class AppVersion {
  AppVersion._internal({required this.appId});
  static final AppVersion instance = AppVersion._internal(appId: 'hvo');
  final String appId;
  bool _blockingShown = false;
  bool _inFlight = false;
  final HttpRequest _apiService = HttpRequest();

  GlobalKey<NavigatorState>? _navKey;
  Timer? _timer;

  bool earlyAccess = false;
  String? earlyAccessUrl;

  Future<void> loadEarlyAccess() async {
    earlyAccess = await SecureStore.read(key: 'earlyAccess') == 'true';
    final url = await SecureStore.read(key: 'earlyAccessUrl');
    earlyAccessUrl = (url == null || url.isEmpty) ? null : url;
  }

  Future<bool> checkVersionAndBlockIfNeeded(BuildContext context) async {
    return _checkAndBlock(
      push: (storeUrl) {
        Navigator.of(context).pushAndRemoveUntil(
          MaterialPageRoute(builder: (_) => ForceUpdatePage(storeUrl: storeUrl)),
              (_) => false,
        );
      },
      isMounted: () => context.mounted,
    );
  }

  Future<bool> checkNow() async {
    final nav = _navKey?.currentState;
    if (nav == null) return false;

    return _checkAndBlock(
      push: (storeUrl) {
        nav.pushAndRemoveUntil(
          MaterialPageRoute(builder: (_) => ForceUpdatePage(storeUrl: storeUrl)),
              (_) => false,
        );
      },
      isMounted: () => true,
    );
  }

  void attachNavigator(GlobalKey<NavigatorState> navKey) {
    _navKey = navKey;
  }

  void startPeriodicChecks({Duration interval = const Duration(minutes: 10)}) {
    _timer?.cancel();
    _timer = Timer.periodic(interval, (_) => checkNow());
  }

  void dispose() {
    _timer?.cancel();
    _timer = null;
  }

  // A failed write does not affect the update decision.
  // Early access builds are compared by build number only.
  Future<bool> _checkAndBlock({
    required void Function(String storeUrl) push,
    required bool Function() isMounted,
  }) async {
    if (_blockingShown) return true;
    if (_inFlight) return false;
    if (kIsWeb) return false;

    final platform = Platform.isAndroid ? 'android' : (Platform.isIOS ? 'ios' : null);
    if (platform == null) return false;

    _inFlight = true;
    try {
      final installedBuild = await _getInstalledBuild();
      final installedVersion = await _getInstalledVersion();

      final response = await _apiService.sendRequest(
        method: HttpMethod.GET,
        endpoint: '/meta/appversion?appId=$appId&platform=$platform',
        fastFailIfOffline: true
      );

      final data = jsonDecode(response.body) as Map<String, dynamic>;
      final minBuild = (data['minBuild'] as num?)?.toInt();
      final minVersion = data['minVersion'] as String;
      final storeUrl = data['storeUrl'] as String;
      earlyAccess = data['earlyAccess'] == true;
      final url = data['earlyAccessUrl'];
      earlyAccessUrl = (url is String && url.isNotEmpty) ? url : null;
      try {
        await SecureStore.write(key: 'earlyAccess', value: '$earlyAccess');
        await SecureStore.write(key: 'earlyAccessUrl', value: earlyAccessUrl ?? '');
      } catch (e) {
        AppLogger.w('[AppVersion] Could not store early access state: $e');
      }

      bool needsUpdate = false;
      needsUpdate = earlyAccess && minBuild != null
          ? installedBuild < minBuild
          : compareVersionTriplet(installedVersion, minVersion) < 0;

      if (needsUpdate) {
        _blockingShown = true;
        if (!isMounted()) return true;
        push(earlyAccess ? (earlyAccessUrl ?? storeUrl) : storeUrl);
        return true;
      }

      return false;
    } catch (_) {
      return false;
    } finally {
      _inFlight = false;
    }
  }

  Future<int> _getInstalledBuild() async {
    final info = await PackageInfo.fromPlatform();
    return int.tryParse(info.buildNumber) ?? 0;
  }

  Future<String> _getInstalledVersion() async {
    final info = await PackageInfo.fromPlatform();
    return info.version;
  }

  int compareVersionTriplet(String a, String b) {
    List<int> parse(String v) {
      final parts = v.trim().split('.');
      final nums = <int>[];
      for (final p in parts) {
        nums.add(int.tryParse(p) ?? 0);
      }
      while (nums.length < 3) {
        nums.add(0);
      }
      return nums.take(3).toList();
    }

    final av = parse(a);
    final bv = parse(b);

    for (var i = 0; i < 3; i++) {
      final c = av[i].compareTo(bv[i]);
      if (c != 0) return c;
    }
    return 0;
  }
}

class ForceUpdatePage extends StatelessWidget {
  const ForceUpdatePage({super.key, required this.storeUrl});
  final String storeUrl;

  Future<void> _openStore() async {
    final uri = Uri.parse(storeUrl);
    await launchUrl(uri, mode: LaunchMode.externalApplication);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final earlyAccess = AppVersion.instance.earlyAccess;
    final platformHint = defaultTargetPlatform == TargetPlatform.iOS
        ? l10n.earlyAccessUpdateHintIos
        : l10n.earlyAccessUpdateHintAndroid;
    return PopScope(
      canPop: false,
      child: Scaffold(
        body: SafeArea(
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const Icon(Icons.system_update, size: 64),
                const SizedBox(height: 16),
                Text(
                  earlyAccess ? l10n.earlyAccessUpdateTitle : l10n.appUpdateNeeded,
                  style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 12),
                Text(
                  earlyAccess ? '${l10n.earlyAccessUpdateMessage}\n\n$platformHint' : l10n.appUpdateMessage,
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 24),
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton(
                    onPressed: _openStore,
                    child: Text(earlyAccess ? l10n.earlyAccessUpdateButton : l10n.appUpdateButton),
                  ),
                ),
                if (earlyAccess)
                  TextButton(
                    onPressed: () => openHelpLink(context, earlyAccessGuideUrl()),
                    child: Text(l10n.earlyAccessShowGuide),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}