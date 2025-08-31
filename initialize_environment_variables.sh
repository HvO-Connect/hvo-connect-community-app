#!/bin/sh
cat <<EOF > /usr/share/nginx/html/env.js
window.env = {
  "API_URL": "$API_URL",
  "AUTH_URL": "$AUTH_URL",
  "AUTH_CLIENT_ID": "$AUTH_CLIENT_ID",
  "AUTH_CLIENT_SECRET": "$AUTH_CLIENT_SECRET",
  "CERTS_URL": "$CERTS_URL",
  "AUTH_LOGOUT_URL": "$AUTH_LOGOUT_URL",
  "AUTH_ISSUER": "$AUTH_ISSUER"
};
EOF
exec nginx -g "daemon off;"
