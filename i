#!/usr/bin/env bash
# API-CXC PROTOCOLS - showcase + bootstrap (license-gated installer)
# an install that is still running from before a disconnect is rejoined, not started twice
if [ -t 1 ] && [ -z "${TMUX:-}" ] && command -v tmux >/dev/null 2>&1 && tmux -L cxcinstall has-session -t install 2>/dev/null; then
  exec tmux -u -L cxcinstall attach -d -t install </dev/tty
fi
set -uo pipefail
export LC_ALL=C.UTF-8 LANG=C.UTF-8

GRAD=(27 33 39 45 51 87 51 45 39 33)
SPIN=('[=   ]' '[==  ]' '[=== ]' '[ ===]' '[  ==]' '[   =]' '[  ==]' '[ ===]' '[=== ]' '[==  ]')
FACTS=("SSH uses port 22 by default" "HTTPS runs on port 443" "A byte is 8 bits" "DNS: the internet phonebook" "TLS succeeded SSL" "Linux first appeared in 1991")

# code|symbol|units per 1 PHP x 1,000,000  (offline reference, 23-24 Dec 2026)
CUR=("USD|\$|15580" "EUR|€|14350" "GBP|£|12000" "SGD|S\$|20200" "AED|Dh|57200" "SAR|SR|58400" "MYR|RM|63300" "AUD|A\$|23300" "CAD|C\$|22200")
RATE_NOTE="offline rates: Dec 2026"

PLANS=("7 days|100" "14 days|200" "21 days|600" "1 month|1000" "2 months|2000" "3 months|3000" "6 months|6000" "12 months|12000")

# one list per page, so every page fits a phone screen
F_PROTOCOLS=(
 "SSH|direct, TLS and WebSocket"
 "VLESS VMESS TROJAN|WS gRPC XHTTP Upgrade"
 "SHADOWSOCKS|encrypted proxy"
 "OPENVPN|ready profile files"
 "HYSTERIA 1 and 2|fast UDP"
 "WIREGUARD|modern VPN"
 "DNSTT|over DNS"
 "SLIPSTREAM|DNS tunnel, QUIC"
 "SSH PROXY|SOCKS5 SOCKS4 HTTP"
 "HTTP PROXY|for tunnel apps"
 "UDPGW|games and calls"
)
F_ACCOUNTS=(
 "ACCOUNTS|expiry and renew"
 "ACCOUNT TYPES|public, private, HWID"
 "LIMITS|users and data per account"
 "LIVE USAGE|down / up per user"
 "DEVICES|ban and unban"
 "IP LOCK|allowed addresses only"
 "LINKS|copy or scan and connect"
 "BACKUP|save and restore accounts"
)
F_SERVER=(
 "SERVER POINTER|choose where users appear"
 "LINK SERVERS|ssh ss vless vmess"
 "FREE SERVERS|pick a country"
 "TOR|pick a country"
 "ACCOUNT POINTER|one per account"
 "MAINTENANCE|now or scheduled"
 "CERTIFICATES|free SSL"
 "DOCTOR|check and repair"
)
F_DESIGN=(
 "BANNERS|150+ styles with colors"
 "LOADING|40+ animations"
 "THEMES|colors and box styles"
 "MESSAGES|edit every notice"
 "HTTP RESPONSE|live editor"
 "WEBSITE|upload your own pages"
 "LICENSE|one key, one server"
)

RAW=""; ALT=0; T=""; D=""; RESIZED=1
cleanup() { [ $ALT -eq 0 ] || printf '\e[?25h\e[?1049l'; ALT=0; [ -z "$RAW" ] || rm -f "$RAW"; [ -z "$T" ] || rm -f "$T"; [ -z "$D" ] || rm -f "$D"; }
trap cleanup EXIT
trap 'exit 130' INT TERM
trap 'RESIZED=1' WINCH

size() {
  local s; s=$(stty size 2>/dev/null </dev/tty) || s="24 80"
  COLS=${s#* }
  ROWS=${s% *}; [ "${ROWS:-0}" -ge 10 ] || ROWS=24
  [ "${COLS:-0}" -ge 30 ] || COLS=80
  W=$((COLS-2)); [ $W -le 56 ] || W=56
  printf -v M '%*s' $(((COLS-W)/2)) ''
}
rep() { local s; printf -v s '%*s' "$2" ''; REPLY=${s// /$1}; }
us_of() { local v=$1 f=${1#*.}; f="${f}000000"; REPLY=$((10#${v%.*} * 1000000 + 10#${f:0:6})); }  # EPOCHREALTIME -> int us, no fork
c() { printf -v REPLY '\e[1;38;5;%sm' "$1"; }

# every frame is built in one buffer, then written once (no flicker)
F=""
add() { F+="$M$1"$'\e[0m\e[K\n'; }
center() {  # text colour [width]
  local t=${1:0:W} l
  l=$(((W-${#t})/2)); c "$2"; printf -v t '%*s%s%s' $l '' "$REPLY" "$t"; add "$t"
}
grad() {  # text shift -> REPLY
  local i out="" s=$1
  for ((i=0;i<${#s};i++)); do out+=$'\e[1;38;5;'${GRAD[(i/2+$2)%10]}m${s:i:1}; done
  REPLY=$out
}

header() {  # tick
  local t=$1 in=$((W-2)) h seg i wire1="" wire2="" title="API-CXC PROTOCOLS" l r edge spark=("✦" "∙" "·" "∙")
  rep '═' $in; h=$REPLY
  grad "╔$h╗" $t; add "$REPLY"
  c ${GRAD[t%10]}; edge="$REPLY║"
  l=$(((in-${#title}-4)/2)); r=$((in-${#title}-4-l))
  grad "$title" $t
  printf -v i '%s%*s\e[38;5;87m%s %s \e[38;5;87m%s%*s%s' "$edge" $l '' "${spark[t%4]}" "$REPLY" "${spark[(t+2)%4]}" $r '' "$edge"; add "$i"
  seg=$(((in-22)/2)); [ $seg -le 10 ] || seg=10; [ $seg -ge 3 ] || seg=3
  for ((i=0;i<seg;i++)); do
    if ((i==t%seg)); then wire1+=$'\e[38;5;226m●'; else wire1+=$'\e[38;5;240m─'; fi
    if ((i==(t+seg/2)%seg)); then wire2+=$'\e[38;5;226m●'; else wire2+=$'\e[38;5;240m─'; fi
  done
  l=$(((in-(2*seg+19))/2)); r=$((in-(2*seg+19)-l))
  printf -v i '%s%*s\e[38;5;51m▣ you %s \e[38;5;213m◈ net %s \e[38;5;46m▤ vps%*s%s' "$edge" $l '' "$wire1" "$wire2" $r '' "$edge"; add "$i"
  grad "╚$h╝" $((t+5)); add "$REPLY"
}

BC=39
box_top() {  # title
  local h; rep '─' $((W-${#1}-7)); h=$REPLY
  c $BC; local b=$REPLY; add "$b╭─┤ "$'\e[1;37m'"$1$b ├$h╮"
}
box_row() {  # plain_text coloured_text
  local p; printf -v p '%*s' $((W-4-${#1})) ''
  c $BC; add "$REPLY│ "$'\e[0m'"$2$p $REPLY│"
}
box_end() { local h; rep '─' $((W-2)); h=$REPLY; c $BC; add "$REPLY╰$h╯"; }
row() { local t=${1:0:W-4} col; c "$2"; col=$REPLY; box_row "$t" "$col$t"; }

page_intro() {  # age
  local msg="One script that turns your VPS into a multi-protocol VPN server." words line="" shown=$(($1*3))
  box_top "// INTRODUCTION"
  row "" 250
  msg=${msg:0:shown}
  for words in $msg; do
    if [ -n "$line" ] && ((${#line}+${#words}+1 > W-4)); then row "$line" 87; line=""; fi
    line+="${line:+ }$words"
  done
  row "${line}_" 87
  row "" 250
  row "> install   one command" 250
  row "> manage    type: menu" 250
  row "> built for systemd Linux VPS" 250
  row "> menu      4 clear sections" 250
  box_end
}

pair() {  # left_colour left right  -> left at the left edge, right at the right edge
  local gap sp l=$2 r=$3 a
  gap=$((W-4-${#l}-${#r}))
  if ((gap<1)); then          # narrow screen: name on one line, details wrapped under it
    row "$l" $1
    local word line=""
    for word in $r; do
      if [ -n "$line" ] && ((${#line}+${#word}+1 > W-6)); then row "  $line" 252; line=""; fi
      line+="${line:+ }$word"
    done
    row "  $line" 252
    return
  fi
  printf -v sp '%*s' $gap ''
  c $1; a=$REPLY
  box_row "$l$sp$r" "$a$l$sp"$'\e[0;38;5;252m'"$r"
}
list_page() {  # age title left_head right_head entry...
  local age=$1 title=$2 lh=$3 rh=$4 h i k v; shift 4
  local -a list=("$@")
  box_top "// $title"
  pair 226 "$lh" "$rh"
  rep '─' $((W-4)); h=$REPLY; row "$h" 240
  for ((i=0;i<${#list[@]} && i<=age;i++)); do
    k=${list[i]%%|*}; v=${list[i]#*|}
    pair ${GRAD[(i+age/3)%10]} "$k" "$v"
  done
  box_end
}
page_protocols() { list_page "$1" PROTOCOLS NAME DETAILS "${F_PROTOCOLS[@]}"; }
page_accounts()  { list_page "$1" ACCOUNTS FEATURE DETAILS "${F_ACCOUNTS[@]}"; }
page_server()    { list_page "$1" SERVER FEATURE DETAILS "${F_SERVER[@]}"; }
page_design()    { list_page "$1" DESIGN FEATURE DETAILS "${F_DESIGN[@]}"; }

rj() { local p=""; (($2 > ${#1})) && printf -v p '%*s' $(($2-${#1})) ''; REPLY=$p$1; }
money() {  # php rate -> REPLY with 2 decimals
  local c=$((($1*$2+5000)/10000))
  printf -v REPLY '%d.%02d' $((c/100)) $((c%100))
}
peso() { if (($1>=1000)); then printf -v REPLY '₱%d,%03d' $(($1/1000)) $(($1%1000)); else REPLY="₱$1"; fi; }

price_rule() {  # left middle right  (uses the column widths of page_price)
  local j line=$1
  for ((j=0;j<cols;j++)); do
    rep '─' $((w[j]+2*pad)); line+=$REPLY
    ((j<cols-1)) && line+=$2
  done
  c $BC; add "$REPLY$line$3"
}
price_row() {  # colour cells...
  local col=$1 j t fill line edge ink; shift
  local -a cell=("$@")
  c $BC; edge="$REPLY│"$'\e[0m'; c $col; ink=$REPLY; line=$edge
  for ((j=0;j<cols;j++)); do
    t=${cell[j]}; printf -v fill '%*s' $((w[j]-${#t})) ''
    if ((j)); then t=$fill$t; else t=$t$fill; fi
    line+="$sp$ink$t$sp$edge"
  done
  add "$line"
}
page_price() {  # age
  local i j n=${#CUR[@]} k p php ac as ar bc bs br cols=4 pad=1 total=0 extra sp
  local -a nm ph va vb w
  k=$((($1/22)*2 % n))
  IFS='|' read -r ac as ar <<<"${CUR[k]}"
  IFS='|' read -r bc bs br <<<"${CUR[(k+1)%n]}"
  nm=(PLAN); ph=(PHP); va=("$ac"); vb=("$bc")
  for p in "${PLANS[@]}"; do
    php=${p#*|}
    nm+=("${p%|*}")
    peso $php; ph+=("$REPLY")
    money $php $ar; va+=("$as$REPLY")
    money $php $br; vb+=("$bs$REPLY")
  done
  w=(0 0 0 0)
  for ((i=0;i<${#nm[@]};i++)); do
    ((${#nm[i]} > w[0])) && w[0]=${#nm[i]}
    ((${#ph[i]} > w[1])) && w[1]=${#ph[i]}
    ((${#va[i]} > w[2])) && w[2]=${#va[i]}
    ((${#vb[i]} > w[3])) && w[3]=${#vb[i]}
  done
  ((w[0]+w[1]+w[2]+w[3]+13 <= W)) || cols=3
  ((w[0]+w[1]+w[2]+10 <= W)) || pad=0
  for ((j=0;j<cols;j++)); do total=$((total+w[j])); done
  extra=$((W-total-cols*2*pad-cols-1)); ((extra<0)) && extra=0
  for ((j=0;j<cols;j++)); do w[j]=$((w[j]+extra/cols+(j<extra%cols ? 1 : 0))); done
  printf -v sp '%*s' $pad ''
  box_top "// PRICES"
  price_rule '├' '┬' '┤'
  price_row 226 "${nm[0]}" "${ph[0]}" "${va[0]}" "${vb[0]}"
  price_rule '├' '┼' '┤'
  for ((i=1;i<${#nm[@]} && i<=$1+1;i++)); do
    price_row $((i%2 ? 87 : 252)) "${nm[i]}" "${ph[i]}" "${va[i]}" "${vb[i]}"
  done
  price_rule '╰' '┴' '╯'
  center "$RATE_NOTE" 244
}

page_contact() {  # age
  local i=$((($1/5)%5)) n col v=("+639204571391" "mitsukitobashi@gmail.com" "Facebook.com/cxcscriptmaker" "t.me/cxcscriptmaker" "evaporizedcc@gmail.com")
  local k=("CONTACT ->" "(main)" "(reserved)" "(priority)" "(scheduled)") txt
  box_top "// CONTACT"
  row "" 250
  for n in 0 1 2 3 4; do
    col=87; ((n!=i)) || col=226
    printf -v txt '%-11s %s' "${k[n]}" "${v[n]}"
    if ((${#txt} <= W-4)); then row "$txt" $col
    else row "${k[n]}" 244; row "  ${v[n]}" $col; fi
    row "" 250
  done
  box_end
}

page_commands() {  # age
  local i k v
  local -a cmds=("menu|open the manager" "cxc setup|host and NS" "cxc list|all accounts"
    "cxc add|new account" "cxc del NAME|remove account" "cxc verify|check services"
    "cxc repair|fix problems" "cxc doctor|diagnose" "cxc pointer list|pointed servers"
    "cxc update|get latest version")
  box_top "// COMMANDS"
  row "Run as root after install." 244
  for ((i=0;i<${#cmds[@]} && i<=$1;i++)); do
    k=${cmds[i]%%|*}; v=${cmds[i]#*|}
    pair ${GRAD[(i+$1/3)%10]} "$k" "$v"
  done
  row "add: cxc add TYPE NAME DAYS" 87
  box_end
}

PAGES=(intro protocols accounts server design price commands contact)
DUR=(45 50 50 50 50 90 70 55)

DEMO_URL='https://raw.githubusercontent.com/saekacutie/cxc/main/demo_cxc.sh'

run_demo() {  # preview only: needs no root and no license
  printf '\e[?25h\e[?1049l\e[H\e[2J'; ALT=0
  printf 'Loading the demo...\n'
  D=$(mktemp 2>/dev/null) || D=""
  if [ -n "$D" ] && curl -fsSL -m 30 -o "$D" "$DEMO_URL" 2>/dev/null && [ "$(head -c 2 "$D")" = '#!' ] && bash -n "$D" 2>/dev/null; then
    trap ':' INT                  # Ctrl+C closes the demo, not this page
    bash "$D" </dev/tty
    trap 'exit 130' INT
  else
    printf 'The demo could not be downloaded. Check the connection.\nPress Enter to go back. '
    IFS= read -r </dev/tty || true
  fi
  [ -z "$D" ] || rm -f "$D"; D=""
  RESIZED=1
}

live_rates() {
  [ -n "$RAW" ] && [ -s "$RAW" ] || return 0
  grep -q '"result":"success"' "$RAW" || return 0
  local i code sym v int frac
  for i in "${!CUR[@]}"; do
    IFS='|' read -r code sym _ <<<"${CUR[i]}"
    v=$(grep -o "\"$code\":[0-9.]*" "$RAW" | head -n1); v=${v#*:}
    [[ $v =~ ^[0-9]+(\.[0-9]+)?$ ]] || continue
    int=${v%%.*}; frac=""; [[ $v == *.* ]] && frac=${v#*.}
    frac="${frac}000000"; v=$((10#$int*1000000 + 10#${frac:0:6}))
    ((v>0)) && CUR[i]="$code|$sym|$v"
  done
  RATE_NOTE="live rates: exchangerate-api.com"
  rm -f "$RAW"; RAW=""
}

showcase() {
  local t=0 age=0 pg=0 key pct n b i t0 wait frame=0.12
  local have_clock=0 FRAME_US=120000 MIN_US=20000; [[ -n ${EPOCHREALTIME:-} ]] && have_clock=1
  RAW=$(mktemp 2>/dev/null) || RAW=""
  [ -z "$RAW" ] || curl -fsS -m 6 -o "$RAW" https://open.er-api.com/v6/latest/PHP >/dev/null 2>&1 &
  ALT=1; printf '\e[?1049h\e[?25l\e[2J'
  while :; do
    ((have_clock)) && t0=$EPOCHREALTIME
    if ((RESIZED)) || ((t % 5 == 0)); then size; RESIZED=0; fi
    live_rates
    F=$'\e[H'
    header $t
    center "${FACTS[(t/25)%${#FACTS[@]}]}" 245
    page_${PAGES[pg]} $age
    n=$((W-12)); pct=$((age*100/DUR[pg])); b=""
    for ((i=0;i<n;i++)); do
      if ((i*100<pct*n)); then b+=$'\e[38;5;'${GRAD[i*10/n]}'m█'; else b+=$'\e[38;5;238m░'; fi
    done
    add "$b "$'\e[38;5;51m'"${SPIN[t%10]} $((pg+1))/${#PAGES[@]}"
    center "ENTER install | n next | q quit" $(( (t/5)%2 ? 46 : 226 ))
    center "[ d ]  TRY DEMO" $(( (t/5)%2 ? 226 : 46 ))
    local -a L; mapfile -t L <<<"${F%$'\n'}"
    if ((${#L[@]}>ROWS)); then   # never taller than the screen, so the banner cannot scroll away
      F=""; for ((i=0;i<ROWS-2;i++)); do F+="${L[i]}"$'\n'; done
      F+="${L[-2]}"$'\n'"${L[-1]}"
    fi
    printf '%s\e[J' "${F%$'\n'}"
    wait=$frame
    if ((have_clock)); then                    # keep a steady pace however heavy the page is, no forks
      us_of "$t0"; local a_us=$REPLY
      us_of "$EPOCHREALTIME"; local w_us=$((FRAME_US - (REPLY - a_us)))
      ((w_us < MIN_US)) && w_us=$MIN_US
      printf -v wait '%d.%06d' $((w_us/1000000)) $((w_us%1000000))
    fi
    key=none
    if IFS= read -rsn1 -t "$wait" key </dev/tty; then :; else key=none; fi
    case $key in
      "") break ;;
      q|Q) exit 0 ;;
      n|N) pg=$(((pg+1)%${#PAGES[@]})); age=0 ;;
      d|D) run_demo; ALT=1; printf '\e[?1049h\e[?25l\e[2J' ;;
    esac
    t=$((t+1)); age=$((age+1))
    if ((age>=DUR[pg])); then pg=$(((pg+1)%${#PAGES[@]})); age=0; fi
  done
  printf '\e[?25h\e[?1049l'; ALT=0
}

# static copy that stays on screen above the license prompt
token_banner() {
  size; F=""
  header 4
  page_contact 0
  box_top "// ACCESS"
  row "1. Send your Server ID to get a key." 87
  row "2. Enter the key to install." 87
  row "Type demo to try it first." 226
  row "Ctrl+C cancels." 244
  box_end
  printf '%s' "$F"
}

die() { printf '%s\e[1;38;5;196m[FAIL]\e[0m %s\n' "${M:-}" "$1"; exit 1; }
LIC_URL='https://cxc-license.mindoc651.workers.dev'    # filled by: key embed

server_id() {
  local a b h
  a=$(tr 'A-Z' 'a-z' 2>/dev/null </etc/machine-id); b=$(cat /sys/class/dmi/id/product_uuid 2>/dev/null | tr 'A-Z' 'a-z')
  h=$(printf 'cxc|%s|%s' "$a" "$b" | sha256sum | cut -c1-24 | tr 'a-f' 'A-F')
  printf '%s-%s-%s-%s' "${h:0:6}" "${h:6:6}" "${h:12:6}" "${h:18:6}"
}

if [ "${1:-}" = demo ]; then
  command -v curl >/dev/null || die "curl is required."
  [ -t 1 ] || die "Run the demo in a terminal."
  run_demo; exit 0
fi
if [ -t 0 ] && [ -t 1 ]; then showcase; fi
command -v curl >/dev/null || die "curl is required."
token_banner
[ "$(id -u)" -eq 0 ] || die "Run as root on your VPS to install."
[ -n "$LIC_URL" ] || die "Installer is not set up yet (owner: run key embed)."

SID=$(server_id)
printf '%sServer ID: \e[1;38;5;51m%s\e[0m\n' "$M" "$SID"
T=$(mktemp /root/.cxc.XXXXXX) || die "Cannot create a temp file."
KEY=${CXC_LICENSE:-}; OK=0
for try in 1 2 3 4 5; do
  if [ -z "$KEY" ]; then
    printf '%s\e[1;38;5;51mLicense key > \e[0m' "$M"
    IFS= read -r KEY </dev/tty || die "No key entered."
    while [[ $KEY == [Dd][Ee][Mm][Oo] ]]; do
      run_demo
      token_banner
      printf '%sServer ID: \e[1;38;5;51m%s\e[0m\n' "$M" "$SID"
      printf '%s\e[1;38;5;51mLicense key > \e[0m' "$M"
      IFS= read -r KEY </dev/tty || die "No key entered."
    done
  fi
  KEY=$(printf '%s' "$KEY" | tr 'a-z' 'A-Z' | tr -cd 'A-Z0-9-')
  if [ -n "$KEY" ]; then
    # the key is passed on stdin so it never shows in the process list
    CODE=$(printf 'header = "X-License: %s"\n' "$KEY" | curl -sS --max-time 60 -K - -A cxc -H "X-Machine: $SID" \
      -H "Accept: application/vnd.github.raw" -w '%{http_code}' -o "$T" "$LIC_URL/script") || CODE=000
    [ "$CODE" = 200 ] && { OK=1; break; }
    WHY=$(sed -n 's/.*"cxc_denied":"\([^"]*\)".*/\1/p' "$T" 2>/dev/null)
    printf '%s\e[1;38;5;196m%s\e[0m (try %s of 5)\n' "$M" "${WHY:-server error $CODE, check the connection}" "$try"
  fi
  KEY=""; sleep 2
done
[ $OK -eq 1 ] || die "Could not verify the license."
[ "$(head -c 2 "$T")" = '#!' ] || die "That response is not a script."
bash -n "$T" || die "The downloaded script is incomplete."
install -m 700 -o root -g root "$T" /root/cxc.sh || die "Could not save /root/cxc.sh"
rm -f "$T"; T=""
mkdir -p /etc/cxc && (umask 077; printf '%s\n' "$KEY" > /etc/cxc/license.code) || die "Could not save the key."
printf '%s\e[1;38;5;46m[ OK ]\e[0m license verified, starting installer\n' "$M"
bash /root/cxc.sh --reinstall
rc=$?
[ $rc -eq 0 ] || die "Install did not finish. See /var/log/cxc-install.log, then run:  bash /root/cxc.sh --reinstall"
