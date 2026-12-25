import 'package:app/src/auth/backend_service_page.dart';
import 'package:app/src/auth/local_login.dart';
import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:app/l10n/gen/app_localizations.dart';
import 'package:app/components/notification_bar.dart';
import 'package:app/src/secure_store.dart';
import 'package:app/components/web/environment_check.dart';

class LocalLoginPage extends StatefulWidget {
  const LocalLoginPage({super.key, this.localLogin, this.onUnlocked});

  // Whether the device was unlocked in this app run. Not used on the web.
  static bool isUnlocked = false;

  @visibleForTesting
  final LocalLogin? localLogin;
  @visibleForTesting
  final VoidCallback? onUnlocked;

  @override
  State<LocalLoginPage> createState() => _LocalLoginPage();
}

class _LocalLoginPage extends State<LocalLoginPage> with WidgetsBindingObserver {
  bool _started = false;
  bool _unlocking = false;
  LocalUnlockResult? _problem;
  late final LocalLogin _localLogin = widget.localLogin ?? LocalLogin();

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted || _started) return;
      _started = true;
      authenticate(context);
    });
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  // Checks again after returning from the device settings.
  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed && _problem == LocalUnlockResult.noScreenLock) {
      _unlock();
    }
  }

  @override
  Widget build(BuildContext context) {
    if (kIsWeb) {
      return Scaffold(
        appBar: AppBar(),
        body: const Center(child: CircularProgressIndicator()),
      );
    }

    final problem = _problem;
    return Scaffold(
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(24),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 480),
              child: AnimatedSwitcher(
                duration: const Duration(milliseconds: 250),
                child: problem == null
                    ? const _UnlockingView(key: ValueKey('unlocking'))
                    : _UnlockProblemView(
                        key: ValueKey(problem),
                        problem: problem,
                        onRetry: _unlock,
                      ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Future<void> _unlock() async {
    if (_unlocking) return;
    _unlocking = true;
    final l10n = AppLocalizations.of(context)!;
    setState(() => _problem = null);

    final result = await _localLogin.unlock(
      reason: l10n.localAuthReason,
      promptTitle: l10n.localAuthPromptTitle,
      promptHint: l10n.localAuthPromptHint,
    );
    _unlocking = false;
    if (!mounted) return;

    if (result != LocalUnlockResult.unlocked) {
      setState(() => _problem = result);
      return;
    }
    LocalLoginPage.isUnlocked = true;
    if (widget.onUnlocked != null) {
      widget.onUnlocked!();
      return;
    }
    Navigator.of(context).pushAndRemoveUntil(
      MaterialPageRoute(builder: (context) => const BackendServicePage()),
      (Route<dynamic> route) => false,
    );
  }

  Future<void> authenticate(BuildContext context) async {
    if (!mounted) return;

    if (kIsWeb){
      final providerId = getEnvVariable('AUTH_PROVIDER_ID', defaultValue: '');
      if (providerId.isNotEmpty) {
        await SecureStore.write(key: 'authProviderId', value: providerId);
      }

      // HiOrg has the same login server for everyone.
      final authIssuer = providerId.toLowerCase() == 'hiorg'
          ? 'https://api.hiorg-server.de'
          : getEnvVariable('AUTH_ISSUER');
      final authClientId = getEnvVariable('AUTH_CLIENT_ID');
      final apiUrl = getEnvVariable('API_URL');

      if (authIssuer.isEmpty || authClientId.isEmpty || apiUrl.isEmpty) {
        if (!mounted) return;
        ErrorNotification(
          AppLocalizations.of(context)!.metadataLoadingInWebError,
        ).show(context);
        return;
      }

      await SecureStore.write(key: "authClientId", value: authClientId);
      await SecureStore.write(key: "apiUrl", value: apiUrl);
      await SecureStore.write(key: "authIssuer", value: authIssuer);

      if (!mounted) return;
      Navigator.of(context).pushAndRemoveUntil(
        MaterialPageRoute(builder: (context) => const BackendServicePage()),
            (Route<dynamic> route) => false,
      );

    }else{
      await _unlock();
    }
    }

}

Widget _appLogo(BuildContext context) {
  final scheme = Theme.of(context).colorScheme;
  return Container(
    width: 72,
    height: 72,
    padding: const EdgeInsets.all(10),
    decoration: BoxDecoration(
      color: scheme.primary.withValues(alpha: 0.12),
      borderRadius: BorderRadius.circular(22),
    ),
    child: ClipRRect(
      borderRadius: BorderRadius.circular(12),
      child: SvgPicture.asset('assets/icon.svg', fit: BoxFit.contain, semanticsLabel: 'App Logo'),
    ),
  );
}

class _UnlockingView extends StatelessWidget {
  const _UnlockingView({super.key});

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        _appLogo(context),
        const SizedBox(height: 28),
        const CircularProgressIndicator(),
        const SizedBox(height: 20),
        Text(
          AppLocalizations.of(context)!.localAuthUnlocking,
          textAlign: TextAlign.center,
          style: Theme.of(context).textTheme.bodyMedium,
        ),
      ],
    );
  }
}

class _UnlockProblemView extends StatelessWidget {
  const _UnlockProblemView({super.key, required this.problem, required this.onRetry});

  final LocalUnlockResult problem;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final scheme = Theme.of(context).colorScheme;

    final (IconData icon, String title, String body, IconData buttonIcon, String button) = switch (problem) {
      LocalUnlockResult.noScreenLock => (
        Icons.phonelink_lock,
        l10n.localAuthNoLockTitle,
        l10n.localAuthNoLockBody,
        Icons.refresh,
        l10n.localAuthCheckAgain,
      ),
      LocalUnlockResult.canceled => (
        Icons.lock_outline,
        l10n.localAuthCanceledTitle,
        l10n.localAuthCanceledBody,
        Icons.lock_open,
        l10n.localAuthUnlockButton,
      ),
      LocalUnlockResult.lockedOut => (
        Icons.lock_clock,
        l10n.localAuthLockedOutTitle,
        l10n.localAuthLockedOutBody,
        Icons.refresh,
        l10n.localAuthTryAgain,
      ),
      _ => (
        Icons.error_outline,
        l10n.localAuthFailedTitle,
        l10n.localAuthFailedBody,
        Icons.refresh,
        l10n.localAuthTryAgain,
      ),
    };

    return Card(
      elevation: 6,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(24, 28, 24, 24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            _appLogo(context),
            const SizedBox(height: 24),
            Icon(icon, size: 36, color: scheme.primary),
            const SizedBox(height: 12),
            Text(
              title,
              textAlign: TextAlign.center,
              style: Theme.of(context).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 10),
            Text(body, textAlign: TextAlign.center, style: Theme.of(context).textTheme.bodyMedium),
            const SizedBox(height: 24),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton.icon(
                onPressed: onRetry,
                icon: Icon(buttonIcon),
                label: Text(button),
                style: ElevatedButton.styleFrom(
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                  padding: const EdgeInsets.symmetric(vertical: 14),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
