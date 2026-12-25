# Changelog
All notable changes to this project will be documented in this file.

## [2.1.1] - 2026-12-25

This version needs the API of the same release. Update the API first.

### Added
- New fields, for example ventilation, blood gas, vascular access, perfusor, injury map, Glasgow Coma Scale, status times and vehicle trips
- Library with predefined protocol templates
- Address book
- Logo for exported PDF files
- Group hierarchy
- More statistics, for example comparison, durations, helper hours and mileage
- Sharing of protocols. It is off by default and needs a separate share service, see the README.
- Export and import of the system
- Login with HiOrg-Server
- Page with the licenses of all packages

### Changed
- The configuration is now in `.env`, see `.env.example`
- The app is available on port 8080 instead of 80
- Flutter 3.50.1

### Removed
- `AUTH_CLIENT_SECRET`, `AUTH_URL`, `AUTH_LOGOUT_URL` and `CERTS_URL`. Change the client in Keycloak to a public client.

### Security
- The app only accepts responses that are encrypted, in addition to HTTPS
- Local data in the browser is encrypted
- The web server sends security headers

## [1.2.14] - 2025-08-31
### Added
- Initial open source release of HvO-Connect-Community-APP
