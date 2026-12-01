#!/usr/bin/env bash
# Cai ban Zalo tu dung (ho so "long" = full + P21) va dat thu muc tai ve = ~/Downloads.
# Lui lai: sudo snap revert zalo-desktop
set -euo pipefail
HERE="$(cd "$(dirname "$0")" && pwd)"
SNAP_FILE="$(ls -t "$HERE"/dist/zalo-desktop_*-long*_amd64.snap | head -1)"
if pgrep -f '/snap/zalo-desktop/[^ ]*/opt/zalo/electron/electron --no-sandbox --enable-gpu' >/dev/null; then
  echo "Zalo dang chay — thoat Zalo (khay he thong -> Thoat) roi chay lai." >&2; exit 1
fi
echo "Cai: $SNAP_FILE"
# snap CHEP toan bo du lieu revision cu sang revision moi khi cai. ZaloData co the vai chuc GB
# (mot may do 30/11/2026: 81 GB, o con 7,8 GB) -> cai hong, snap tu quay ve ban cu. Khi o trong
# khong du, doi ZaloData ra ngoai (mv cung o = tuc thi), cai, roi doi vao revision moi.
OLD_REV="$(snap list zalo-desktop 2>/dev/null | awk 'NR==2{print $3}')"
OLD_DATA="$HOME/snap/zalo-desktop/$OLD_REV/.config/ZaloData"
PARK=""
if [[ -n "$OLD_REV" && -d "$OLD_DATA" ]]; then
  NEED_KB="$(du -sk "$OLD_DATA" | cut -f1)"
  FREE_KB="$(df -k --output=avail "$HOME" | tail -1)"
  if (( FREE_KB < NEED_KB + 2*1024*1024 )); then
    PARK="$HOME/.zalodata-giu-$(date +%Y%m%d-%H%M%S)"
    echo "O trong $((FREE_KB/1024/1024)) GB < ZaloData $((NEED_KB/1024/1024)) GB: tam doi ZaloData ra $PARK"
    mv "$OLD_DATA" "$PARK"
    trap '[[ -n "$PARK" && -d "$PARK" && ! -e "$OLD_DATA" ]] && mv "$PARK" "$OLD_DATA" && echo "Cai loi — da tra ZaloData ve $OLD_DATA" >&2' EXIT
  fi
fi
sudo snap install --dangerous "$SNAP_FILE"
# Khong doc ~/snap/zalo-desktop/current: lien ket nay chi doi khi Zalo CHAY lan dau sau khi cai,
# nen ngay sau `snap install` no van tro ban cu (do 30/11/2026: ghi nham vao x3 khi vua cai x4).
REV="$(snap list zalo-desktop | awk 'NR==2{print $3}')"
if [[ -n "$PARK" ]]; then
  NEW_DATA="$HOME/snap/zalo-desktop/$REV/.config/ZaloData"
  [[ -e "$NEW_DATA" ]] && mv "$NEW_DATA" "$NEW_DATA.snap-tao-$(date +%s)"
  mkdir -p "$(dirname "$NEW_DATA")"
  mv "$PARK" "$NEW_DATA"; PARK=""; trap - EXIT
  echo "Da doi ZaloData vao $NEW_DATA"
fi
CFG="$HOME/snap/zalo-desktop/$REV/.config/ZaloData/config.json"
python3 - "$CFG" "$HOME/Downloads" <<'PY'
import json, sys
p, dl = sys.argv[1], sys.argv[2]
d = json.load(open(p))
d['new_zrf_path'] = {'path': dl, 'version': d.get('new_zrf_path', {}).get('version', 0)}
json.dump(d, open(p, 'w'), ensure_ascii=False)
print('Thu muc tai ve:', dl)
PY
snap list zalo-desktop
echo "Xong. Mo lai Zalo."
