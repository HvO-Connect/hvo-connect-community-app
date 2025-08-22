import 'dart:async';
import 'package:app/pages/home_page.dart';
import 'package:app/src/secure_store.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_gen/gen_l10n/app_localizations.dart';
import 'package:app/components/notification_bar.dart';
import 'package:provider/provider.dart';
import 'package:app/components/notifier/online_status_notifier.dart';
import 'package:app/components/notifier/user_manager_notifier.dart';
import '../../components/deep_link_handler.dart';
import '../db/database_service.dart';
import 'package:app/src/auth/web_support/oidc_web_auth.dart';

Future<bool> validateToken(BuildContext context) async {
  if (kIsWeb) {
    final fresh = await OIDCWebAuth.instance.ensureFreshAccessToken();
    if (fresh != null) {
      await OnlineStatusNotifier().checkIfSystemIsOnline();
      if (!context.mounted) return true;
      Navigator.of(context).pushAndRemoveUntil(
        MaterialPageRoute(builder: (_) => const HomePage()),
            (_) => false,
      );
      return true;
    }
    return false;
  }
  return false;
}

class BackendServicePage extends StatefulWidget {
  const BackendServicePage({super.key});

  @override
  State<BackendServicePage> createState() => _BackendServicePage();
}

class _BackendServicePage extends State<BackendServicePage> {
  final urlController = TextEditingController();
  final databaseService = DatabaseService();
  StreamSubscription<Uri>? _linkSubscription;
  Uri? _lastProcessedUri;

  bool _isLoggingIn = false;

  @override
  void initState() {
    super.initState();

    WidgetsBinding.instance.addPostFrameCallback((_) async {
      if (kIsWeb) {
        final issuer   = await SecureStore.read(key: "authIssuer") ?? "";
        final clientId = await SecureStore.read(key: "authClientId") ?? "";


        if (issuer.isNotEmpty && clientId.isNotEmpty) {
          await OIDCWebAuth.instance.init(issuer: issuer, clientId: clientId);
          final logged = await OIDCWebAuth.instance.isLoggedIn();
          if (logged) {
            final userManager = context.read<UserManager>();
            await userManager.fetchAndSetUserData();
            await OnlineStatusNotifier().checkIfSystemIsOnline();
            if (!mounted) return;
            Navigator.of(context).pushAndRemoveUntil(
                MaterialPageRoute(builder: (_) => const HomePage()), (r) => false);
            return;
          }
        }
      }

      final didRedirect = await validateToken(context);
      if (didRedirect) return;

      final deeplinkApiUrl = DeepLinkHandler.pendingApiUrl;
      DeepLinkHandler.pendingApiUrl = null;
      if (deeplinkApiUrl != null) {
        urlController.text = deeplinkApiUrl;
        await Future.delayed(Duration.zero);
        onPressed();
      }
    });

    _linkSubscription = DeepLinkHandler().uriStream.listen((uri) async {
      if (_lastProcessedUri?.toString() == uri.toString()) return;
      _lastProcessedUri = uri;

      final apiUrl = uri.queryParameters['apiUrl'];
      if (apiUrl != null && mounted) {
        final decoded = Uri.decodeComponent(apiUrl);
        urlController.text = decoded;

        DeepLinkHandler.pendingApiUrl = null;

        await Future.delayed(Duration.zero);
        onPressed();
      }
    });
  }

  @override
  void dispose() {
    _linkSubscription?.cancel();
    super.dispose();
  }

  Future<void> login() async {
    try{
      if(!mounted) return;
      var authIssuer = await SecureStore.read(key: "authIssuer") ?? "";
      final authClientId = await SecureStore.read(key: "authClientId") ?? "";

      if (kIsWeb) {
        await OIDCWebAuth.instance.init(issuer: authIssuer, clientId: authClientId);
        await OIDCWebAuth.instance.login(context);

        final userManager = context.read<UserManager>();
        await userManager.fetchAndSetUserData();
        await OnlineStatusNotifier().checkIfSystemIsOnline();
        if (!mounted) return;
        Navigator.of(context).pushAndRemoveUntil(
            MaterialPageRoute(builder: (context) => const HomePage()), (r) => false);
        return;
      }
    }catch(e){
      ErrorNotification(
        AppLocalizations.of(context)!.loginFailed,
      ).show(context);
    }
  }

  Future<void> onPressed() async {
    if (_isLoggingIn) return;

    setState(() {
      _isLoggingIn = true;
    });
    try {
      if (kIsWeb) {
        await login();
        return;
      }
    } finally {
      if (mounted) {
        setState(() {
          _isLoggingIn = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(AppLocalizations.of(context)!.backendServiceTitle),
      ),
      body: Center(
      child: ConstrainedBox(
      constraints: const BoxConstraints(
      maxWidth: 600,
    ),
        child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                if (!kIsWeb)
                  TextField(
                    keyboardType: TextInputType.url,
                    controller: urlController,
                    decoration: InputDecoration(
                      border: OutlineInputBorder(),
                      labelText: AppLocalizations.of(context)!.backendServiceUrl,
                    ),
                  ),

                OutlinedButton(
                  onPressed: _isLoggingIn ? null : onPressed,
                  style: OutlinedButton.styleFrom(
                    disabledForegroundColor: Colors.white,
                    disabledBackgroundColor: Colors.grey,
                    side: BorderSide(
                      color: _isLoggingIn ? Colors.grey : Colors.blueGrey,
                    ),
                  ),
                  child: _isLoggingIn
                      ? Text(AppLocalizations.of(context)!.loginWaitTitle)
                      : Text(
                    kIsWeb
                        ? AppLocalizations.of(context)!.loginButton
                        : AppLocalizations.of(context)!.backendServiceButton,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
