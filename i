#!/usr/bin/env bash
# CXC bootstrap - pulls the real installer from a token-gated private repo.
set -euo pipefail

[ "$(id -u)" -eq 0 ] || { echo "Run as root."; exit 1; }
command -v curl >/dev/null || { echo "curl is required."; exit 1; }

cxc_banner() {
  local w=$(tput cols 2>/dev/null || echo 60)
  [ "$w" -ge 48 ] || w=48
  local i rule="" p=""
  [ "$w" -le 60 ] || w=60
  for ((i=0;i<w-2;i++)); do rule+="─"; done
  p=$(printf '%*s' $(((w-31)/2)) '')
  printf '\n\e[1;36m%s┌%s┐\e[0m\n' "$p" "$rule"
  printf '\e[1;36m%s│ CXC-SCRIPT - VPN VPS INSTALLER & MANAGER │\e[0m\n' "$p"
  printf '\e[1;36m%s│ SSH · XRAY VLESS/VMESS/TROJAN · OPENVPN │\e[0m\n' "$p"
  printf '\e[1;36m%s│ PRICES: 7D ₱100 · 14D ₱200 · 21D ₱600 │\e[0m\n' "$p"
  printf '\e[1;36m%s│ 1MO ₱1,000 · 2MO ₱2,000 · 3MO ₱3,000 │\e[0m\n' "$p"
  printf '\e[1;36m%s│ USD*: 7D $2 · 14D $4 · 21D $11 · 1MO $18 │\e[0m\n' "$p"
  printf '\e[1;36m%s│ CONTACT: +639204571391 · mitsukitobashi@gmail.com │\e[0m\n' "$p"
  printf '\e[1;36m%s│ RESERVED: mitsukitobashi@gmail.com │\e[0m\n' "$p"
  printf '\e[1;36m%s│ PRIORITY: t.me/cxcscriptmaker │\e[0m\n' "$p"
  printf '\e[1;36m%s│ FB: facebook.com/cxcscriptmaker │\e[0m\n' "$p"
  printf '\e[1;36m%s│ SCHEDULED: evaporizedcc@gmail.com │\e[0m\n' "$p"
  printf '\e[1;36m%s└%s┘\e[0m\n' "$p" "$rule"
  printf '\e[1;33m%s*Approximate USD conversion (₱56 per USD)\e[0m\n\n' "$p"
}

clear 2>/dev/null || true
cxc_banner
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
