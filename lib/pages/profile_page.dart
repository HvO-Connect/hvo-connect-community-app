import 'dart:convert';
import 'package:app/components/notification_bar.dart';
import 'package:app/components/early_access_badge.dart';
import 'package:app/src/auth/web_support/oidc_web_auth.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:app/components/nav_bar.dart';
import 'package:app/l10n/gen/app_localizations.dart';
import 'package:app/components/http_request.dart';
import 'package:app/src/auth/save_auth_in_secure_store.dart';
import 'package:flutter/services.dart';
import 'package:package_info_plus/package_info_plus.dart';
import 'package:provider/provider.dart';
import 'package:app/components/notifier/theme_notifier.dart';
import 'package:app/components/language_selector.dart';
import 'package:app/src/secure_store.dart';
import 'package:app/src/auth/authenticator.dart';
import '../components/base_confirmation_dialog.dart';
import 'package:app/components/saver/user_notifications/user_notification_saver.dart';

import '../components/base_info_dialog.dart';
import '../src/widgets/server_qr.dart';
import '../src/pages/licenses_page.dart';
import '../components/help_links.dart';
import '../src/error_reports/error_report_prompt.dart';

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

  // State of the notification settings.
  bool notifyIfDeclined = false;
  bool notifyIfAccepted = false;
  bool notifyIfTooLongDraft = false;
  bool isLoadingNotifications = false;
  bool isSavingNotifications = false;
  bool isSendingTestEmail = false;
  String diveraKey = '';
  bool isDiveraKeyVisible = false;
  final TextEditingController _diveraKeyController = TextEditingController();

  int _tapCount = 0;
  DateTime? _lastTapTime;

  @override
  void initState() {
    super.initState();
    fetchInfo();
    loadAppVersion();
    loadOfflineExpiryWarning();
    loadNotificationSettings();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) ErrorReportPrompt.maybePromptApp(context);
    });
  }

  @override
  void dispose() {
    _diveraKeyController.dispose();
    super.dispose();
  }

  Future<void> loadNotificationSettings() async {
    setState(() => isLoadingNotifications = true);
    try {
      final saver = UserNotificationSaver();
      final dto = await saver.fetchNotificationSettings(
        context: context,
        isStillNeeded: () => mounted,
      );

      if (!mounted) return;
      setState(() {
        notifyIfDeclined = dto.sentEmailIfProtocolWasDeclined;
        notifyIfAccepted = dto.sentEmailIfProtocolWasAccepted;
        notifyIfTooLongDraft = dto.sentEmailIfProtocolIsTooLongInStateDraft;
        diveraKey = dto.diveraKey ?? '';
        _diveraKeyController.text = diveraKey;
      });
    } on RequestCancelledException {
      // Ignored on purpose.
    } catch (e) {
      if (!mounted) return;
      ErrorNotification(AppLocalizations.of(context)!.errorShowingNotifications, Icons.error_outline).show(context);
    } finally {
      if (mounted) setState(() => isLoadingNotifications = false);
    }
  }

  Future<void> sendTestEmailNotification() async {
    setState(() => isSendingTestEmail = true);
    try {
      final saver = UserNotificationSaver();
      final errorCode = await saver.sendTestEmail(context: context);
      if (!mounted) return;
      final l10n = AppLocalizations.of(context)!;
      if (errorCode == null) {
        InfoNotification(l10n.testEmailSentSuccess, Icons.check_circle_outline).show(context);
      } else if (errorCode == 'no_email_configured') {
        ErrorNotification(l10n.testEmailNoEmail, Icons.email_outlined).show(context);
      } else if (errorCode == 'smtp_error') {
        ErrorNotification(l10n.testEmailSmtpError, Icons.error_outline).show(context);
      } else {
        ErrorNotification(l10n.testEmailUnknownError, Icons.error_outline).show(context);
      }
    } finally {
      if (mounted) setState(() => isSendingTestEmail = false);
    }
  }

  Future<void> saveNotificationSettings() async {
    final emailValue = (email ?? '').trim();
    if (emailValue.isEmpty) {
      ErrorNotification(AppLocalizations.of(context)!.noAccountEmailFound, Icons.error_outline).show(context);
      return;
    }

    setState(() => isSavingNotifications = true);
    try {
      final dto = UserNotificationSettingsDto(
        email: emailValue,
        sentEmailIfProtocolWasDeclined: notifyIfDeclined,
        sentEmailIfProtocolWasAccepted: notifyIfAccepted,
        sentEmailIfProtocolIsTooLongInStateDraft: notifyIfTooLongDraft,
        diveraKey: _diveraKeyController.text.trim(),
      );

      final saver = UserNotificationSaver();
      await saver.saveNotificationSettings(dto, context: context);
    } catch (e) {
      ErrorNotification(AppLocalizations.of(context)!.errorSavingNotificationSettings, Icons.error_outline).show(context);
    } finally {
      if (mounted) setState(() => isSavingNotifications = false);
    }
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

  // The version is read from the platform, because a logout clears the storage.
  Future<void> loadAppVersion() async {
    final v = (await PackageInfo.fromPlatform()).version;
    if (mounted) setState(() => appVersion = v);
  }

  Future<void> copyToClipboard(BuildContext context, String text) async {
    final value = text.trim();
    if (value.isEmpty) return;

    try {
      await Clipboard.setData(ClipboardData(text: value));
      if (!context.mounted) return;
      InfoNotification(
        AppLocalizations.of(context)!.urlCopiedNotification,
        Icons.info_outline,
      ).show(context);
    } catch (_) {
      if (!context.mounted) return;
      ErrorNotification(
        AppLocalizations.of(context)!.urlCopiedNotificationFailed,
        Icons.error_outline,
      ).show(context);
    }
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
            await AuthenticatorOpenID().forceLocalLogout(context);
          },
          onCancel: () {
            Navigator.of(context).pop();
          },
        ),
      );
    }
  }

  String get _initials {
    final first = (firstName ?? '').trim();
    final last = (lastName ?? '').trim();
    final initials = '${first.isNotEmpty ? first[0] : ''}${last.isNotEmpty ? last[0] : ''}'.toUpperCase();
    return initials.isEmpty ? '?' : initials;
  }

  Widget _buildHeaderCard(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final displayName = '${firstName ?? ''} ${lastName ?? ''}'.trim();
    final roleChips = (role ?? '')
        .split(',')
        .map((r) => r.trim())
        .where((r) => r.isNotEmpty)
        .toList();

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: colorScheme.primary.withValues(alpha: 0.10),
        borderRadius: BorderRadius.circular(24),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          CircleAvatar(
            radius: 30,
            backgroundColor: colorScheme.primary,
            child: Text(
              _initials,
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.bold,
                color: colorScheme.onPrimary,
              ),
            ),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  displayName.isEmpty ? '...' : displayName,
                  style: Theme.of(context).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.bold),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                const SizedBox(height: 8),
                if (roleChips.isEmpty)
                  Text('...', style: Theme.of(context).textTheme.bodyMedium)
                else
                  Wrap(
                    spacing: 6,
                    runSpacing: 6,
                    children: roleChips.map((r) {
                      return Container(
                        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                        decoration: BoxDecoration(
                          color: colorScheme.primary.withValues(alpha: 0.16),
                          borderRadius: BorderRadius.circular(999),
                        ),
                        child: Text(
                          r,
                          style: TextStyle(
                            color: colorScheme.primary,
                            fontWeight: FontWeight.w600,
                            fontSize: 12,
                          ),
                        ),
                      );
                    }).toList(),
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildExpiryBanner(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return Container(
      margin: const EdgeInsets.fromLTRB(16, 12, 16, 0),
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
      decoration: BoxDecoration(
        color: Colors.orange.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: Colors.orange.withValues(alpha: 0.4)),
      ),
      child: Row(
        children: [
          Icon(Icons.wifi_off_rounded, color: Colors.orange[800], size: 20),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              '${l10n.offlineAccessExpiresIn}'
                  '$daysUntilOfflineExpiry'
                  '${l10n.offlineAccessExpiresInSuffix}',
              style: TextStyle(
                color: Colors.orange[800],
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildServerSection(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final hasApiInfo = apiInfo != null && apiInfo!.trim().isNotEmpty;

    return _sectionCard(
      context,
      icon: Icons.dns_outlined,
      title: l10n.profileBackendUrl,
      trailing: const EarlyAccessBadge(),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          Expanded(
            child: Text(
              apiInfo ?? '...',
              style: Theme.of(context).textTheme.bodyMedium,
            ),
          ),
          if (hasApiInfo) ...[
            Tooltip(
              message: l10n.serverQrShowTooltip,
              child: IconButton(
                key: const Key('server-qr-button-backend'),
                icon: const Icon(Icons.qr_code),
                iconSize: 22,
                onPressed: () => showServerQrSheet(
                  context,
                  serverName: l10n.profileBackendUrl,
                  serverUri: apiInfo!,
                ),
              ),
            ),
            IconButton(
              icon: const Icon(Icons.copy),
              tooltip: l10n.copy,
              onPressed: () => copyToClipboard(context, apiInfo!),
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildNotificationSection(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;

    return _sectionCard(
      context,
      icon: Icons.notifications_outlined,
      title: l10n.notificationTitle,
      trailing: InfoIconButton(
        dialogTitle: l10n.notificationTitle,
        dialogContent: l10n.notificationInfoAgreement,
        confirmText: l10n.okOption,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (isLoadingNotifications) ...[
            const Center(child: CircularProgressIndicator()),
            const SizedBox(height: 8),
          ],
          Row(
            children: [
              const Icon(Icons.email_outlined, size: 18, color: Colors.grey),
              const SizedBox(width: 8),
              Expanded(child: Text(email ?? '...', style: Theme.of(context).textTheme.bodyMedium)),
            ],
          ),
          const SizedBox(height: 4),
          SwitchListTile(
            contentPadding: EdgeInsets.zero,
            secondary: const Icon(Icons.thumb_down_outlined),
            value: notifyIfDeclined,
            onChanged: (v) => setState(() => notifyIfDeclined = v),
            title: Text(l10n.notifyIfDeclinedText),
          ),
          SwitchListTile(
            contentPadding: EdgeInsets.zero,
            secondary: const Icon(Icons.thumb_up_outlined),
            value: notifyIfAccepted,
            onChanged: (v) => setState(() => notifyIfAccepted = v),
            title: Text(l10n.notifyIfApprovedText),
          ),
          SwitchListTile(
            contentPadding: EdgeInsets.zero,
            secondary: const Icon(Icons.hourglass_bottom_outlined),
            value: notifyIfTooLongDraft,
            onChanged: (v) => setState(() => notifyIfTooLongDraft = v),
            title: Text(l10n.notifyIfTooLongDraftText),
          ),
          const SizedBox(height: 8),
          TextField(
            controller: _diveraKeyController,
            obscureText: !isDiveraKeyVisible && _diveraKeyController.text.isNotEmpty,
            decoration: InputDecoration(
              labelText: l10n.diveraKeyLabel,
              helperText: l10n.diveraKeyHelperText,
              helperMaxLines: 4,
              helperStyle: const TextStyle(
                fontStyle: FontStyle.italic,
                color: Colors.blueGrey,
              ),
              border: OutlineInputBorder(borderRadius: BorderRadius.circular(14)),
              suffixIcon: _diveraKeyController.text.isNotEmpty
                  ? IconButton(
                      icon: Icon(
                        isDiveraKeyVisible ? Icons.visibility_off : Icons.visibility,
                      ),
                      onPressed: () {
                        setState(() {
                          isDiveraKeyVisible = !isDiveraKeyVisible;
                        });
                      },
                    )
                  : null,
            ),
            onChanged: (value) {
              setState(() {
              });
            },
            style: TextStyle(
              letterSpacing: _diveraKeyController.text.isNotEmpty ? 1.5 : null,
            ),
          ),
          const SizedBox(height: 12),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              OutlinedButton.icon(
                onPressed: (isSendingTestEmail || isSavingNotifications) ? null : sendTestEmailNotification,
                icon: isSendingTestEmail
                    ? const SizedBox(
                        width: 16,
                        height: 16,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      )
                    : const Icon(Icons.send_outlined, size: 18),
                label: Text(l10n.sendTestEmailButton),
              ),
              ElevatedButton(
                onPressed: isSavingNotifications ? null : saveNotificationSettings,
                child: Text(l10n.saveButton),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildLanguageSection(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return _sectionCard(
      context,
      icon: Icons.language_outlined,
      title: l10n.language,
      child: const LanguageSelector(),
    );
  }

  Widget _buildThemeSection(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final themeManager = context.watch<ThemeManager>();
    final colorScheme = Theme.of(context).colorScheme;

    final options = [
      (mode: ThemeMode.light, label: l10n.themeLight),
      (mode: ThemeMode.dark, label: l10n.themeDark),
      (mode: ThemeMode.system, label: l10n.themeSystemDefault),
    ];

    return _sectionCard(
      context,
      icon: Icons.brightness_6_outlined,
      title: l10n.appTheme,
      child: Wrap(
        spacing: 8,
        runSpacing: 8,
        children: options.map((option) {
          final selected = themeManager.themeMode == option.mode;
          return ChoiceChip(
            label: Text(option.label),
            selected: selected,
            showCheckmark: false,
            labelStyle: TextStyle(
              fontWeight: FontWeight.w600,
              color: selected ? colorScheme.onPrimary : null,
            ),
            selectedColor: colorScheme.primary,
            onSelected: (_) => themeManager.setThemeMode(option.mode),
          );
        }).toList(),
      ),
    );
  }

  Widget _buildAboutSection(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return Material(
      color: Theme.of(context).colorScheme.surfaceContainerHigh,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      clipBehavior: Clip.antiAlias,
      child: ListTile(
        leading: const Icon(Icons.balance),
        title: Text(l10n.licensesPageTitle),
        subtitle: Text(l10n.licensesProfileTileSubtitle),
        trailing: const Icon(Icons.chevron_right),
        onTap: () => Navigator.of(context).push(
          MaterialPageRoute(builder: (_) => const LicensesPage()),
        ),
      ),
    );
  }

  // Tapping seven times forces a logout.
  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;

    return Scaffold(
      extendBody: true,
      appBar: AppBar(
        title: Text(l10n.profileHeaderTitle,
          style: Theme.of(context)
              .textTheme
              .headlineSmall
              ?.copyWith(fontWeight: FontWeight.bold),
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
        ),
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 8),
            child: TextButton.icon(
              onPressed: () async {
                if (kIsWeb){
                  await OIDCWebAuth().logout(context);
                } else{
                  await AuthenticatorOpenID().logout(context);
                }
              },
              icon: const Icon(Icons.logout),
              label: Text(l10n.logoutTitle),
            ),
          ),
        ],
      ),
      body: Column(
        children: [
          if (daysUntilOfflineExpiry != null) _buildExpiryBanner(context),
          Expanded(
            child: SingleChildScrollView(
              padding: EdgeInsets.fromLTRB(
                16,
                16,
                16,
                16 + MediaQuery.of(context).viewPadding.bottom + 100,
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  _buildHeaderCard(context),
                  const SizedBox(height: 16),
                  _buildServerSection(context),
                  const SizedBox(height: 16),
                  _buildNotificationSection(context),
                  const SizedBox(height: 16),
                  _buildLanguageSection(context),
                  const SizedBox(height: 16),
                  _buildThemeSection(context),
                  const SizedBox(height: 16),
                  _buildAboutSection(context),
                  const SizedBox(height: 24),
                  Center(
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        GestureDetector(
                          onTap: () => _handleVersionTap(context),
                          child: Text(
                            appVersion != null ? 'v$appVersion' : 'v2...',
                            style: const TextStyle(
                              color: Colors.grey,
                              fontSize: 14,
                            ),
                          ),
                        ),
                        const HelpLinksButton(),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
      bottomNavigationBar: NavBar(),
    );
  }
}

// Card with icon and title for a section of the page.
Widget _sectionCard(
  BuildContext context, {
  required IconData icon,
  required String title,
  required Widget child,
  Widget? trailing,
}) {
  final colorScheme = Theme.of(context).colorScheme;
  return Material(
    color: colorScheme.surfaceContainerHigh,
    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
    child: Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(6),
                decoration: BoxDecoration(
                  color: colorScheme.primary.withValues(alpha: 0.12),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Icon(icon, size: 18, color: colorScheme.primary),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  title,
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold),
                ),
              ),
              ?trailing,
            ],
          ),
          const SizedBox(height: 12),
          child,
        ],
      ),
    ),
  );
}
