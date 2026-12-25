import 'package:flutter/foundation.dart' show defaultTargetPlatform;
import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:app/config/app_config.dart';
import 'package:app/components/dialog_helper.dart';
import 'package:app/components/notification_bar.dart';
import 'package:app/l10n/gen/app_localizations.dart';
import 'package:app/src/error_reports/error_report_prompt.dart';

// Early access guide for the current platform.
String earlyAccessGuideUrl() => defaultTargetPlatform == TargetPlatform.iOS
    ? '${AppConfig.earlyAccessUrl}#anleitung-ios'
    : '${AppConfig.earlyAccessUrl}#anleitung-android';

// Contact address for messages. The messages leave out the sentence for "none".
String contactForMessage() => AppConfig.contactUrl.isEmpty ? 'none' : AppConfig.contactUrl;

class HelpLink {
  final IconData icon;
  final String url;
  final String Function(AppLocalizations) title;
  final String Function(AppLocalizations) subtitle;

  const HelpLink({required this.icon, required this.url, required this.title, required this.subtitle});
}

final HelpLink kKnownIssuesLink = HelpLink(
  icon: Icons.bug_report_outlined,
  url: AppConfig.knownIssuesUrl,
  title: (l10n) => l10n.helpKnownIssues,
  subtitle: (l10n) => l10n.helpKnownIssuesSubtitle,
);

final List<HelpLink> kHelpLinks = [
  kKnownIssuesLink,
  HelpLink(
    icon: Icons.history,
    url: AppConfig.versionLogUrl,
    title: (l10n) => l10n.helpVersionLog,
    subtitle: (l10n) => l10n.helpVersionLogSubtitle,
  ),
  HelpLink(
    icon: Icons.menu_book_outlined,
    url: AppConfig.wikiUrl,
    title: (l10n) => l10n.helpWiki,
    subtitle: (l10n) => l10n.helpWikiSubtitle,
  ),
];

// Only shown on the profile page, not at the login.
final HelpLink kBugReportLink = HelpLink(
  icon: Icons.feedback_outlined,
  url: AppConfig.contactUrl,
  title: (l10n) => l10n.helpBugReport,
  subtitle: (l10n) => l10n.helpBugReportSubtitle,
);

Future<void> openHelpLink(BuildContext context, String url) async {
  final failedText = AppLocalizations.of(context)!.helpLinkOpenFailed;
  var ok = false;
  try {
    ok = await launchUrl(Uri.parse(url), mode: LaunchMode.externalApplication);
  } catch (_) {}
  if (!ok && context.mounted) ErrorNotification(failedText).show(context);
}

// Shows the help links as a selection.
Future<void> showHelpLinksDialog(BuildContext context) async {
  final url = await showUnfocusingDialog<String>(
    context: context,
    builder: (dialogContext) {
      final l10n = AppLocalizations.of(dialogContext)!;
      return SimpleDialog(
        title: Text(l10n.helpLinksDialogTitle),
        children: [
          for (final link in [...kHelpLinks, kBugReportLink].where((link) => link.url.isNotEmpty))
            SimpleDialogOption(
              onPressed: () => Navigator.pop(dialogContext, link.url),
              child: ListTile(
                leading: Icon(link.icon, color: Colors.blueGrey),
                title: Text(link.title(l10n)),
                subtitle: Text(link.subtitle(l10n)),
                trailing: const Icon(Icons.open_in_new, size: 18),
              ),
            ),
          SimpleDialogOption(
            onPressed: () => Navigator.pop(dialogContext, _sendErrorReportAction),
            child: ListTile(
              leading: const Icon(Icons.outbox_outlined, color: Colors.blueGrey),
              title: Text(l10n.errorReportSendTitle),
              subtitle: Text(l10n.errorReportSendSubtitle),
            ),
          ),
        ],
      );
    },
  );
  if (url == null || !context.mounted) return;
  if (url == _sendErrorReportAction) {
    await ErrorReportPrompt.sendManually(context);
  } else {
    await openHelpLink(context, url);
  }
}

// Dialog result that is not a link.
const String _sendErrorReportAction = 'action:send-error-report';

class HelpLinksButton extends StatelessWidget {
  const HelpLinksButton({super.key});

  @override
  Widget build(BuildContext context) {
    return IconButton(
      icon: const Icon(Icons.bug_report_outlined, color: Colors.grey),
      tooltip: AppLocalizations.of(context)!.helpLinksTooltip,
      onPressed: () => showHelpLinksDialog(context),
    );
  }
}
