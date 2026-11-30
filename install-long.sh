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
sudo snap install --dangerous "$SNAP_FILE"
# Khong doc ~/snap/zalo-desktop/current: lien ket nay chi doi khi Zalo CHAY lan dau sau khi cai,
# nen ngay sau `snap install` no van tro ban cu (do 30/11/2026: ghi nham vao x3 khi vua cai x4).
REV="$(snap list zalo-desktop | awk 'NR==2{print $3}')"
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
