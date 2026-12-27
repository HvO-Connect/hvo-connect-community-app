# HvO-Connect-Community-APP

HvO-Connect lets you and your team document operations on your phone, tablet or computer. You only need a browser.
Create your own protocol templates, share them with your team, fill them in and evaluate them.

Try the demo: <https://hvo-connect.de/demo/>

## What you need

- A running [HvO-Connect-Community-API](https://github.com/HvO-Connect/hvo-connect-community-api) of the same release
- A [Keycloak](https://www.keycloak.org) realm for the login (HiOrg-Server also works)
- [Docker](https://docs.docker.com/get-started/get-docker/)

This repository contains the web app only. There is no mobile version in the community edition.

## Quick start

New here? [This guide](https://github.com/HvO-Connect/hvo-connect-community-api/blob/main/GETTING_STARTED.md) sets up Keycloak, the API and the app step by step.

1. Set up the API and Keycloak. The client for the web app is described [below](#keycloak-client).
2. Clone this repository and copy the example configuration:

   ```
   git clone https://github.com/HvO-Connect/hvo-connect-community-app.git
   cd hvo-connect-community-app
   cp .env.example .env
   ```

3. Enter your own values in `.env`.
4. Build and start the app:

   ```
   docker compose up --build -d
   ```

5. Open <http://localhost:8080> and log in with a user of your Keycloak realm.
6. Set up groups and permissions, see [First login](#first-login).

The app reads `.env` when the container starts. After a change, run `docker compose up -d` again.

## Configuration

| Variable | Required | Description |
|---|---|---|
| `API_URL` | yes | URL of the API |
| `AUTH_PROVIDER_ID` | yes | `keycloak` or `hiorg` |
| `AUTH_CLIENT_ID` | yes | Client ID of the web app |
| `AUTH_ISSUER` | Keycloak only | URL of the realm, with a slash at the end |
| `WEBSITE_URL` | no | Link "About us" on the login page |
| `CONTACT_URL` | no | Contact form for questions and errors |
| `WIKI_URL` | no | Link to your documentation |
| `KNOWN_ISSUES_URL` | no | Page with known issues |
| `VERSION_LOG_URL` | no | Page with the version history |

Every visitor of the web app can read these values. **Never enter passwords or secrets.**
The app does not show optional links that are empty.

### Keycloak client

The web app and the API need **different** clients. Create this one for the web app, in the same realm as the API:

- Client type: OpenID Connect
- Client authentication: off (public client, there is no secret)
- Authentication flow: only **Standard flow**, with PKCE method `S256`
- Valid redirect URI: `https://<your-app>/callback.html`, on your own computer `http://localhost:8080/callback.html`
- Valid post logout redirect URI and web origin: the address of your app

The client of the API is described in the [API repository](https://github.com/HvO-Connect/hvo-connect-community-api).

### First login

Open **Settings** -> **Configure permissions**:

1. Add a group, click it, choose **edit permissions** and add a role.
2. Add yourself to the group with **edit user**.
3. Add a **system-wide role**, for example `ADMIN`, add yourself to it and grant it all permissions.
4. **Required: remove all permissions from Default_ApplicationRole.** Every new user gets this role. As long as it has permissions, every user can make themselves an administrator.

The information icon on this page explains the permissions.

### Sharing protocols

The API can create links that open a protocol without a login. This needs a separate share service that is not part of the
community edition. Sharing is off by default, and the app then shows no share button. Leave `PROTOCOL_SHARING_ENABLED=false` in the API.

### HTTPS

Use HTTPS outside of your own computer. The browser only allows the encryption of the local data on `https://` or `localhost`.
Run the container behind a reverse proxy that handles the certificates.

## Update

1. Read the [CHANGELOG](CHANGELOG.md).
2. Update the API first, then the app:

   ```
   git pull
   docker compose up --build -d
   ```

## Documentation

- **[CONTRIBUTING.md](CONTRIBUTING.md)**: how to develop and contribute
- **[CHANGELOG.md](CHANGELOG.md)**: what has changed
- **[SECURITY.md](SECURITY.md)**: how to report vulnerabilities
- **[CODE_OF_CONDUCT.md](CODE_OF_CONDUCT.md)**: rules for participating in this project

## License

This project is licensed under the AGPL-3.0 License. See [LICENSE](LICENSE) for details.

Third-party dependencies are licensed separately. See [THIRD_PARTY_NOTICES.md](THIRD_PARTY_NOTICES.md).
