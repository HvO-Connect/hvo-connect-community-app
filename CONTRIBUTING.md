# Contributing to HvO-Connect-Community-APP

Thank you for considering contributing! 🚀

## Getting Started
1. Fork the repo and clone your fork.
2. Install Flutter (see [Flutter docs](https://docs.flutter.dev/get-started/install)).
3. Configure **Keycloak** as described below.
4. Run `flutter pub get` inside the project root folder.
5. Start via:
   ```bash
   docker compose up -d
   ```
6. Head to your application URL/Domain and login with your credentials
7. Go to **Settings** -> **Configure permissions**:
    - add a **group** -> click -> **edit permissions** -> add a **role**
    - add **yourself** to the group (via click -> **edit user** -> search for name)
    - add **System-wide role** (name it ADMIN, or something similar)
    - add yourself to the **System-wide role**
    - grant **ALL** permissions (ADMIN (system-wide role))
    - remove **ALL** permissions from **Default_ApplicationRole**
    - **click information-icon -> read**

## Keycloak (most important settings)
⚠️ Important: There is a difference between **Backend Client** and **Frontend Client**.

### Frontend Client (for APP)
1. Create a realm (if not done already, use same as for API)
2. Create a client for api (**Client Protocol**: openid-connect; **Access Type**: confidential)
3. Set **redirect URIs** and activate: **Standart flow** (only)
4. Adjust additional settings (e.g. E-Mail verification, Token ifetime, ...)
5. Create a user (if not done yet)

### Backend Client (for API)
➡️ See [HvO-Connect-Community-API](https://github.com/HvO-Connect/hvo-connect-community-api).
