#!/usr/bin/env bash
set -euo pipefail

REPO_ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/../../.." && pwd)"
OUT_FILE="${REPO_ROOT}/src/docs/generated/firewall_rules.adoc"
UDM_HOST="${UDM_HOST:-10.20.10.1}"

if [ -z "${UNIFI_API_KEY:-}" ]; then
  UNIFI_API_KEY=$(ansible-vault view "${REPO_ROOT}/src/main/ansible/inventory/home/group_vars/all/vault.yml" \
    | awk -F': ' '/vault_unifi_api_key/ {gsub(/["\r\n]/, "", $2); print $2; exit}')
fi

if [ -z "${UNIFI_API_KEY:-}" ]; then
  echo "Fehler: Weder UNIFI_API_KEY gesetzt noch vault_unifi_api_key in vault.yml gefunden." >&2
  exit 1
fi

TMP_DIR="$(mktemp -d)"
trap 'rm -rf "${TMP_DIR}"' EXIT

BASE_URL="https://${UDM_HOST}/proxy/network/integration/v1"

if [ -z "${UNIFI_SITE_ID:-}" ]; then
  UNIFI_SITE_ID=$(curl -sk -H "X-API-KEY: ${UNIFI_API_KEY}" -H "Accept: application/json" \
    "${BASE_URL}/sites" | jq -r '.data[0].id // empty')
fi

if [ -z "${UNIFI_SITE_ID:-}" ]; then
  echo "Fehler: Konnte keine Site-ID unter ${BASE_URL}/sites ermitteln." >&2
  exit 1
fi

curl -sk -H "X-API-KEY: ${UNIFI_API_KEY}" -H "Accept: application/json" \
  "${BASE_URL}/sites/${UNIFI_SITE_ID}/firewall/zones?limit=200" > "${TMP_DIR}/zones.json"

echo "[]" > "${TMP_DIR}/all_policies.json"
OFFSET=0
while true; do
  curl -sk -H "X-API-KEY: ${UNIFI_API_KEY}" -H "Accept: application/json" \
    "${BASE_URL}/sites/${UNIFI_SITE_ID}/firewall/policies?offset=${OFFSET}&limit=200" > "${TMP_DIR}/page.json"
  COUNT=$(jq '.data | length' "${TMP_DIR}/page.json")
  jq -s '.[0] + (.[1].data // [])' "${TMP_DIR}/all_policies.json" "${TMP_DIR}/page.json" > "${TMP_DIR}/merged.json"
  mv "${TMP_DIR}/merged.json" "${TMP_DIR}/all_policies.json"
  [ "${COUNT}" -lt 200 ] && break
  OFFSET=$((OFFSET + 200))
done

mkdir -p "$(dirname "${OUT_FILE}")"

cat <<'EOF' > "${OUT_FILE}"
// DIESE DATEI WIRD AUTOMATISCH VON SCRIPTS/EXPORT_FIREWALL_DOCS.SH GENERIERT - NICHT MANUELL BEARBEITEN!

.Automatisch generierte UDM-SE Firewall-Übersicht (Stand: Live-Export)
[cols="2,1,1,1,1,1,1",options="header"]
|===

|Regel-Name |Status |Quelle (Zone) |Ziel (Zone) |Aktion |Protokoll |Ziel-Ports

EOF

jq -r --slurpfile zones "${TMP_DIR}/zones.json" '
  ($zones[0].data // [] | map({(.id): .name}) | add // {}) as $zmap
  | sort_by(.index // 9999)
  | .[]
  | "| \(.name) | \(if .enabled then "Aktiv" else "Deaktiviert" end) | `\($zmap[.source.zoneId] // .source.zoneId // "-")` | `\($zmap[.destination.zoneId] // .destination.zoneId // "-")` | `\(.action.type // "-")` | `\(.ipProtocolScope.protocolFilter.protocol.name // "all")` | `\((.destination.portFilter.items // [] | map(if .type == "PORT_NUMBER" then (.value | tostring) elif .type == "PORT_NUMBER_RANGE" then "\(.start)-\(.stop)" else "-" end) | join(", ")) as $p | if $p == "" then "any" else $p end)`"
' "${TMP_DIR}/all_policies.json" >> "${OUT_FILE}"

echo "|===" >> "${OUT_FILE}"
TOTAL=$(jq 'length' "${TMP_DIR}/all_policies.json")
echo "Firewall-Dokumentation erfolgreich aktualisiert (${TOTAL} Regeln, Site ${UNIFI_SITE_ID}): ${OUT_FILE}"
