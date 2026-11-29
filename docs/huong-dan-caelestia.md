# Caelestia — session Hyprland thứ hai

Trạng thái: **đã dựng xong phần cấu hình, CHƯA cài phần mềm.** Việc còn lại là
chạy một lệnh (mục [Còn phải làm](#còn-phải-làm)).

Caelestia = [dotfiles](https://github.com/caelestia-dots/caelestia) +
[shell](https://github.com/caelestia-dots/shell) (bar/launcher/thông báo viết
bằng Quickshell) + [cli](https://github.com/caelestia-dots/cli). Nó **thay cả
waybar + wofi + mako** bằng shell riêng của nó.

## Cách bố trí: ba thư mục, không đụng nhau

| Thư mục | Của ai | Ai quản |
|---|---|---|
| `~/.config/hypr` | config Hyprland **hiện tại** (waybar/wofi/mako) | repo này, symlink |
| `~/.config/hypr-caelestia` | config Hyprland **của caelestia** | `scripts/caelestia-setup.sh` copy từ upstream + vá 1 dòng — **đừng sửa tay** |
| `~/.config/caelestia/hypr-{vars,user}.lua` | phần **riêng của mình** | repo này (`caelestia/`), symlink |

Chọn bên nào ở màn đăng nhập GDM: `Hyprland` hoặc `Hyprland (Caelestia)`.
Mục thứ hai gọi `bin/hypr-caelestia`, script này đặt `CAELESTIA_HYPR_DIR` rồi
`exec Hyprland -c ~/.config/hypr-caelestia/hyprland.lua`.

**Vì sao phải vá một dòng:** `hyprland.lua` của caelestia ghi cứng
`~/.config/hypr` cho thư mục của *chính nó*. Ở máy này đường dẫn đó đã là config
Hyprland riêng, nên bản vá đổi thành `os.getenv("CAELESTIA_HYPR_DIR") or ...`.
Đó là **chỗ duy nhất** phải vá; mọi chỉnh khác để ở `hypr-vars.lua` /
`hypr-user.lua` vì upstream không bao giờ ghi lên hai file đó.

## Những gì được giữ lại từ bộ hiện tại

`caelestia/hypr-user.lua` (nạp sau cùng nên ghi đè được caelestia):

- **Bộ gõ fcitx5** — `QT_IM_MODULE` / `XMODIFIERS` / `SDL_IM_MODULE`, cố ý
  **không** set `GTK_IM_MODULE`, `fcitx5 -d --replace` lúc khởi động, và phím
  `SUPER+ALT+E/V/J` + `SUPER+ALT+SPACE`. `~/.config/fcitx5` đã symlink từ repo
  nên hai session dùng chung một cấu hình bộ gõ.
- **Bàn phím JIS** — caelestia để `kb_layout = "us"`, phải ghi đè về `jp`.
- **Bố trí hai màn hình** — `require("monitors").apply()`. Bảng `LAYOUTS` đã
  tách khỏi `hypr/hyprland.lua` sang **`hypr/monitors.lua`** để hai session dùng
  chung; `hypr-screen` cũng đọc file đó.
- **Script hypr-\*** — `hypr-screen`, `hypr-map`, `hypr-audio`, `hypr-theme`.
  Ảnh chụp màn hình / clipboard / âm lượng / độ sáng thì dùng của caelestia.

`caelestia/hypr-vars.lua`: `kitty` thay `foot`, Brave (flatpak) thay firefox,
`nautilus` thay thunar, `pavucontrol` thay pwvucontrol, con trỏ
`Bibata-Modern-Classic` thay `sweet-cursors` (bộ của Arch, máy này không có).

**Hai phím phải đổi của caelestia** (vì bộ gõ chiếm trước):
`kbToggleWindowFloating` → `SUPER+SHIFT+Space`, `kbClipboardDel` →
`SUPER+ALT+Delete`. Đã kiểm 12 tổ hợp, chỉ hai cái đó trùng.

## Còn phải làm

**Một lệnh, tự chạy vì cần mật khẩu sudo:**

```bash
bash ~/dotfiles/scripts/caelestia-setup.sh
```

Script làm 8 bước (chạy lại được nhiều lần): cài gói Fedora → tải nguồn →
build `libcava` → build `m3shapes` → build `caelestia-shell` → `pipx install`
caelestia-cli → copy + vá config → ghi mục session cho GDM → in bảng kiểm.

Dự kiến 15–30 phút, phần lớn là biên dịch C++.

### Rủi ro đã biết, kiểm khi chạy xong

1. **Quickshell lệch bản.** Upstream ghim Quickshell ở master ~21/10/2026, Fedora
   đóng gói snapshot `0.2.1^git20260209`. Nếu shell không lên hoặc báo lỗi QML
   kiểu "unknown component", đó là nguyên nhân → phải build Quickshell từ
   `https://git.outfoxxed.me/outfoxxed/quickshell` vào `/usr/local`
   (COPR Hyprland đã `excludepkgs=quickshell` nên không tranh gói).
   Thử nhanh bằng `caelestia shell` ngay trong session hiện tại, đọc lỗi ở
   terminal — **không cần đăng xuất mới biết**.
2. **Tên font Nerd Font.** Shell cấu hình mặc định family `CaskaydiaCove NF`;
   gói `cascadia-code-nf-fonts` của Fedora có thể khai tên khác. Lệch thì đặt
   lại trong `~/.config/caelestia/shell.json` (xem README của repo shell, mục
   `appearance.font`). Bảng kiểm cuối script đếm số font khớp.
3. **Chưa cài**: `gnome-keyring` (caelestia gọi để giữ khoá bí mật),
   `gammastep` (ánh sáng đêm), `gpu-screen-recorder` (quay màn hình — không có
   trong repo Fedora), `dart-sass` (chỉ dùng cho theme Discord). Thiếu thì lệnh
   tương ứng im lặng thất bại, không ảnh hưởng phần còn lại.
4. **Mấy lệnh khởi động của caelestia là đường dẫn Arch**
   (`/usr/lib/polkit-gnome/...`) nên thất bại im lặng trên Fedora;
   `hypr-user.lua` đã bật `hyprpolkitagent` thay thế.

### Chưa làm, để sau

- `~/.config/caelestia/shell.json` — chưa tạo. Shell chạy được với mặc định;
  tạo khi cần đổi font / module trên bar.
- Theme sáng/tối: caelestia có hệ màu riêng (`caelestia scheme`), chưa nối với
  `hypr-theme`. Hiện trong session caelestia, `hypr-theme` vẫn đổi phần GTK
  (lớp 1-3) nhưng waybar/wofi/mako không chạy ở đó nên bốn lớp kia vô nghĩa.
- Chưa thử chạy thật lần nào (chưa cài xong), nên **giữ lại session Hyprland cũ**
  cho tới khi caelestia lên được.
