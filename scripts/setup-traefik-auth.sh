#!/usr/bin/env bash
set -euo pipefail

ROOT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
ENV_FILE="${ROOT_DIR}/.env"
MIDDLEWARE_FILE="${ROOT_DIR}/traefik/conf/middleware.yaml"
EXAMPLE_FILE="${ROOT_DIR}/traefik/conf/middleware.yaml.example"

if [[ ! -f "${ENV_FILE}" ]]; then
  cp "${ROOT_DIR}/.env.example" "${ENV_FILE}"
  echo "Created ${ENV_FILE} from .env.example — edit it before continuing."
  exit 1
fi

# shellcheck disable=SC1090
source "${ENV_FILE}"

USER_NAME="${TRAEFIK_BASIC_AUTH_USER:-garmin}"
PASSWORD="${TRAEFIK_BASIC_AUTH_PASSWORD:-}"

if [[ -z "${PASSWORD}" || "${PASSWORD}" == "change-me" ]]; then
  PASSWORD="$(openssl rand -base64 18)"
  if grep -q "^TRAEFIK_BASIC_AUTH_PASSWORD=" "${ENV_FILE}"; then
    sed -i "s|^TRAEFIK_BASIC_AUTH_PASSWORD=.*|TRAEFIK_BASIC_AUTH_PASSWORD=${PASSWORD}|" "${ENV_FILE}"
  else
    echo "TRAEFIK_BASIC_AUTH_PASSWORD=${PASSWORD}" >> "${ENV_FILE}"
  fi
  echo "Generated TRAEFIK_BASIC_AUTH_PASSWORD in ${ENV_FILE}"
fi

if ! grep -q "^TRAEFIK_BASIC_AUTH_USER=" "${ENV_FILE}"; then
  echo "TRAEFIK_BASIC_AUTH_USER=${USER_NAME}" >> "${ENV_FILE}"
fi

HASH="$(docker run --rm httpd:2.4-alpine htpasswd -nbB "${USER_NAME}" "${PASSWORD}")"

mkdir -p "$(dirname "${MIDDLEWARE_FILE}")"
cat > "${MIDDLEWARE_FILE}" <<EOF
http:
  middlewares:
    garmin-auth:
      basicAuth:
        users:
          - "${HASH}"
EOF

B64_AUTH="$(printf "%s:%s" "${USER_NAME}" "${PASSWORD}" | base64 | tr -d "\n")"

echo
echo "Traefik basic auth configured:"
echo "  user:     ${USER_NAME}"
echo "  password: ${PASSWORD}"
echo "  file:     ${MIDDLEWARE_FILE}"
echo
echo "Cursor ~/.cursor/mcp.json snippet:"
cat <<EOF
{
  "mcpServers": {
    "garmin": {
      "url": "https://garmin-mcp.dgone.net/mcp",
      "headers": {
        "Authorization": "Basic ${B64_AUTH}"
      }
    }
  }
}
EOF
echo
echo "Restart the stack: docker compose up -d"
