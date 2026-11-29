# Hyprland — hướng dẫn dùng và chỉnh cấu hình

> **Khôi phục ngày 2026-11-29.** Bộ này từng bị gỡ khi chuyển sang GNOME, nay
> dựng lại từ commit `35cd911`. Có bốn chỗ khác bản gốc:
>
> - **Terminal là `kitty`**, không còn alacritty (alacritty đã gỡ).
> - **Ba script `hypr-map` / `hypr-screen` / `hypr-audio` nay nằm trong repo**
>   ở `bin/`, `install.sh` tự link vào `~/.local/bin`. Trước đây chúng chỉ nằm
>   ở `~/.local/bin` nên lúc gỡ Hyprland là mất sạch — phải dựng lại từ
>   transcript. Đừng để script ngoài repo nữa.
> - **GNOME vẫn còn song song.** Chọn session ở màn đăng nhập GDM (bánh răng
>   góc dưới phải). Xem [`huong-dan-gnome.md`](huong-dan-gnome.md).
> - Không còn `scripts/hyprland-setup.sh`; cách cài ghi ở cuối file này.


> Máy: Surface Laptop 4 (AMD) · Fedora 45 · Hyprland 0.57.2 · cấu hình ở `~/dotfiles`
> Cập nhật: 28/11/2026

Hyprland là *tiling compositor*: cửa sổ tự xếp kín màn hình, điều khiển gần như
hoàn toàn bằng bàn phím. GNOME vẫn còn nguyên trên máy — nếu Hyprland hỏng, đăng
xuất rồi chọn lại GNOME ở màn hình đăng nhập (bánh răng ⚙ góc dưới phải GDM).

---

## 1. Những gì đang chạy

| Thành phần | Việc | Khởi động bởi |
|---|---|---|
| **Hyprland** | compositor (quản lý cửa sổ) | GDM |
| **waybar** | thanh trạng thái trên cùng | `hyprland.lua` |
| **wofi** | tìm & mở ứng dụng (`SUPER+SPACE`) | gọi khi bấm phím |
| **mako** | thông báo góc phải trên | `hyprland.lua` |
| **hyprpaper** | ảnh nền | `hyprland.lua` |
| **hypridle** | tự giảm sáng / khoá / tắt màn | `hyprland.lua` |
| **hyprlock** | màn hình khoá | hypridle gọi |
| **fcitx5** | gõ tiếng Việt (unikey) + Nhật (mozc) | `hyprland.lua` |
| **hyprpolkitagent** | hộp thoại hỏi mật khẩu admin | systemd user |
| **cliphist** | lịch sử clipboard (`SUPER+C`) | `wl-paste --watch` |
| **nm-applet / blueman** | wifi + bluetooth ở khay | `hyprland.lua` |
| **xdg-desktop-portal-hyprland** | chia sẻ màn hình, hộp thoại chọn file | dbus |

Tất cả đều chạy dưới dạng tiến trình thường (`exec-once` trong config), **không**
qua systemd service — nên đừng `systemctl --user enable waybar` kẻo chạy hai bản.

---

## 2. File cấu hình ở đâu

Mọi thứ nằm trong repo `~/dotfiles`, được symlink vào `~/.config`:

| File | Việc |
|---|---|
| `hypr/hyprland.lua` | **File chính**: màn hình, phím tắt, giao diện, autostart |
| `hypr/hyprlock.conf` | màn hình khoá |
| `hypr/hypridle.conf` | mốc thời gian tự khoá / tắt màn |
| `hypr/hyprpaper.conf` | ảnh nền |
| `scripts/wallpaper.sh` | đổi ảnh nền bằng phím tắt |
| `waybar/config.jsonc` + `style.css` | thanh trạng thái |
| `wofi/config` + `style.css` | launcher |
| `mako/config` | thông báo |
| `fcitx5/` | bộ gõ (config, profile, kiểu gõ Telex/VNI) |
| `kitty/kitty.conf` | terminal |

Sửa file trong `~/dotfiles` hay trong `~/.config` đều như nhau (cùng một file).
Sửa xong nhớ `cd ~/dotfiles && git add -A && git commit` để không mất.

### ⚠ Hyprland 0.57 dùng Lua, không dùng `hyprland.conf` nữa

Từ 0.57, file chính là **`hyprland.lua`** — cú pháp Lua, không phải cú pháp
`key = value` kiểu cũ. Hai tài liệu tra cứu có sẵn trên máy:

```bash
less /usr/share/hypr/hyprland.lua          # config mẫu của bản cài
less /usr/share/hypr/stubs/hl.meta.lua     # DANH SÁCH ĐẦY ĐỦ mọi option + hàm hl.*
```

`hl.meta.lua` là thứ đáng giá nhất: muốn biết một option còn tồn tại không, cứ
`grep` trong đó.

```bash
grep -n "decoration.rounding" /usr/share/hypr/stubs/hl.meta.lua
```

---

## 3. Phím tắt

### Ứng dụng & cửa sổ

| Phím | Việc |
|---|---|
| `SUPER + Return` | mở terminal (kitty) |
| `SUPER + SPACE` | tìm & mở ứng dụng |
| `SUPER + B` | Brave |
| `SUPER + E` | quản lý file (Nautilus) |
| `SUPER + W` | đóng cửa sổ |
| `SUPER + V` | cho cửa sổ nổi / thôi nổi |
| `SUPER + F` | toàn màn hình |
| `SUPER + P` | pseudotile (cửa sổ giữ kích thước gốc trong ô) |
| `SUPER + J` | đổi chiều chia đôi (ngang ↔ dọc) |
| `SUPER + giữ chuột trái` | kéo cửa sổ |
| `SUPER + giữ chuột phải` | đổi kích thước |

### Di chuyển

| Phím | Việc |
|---|---|
| `SUPER + ← ↑ ↓ →` | chuyển focus sang cửa sổ bên cạnh |
| `SUPER + SHIFT + ← ↑ ↓ →` | dời cửa sổ |
| `SUPER + 1..9` | sang workspace 1..9 |
| `SUPER + SHIFT + 1..9` | ném cửa sổ sang workspace đó |
| `SUPER + lăn chuột` | workspace kế trước / kế sau |
| `SUPER + S` | mở/đóng workspace đặc biệt (chỗ giấu cửa sổ tạm) |
| `SUPER + SHIFT + S` | ném cửa sổ vào workspace đặc biệt |
| Quẹt 3 ngón ngang | đổi workspace |

### Tiện ích

| Phím | Việc |
|---|---|
| `SUPER + L` | khoá màn hình |
| `SUPER + C` | lịch sử clipboard |
| `SUPER + X` | lấy mã màu trên màn hình |
| `SUPER + SHIFT + W` | đổi ảnh nền (bảng chọn có xem trước) |
| `SUPER + CTRL + W` | ảnh nền kế tiếp |
| `Print` | chụp vùng chọn → clipboard |
| `SHIFT + Print` | chụp cả màn → clipboard |
| `SUPER + Print` | chụp vùng chọn → lưu `~/Pictures` |
| `SUPER + SHIFT + E` | thoát Hyprland (về GDM) |

Phím chức năng (âm lượng, độ sáng, nhạc) dùng được cả khi màn đang khoá.

---

## 4. Gõ tiếng Việt / tiếng Nhật (fcitx5)

| Phím | Việc |
|---|---|
| `CTRL + SPACE` | bật/tắt bộ gõ (Anh ↔ bộ gõ đang chọn) |
| `SUPER + SHIFT + SPACE` | xoay vòng **us → unikey (Việt) → mozc (Nhật)** |
| `CTRL + SHIFT + SPACE` | xoay vòng ngược |

Mặc định khi mới đăng nhập là **tiếng Anh** (`ActiveByDefault=False`).

**Đổi kiểu gõ Telex ↔ VNI**: sửa `~/dotfiles/fcitx5/conf/unikey.conf`

```ini
InputMethod=Telex      # đổi thành VNI hoặc VIQR
```

rồi `pkill fcitx5 && fcitx5 -d`. Hoặc dùng giao diện: `fcitx5-configtool`.

**Vì sao fcitx5 chứ không phải ibus**: Hyprland không tự làm input-method server
như GNOME, mà ibus không implement `zwp_input_method_v2`. Hậu quả là ibus chỉ gõ
được trong app GTK/Qt, còn kitty và app Flatpak (Brave, VS Code,
Obsidian) thì **không bao giờ gõ được**. fcitx5 implement giao thức đó native.

**Cố ý không đặt `GTK_IM_MODULE`**: app GTK3/GTK4 trên Wayland nói chuyện
text-input-v3 thẳng với fcitx5; đặt biến này chỉ ép chúng quay về đường X11 cũ
và hay lỗi preedit trên GTK4.

Nếu một app bỗng không gõ được: kiểm tra `pgrep fcitx5`, rồi `fcitx5-diagnose | head -40`.

---

## 5. Sửa cấu hình

### Quy trình an toàn

```bash
nvim ~/.config/hypr/hyprland.lua
Hyprland --verify-config     # phải in "config ok" -> chưa ok thì ĐỪNG đăng xuất
hyprctl reload               # áp dụng ngay, không cần đăng xuất lại
hyprctl configerrors         # phải trống
```

`hyprctl reload` **không** chạy lại phần `exec-once`, nên waybar/mako không bị
nhân đôi. Muốn khởi động lại riêng waybar: `pkill waybar; waybar & disown`.

### Vài chỗ hay sửa

**Cỡ chữ / độ phân giải** — `hyprland.lua`, khối `hl.monitor{}`:

```lua
scale = 1.6     -- chữ nhỏ hơn: 1.333333 · chữ to hơn: 1.5
```

Màn 2256×1504 chia 1.6 = 1410×940 (chẵn cả hai chiều nên không bị cảnh báo).

**Khoảng cách, bo góc, màu viền** — khối `hl.config{ general = ..., decoration = ... }`:

```lua
gaps_in = 4, gaps_out = 8, border_size = 2, rounding = 10
```

**Thêm phím tắt** — cuối phần phím tắt:

```lua
hl.bind(mod .. " + N", hl.dsp.exec_cmd("nautilus"))
```

Tên dispatcher tra trong `/usr/share/hypr/stubs/hl.meta.lua` (`hl.dsp.`...).

**Đổi ảnh nền** — xem mục 5b ngay dưới.

> ⚠ hyprpaper **0.8 đã đổi cú pháp**. Kiểu cũ `preload =` / `wallpaper = <màn>,<ảnh>`
> bị **bỏ qua im lặng** — không báo lỗi, nền chỉ đen. Bây giờ phải là khối
> `wallpaper { monitor = ; path = ; fit_mode = fill }`. Trỏ `path` vào một
> **thư mục** thì hyprpaper chiếu luân phiên (`order`, `recursive`).

---

## 5b. Ảnh nền — đổi bằng phím tắt

| Phím | Việc |
|---|---|
| `SUPER + SHIFT + W` | mở bảng chọn ảnh (wofi, có ảnh xem trước) |
| `SUPER + CTRL + W` | ảnh kế tiếp |

Thêm ảnh: cứ thả file `.jpg/.png/.webp` vào **`~/Pictures/wallpapers/`**, không
cần sửa gì cả. Dùng thư mục khác thì đặt biến `WALLPAPER_DIR`.

Dòng lệnh (`~/dotfiles/scripts/wallpaper.sh`):

```bash
wallpaper.sh pick       # bảng chọn
wallpaper.sh next       # kế tiếp   · prev · random
wallpaper.sh set ~/Pictures/anh.jpg
wallpaper.sh list       # liệt kê ảnh script nhìn thấy
```

**Vì sao cần script chứ không gọi thẳng `hyprctl hyprpaper wallpaper`:** lệnh IPC
của hyprpaper **không ghi vào config**, đăng nhập lại là mất. Script giải quyết
bằng một symlink:

```text
~/.local/state/hyprpaper/current  ->  ảnh đang chọn
```

`hyprpaper.conf` trỏ `path` vào symlink đó, script vừa đổi symlink vừa báo cho
hyprpaper vẽ lại ngay. Lúc đăng nhập, `hyprland.lua` chạy
`wallpaper.sh init; hyprpaper` trong **cùng một lệnh** — phải vậy vì `exec_cmd`
không bảo đảm thứ tự, mà symlink thì cần có trước khi hyprpaper đọc config.

Muốn bỏ phím tắt, cố định một ảnh: sửa `hyprpaper.conf`, trỏ `path` thẳng vào
file ảnh.

---

**Thanh trạng thái** — `waybar/config.jsonc` (module) và `style.css` (màu, cỡ).
Danh sách module: `man 5 waybar`. Sửa xong: `pkill waybar; waybar & disown`.

**Mốc thời gian tự khoá** — `hypr/hypridle.conf`:

| Sau | Việc |
|---|---|
| 2,5 phút | giảm độ sáng (báo sắp khoá) |
| 5 phút | khoá màn hình |
| 5,5 phút | tắt màn hình |

> ⚠ **Cố ý KHÔNG có `suspend`.** Surface Laptop 4 AMD treo máy khi s2idle.
> Việc gập nắp giao cho logind: `/etc/systemd/logind.conf.d/50-surface-lid.conf`
> đặt `HandleLidSwitch=lock` — gập nắp chỉ khoá, không ngủ.

---

## 5c. Giao diện sáng / tối — `hypr-theme`

`SUPER + SHIFT + T` đảo sáng ⇄ tối. Hoặc:

```bash
hypr-theme            # menu wofi chọn
hypr-theme sang       # bật sáng
hypr-theme toi        # bật tối
hypr-theme -s         # xem từng lớp đang ở màu nào
hypr-theme -g         # in preset đang dùng (cho script khác)
```

Preset nằm ở `~/.config/hypr/theme-preset`, y như `monitor-preset` của
`hypr-screen`.

### Vì sao một lệnh mà phải sửa bảy chỗ

Dưới Hyprland **không có "chế độ tối của hệ thống"**: mỗi thành phần tự giữ màu
của nó, đổi thiếu một lớp là lớp đó chỏi ra. `hypr-theme` đổi cả bảy:

| Lớp | Ảnh hưởng tới | Cách đổi |
|---|---|---|
| `gsettings org.gnome.desktop.interface` | GNOME + app GTK4/libadwaita | đặt `color-scheme`, `gtk-theme`, `icon-theme` |
| `~/.config/gtk-3.0/settings.ini` | app GTK3 (nm-applet, blueman) | **sinh ra** từ `theme/settings.ini.in` |
| `~/.config/gtk-4.0/gtk.css` | libadwaita (nó BỎ QUA `gtk-theme`) | symlink vào css gtk4 của theme |
| waybar | thanh trạng thái | `@import "mau.css"` |
| wofi | menu tìm ứng dụng | `@import "mau.css"` |
| kitty | terminal (Mocha ⇄ Latte) | `include mau.conf`, nạp lại bằng SIGUSR1 |
| mako | thông báo | `include=~/.config/mako/mau.conf`, `makoctl reload` |

Cộng viền cửa sổ của chính Hyprland: `hyprland.lua` đọc `theme-preset` và lấy
màu từ bảng `VIEN`.

Mã màu **không** nằm trong các file cấu hình đó. Chúng chỉ gọi tên màu, còn mã
màu ở `theme/gtk-sang.css` / `theme/gtk-toi.css` (dùng chung cho waybar + wofi),
`theme/kitty-*.conf`, `theme/mako-*.conf`. `hypr-theme` chỉ trỏ lại symlink
`<app>/mau.*`. Nhờ vậy không script nào phải `sed` vào file đang được git theo
dõi — đổi theme không làm `git status` bẩn.

### Theme GTK: còn thiếu bản sáng của WhiteSur

Danh sách ứng viên trong `bin/hypr-theme` lấy **cái đầu tiên có thật trên máy**:

- tối: `WhiteSur-Dark-solid` → `WhiteSur-Dark` → `adw-gtk3-dark` → `Adwaita-dark`
- sáng: `WhiteSur-Light-solid` → `WhiteSur-Light` → `adw-gtk3` → `Adwaita`

`~/.themes` hiện **chỉ có các bản Dark**, nên bên sáng đang rơi về `adw-gtk3`
(sạch sẽ nhưng không phải dáng macOS). Muốn sáng cũng là WhiteSur thì cài thêm
bản Light — installer của WhiteSur không có gói RPM, phải tự chạy:

```bash
git clone --depth 1 https://github.com/vinceliuice/WhiteSur-gtk-theme.git /tmp/whitesur
bash /tmp/whitesur/install.sh -c light -o solid -t default
hypr-theme -r     # script tự thấy WhiteSur-Light-solid và dùng luôn
```

Máy đã có đủ `sassc`, `glib-compile-resources`, `xmllint` nên không cần cài gì thêm.

### Lưu ý

- App **GTK3 đang mở** (nm-applet, blueman) phải mở lại mới đổi theme. App
  GTK4/libadwaita đổi ngay.
- kitty đang mở đổi màu ngay (SIGUSR1), không cần mở terminal mới.
- Lúc đăng nhập, `hyprland.lua` gọi `hypr-theme -r` vì **mako không nhớ gì** qua
  các lần chạy, và phiên GNOME có thể đã đổi `gsettings` mất.

## 6. Màn hình ngoài

Cắm vào là tự nhận, đặt bên phải, scale 1 (khối `hl.monitor{ output = "" }`).
Xem tên và trạng thái:

```bash
hyprctl monitors
```

Muốn cấu hình riêng một màn, thêm một khối `hl.monitor{}` với `output` đúng tên
(ví dụ `"HDMI-A-1"`) **phía trên** khối mặc định.

---

## 7. Lệnh `hyprctl` hay dùng

```bash
hyprctl monitors          # màn hình
hyprctl clients           # danh sách cửa sổ đang mở (xem class/title để viết window rule)
hyprctl activewindow      # cửa sổ đang focus
hyprctl binds             # mọi phím tắt đang hiệu lực
hyprctl devices           # bàn phím, chuột, touchpad
hyprctl dispatch exec kitty
hyprctl keyword general:gaps_out 20     # thử một option tức thì (mất khi reload)
```

Viết window rule mới: chạy `hyprctl clients | grep -E "class|title"` để lấy đúng
tên, rồi thêm `hl.window_rule{ ... }` trong `hyprland.lua`.

---

## 8. Khi có sự cố

| Triệu chứng | Làm gì |
|---|---|
| Sửa config xong sợ hỏng | `Hyprland --verify-config` trước khi đăng xuất |
| Hyprland không lên | ở GDM chọn **GNOME** — còn nguyên, không mất gì |
| Cần vào Hyprland sạch để sửa | `Hyprland --safe-mode` |
| Không rõ lỗi gì | `cat /run/user/1000/hypr/*/hyprland.log` |
| Thanh trạng thái mất | `pkill waybar; waybar & disown` |
| Nền đen | `hyprctl hyprpaper listactive` (xem mục 5) |
| Không gõ được tiếng Việt | `pgrep fcitx5`, rồi `fcitx5 -d --replace` |
| Không có thông báo | `pgrep mako`, thử `notify-send test` |
| Chia sẻ màn hình hỏng | `pgrep -a xdg-desktop-portal-hyprland` phải có |
| Treo hẳn | `CTRL+ALT+F3` sang tty, `pkill Hyprland`, đăng nhập lại |

Log của phiên hiện tại:

```bash
ls /run/user/1000/hypr/            # thư mục = chữ ký phiên
tail -50 /run/user/1000/hypr/*/hyprland.log
```

---

## 9. Cập nhật — chỗ dễ vỡ nhất

Hyprland cài từ COPR cá nhân `pm4rcin/Hyprland` (Fedora 45 không đóng gói
hyprland). Hệ sinh thái Hypr* **đổi cú pháp config giữa các bản minor** và
thường **không báo lỗi**, chỉ lặng lẽ không hoạt động — đúng như vụ hyprpaper 0.8.

Sau mỗi lần `sudo dnf upgrade` có đụng gói `hypr*`, chạy nhanh 4 lệnh này:

```bash
Hyprland --verify-config              # config ok ?
hyprctl configerrors                  # trống ?
hyprctl hyprpaper listactive          # có ảnh nền ?
pgrep -x waybar && pgrep -x fcitx5    # còn sống ?
```

Repo COPR đã chặn 4 gói trùng tên với bản Fedora (`cliphist matugen qt6ct
quickshell`) qua `excludepkgs` trong
`/etc/yum.repos.d/_copr:copr.fedorainfracloud.org:pm4rcin:Hyprland.repo`
— đừng xoá dòng đó, kẻo `dnf upgrade` âm thầm thay chúng.

Cài lại từ đầu / gỡ sạch:

```bash
# 1. Bật COPR (Fedora 45 không đóng gói hyprland)
sudo dnf copr enable -y copr.fedorainfracloud.org/pm4rcin/Hyprland
# COPR này cũng cấp cliphist/matugen/qt6ct/quickshell trùng tên với bản Fedora:
echo 'excludepkgs=cliphist matugen qt6ct quickshell' | sudo tee -a \
  /etc/yum.repos.d/_copr:copr.fedorainfracloud.org:pm4rcin:Hyprland.repo

# 2. Cài
sudo dnf install -y hyprland hyprlock hypridle hyprpaper hyprpolkitagent \
  hyprshot hyprpicker hyprsunset xdg-desktop-portal-hyprland \
  waybar wofi mako cliphist grim slurp blueman network-manager-applet \
  fcitx5 fcitx5-unikey fcitx5-mozc fcitx5-gtk fcitx5-qt fcitx5-configtool

# 3. Symlink config + script
~/dotfiles/install.sh

# 4. Kiểm tra TRƯỚC khi đăng xuất
Hyprland --verify-config
~/dotfiles/install.sh                                       # chỉ tạo symlink
```

---

## 10. Những chỗ ghi cứng cho riêng máy này

Nếu bê cấu hình sang máy khác thì phải sửa:

- `hypr/hyprland.lua` — `hl.monitor{ mode = "2256x1504@60", scale = 1.6 }`
- `hypr/hyprland.lua` — `hl.env("XDG_DATA_DIRS", ...)` ghi cứng `/home/thanhoai123`
  (cần thiết để launcher thấy app Flatpak, vì GDM không chắc source
  `/etc/profile.d/flatpak.sh`)
- `waybar/config.jsonc` — pin `"bat": "BAT1"` và đường dẫn hwmon của k10temp
  `/sys/devices/pci0000:00/0000:00:18.3/hwmon` (dùng đường dẫn PCI vì số `hwmonN`
  đổi mỗi lần khởi động)
- `hypr/hypridle.conf` — không có `suspend` (lỗi s2idle của AMD Surface)

---

## 11. Công cụ có sẵn nhưng chưa gán phím

- `hyprsunset -t 4000` — lọc ánh sáng xanh buổi tối (`pkill hyprsunset` để tắt)
- `wlogout` — menu đăng xuất / khởi động lại / tắt máy dạng icon
- `nwg-look` — đổi theme GTK, icon, con trỏ bằng giao diện
- `btop` — theo dõi tài nguyên (bấm vào mục CPU trên waybar cũng mở)

Muốn gán phím, thêm vào `hyprland.lua`:

```lua
hl.bind(mod .. " + SHIFT + X", hl.dsp.exec_cmd("wlogout"))
```
