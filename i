#!/usr/bin/env bash
# CXC bootstrap - pulls the real installer from a token-gated private repo.
set -euo pipefail

[ "$(id -u)" -eq 0 ] || { echo "Run as root."; exit 1; }
command -v curl >/dev/null || { echo "curl is required."; exit 1; }

read -rsp "GitHub token: " T; echo
[ -n "$T" ] || { echo "No token entered."; exit 1; }

TMP=$(mktemp /root/.cxc.XXXXXX)
trap 'rm -f "$TMP"; unset T' EXIT

HTTP_CODE=$(curl -fsSL -w '%{http_code}' -o "$TMP" \
  -H "Authorization: Bearer $T" -H "Accept: application/vnd.github.raw" \
  "https://api.github.com/repos/saekacutie/cxc-script/contents/cxc.sh") || {
    echo "Download failed. Token is invalid, expired, or revoked."
    exit 1
  }

[ "$HTTP_CODE" = "200" ] || { echo "Unexpected response ($HTTP_CODE). Aborting."; exit 1; }
[ -s "$TMP" ] || { echo "Empty response. Aborting."; exit 1; }
head -c 2 "$TMP" | grep -q '#!' || { echo "Response doesn't look like a script. Aborting."; exit 1; }

install -m 700 -o root -g root "$TMP" /root/cxc.sh
bash /root/cxc.sh --reinstall
