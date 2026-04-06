#!/usr/bin/env bash
set -euo pipefail

# Usage:
#   NETLIFY_AUTH_TOKEN=... ./deploy_netlify.sh [site-slug]
#
# Optional env vars:
#   SITE_ID=<existing-site-id>          # Deploy to an existing Netlify site
#   ZIP_PATH=<path-to-zip>              # Defaults to ikoverk-teenpreneur-live.zip

API_BASE="https://api.netlify.com/api/v1"
ZIP_PATH="${ZIP_PATH:-ikoverk-teenpreneur-live.zip}"
SITE_SLUG="${1:-${SITE_SLUG:-}}"

if [[ -z "${NETLIFY_AUTH_TOKEN:-}" ]]; then
  echo "ERROR: NETLIFY_AUTH_TOKEN is required." >&2
  exit 1
fi

if [[ ! -f "${ZIP_PATH}" ]]; then
  echo "Creating ${ZIP_PATH}..."
  zip -r "${ZIP_PATH}" index.html styles.css script.js assets ikoverk-logo-cropped.png ikoverk-logo.png >/dev/null
fi

auth_header="Authorization: Bearer ${NETLIFY_AUTH_TOKEN}"

if [[ -n "${SITE_ID:-}" ]]; then
  site_id="${SITE_ID}"
  site_url="$(curl -sS -H "${auth_header}" "${API_BASE}/sites/${site_id}" | python3 -c 'import json,sys; d=json.load(sys.stdin); print(d.get("ssl_url") or d.get("url") or "")')"
else
  if [[ -n "${SITE_SLUG}" ]]; then
    create_payload="$(printf '{"name":"%s"}' "${SITE_SLUG}")"
    create_response="$(curl -sS -X POST \
      -H "${auth_header}" \
      -H "Content-Type: application/json" \
      -d "${create_payload}" \
      "${API_BASE}/sites")"
  else
    create_response="$(curl -sS -X POST -H "${auth_header}" "${API_BASE}/sites")"
  fi

  site_id="$(printf "%s" "${create_response}" | python3 -c 'import json,sys; d=json.load(sys.stdin); print(d.get("id",""))')"
  site_url="$(printf "%s" "${create_response}" | python3 -c 'import json,sys; d=json.load(sys.stdin); print(d.get("ssl_url") or d.get("url") or "")')"

  if [[ -z "${site_id}" ]]; then
    echo "ERROR: Could not create Netlify site." >&2
    printf "%s\n" "${create_response}" >&2
    exit 1
  fi
fi

echo "Deploying ZIP to site: ${site_id}"
deploy_response="$(curl -sS -X POST \
  -H "${auth_header}" \
  -H "Content-Type: application/zip" \
  --data-binary @"${ZIP_PATH}" \
  "${API_BASE}/sites/${site_id}/deploys")"

deploy_id="$(printf "%s" "${deploy_response}" | python3 -c 'import json,sys; d=json.load(sys.stdin); print(d.get("id",""))')"
deploy_state="$(printf "%s" "${deploy_response}" | python3 -c 'import json,sys; d=json.load(sys.stdin); print(d.get("state",""))')"

if [[ -z "${deploy_id}" ]]; then
  echo "ERROR: Could not create deploy." >&2
  printf "%s\n" "${deploy_response}" >&2
  exit 1
fi

echo "Deploy ID: ${deploy_id}"
echo "Waiting for deploy to be ready..."

for _ in $(seq 1 60); do
  status_json="$(curl -sS -H "${auth_header}" "${API_BASE}/deploys/${deploy_id}")"
  deploy_state="$(printf "%s" "${status_json}" | python3 -c 'import json,sys; d=json.load(sys.stdin); print(d.get("state",""))')"
  if [[ "${deploy_state}" == "ready" ]]; then
    break
  fi
  sleep 2
done

if [[ "${deploy_state}" != "ready" ]]; then
  echo "ERROR: Deploy did not become ready in time. Last state: ${deploy_state}" >&2
  exit 1
fi

final_url="${site_url}"
if [[ -z "${final_url}" ]]; then
  final_url="$(curl -sS -H "${auth_header}" "${API_BASE}/sites/${site_id}" | python3 -c 'import json,sys; d=json.load(sys.stdin); print(d.get("ssl_url") or d.get("url") or "")')"
fi

echo
echo "Live URL: ${final_url}"
echo "Site ID: ${site_id}"
echo "Deploy ID: ${deploy_id}"
