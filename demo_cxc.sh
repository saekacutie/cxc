#!/usr/bin/env bash
# API-CXC PROTOCOLS - DEMO. Preview only: it installs nothing, changes nothing and needs no root.
set -u
export LC_ALL=C.UTF-8 LANG=C.UTF-8

FB_URL='https://www.facebook.com/cxcscriptmaker'
FB_SHOW='Facebook.com/cxcscriptmaker'
MSG_URL='https://m.me/cxcscriptmaker'

R=$'\e[0m'; B=$'\e[1;37m'; G=$'\e[38;5;245m'; C1=$'\e[38;5;39m'; C2=$'\e[1;38;5;51m'; Y=$'\e[1;38;5;226m'; GR=$'\e[1;38;5;46m'; RD=$'\e[1;38;5;196m'
SEL=$'\e[1;38;5;16;48;5;39m'
PICK=0; NOTE=""

cleanup() { printf '\e[?25h%s\n' "$R"; }
trap cleanup EXIT
trap 'exit 130' INT TERM

fit() {
  local s; s=$(stty size 2>/dev/null </dev/tty) || s="24 80"
  COLS=${s#* }; [ "${COLS:-0}" -ge 30 ] || COLS=80
  W=$((COLS-2)); [ $W -le 50 ] || W=50
  printf -v M '%*s' $(((COLS-W)/2)) ''
}
rule() { local s; printf -v s '%*s' "$1" ''; printf '%s' "${s// /─}"; }
top() {  # title
  printf '%s%s╭─ %s%s %s%s╮%s\n' "$M" "$C1" "$B" "$1" "$C1" "$(rule $((W-${#1}-5)))" "$R"
}
line() {  # text [colour]
  local t=${1:0:W-4}
  printf '%s%s│ %s%s%*s %s│%s\n' "$M" "$C1" "${2:-$R}" "$t" $((W-4-${#t})) '' "$R$C1" "$R"
}
wrap() {  # text [colour]
  local word cur=""
  for word in $1; do
    if [ -n "$cur" ] && ((${#cur}+${#word}+1 > W-4)); then line "$cur" "${2:-}"; cur=""; fi
    cur+="${cur:+ }$word"
  done
  line "$cur" "${2:-}"
}
bottom() { printf '%s%s╰%s╯%s\n' "$M" "$C1" "$(rule $((W-2)))" "$R"; }
header() {
  fit; printf '\e[H\e[2J\e[?25l'
  top "API-CXC PROTOCOLS"
  line "DEMO VERSION - preview only" "$Y"
  bottom
}

read_key() {  # -> KEY: up down enter or the character typed
  local k rest=""
  IFS= read -rsn1 k </dev/tty || { KEY=eof; return; }
  if [ "$k" = $'\e' ]; then
    IFS= read -rsn2 -t 0.1 rest </dev/tty || true
    case $rest in '[A') KEY=up ;; '[B') KEY=down ;; *) KEY=other ;; esac
  elif [ -z "$k" ]; then KEY=enter
  else KEY=$k; fi
}

# menu TITLE DRAW_FUNCTION "item"... -> PICK = 1..n, or 0 for back
menu() {
  local title=$1 draw=$2 pos=0 i n t; shift 2
  local -a items=("$@")
  n=${#items[@]}
  while :; do
    header
    $draw
    top "$title"
    for ((i=0;i<=n;i++)); do
      if ((i<n)); then t="$((i+1))  ${items[i]}"; else t="0  Back"; fi
      if ((i==pos)); then
        t="▶ $t"; printf '%s%s│%s %s%s%*s%s %s│%s\n' "$M" "$C1" "$R" "$SEL" "${t:0:W-4}" $((W-4-${#t}>0 ? W-4-${#t} : 0)) '' "$R" "$C1" "$R"
      else line "  $t"; fi
    done
    bottom
    printf '%s%s↑↓ · Enter · number · 0 back%s\n' "$M" "$G" "$R"
    read_key
    case $KEY in
      up) pos=$(((pos+n)%(n+1))) ;;
      down) pos=$(((pos+1)%(n+1))) ;;
      enter) if ((pos<n)); then PICK=$((pos+1)); else PICK=0; fi; return ;;
      0|q|eof) PICK=0; return ;;
      [1-9]) if ((KEY<=n)); then PICK=$KEY; return; fi ;;
    esac
  done
}

nothing() { :; }

# ---------------- open Facebook / Messenger on the phone ----------------
try_app() {  # package url
  local out
  out=$(am start --user 0 -a android.intent.action.VIEW -d "$2" -p "$1" 2>&1) || return 1
  case $out in *Error*|*"unable to resolve"*|*Exception*) return 1 ;; esac
  return 0
}
open_contact() {  # buy | chat
  local order app pkg url
  if [ "$1" = chat ]; then order="messenger lite facebook"; else order="lite facebook messenger"; fi
  if command -v am >/dev/null 2>&1; then
    for app in $order; do
      case $app in
        lite) pkg=com.facebook.lite; url=$FB_URL ;;
        facebook) pkg=com.facebook.katana; url=$FB_URL ;;
        *) pkg=com.facebook.orca; url=$MSG_URL ;;
      esac
      if try_app "$pkg" "$url"; then NOTE="Opening the app..."; return; fi
    done
  fi
  url=$FB_URL; [ "$1" != chat ] || url=$MSG_URL
  if command -v termux-open-url >/dev/null 2>&1 && termux-open-url "$url" >/dev/null 2>&1; then
    NOTE="Opening in your browser..."
  elif [ -n "${DISPLAY:-}" ] && command -v xdg-open >/dev/null 2>&1; then
    xdg-open "$url" >/dev/null 2>&1 & NOTE="Opening in your browser..."
  else
    NOTE="This screen cannot open apps. Tap or copy the link below."
  fi
}

contact_card() {
  top "BUY A LICENSE"
  wrap "$NOTE" "$GR"
  line ""
  line "Facebook page:" "$G"
  line "$FB_SHOW" "$C2"
  line "Messenger:" "$G"
  line "m.me/cxcscriptmaker" "$C2"
  bottom
  # clickable in terminals that support links
  printf '%s\e]8;;%s\e\\Open Facebook page\e]8;;\e\\\n' "$M" "$FB_URL"
}

license_text() {
  top "⚠ LICENSE REQUIRED"
  wrap "This is a preview. You can look at every feature, but you cannot use it." "$RD"
  wrap "Buy a license to unlock the full script." "$B"
  bottom
}
popup() {
  while :; do
    printf '\a'
    menu "CHOOSE" license_text "Buy license (opens Facebook)" "Message us on Messenger"
    case $PICK in
      1) open_contact buy ;;
      2) open_contact chat ;;
      *) return ;;
    esac
    menu "NEXT" contact_card "Open again"
    ((PICK == 1)) && open_contact buy
    return
  done
}

# ---------------- feature previews (sample text only) ----------------
F_NAME=""; F_ABOUT=""; F_ROWS=""
preview_card() {
  local IFS='|' row
  local -a list
  read -ra list <<<"$F_ROWS"
  unset IFS
  top "$F_NAME"
  wrap "$F_ABOUT" "$G"
  line ""
  for row in "${list[@]}"; do line "• $row"; done
  line ""
  line "PREVIEW ONLY" "$Y"
  bottom
}
feature() {  # "NAME~ABOUT~action|action"
  IFS='~' read -r F_NAME F_ABOUT F_ROWS <<<"$1"
  local IFS='|'
  local -a acts
  read -ra acts <<<"$F_ROWS"
  unset IFS
  while :; do
    menu "TRY IT" preview_card "${acts[@]}"
    ((PICK)) || return 0
    popup
  done
}
section() {  # title entry...
  local title=$1 e; shift
  local -a all=("$@") names=()
  for e in "${all[@]}"; do names+=("${e%%~*}"); done
  while :; do
    menu "$title" nothing "${names[@]}"
    ((PICK)) || return 0
    feature "${all[PICK-1]}"
  done
}

ACCOUNTS=(
  "SSH~New SSH login with an expiry date.~Create account|Set user limit|Set data limit"
  "XRAY~VLESS, VMESS, TROJAN and SHADOWSOCKS accounts.~Create VLESS|Create VMESS|Create TROJAN|Create SHADOWSOCKS"
  "OPENVPN~A ready profile file for each user.~New profile|Download profile"
  "USERS~Usage, renew, reset or remove accounts.~View accounts|Renew|Delete"
  "LIVE USAGE~Down and up speed of every user.~Watch live"
  "HWID~Lock an account to a device.~Create HWID account|View saved HWIDs"
  "DEVICES~Control which devices may connect.~Ban device|Unban device"
  "IP LOCK~An account works only from chosen places.~Add allowed address|Remove"
)
SERVER=(
  "NETWORK~Domain, nameservers, certificate and paths.~Set domain|Get free SSL|HTTP response editor"
  "SERVER POINTER~Users appear from a pointed server. Addresses stay hidden.~Add pointed server|Add ssh, ss, vless, vmess or trojan link|Free servers by country|Tor by country|Account pointer"
  "SLIPSTREAM~DNS tunnel over QUIC for SSH users.~Turn on|Show DNS records"
  "SSH PROXY~Apps use it as SOCKS5, SOCKS4 or HTTP proxy.~Turn on|Change port"
  "AD BLOCK~Block ads by category, list link or account.~Turn on|Choose categories|Add list link"
  "SYSTEM~Verify, repair, restart, logs and backups.~Verify|Repair|Back up accounts"
  "MAINTENANCE~Maintenance now or on a schedule.~Start now|Schedule"
  "DOCTOR~Finds and fixes connection problems.~Run doctor"
)
DESIGN=(
  "BANNER~The message users see when they connect. 150+ styles.~Choose style|Choose colors|Preview"
  "MESSAGES~Edit the notices users receive.~Add line|Edit line"
  "LOOK~Themes, colors and 40+ loading animations.~Color theme|Loading animation|Pop-up effect"
)
HELP=(
  "GUIDE~First steps after installing.~Open guide"
  "LICENSE~One key for one server.~Check license|Enter key"
)

intro_card() {
  top "WELCOME"
  wrap "Look around the full menu. Using a feature needs a license." "$G"
  bottom
}

if [ ! -t 0 ] || [ ! -t 1 ]; then echo "Run this in a terminal:  bash demo_cxc.sh"; exit 1; fi
while :; do
  menu "MAIN MENU" intro_card "ACCOUNTS" "SERVER" "DESIGN" "HELP" "BUY LICENSE"
  case $PICK in
    1) section ACCOUNTS "${ACCOUNTS[@]}" ;;
    2) section SERVER "${SERVER[@]}" ;;
    3) section DESIGN "${DESIGN[@]}" ;;
    4) section HELP "${HELP[@]}" ;;
    5) popup ;;
    *) break ;;
  esac
done
printf '\e[H\e[2J'
fit; top "THANK YOU"; line "Buy a license:" "$G"; line "$FB_SHOW" "$C2"; bottom
