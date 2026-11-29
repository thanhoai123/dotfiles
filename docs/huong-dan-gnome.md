# GNOME với bộ phím tắt kiểu Hyprland

Máy này chạy **GNOME 51 trên Fedora 45** (Surface Laptop 4, AMD), Wayland, GDM.
Trước đây dùng Hyprland; đã gỡ hẳn, chỉ giữ lại ba thứ đáng giữ: bộ phím tắt,
cách chia màn hình, và tìm app bằng phím.

## Vì sao làm thành script chứ không symlink

GNOME **không đọc file cấu hình**. Mọi thiết lập nằm trong dconf (một cơ sở dữ
liệu nhị phân), nên không symlink được như `hypr/` hay `nvim/`. Hai script dưới
ghi vào dconf bằng `gsettings`, chạy lại bao nhiêu lần cũng được, không nhân đôi:

| Script | Việc |
|---|---|
| `gnome/keybindings.sh` | Phím tắt: mở app, workspace, cửa sổ, chụp ảnh, bộ gõ |
| `gnome/tiling.sh` | Tiling Shell: tự xếp cửa sổ, focus theo hướng, nới cửa sổ |
| `gnome/toc-do.sh` | Rút ngắn hoạt ảnh, tắt blur ở Overview |

`install.sh` tự chạy cả hai khi thấy đang ở trong phiên GNOME.

## Chia màn hình: Tiling Shell, không phải Forge

Hyprland xếp cửa sổ kiểu dwindle. Bên GNOME thì extension lo việc đó.

**Đã thử Forge và bỏ**: Forge 89 — cả bản upstream trên extensions.gnome.org lẫn
gói `gnome-shell-extension-forge` của Fedora — chỉ khai `shell-version` tới
**49/50**. Máy này GNOME **51**, nên extension bị đánh dấu lỗi thời và tắt. Ép bật
bằng `disable-extension-version-validation` thì Forge (viết cho GNOME 45–50) có
nguy cơ làm sập GNOME Shell, mà **trên Wayland sập shell là mất cả session** —
không khởi động lại shell được như hồi X11.

**Dùng Tiling Shell 18** (`tilingshell@ferrarodomenico.com`): khai rõ hỗ trợ
GNOME 51, còn được bảo trì, và có đủ thứ cần. Điểm then chốt là
`enable-autotiling = true` — mặc định Tiling Shell chỉ xếp khi mình kéo cửa sổ;
bật cái này thì cửa sổ mới tự chèn vào ô trống, tức là phần giống Hyprland nhất.

## Làm GNOME phản hồi nhanh gần bằng Hyprland

Hai thứ quyết định cảm giác "nhanh", `gnome/toc-do.sh` chỉnh cả hai:

**Độ dài hoạt ảnh** — mắt đánh giá nhanh/chậm gần như hoàn toàn theo cái này
chứ không theo FPS. GNOME mặc định 250–400ms cho Overview và đổi workspace,
cấu hình Hyprland cũ để ~100ms. Just Perfection có sẵn hệ số nhân (bảng trong
`lib/Manager.js` của nó):

| giá trị | hệ số | | giá trị | hệ số |
|---|---|---|---|---|
| 0 | tắt hẳn | | 4 | ×0.6 |
| 1 | mặc định ×1.0 | | 5 | ×0.8 |
| 2 | ×0.01 | | 6 | ×1.3 |
| 3 | **×0.2 ← đang dùng** | | 7 | ×1.6 |

Chọn 3 vì vẫn còn đủ chuyển cảnh để không mất phương hướng khi đổi workspace,
nhưng ngắn tới mức coi như tức thì.

**Blur** — Blur My Shell làm mờ nền Overview, tức một lượt blur **toàn màn
hình** mỗi lần bấm `SUPER`. Máy này GPU tích hợp (Ryzen 5 Renoir) kéo 3440×1440
cộng 2256×1504 nên đó là việc thật. Đã tắt blur ở Overview, popup và app folder;
giữ ở panel và dock vì chúng mờ một lần rồi đứng yên, không tốn gì thêm.

**Phần không sửa được**: GNOME Shell viết bằng JavaScript (GJS) nên có dừng gom
rác, còn Hyprland là C++ chạy thẳng. Khoảng cách đó thu hẹp chứ không xoá.

Muốn đổi mức: sửa số trong `gnome/toc-do.sh` rồi chạy lại, đừng chỉnh trong giao
diện Just Perfection — lần cài lại máy là mất.

## Bảng phím tắt

### Mở app

| Phím | Việc |
|---|---|
| `SUPER + Return` | Terminal (kitty) |
| `SUPER` (bấm lẻ) | **Tìm & mở ứng dụng** (Overview, gõ tên luôn) |
| `SUPER + B` / `E` | Brave (flatpak) / Nautilus |
| `SUPER + Tab` | Danh sách cửa sổ, chọn rồi nhảy tới — thay `hypr-map -s` cũ |

### Cửa sổ

| Phím | Việc |
|---|---|
| `SUPER + W` | Đóng cửa sổ |
| `SUPER + F` / `SHIFT + F` | Toàn màn hình / phóng to |
| `SUPER + V` / `SHIFT + V` | Bỏ xếp 1 cửa sổ / tất cả (thay "cửa sổ nổi") |
| `SUPER + J` / `SHIFT + J` | Xoay qua các layout (thay `togglesplit`) |
| `SUPER + ←↑↓→` | Chuyển focus theo hướng |
| `SUPER + SHIFT + ←↑↓→` | Dời cửa sổ |
| `SUPER + CTRL + ←↑↓→` | **Nới cửa sổ sang ô kế** (thay resize bằng chuột) |
| `SUPER + CTRL + Return` | Nới cửa sổ ra cả màn |
| `SUPER + SHIFT + C` | Đưa cửa sổ về giữa |

### Workspace và màn hình

| Phím | Việc |
|---|---|
| `SUPER + 1..9` | Chuyển workspace |
| `SUPER + SHIFT + 1..9` | Ném cửa sổ sang workspace |
| `SUPER + ALT + ←→` | Workspace trước / sau |
| `SUPER + SHIFT + ALT + ←↑↓→` | Ném cửa sổ sang màn hình khác |

Workspace đặt **9 cái, tĩnh** (`dynamic-workspaces = false`). Phải tắt chế độ
động, nếu không `SUPER+5` không tới được workspace 5 khi chưa có cửa sổ nào ở đó.

GNOME mặc định lấy `SUPER+1..9` để nhảy tới app thứ N trên dock
(`org.gnome.shell.keybindings switch-to-application-N`). `keybindings.sh` gỡ các
phím đó, nếu không hai bên tranh nhau và **không phím nào chạy cả**.

### Hệ thống

| Phím | Việc |
|---|---|
| `SUPER + L` | Khoá màn hình |
| `SUPER + SHIFT + E` | Đăng xuất |
| `SUPER + S` hoặc `SHIFT + A` | Bảng điều khiển nhanh (âm lượng, chọn loa, Wi-Fi) |
| `SUPER + N` | Khay thông báo |
| `SUPER + C` | Lịch sử clipboard (Clipboard Indicator) |
| `Print` | Chụp — chọn vùng, có cả quay phim màn hình |
| `SHIFT + Print` | Chụp cả màn vào clipboard |
| `SUPER + Print` | Chụp cửa sổ đang focus |
| `SUPER + SHIFT + W` | Chọn ảnh nền (mở trang Giao diện) |
| `SUPER + CTRL + W` | Ảnh nền kế tiếp |

### Bộ gõ

| Phím | Việc |
|---|---|
| `SUPER + SPACE` | Xoay vòng jp / Bamboo (Việt) / mozc (Nhật) |
| `SUPER + SHIFT + SPACE` | Xoay vòng ngược |

**Đổi so với Hyprland**: bên Hyprland `SUPER+SPACE` là phím tìm app, còn GNOME
mặc định dùng nó để đổi bộ gõ. Đã **giữ theo GNOME**: `SUPER+SPACE` đổi bộ gõ,
còn tìm app thì **bấm `SUPER` lẻ** rồi gõ tên luôn.

Đã thử phương án ngược lại (tìm app ở `SUPER+SPACE`, bộ gõ sang `CTRL+SPACE`)
nhưng bỏ: `CTRL+SPACE` trùng với phím gợi ý code của IDE. Vì vậy
`gnome/keybindings.sh` **để trống** `toggle-overview` và dựa vào
`org.gnome.mutter overlay-key = 'Super'` — đó là cơ chế mở Overview khi bấm
`SUPER` lẻ, bind thêm một phím nữa là không cần.

## Những thứ Hyprland có mà GNOME không

| Hyprland | Thay bằng |
|---|---|
| `hypr-map` (bản đồ cửa sổ) | Overview (bấm `SUPER` lẻ) hiện mọi cửa sổ mọi workspace |
| `hypr-screen` (preset bố trí màn) | Cài đặt → Màn hình. GNOME tự nhớ bố trí theo từng bộ màn hình cắm vào |
| `hypr-audio` (chọn loa/micro) | Bảng điều khiển nhanh (`SUPER+S`) có sẵn mục chọn thiết bị ra/vào |
| `hypr-bo` (đổi bộ cấu hình) | Không còn cần — chỉ còn một bộ |
| Workspace đặc biệt (`SUPER+S`) | Không có khái niệm tương đương |
| `SUPER + giữ chuột` kéo/đổi cỡ | Dùng `SUPER + CTRL + mũi tên`, hoặc kéo viền cửa sổ |
| Focus sang màn hình bên | `SUPER + mũi tên` đi xuyên màn hình được, vì `enable-directional-focus-tiled-only = false` |
| `hyprpicker` (lấy mã màu) | Chưa có thay thế. Cần thì cài `gcolor3` hoặc `gnome-screenshot` rồi đọc màu |
| `hypr-theme` (đổi sáng/tối) | Cài đặt → Giao diện (xem dưới bảng) |
| `hypr-im` (xoay bộ gõ) | `SUPER+SPACE`, hoặc `ibus-cycle` / `ibus-toggle` |

Về `hypr-theme`: nó phải sửa **bảy** lớp cùng lúc vì dưới Hyprland không có thứ
gì gọi là "chế độ tối của hệ thống" — mỗi thành phần tự giữ màu của nó. GNOME
chỉ có một lớp, vì nó quản luôn gsettings và app GTK4 nghe theo; sáu lớp còn
lại (waybar, wofi, kitty, mako, GTK3 `settings.ini`, css GTK4) hết thành phần
nào cần đồng bộ. Theme **WhiteSur** vẫn nằm ở `~/.themes` và `~/.config/gtk-4.0`
vẫn trỏ vào `WhiteSur-Dark-solid`; đổi theme GTK thì dùng GNOME Tweaks. Bảng màu
kitty giờ nhúng thẳng trong `kitty/kitty.conf`.

## App đã gỡ cùng Hyprland (2026-11-29)

Hyprland bị gỡ, khôi phục, rồi **gỡ hẳn lần cuối** trong cùng ngày 2026-11-29.
Lần cuối gỡ nốt bản thân compositor và mọi thứ chỉ nó dùng:

```text
hyprland hyprland-uwsm hyprpaper hyprlock hypridle hyprsunset hyprpicker
hyprshot hyprpolkitagent xdg-desktop-portal-hyprland
hyprcursor hyprgraphics hyprlang hyprtoolkit hyprutils hyprwire aquamarine
uwsm waybar wofi mako cliphist fcitx5*
```

Giữ `wl-clipboard` (Neovim dùng để copy ra ngoài) và `kitty`.

Trước đó đã gỡ 76 gói, vì GNOME có sẵn thứ thay thế:

| Đã gỡ | GNOME dùng gì thay |
|---|---|
| Alacritty | kitty (`SUPER+Return` đã trỏ sang kitty, cấu hình ở `kitty/`) |
| Rofi + Rofi Theme Selector | Overview (bấm `SUPER` lẻ) |
| Fcitx 5 Configuration, Keyboard layout viewer | Cài đặt → Bàn phím (ibus) |
| Bluetooth Manager (blueman) | Cài đặt → Bluetooth |
| Volume Control (pavucontrol) | Cài đặt → Âm thanh, hoặc `SUPER+S` |
| nm-applet / nm-connection-editor | Cài đặt → Mạng |
| Qt5 Settings, Qt6 Settings (qt5ct/qt6ct) | Không cần — GNOME tự lo chủ đề Qt |
| btop++, Htop | Trình theo dõi hệ thống của GNOME, hoặc `top` |
| udiskie | GNOME tự gắn USB |
| papirus-icon-theme | Adwaita |
| xclip, tumbler, figlet, tesseract, lua, python3-i3ipc | không còn dùng |

Giữ lại dù cũng cài thời Hyprland: `kitty`, `neovim`, `eza`, `ddcutil`
(chỉnh sáng màn Xiaomi qua DDC/CI — GNOME không làm được), `NetworkManager-tui`,
`fastfetch`, `wl-clipboard`, `brightnessctl`, `playerctl`, và **toàn bộ font**
(JetBrains Mono Nerd Font cho terminal, Noto CJK cho tiếng Nhật).

## Extension đang bật

```
tilingshell@ferrarodomenico.com     chia màn hình
clipboard-indicator@tudmotu.com     lịch sử clipboard (SUPER+C)
dash-to-dock@micxgx.gmail.com       dock
blur-my-shell@aunetx               hiệu ứng mờ
just-perfection-desktop@...        tinh chỉnh giao diện shell
appindicatorsupport@rgcjonas...    khay icon cho app cũ
background-logo@fedorahosted.org   logo Fedora trên nền
```

## Chỗ cần sửa nếu dùng trên máy khác

- `gnome/keybindings.sh` — `lenh=()` ghi cứng `kitty`, `flatpak run
  com.brave.Browser`, `nautilus`. Đổi theo app bạn dùng.
- `scripts/wallpaper.sh` — đọc ảnh ở `~/Pictures/wallpapers` (đổi bằng biến
  `WALLPAPER_DIR`). Ảnh **không** nằm trong repo.
- Gập nắp: Surface Laptop 4 AMD **bị treo khi s2idle**, nên việc gập nắp giao cho
  logind khoá máy thay vì ngủ —
  `/etc/systemd/logind.conf.d/50-surface-lid.conf` đặt `HandleLidSwitch=lock`.
  File này nằm ngoài repo, phải tạo lại bằng tay.
- Bộ gõ: GNOME dùng **ibus** (`ibus-bamboo` cho tiếng Việt, `ibus-mozc` cho tiếng
  Nhật), khai trong `org.gnome.desktop.input-sources sources`. Khác hẳn thời
  Hyprland: hồi đó **phải** dùng fcitx5 vì ibus không implement
  `zwp_input_method_v2`, nên dưới Hyprland chỉ gõ được trong app GTK/Qt.
  GNOME không có hạn chế đó, ibus chạy khắp nơi kể cả Flatpak.
  fcitx5 **đã gỡ hẳn** ngày 2026-11-29 (gói lẫn thư mục `fcitx5/` trong repo);
  ibus khai trong dconf nên không có file nào để symlink.
- Một Nerd Font cho terminal (icon trong Neovim/lazygit). Fedora không đóng gói
  JetBrainsMono Nerd Font — tải từ
  [ryanoasis/nerd-fonts](https://github.com/ryanoasis/nerd-fonts/releases),
  giải nén vào `~/.local/share/fonts/`, rồi `fc-cache -f`.
