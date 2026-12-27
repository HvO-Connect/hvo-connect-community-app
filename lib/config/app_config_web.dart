import 'package:app/components/web/environment_check.dart';

// Values of the web version, see .env.example.
// A link that is not set is not shown in the app.
class AppConfig {
  static String get websiteUrl => getEnvVariable('WEBSITE_URL').trim();
  static String get contactUrl => getEnvVariable('CONTACT_URL').trim();
  static String get wikiUrl => getEnvVariable('WIKI_URL').trim();
  static String get knownIssuesUrl => getEnvVariable('KNOWN_ISSUES_URL').trim();
  static String get versionLogUrl => getEnvVariable('VERSION_LOG_URL').trim();

  // Only used by the mobile apps.
  static const String earlyAccessUrl = '';
  static const String customerDomain = '';
  static const String loginRedirectUrl = '';
}
