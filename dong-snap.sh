#!/usr/bin/env bash
# Đóng snap từ stage/ MÀ KHÔNG cần snapcraft: lấy một snap đã dựng trước (giữ nguyên phần thư viện hệ thống
# — ffmpeg, libjxl, gpu/gnome wrapper), thay opt/zalo/{app,electron} bằng stage/ mới, thêm sqlcipher (P23 cần),
# đặt số phiên bản rồi `snap pack`.
#
#   ZALO_PROFILE=long ZALO_STAGE_ONLY=1 ZALO_DMG=… ZALO_SNAP=… ELECTRON_ZIP=… ./build.sh --from-source
#   ./dong-snap.sh dist/zalo-desktop_26.8.10-long2_amd64.snap 26.11.20-long3
#
# Lần đầu làm 28/11/2026 (26.8.10-long2 → 26.11.20-long3). Kiểm sau khi đóng: cài song song
#   sudo snap set system experimental.parallel-instances=true
#   sudo snap install --dangerous dist/<snap> --name zalo-desktop_thu
#   snap run --shell zalo-desktop_thu -c 'echo "PRAGMA cipher_version;" | sqlcipher :memory:'
set -euo pipefail
HERE="$(cd "$(dirname "$0")" && pwd)"
GOC="${1:?can snap goc (vd dist/zalo-desktop_26.8.10-long2_amd64.snap)}"
VER="${2:?can so phien ban (vd 26.11.20-long3)}"
STAGE="${STAGE:-$HERE/stage}"   # STAGE=… de dong tu mot cay khac (vd stage43 cho Electron 43)
[[ -f "$STAGE/app/package.json" && -x "$STAGE/electron/electron" ]] || { echo "chua co stage/ — chay build.sh truoc"; exit 1; }
grep -q zWinImport "$STAGE/app/main-dist/utility-process-sqlite.js" || { echo "stage/ chua co P23 — dung lai voi ZALO_PROFILE=long"; exit 1; }

W="$(mktemp -d "${TMPDIR:-/tmp}/dong-snap.XXXXXX")"
trap 'rm -rf "${W:?}"' EXIT
unsquashfs -q -d "$W/root" "$GOC"
R="$W/root"
rm -rf "${R:?}/opt/zalo/app" "${R:?}/opt/zalo/electron" "${R:?}/stage.tar.zst"
cp -a "$STAGE/app" "$R/opt/zalo/app"
cp -a "$STAGE/electron" "$R/opt/zalo/electron"
# sqlcipher + libsqlcipher1 của noble (= base core24) — P23 gọi $SNAP/usr/bin/sqlcipher để giải CSDL Zalo Windows
( cd "$W" && apt-get download sqlcipher libsqlcipher1 >/dev/null )
for d in "$W"/*.deb; do dpkg-deb -x "$d" "$R"; done
sed -i "s/^version: .*/version: $VER/" "$R/meta/snap.yaml"
mkdir -p "$HERE/dist"
snap pack --compression=lzo "$R" "$HERE/dist/"
ls -la "$HERE/dist/zalo-desktop_${VER}_amd64.snap"
