#!/usr/bin/env bash
# ╔══════════════════════════════════════════════════════════════════════╗
# ║  caelestia-setup.sh — dựng session "Hyprland (Caelestia)"            ║
# ╚══════════════════════════════════════════════════════════════════════╝
# Chạy LẠI ĐƯỢC nhiều lần. Chạy bằng user thường (có sudo ở trong), KHÔNG
# chạy bằng root:   bash ~/dotfiles/scripts/caelestia-setup.sh
#
# Session này CHẠY SONG SONG, không thay gì của bộ Hyprland hiện tại:
#   • config của caelestia  -> ~/.config/hypr-caelestia   (bản vá, xem bước 5)
#   • config Hyprland cũ    -> ~/.config/hypr             (không đụng)
#   • phần riêng của mình   -> ~/.config/caelestia/hypr-{vars,user}.lua
#                              (symlink từ repo này)
#   • chọn ở màn đăng nhập GDM: "Hyprland" hay "Hyprland (Caelestia)"
#
# Vì sao phải tự build 3 thứ: Fedora 45 không đóng gói libcava (gói `cava` của
# Fedora không có pkg-config nên plugin của shell không link được), m3shapes,
# và caelestia-cli. Mọi thứ còn lại có trong repo Fedora.
set -euo pipefail

DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
SRC="$HOME/.local/src/caelestia"
CFG="${XDG_CONFIG_HOME:-$HOME/.config}"
JOBS="$(nproc)"

[ "$(id -u)" -ne 0 ] || { echo "Đừng chạy bằng root — script tự gọi sudo khi cần."; exit 1; }

buoc() { printf '\n\033[1;34m── %s\033[0m\n' "$*"; }

# ── 1. Gói từ repo Fedora ──────────────────────────────────────────────
# ffmpeg KHÔNG có trong danh sách: máy này đã cài bản RPM Fusion, thêm
# ffmpeg-free vào là xung đột.
buoc "1/8  Gói Fedora (sẽ hỏi mật khẩu sudo)"
sudo dnf install -y --setopt=install_weak_deps=False \
    quickshell ddcutil brightnessctl lm_sensors power-profiles-daemon \
    aubio libqalculate fish swappy fuzzel libnotify hyprpicker ydotool \
    trash-cli bat ripgrep xdg-user-dirs pavucontrol \
    google-rubik-fonts cascadia-code-nf-fonts \
    cmake ninja-build gcc-c++ pkgconf \
    qt6-qtbase-devel qt6-qtdeclarative-devel qt6-qtshadertools-devel \
    qt6-qtmultimedia-devel qt6-qtimageformats \
    libqalculate-devel pipewire-devel aubio-devel lm_sensors-devel pipx

# ── 2. Nguồn ───────────────────────────────────────────────────────────
buoc "2/8  Tải / cập nhật nguồn vào $SRC"
mkdir -p "$SRC"
for r in shell:caelestia-dots/shell dots:caelestia-dots/caelestia \
         cli:caelestia-dots/cli m3shapes:soramanew/m3shapes libcava:LukashonakV/cava; do
    n="${r%%:*}"; u="${r#*:}"
    if [ -d "$SRC/$n/.git" ]; then
        git -C "$SRC/$n" pull --ff-only || echo "   (bỏ qua: $n có thay đổi cục bộ)"
    else
        git clone "https://github.com/$u.git" "$SRC/$n"
    fi
done

# ── 3. libcava ─────────────────────────────────────────────────────────
# Plugin của shell tìm pkg-config `libcava`, nếu không có thì tìm `cava`.
# Gói cava của Fedora KHÔNG cấp file .pc nào -> phải build bản fork này.
buoc "3/8  Build libcava -> /usr/local"
cmake -S "$SRC/libcava" -B "$SRC/libcava/build" -G Ninja \
    -DCMAKE_BUILD_TYPE=Release -DCMAKE_INSTALL_PREFIX=/usr/local
cmake --build "$SRC/libcava/build" -j "$JOBS"
sudo cmake --install "$SRC/libcava/build"
sudo ldconfig

# ── 4. m3shapes (module QML của Material 3) ────────────────────────────
buoc "4/8  Build m3shapes -> /usr"
cmake -S "$SRC/m3shapes" -B "$SRC/m3shapes/build" -G Ninja \
    -DCMAKE_BUILD_TYPE=Release -DCMAKE_INSTALL_PREFIX=/usr
cmake --build "$SRC/m3shapes/build" -j "$JOBS"
sudo cmake --install "$SRC/m3shapes/build"

# ── 5. Shell + bản vá đường dẫn ────────────────────────────────────────
# Cài QML/lib vào hệ thống, còn phần config QML thì để ở
# ~/.config/quickshell/caelestia cho dễ sửa (đúng cách README gợi ý).
buoc "5/8  Build caelestia-shell"
mkdir -p "$CFG/quickshell/caelestia"
cmake -S "$SRC/shell" -B "$SRC/shell/build" -G Ninja \
    -DCMAKE_BUILD_TYPE=Release -DCMAKE_INSTALL_PREFIX=/ \
    -DDISTRIBUTOR="dotfiles/$(whoami)" \
    -DINSTALL_QSCONFDIR="$CFG/quickshell/caelestia"
cmake --build "$SRC/shell/build" -j "$JOBS"
sudo cmake --install "$SRC/shell/build"
sudo chown -R "$USER" "$CFG/quickshell/caelestia"

# ── 6. CLI (python, cần >=3.13) ────────────────────────────────────────
buoc "6/8  caelestia-cli qua pipx"
pipx install --force "$SRC/cli"
pipx ensurepath > /dev/null || true

# ── 7. Config Hyprland của caelestia + bản vá CAELESTIA_HYPR_DIR ───────
# Upstream ghi cứng ~/.config/hypr cho thư mục của NÓ. Ở máy này đường dẫn đó
# là config Hyprland riêng của mình, nên phải vá đúng một dòng để nó đọc biến
# môi trường CAELESTIA_HYPR_DIR (bin/hypr-caelestia đặt biến này).
# Vì vá lại sau mỗi lần cập nhật, đừng sửa gì khác trong thư mục đó —
# chỉnh của mình để ở ~/.config/caelestia/hypr-{vars,user}.lua.
buoc "7/8  Config -> $CFG/hypr-caelestia"
mkdir -p "$CFG/hypr-caelestia" "$CFG/caelestia"
cp -r "$SRC/dots/hypr/." "$CFG/hypr-caelestia/"
python3 - "$CFG/hypr-caelestia/hyprland.lua" <<'PY'
import sys, pathlib
p = pathlib.Path(sys.argv[1]); s = p.read_text()
old = 'local hypr   = home .. "/.config/hypr"'
new = ('-- VA cho session song song (xem scripts/caelestia-setup.sh)\n'
       'local hypr   = os.getenv("CAELESTIA_HYPR_DIR") or (home .. "/.config/hypr")')
if old in s:
    p.write_text(s.replace(old, new)); print("   đã vá hyprland.lua")
elif 'CAELESTIA_HYPR_DIR' in s:
    print("   đã vá từ trước")
else:
    sys.exit("   LỖI: không thấy dòng cần vá — upstream đã đổi, phải vá tay")
PY
ln -sfn "$DIR/caelestia/hypr-vars.lua" "$CFG/caelestia/hypr-vars.lua"
ln -sfn "$DIR/caelestia/hypr-user.lua" "$CFG/caelestia/hypr-user.lua"

# ── 8. Mục session cho GDM ─────────────────────────────────────────────
buoc "8/8  Mục đăng nhập cho GDM"
sudo tee /usr/share/wayland-sessions/hyprland-caelestia.desktop > /dev/null <<DESKTOP
[Desktop Entry]
Name=Hyprland (Caelestia)
Comment=Hyprland voi shell Caelestia (quickshell)
Exec=$HOME/.local/bin/hypr-caelestia
Type=Application
DesktopNames=Hyprland
DESKTOP

# ── Kiểm ──────────────────────────────────────────────────────────────
buoc "Kiểm tra"
ok() { printf '   %-34s %s\n' "$1" "$2"; }
ok "quickshell" "$(command -v qs || echo 'THIẾU')"
ok "caelestia (cli)" "$(command -v caelestia || echo 'THIẾU — mở shell mới cho PATH')"
ok "libcava.pc" "$(pkg-config --modversion libcava 2>/dev/null || echo 'THIẾU')"
ok "font Material Symbols Rounded" "$(fc-list : family | grep -c 'Material Symbols Rounded' || true)"
ok "font Rubik" "$(fc-list : family | grep -ci rubik || true)"
ok "font CaskaydiaCove/Cascadia NF" "$(fc-list : family | grep -ci 'caskaydia\|cascadia.*nf' || true)"
ok "config caelestia" "$(CAELESTIA_HYPR_DIR="$CFG/hypr-caelestia" Hyprland --verify-config -c "$CFG/hypr-caelestia/hyprland.lua" 2>&1 | tail -1)"
echo
echo "Xong. Đăng xuất rồi ở GDM chọn \"Hyprland (Caelestia)\"."
echo "Muốn thử shell ngay trong session hiện tại (bar của caelestia sẽ nằm đè"
echo "lên waybar, Esc/kill là xong):   caelestia shell"
