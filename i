#!/usr/bin/env bash
read -rsp "GitHub token: " T; echo
curl -fsSL -H "Authorization: Bearer $T" -H "Accept: application/vnd.github.raw" \
  https://api.github.com/repos/saekacutie/cxc-script/contents/cxc.sh -o /root/cxc.sh \
  || { echo "Download failed. Check the token."; exit 1; }
bash /root/cxc.sh --reinstall
