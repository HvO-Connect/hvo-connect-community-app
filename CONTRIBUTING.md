# Contributing to HvO-Connect-Community-APP

Thank you for considering contributing! 🚀

Issues and pull requests are welcome. Please follow the [Code of Conduct](CODE_OF_CONDUCT.md).
Report security problems as described in [SECURITY.md](SECURITY.md), not in an issue.

## Getting Started

1. Fork the repo and clone your fork.
2. Install Flutter 3.50.1 (see the [Flutter docs](https://docs.flutter.dev/get-started/install)).
3. Set up the API, Keycloak and the permissions as described in the [README](README.md).
4. Create the file `web/env.js` with your values. Git ignores this file:

   ```js
   window.env = {
     "API_URL": "http://localhost:3000",
     "AUTH_PROVIDER_ID": "keycloak",
     "AUTH_CLIENT_ID": "web-client",
     "AUTH_ISSUER": "http://localhost:8081/realms/my-realm/"
   };
   ```

5. Start the app:

   ```
   flutter pub get
   flutter run -d chrome --web-port 8080
   ```

   Port 8080 must be part of the redirect URI and the web origin in Keycloak.

## Before you open a pull request

1. Run the checks:

   ```
   flutter analyze
   flutter test
   ```

2. The translations are in `lib/l10n/*.arb`. Run `flutter gen-l10n` after a change.
3. Never commit `.env`, `web/env.js`, passwords or real personal data.
4. Describe what you changed and how you tested it.

## How changes get into a release

The maintainers develop HvO-Connect in a separate project and publish each release here.
They add your accepted change to that project first, so it can take until the next release to appear here.
Parts of the code belong to mobile functions. They are switched off in the web app.
