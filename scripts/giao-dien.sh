#!/usr/bin/env bash
# ╔══════════════════════════════════════════════════════════════════════╗
# ║  giao-dien.sh — bật theme macOS (WhiteSur) cho CẢ GNOME và Hyprland  ║
# ╚══════════════════════════════════════════════════════════════════════╝
# Chạy lại được nhiều lần. Chạy được từ trong phiên nào cũng xong.
#
# Vì sao có file này: WhiteSur đã cài sẵn ở ~/.themes và ~/.local/share/icons
# nhưng chưa ai bật. Trước đó gtk-theme=Adwaita còn icon-theme=kora — mà kora
# KHÔNG tồn tại trên máy, nên mọi app GTK phải dùng icon dự phòng. Đó là lý do
# chính các popup wifi/bluetooth trông vỡ và lạc tông.
#
# Ba lớp phải khớp nhau, thiếu lớp nào là lệch lớp đó:
#   1) gsettings org.gnome.desktop.interface  -> GNOME, và app GTK4/libadwaita
#   2) ~/.config/gtk-3.0/settings.ini         -> app GTK3 dưới Hyprland
#                                                (symlink từ gtk/settings.ini)
#   3) ~/.config/gtk-4.0/gtk.css              -> libadwaita BỎ QUA gtk-theme,
#      phải nạp css gtk4 của WhiteSur bằng tay mới đổi được dáng
set -euo pipefail

THEME=WhiteSur-Dark-solid      # bản nền đục; bản trong suốt là WhiteSur-Dark
ICONS=WhiteSur-dark
CURSOR=Bibata-Modern-Classic
THEME_DIR="$HOME/.themes/$THEME"

[[ -d "$THEME_DIR" ]] || { echo "LỖI: không thấy $THEME_DIR"; exit 1; }

# Inter là font UI gần SF Pro của macOS nhất mà Fedora có sẵn trong repo.
# Chưa cài thì tạm dùng Cantarell, cài xong chạy lại script là tự đổi.
if fc-list : family | grep -q '^Inter$\|,Inter$\|^Inter,'; then
    FONT="Inter 11"
else
    FONT="Cantarell 11"
    echo "   (chưa có font Inter — dùng Cantarell. Muốn sát macOS hơn:"
    echo "    sudo dnf install -y rsms-inter-fonts  rồi chạy lại file này)"
fi

echo "── gsettings (GNOME + app GTK4) ──"
IFACE=org.gnome.desktop.interface
gsettings set $IFACE gtk-theme     "$THEME"
gsettings set $IFACE icon-theme    "$ICONS"
gsettings set $IFACE cursor-theme  "$CURSOR"
gsettings set $IFACE cursor-size   24
gsettings set $IFACE font-name     "$FONT"
gsettings set $IFACE color-scheme  'prefer-dark'
# Nút cửa sổ bên trái như macOS.
gsettings set org.gnome.desktop.wm.preferences button-layout 'close,minimize,maximize:'

echo "── css gtk4 của WhiteSur (cho app libadwaita) ──"
mkdir -p "$HOME/.config/gtk-4.0"
for f in gtk.css gtk-dark.css assets; do
    [[ -e "$THEME_DIR/gtk-4.0/$f" ]] && ln -sfn "$THEME_DIR/gtk-4.0/$f" "$HOME/.config/gtk-4.0/$f"
done
# Bản WhiteSur cũ sinh ra gtk.css có @import "colors.css" nhưng không kèm file
# đó -> đầy "Theme parser error" trong journal. Dọn nếu còn sót.
if [[ -f "$HOME/.config/gtk-4.0/gtk.css" && ! -L "$HOME/.config/gtk-4.0/gtk.css" ]] \
   && grep -q 'colors.css' "$HOME/.config/gtk-4.0/gtk.css" 2>/dev/null; then
    echo "   (xoá gtk.css cũ bị lỗi import colors.css)"
    rm -f "$HOME/.config/gtk-4.0/gtk.css"
    ln -sfn "$THEME_DIR/gtk-4.0/gtk.css" "$HOME/.config/gtk-4.0/gtk.css"
fi

echo "── con trỏ chuột ──"
if [[ "${XDG_CURRENT_DESKTOP:-}" == *Hyprland* ]] && command -v hyprctl > /dev/null; then
    hyprctl setcursor "$CURSOR" 24 > /dev/null 2>&1 || true
fi

echo
echo "── Kiểm tra ──"
printf '   gtk-theme  : %s\n' "$(gsettings get $IFACE gtk-theme)"
printf '   icon-theme : %s  (%s)\n' "$(gsettings get $IFACE icon-theme)" \
    "$([[ -d "$HOME/.local/share/icons/$ICONS" || -d "/usr/share/icons/$ICONS" ]] && echo 'có thật' || echo 'THIẾU!')"
printf '   cursor     : %s\n' "$(gsettings get $IFACE cursor-theme)"
printf '   font       : %s\n' "$(gsettings get $IFACE font-name)"
printf '   gtk4 css   : %s\n' "$(readlink -f "$HOME/.config/gtk-4.0/gtk.css" 2>/dev/null || echo 'chưa có')"
printf '   gtk3 ini   : %s\n' "$(readlink "$HOME/.config/gtk-3.0/settings.ini" 2>/dev/null || echo 'CHƯA symlink — chạy ./install.sh')"
echo
echo "App GTK đang mở phải mở lại mới đổi theme."
