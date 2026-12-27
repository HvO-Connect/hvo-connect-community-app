#!/bin/sh
cat <<EOF > /usr/share/nginx/html/env.js
window.env = {
  "API_URL": "$API_URL",
  "AUTH_PROVIDER_ID": "$AUTH_PROVIDER_ID",
  "AUTH_CLIENT_ID": "$AUTH_CLIENT_ID",
  "AUTH_ISSUER": "$AUTH_ISSUER",
  "WEBSITE_URL": "$WEBSITE_URL",
  "CONTACT_URL": "$CONTACT_URL",
  "WIKI_URL": "$WIKI_URL",
  "KNOWN_ISSUES_URL": "$KNOWN_ISSUES_URL",
  "VERSION_LOG_URL": "$VERSION_LOG_URL"
};
EOF
exec nginx -g "daemon off;"
