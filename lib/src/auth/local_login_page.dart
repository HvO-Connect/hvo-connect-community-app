import 'package:app/src/auth/backend_service_page.dart';
import 'package:flutter/material.dart';
import 'package:flutter_gen/gen_l10n/app_localizations.dart';
import 'package:app/components/notification_bar.dart';
import 'package:app/src/secure_store.dart';
import 'package:app/components/web/environment_check.dart';

class LocalLoginPage extends StatefulWidget {
  const LocalLoginPage({super.key});

  @override
  State<LocalLoginPage> createState() => _LocalLoginPage();
}

class _LocalLoginPage extends State<LocalLoginPage> {
  @override
  Widget build(BuildContext context) {
    authenticate(context);
    return Scaffold(
      appBar: AppBar(
      ),
    );
  }

  Future<void> authenticate(BuildContext context) async {
    final authUrl = getEnvVariable('AUTH_URL', defaultValue: '');
    final authClientId = getEnvVariable('AUTH_CLIENT_ID', defaultValue: '');
    final apiUrl = getEnvVariable('API_URL', defaultValue: '');
    final authClientSecret = getEnvVariable('AUTH_CLIENT_SECRET', defaultValue: '');
    final certsUrl = getEnvVariable('CERTS_URL', defaultValue: '');
    final authLogoutUrl = getEnvVariable('AUTH_LOGOUT_URL', defaultValue: '');
    final authIssuer = getEnvVariable('AUTH_ISSUER', defaultValue: '');

    if (authUrl.isEmpty ||
        authClientId.isEmpty ||
        apiUrl.isEmpty ||
        authClientSecret.isEmpty ||
        certsUrl.isEmpty ||
        authLogoutUrl.isEmpty ||
        authIssuer.isEmpty) {
      ErrorNotification(
        AppLocalizations.of(context)!.metadataLoadingInWebError,
      ).show(context);
      return;
    }

    await SecureStore.write(key: "authUrl", value: authUrl);
    await SecureStore.write(key: "authClientId", value: authClientId);
    await SecureStore.write(key: "apiUrl", value: apiUrl);
    await SecureStore.write(key: "authClientSecret", value: authClientSecret);
    await SecureStore.write(key: "certsUrl", value: certsUrl);
    await SecureStore.write(key: "authLogoutUrl", value: authLogoutUrl);
    await SecureStore.write(key: "authIssuer", value: authIssuer);

    Navigator.of(context).pushAndRemoveUntil(
      MaterialPageRoute(builder: (context) => const BackendServicePage()),
      (Route<dynamic> route) => false,
    );
  }
}
