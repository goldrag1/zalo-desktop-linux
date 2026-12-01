<p align="center">
  <img src="branding/README-header.png" alt="Zalo Desktop for Linux" width="100%">
</p>

<p align="center">
  <img alt="License" src="https://img.shields.io/github/license/Crust92/ZaloDesktopLinux?color=a48bff">
  <img alt="Stars" src="https://img.shields.io/github/stars/Crust92/ZaloDesktopLinux?color=ffb454">
  <img alt="Flatpak" src="https://img.shields.io/badge/Flatpak-%E2%9C%93-4aa8ff">
  <img alt="AppImage" src="https://img.shields.io/badge/AppImage-%E2%9C%93-4aa8ff">
  <img alt="Snap" src="https://img.shields.io/badge/Snap-%E2%9C%93-4aa8ff">
  <img alt="E2EE" src="https://img.shields.io/badge/E2EE%20%C2%B7%20zCloud-%E2%9C%93-3fd06a">
</p>

# Zalo Desktop cho Linux

Zalo chạy **native** trên Linux — không Wine, không trình duyệt. Ghép app Zalo
chính thức (bản macOS) với phần native Linux, vá lại cho chạy đúng, rồi đóng gói
**Flatpak · AppImage · Snap**. Vẫn là mã Zalo gốc, chỉ bù những mảnh Zalo chưa
phát hành cho Linux.

## Tính năng

- ✅ Tin nhắn **mã hoá đầu-cuối (E2EE)** + đồng bộ **zCloud**
- ✅ Xem lại **ảnh/video/file cũ** (tới tận 2019)
- ✅ **Thu nhỏ khay**, đóng/thoát, cửa sổ xem media có nút X — đúng chuẩn Linux
- ✅ Thumbnail video, khung cửa sổ gọn gàng
- ⛔ **Chưa có gọi thoại/video** — engine gọi của Zalo chỉ có bản macOS/Windows

## Cài đặt / Cập nhập 

**Một dòng lệnh** — tự chọn Flatpak/AppImage/Snap tuỳ máy bạn có gì:

```bash
curl -fsSL https://raw.githubusercontent.com/Crust92/ZaloDesktopLinux/main/install.sh | bash
```

Script tải gói từ Releases, **đối chiếu SHA256**, cài vào thư mục người dùng
(không cần root, trừ Snap). Chọn cách cài cụ thể: `... | bash -s -- --method appimage`.
Gỡ: `... | bash -s -- --uninstall`.

> Quen kiểm tra trước khi chạy? Tải về đọc rồi hãy chạy:
> `curl -fsSLO .../install.sh && less install.sh && bash install.sh`

**Snap** — tự cập nhật:

```bash
sudo snap install --edge zalo-desktop
```

Hoặc tải gói thủ công ở [Releases](https://github.com/Crust92/ZaloDesktopLinux/releases):

```bash
# Flatpak (khuyên dùng cho Fedora/Arch/openSUSE)
flatpak install --user ./ZaloDesktop-*-x86_64.flatpak

# AppImage (chạy luôn, không cần cài)
chmod +x ZaloDesktop-*-x86_64.AppImage && ./ZaloDesktop-*-x86_64.AppImage
```

## Dựng từ mã nguồn

Repo **không chứa binary** — tải nguồn trước rồi dựng:

```bash
./fetch-sources.sh   # lấy .dmg macOS + Electron + snap
./build.sh --from-source
```

Đã có `stage/` thì `./build.sh` dựng lại nhanh. Kiểm bản vá không dựng: `./build.sh --check`.

Đóng snap **không cần snapcraft** (thay `opt/zalo` trong một snap đã dựng, thêm `sqlcipher` cho P23):

```bash
ZALO_PROFILE=long ZALO_STAGE_ONLY=1 ZALO_DMG=sources/ZaloSetup-universal-<ver>.dmg \
  ZALO_SNAP=sources/zalo-linux.snap ELECTRON_ZIP=sources/electron-v43.8.7-linux-x64.zip ./build.sh --from-source
./dong-snap.sh dist/zalo-desktop_26.8.10-long2_amd64.snap 26.11.20-long3
```

## Chuyển dữ liệu Zalo Windows sang Linux

Thử thật 28/11/2026 (Windows 26.11.12 → Linux 26.11.20): **giữ được lịch sử tin nhắn**.

1. Trên Windows: tắt Zalo, sao lưu NGUYÊN `%APPDATA%\ZaloData`.
2. Cài Zalo Linux **bằng hoặc mới hơn** bản Windows — bản cũ hơn hiện «Yêu cầu cập nhật ứng dụng» (dữ liệu ghi `major_version`/`db_version` mới).
3. Chép `ZaloData` vào `~/snap/zalo-desktop/current/.config/ZaloData` **trước** lần mở Zalo đầu tiên.
4. Mở Zalo, quét QR (phiên đăng nhập Windows bị DPAPI khoá theo máy — không mang sang được).
   Bản vá **P23** tự chuyển từng CSDL khi app mở tới nó: bản gốc Windows cất ở `.zwin-goc/` cạnh tệp;
   tệp không chuyển được có `<tệp>.zwin-skip` ghi lỗi.

Vì sao cần chuyển: Zalo Windows ghi CSDL bằng **SQLCipher chuẩn v4**; thư viện `sqlite3` native Linux (lấy từ
snap zalo-linux) mã hoá kiểu **riêng** — hai bên không đọc được tệp của nhau dù **cùng khoá** (khoá theo tài khoản,
không gắn máy). P23 giải bằng `sqlcipher` rồi mã hoá lại bằng chính thư viện native.

## Hồ sơ bản vá

Có **19 bản vá** (P1–P23, hồ sơ `long` thêm P21–P22) bù phần nền tảng và bật lại tính năng Zalo tắt cho Linux.
Chọn bằng `--profile=`:

| Hồ sơ | Gồm | Dùng khi |
|---|---|---|
| `compat` | P1, P5 | Chỉ đủ để chạy, không đổi hành vi. Đánh đổi: không xem được media cũ. |
| `default` | P1–P7, P9–P15, P17, P19, P20, P23 | Bật lại mặc định của chính Zalo bị máy chủ tắt cho Linux, và bù các chỗ mã Zalo chỉ chạy trên Windows/macOS. |
| `full` | + P8 | Thêm khai client Windows để mở khoá **E2EE/zCloud**. |
| `long` | `full` + P21, P22 | Tải về / ảnh trong khung chat lưu thẳng `~/Downloads`, không hỏi chỗ lưu. |

> 📖 Toàn bộ chi tiết từng bản vá, hai kho media, hiệu năng, đưa lên store:
> **[docs/KY-THUAT.md](docs/KY-THUAT.md)**

## Chạy

```bash
flatpak run ac.d3v.ZaloLinux
```

App thoát ngay không log? `rm -f ~/.var/app/ac.d3v.ZaloLinux/config/ZaloData/Singleton*`

## Đóng góp

Issue và pull request đều được chào đón. Đây là dự án cộng đồng — một ⭐ cũng là động lực.

---

*Dự án cộng đồng phi lợi nhuận, **không liên kết với VNG/Zalo**. "Zalo" là thương
hiệu của VNG; dự án chỉ đóng gói lại để dùng trên Linux, cho mục đích cá nhân.
Giấy phép [MIT](LICENSE).*
