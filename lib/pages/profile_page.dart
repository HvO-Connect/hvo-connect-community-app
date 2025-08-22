import 'dart:convert';
import 'package:app/components/notification_bar.dart';
import 'package:app/src/auth/web_support/oidc_web_auth.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:app/components/nav_bar.dart';
import 'package:flutter_gen/gen_l10n/app_localizations.dart';
import 'package:app/components/http_request.dart';
import 'package:app/src/auth/save_auth_in_secure_store.dart';
import 'package:provider/provider.dart';
import 'package:app/components/notifier/theme_notifier.dart';
import 'package:app/components/language_selector.dart';
import 'package:app/src/secure_store.dart';
import '../components/base_confirmation_dialog.dart';

class ProfilePage extends StatefulWidget {
  const ProfilePage({super.key});

  @override
  State<ProfilePage> createState() => _ProfilePageState();
}

class _ProfilePageState extends State<ProfilePage> {
  bool showNotch = false;
  String? email;
  String? firstName;
  String? lastName;
  String? role;
  bool? emailVerified;
  final HttpRequest apiService = HttpRequest();
  String? apiInfo;
  String? appVersion;
  int? daysUntilOfflineExpiry;

  int _tapCount = 0;
  DateTime? _lastTapTime;

  @override
  void initState() {
    super.initState();
    fetchInfo();
    loadAppVersion();
    loadOfflineExpiryWarning();
  }

  Future<void> loadOfflineExpiryWarning() async {
    final expiryString = await SecureStore.read(key: 'refreshTokenExpiry');
    if (expiryString != null) {
      final expSeconds = int.tryParse(expiryString);
      if (expSeconds != null) {
        final expiryDate = DateTime.fromMillisecondsSinceEpoch(expSeconds * 1000, isUtc: true);

        final now = DateTime.now().toUtc();
        final diff = expiryDate.difference(now).inDays;
        setState(() => daysUntilOfflineExpiry = diff);
      }
    }
  }

  Future<void> loadAppVersion() async {
    final v = await SecureStore.read(key: 'appVersion');
    if (mounted) setState(() => appVersion = v);
  }

  Future<void> fillData(dynamic data) async {
    final apiInfoValue = await SecureStore.read(key: "apiUrl");
    final groups = await SecureStore.read(key: "groupIds");
    List<String> groupNames = [];
    final decodedGroups = groups != null
        ? jsonDecode(groups) as List
        : [];

    for (var groupEntry in decodedGroups) {
      final name = groupEntry["name"];
      if (name != null) {
        groupNames.add(name);
      }
    }

    setState(() {
      email = data.email;
      emailVerified = data.email_verified;
      firstName = data.given_name;
      lastName = data.family_name;
      role = (groupNames.join(', '));
      apiInfo = apiInfoValue ?? "";
    });
  }

  Future<void> fetchInfo() async {
    try {
      final data = await SaveAuthInSecureStore().getSavedAuth();
      await fillData(data);
    } catch (e) {
      ErrorNotification(
        AppLocalizations.of(context)!.errorFetchingUserInfo,
        Icons.error_outline,
      ).show(context);
    }
  }

  void _handleVersionTap(BuildContext context) {
    final now = DateTime.now();
    if (_lastTapTime == null || now.difference(_lastTapTime!) > const Duration(seconds: 2)) {
      _tapCount = 0;
    }

    _lastTapTime = now;
    _tapCount++;

    if (_tapCount >= 7) {
      _tapCount = 0;
      showDialog(
        context: context,
        builder: (_) => BaseConfirmationDialog(
          title: AppLocalizations.of(context)!.forcedLogoutTitle,
          content: AppLocalizations.of(context)!.forcedLogoutContent,
          confirmText: AppLocalizations.of(context)!.yesOption,
          cancelText: AppLocalizations.of(context)!.cancel,
          onConfirm: () async {
            Navigator.of(context).pop();
            await OIDCWebAuth().logout(context);
          },
          onCancel: () {
            Navigator.of(context).pop();
          },
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    //final userManager = context.watch<UserManager>();
    //final localeManager = context.watch<LocaleManager>();
    return Scaffold(
          appBar: AppBar(
            title: Text(AppLocalizations.of(context)!.profileHeaderTitle,
              style: Theme.of(context)
                  .textTheme
                  .headlineSmall
                  ?.copyWith(fontWeight: FontWeight.bold),
            ),
          ),
          body: Column(
            children: [
              if (daysUntilOfflineExpiry != null) // &&daysUntilOfflineExpiry! >= 0 && daysUntilOfflineExpiry! <= 2
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                  child: Text(
                    '${AppLocalizations.of(context)!.offlineAccessExpiresIn}'
                        '$daysUntilOfflineExpiry'
                        '${AppLocalizations.of(context)!.offlineAccessExpiresInSuffix}',
                    style: TextStyle(
                      color: Colors.orange[800],
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              Expanded(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.all(16.0),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: <Widget>[
                      Row(
                        children: [
                          const Spacer(),
                          Padding(
                            padding: const EdgeInsets.all(2.0),
                            child: ElevatedButton.icon(
                              onPressed: () async {
                                if (kIsWeb){
                                  await OIDCWebAuth().logout(context);
                                }
                              },
                              icon: const Icon(Icons.logout),
                              label: Text(AppLocalizations.of(context)!.logoutTitle),
                            ),
                          ),
                        ],
                      ),
                      Container(
                        padding: const EdgeInsets.symmetric(vertical: 0, horizontal: 0),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            singleInfoCard(
                              context,
                              title: Text(AppLocalizations.of(context)!.profileNameTitle,
                                style: Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold),
                              ),
                              content: '${firstName ?? '...'} ${lastName ?? '...'}',
                            ),
                            const SizedBox(height: 8),
                            singleInfoCard(
                              context,
                              title: Text(AppLocalizations.of(context)!.profileEmailTitle,
                                style: Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold),
                              ),
                              content: email ?? '...',
                              isVerified: emailVerified ?? false,
                            ),
                            const SizedBox(height: 8),
                            singleInfoCard(
                              context,
                              title: Text(AppLocalizations.of(context)!.profileGroupAndRoleTitle,
                                style: Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold),
                              ),
                              content: role ?? '...',
                            ),
                            const SizedBox(height: 8),
                            singleInfoCard(
                              context,
                              title: Text(AppLocalizations.of(context)!.profileBackendUrl,
                                style: Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold),
                              ),
                              content: apiInfo ?? '...',
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 16),
                      LanguageSelector(),
                      const SizedBox(height: 16),
                      Text(
                        AppLocalizations.of(context)!.appTheme,
                        style: Theme.of(context)
                            .textTheme
                            .headlineSmall
                            ?.copyWith(fontWeight: FontWeight.bold),
                      ),
                      const SizedBox(height: 16),
                      Column(
                        children: [
                          DropdownButton<ThemeMode>(
                            value: context.watch<ThemeManager>().themeMode,
                            icon: const Icon(Icons.dark_mode_outlined),
                            isExpanded: true,
                            items: ThemeMode.values.map((mode) {
                              final label = mode == ThemeMode.light
                                  ? AppLocalizations.of(context)!.themeLight
                                  : mode == ThemeMode.dark
                                  ? AppLocalizations.of(context)!.themeDark
                                  : AppLocalizations.of(context)!.themeSystemDefault;
                              return DropdownMenuItem(
                                value: mode,
                                child: Text(label),
                              );
                            }).toList(),
                            onChanged: (newMode) {
                              if (newMode != null) {
                                context.read<ThemeManager>().setThemeMode(newMode);
                              }
                            },
                          ),
                        ],
                      ),
                      const SizedBox(height: 24),
                      Center(
                        child: GestureDetector(
                          onTap: () => _handleVersionTap(context),
                          child: Text(
                            appVersion != null ? 'v$appVersion' : '',
                            style: const TextStyle(
                              color: Colors.grey,
                              fontSize: 18,
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
          bottomNavigationBar: NavBar(
            shape: showNotch ? const CircularNotchedRectangle() : null,
          ),
    );
  }
}

Widget singleInfoCard(BuildContext context, {required Widget title, required String content, bool? isVerified}) {
  return Card(
    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
    elevation: 4,
    margin: const EdgeInsets.symmetric(horizontal: 8),
    child: Padding(
      padding: const EdgeInsets.all(16.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
                title,
              if (isVerified != null && isVerified)
                Row(
                  children: [
                    const SizedBox(width: 8),
                    Icon(Icons.check_circle, color: Colors.green, size: 20),
                    const SizedBox(width: 4),
                      Text(AppLocalizations.of(context)!.verifiedHint,
                        style: const TextStyle(
                        color: Colors.green,
                        fontSize: 14,
                        fontWeight: FontWeight.w600,
                      ),),
                  ],
                )
            ],
          ),
          const SizedBox(height: 1),
          Text(
            content,
            style: Theme.of(context).textTheme.bodyMedium,
          ),
        ],
      ),
    ),
  );
}
/*
Widget infoRow(BuildContext context, {
  required String title,
  required String value,
  bool isVerified = false,
}) {
  return Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      Row(
        children: [
          Expanded(
            child: Text(
              title,
              style: Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold),
            ),
          ),
          if (isVerified)
            Row(
              children: [
                const Icon(Icons.check_circle, color: Colors.green, size: 20),
                const SizedBox(width: 4),
                Text(
                  AppLocalizations.of(context)!.verifiedHint,
                  style: const TextStyle(
                    color: Colors.green,
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                  ),
                )
              ],
            ),
        ],
      ),
      const SizedBox(height: 4),
      Text(
        value,
        style: Theme.of(context).textTheme.bodyMedium,
      ),
    ],
  );
}

Widget infoTile(BuildContext context, {
  required IconData icon,
  required String title,
  required String value,
  bool isVerified = false,
}) {
  return ListTile(
    dense: true,
    leading: Icon(icon, color: Colors.blueGrey),
    title: Text(title, style: Theme.of(context).textTheme.titleMedium),
    subtitle: Row(
      children: [
        Expanded(child: Text(value, style: const TextStyle(fontSize: 14),)),
        if (isVerified)
          Row(
            children: [
              const SizedBox(width: 4),
              const Icon(Icons.check_circle, size: 16, color: Colors.green),
              const SizedBox(width: 4),
              Text(AppLocalizations.of(context)!.verifiedHint,
                  style: const TextStyle(fontSize: 12, color: Colors.green)),
            ],
          ),
      ],
    ),
  );
}

 */
