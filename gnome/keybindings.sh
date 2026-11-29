#!/usr/bin/env bash
# ╔══════════════════════════════════════════════════════════════════════╗
# ║  keybindings.sh — dựng lại bộ phím tắt kiểu Hyprland trên GNOME      ║
# ╚══════════════════════════════════════════════════════════════════════╝
# Chạy lại được nhiều lần, không sợ nhân đôi. Cần GNOME >= 45.
#
# Vì sao có file này: bộ phím tắt Hyprland (SUPER + Return/B/E/Space,
# SUPER+1..9, SUPER+mũi tên...) đã thành quán tính. GNOME làm được gần hết
# bằng gsettings; phần tiling (tách dọc/ngang, focus trong cây) do extension
# Forge lo — xem forge.sh cạnh file này.
#
# Phần KHÁC Hyprland, cố ý:
#   • Tìm app bấm SUPER lẻ (Overview) thay vì Super+Space, để Super+Space giữ
#     nguyên việc đổi bộ gõ như mặc định GNOME.
#   • Không còn "special workspace" (SUPER+S) — GNOME không có khái niệm này.
#   • Chọn nguồn âm thanh / bố trí màn hình: GNOME có sẵn, không cần script.
set -euo pipefail

wm=org.gnome.desktop.wm.keybindings
shell=org.gnome.shell.keybindings
mk=org.gnome.settings-daemon.plugins.media-keys

echo "── Workspace: 9 cái, tĩnh (như Hyprland) ──"
# GNOME mặc định tạo/xoá workspace động -> SUPER+5 không tới được workspace 5.
gsettings set org.gnome.mutter dynamic-workspaces false
gsettings set org.gnome.desktop.wm.preferences num-workspaces 9

for i in $(seq 1 9); do
    gsettings set $wm switch-to-workspace-$i "['<Super>$i']"
    gsettings set $wm move-to-workspace-$i   "['<Super><Shift>$i']"
    # GNOME mặc định lấy Super+1..9 để nhảy tới app thứ N trên dock -> gỡ đi,
    # nếu không hai bên tranh nhau và không phím nào chạy.
    gsettings set $shell switch-to-application-$i "[]"
done

echo "── Cửa sổ ──"
gsettings set $wm close            "['<Super>w', '<Alt>F4']"
gsettings set $wm toggle-fullscreen "['<Super>f']"
gsettings set $wm toggle-maximized  "['<Super><Shift>f']"

echo "── Tìm app: bấm SUPER lẻ ──"
# Không bind Super+Space: phím đó để cho bộ gõ (xem mục dưới). GNOME mở
# Overview khi bấm SUPER lẻ nhờ `overlay-key`, gõ tiếp là tìm app luôn.
gsettings set org.gnome.mutter overlay-key "'Super'"
gsettings set $shell toggle-overview "[]"
# Super+V bên GNOME là khay thông báo; Hyprland dùng cho cửa sổ nổi -> nhường
# cho Forge, đẩy khay thông báo sang Super+N.
gsettings set $shell toggle-message-tray "['<Super>n']"
gsettings set $shell toggle-quick-settings "['<Super>s', '<Super><Shift>a']"

echo "── Bộ gõ: Super+Space ──"
# KHÔNG dùng Ctrl+Space: phím đó trùng với gợi ý code của IDE.
gsettings set $wm switch-input-source          "['<Super>space']"
gsettings set $wm switch-input-source-backward "['<Super><Shift>space']"

echo "── Đa màn hình: ném cửa sổ sang màn khác ──"
gsettings set $wm move-to-monitor-left  "['<Super><Shift><Alt>Left']"
gsettings set $wm move-to-monitor-right "['<Super><Shift><Alt>Right']"
gsettings set $wm move-to-monitor-up    "['<Super><Shift><Alt>Up']"
gsettings set $wm move-to-monitor-down  "['<Super><Shift><Alt>Down']"

echo "── Khoá máy / đăng xuất ──"
gsettings set $mk screensaver "['<Super>l']"
gsettings set $mk logout      "['<Super><Shift>e']"

echo "── Ảnh màn hình ──"
gsettings set $shell show-screenshot-ui "['Print']"          # chọn vùng, như Hyprland
gsettings set $shell screenshot         "['<Shift>Print']"   # cả màn, vào clipboard
gsettings set $shell screenshot-window  "['<Super>Print']"

echo "── Lịch sử clipboard: Super+C (extension Clipboard Indicator) ──"
CI="$HOME/.local/share/gnome-shell/extensions/clipboard-indicator@tudmotu.com/schemas"
if [[ -d "$CI" ]]; then
    gsettings --schemadir "$CI" set org.gnome.shell.extensions.clipboard-indicator \
        enable-keybindings true
    gsettings --schemadir "$CI" set org.gnome.shell.extensions.clipboard-indicator \
        toggle-menu "['<Super>c']"
else
    echo "   (bỏ qua: chưa cài Clipboard Indicator)"
fi

echo "── Mở app + ảnh nền ──"
# gsettings không có chỗ sẵn cho "mở lệnh này" -> phải qua custom-keybindings.
W="$HOME/dotfiles/scripts/wallpaper.sh"
root=/org/gnome/settings-daemon/plugins/media-keys/custom-keybindings
declare -a ten=(   "Terminal"   "Trinh duyet"                   "Quan ly tep" "Chon anh nen"  "Anh nen ke tiep" )
declare -a lenh=(  "kitty"      "flatpak run com.brave.Browser" "nautilus"    "$W pick"       "$W next"         )
declare -a phim=(  "<Super>Return" "<Super>b"                   "<Super>e"    "<Super><Shift>w" "<Super><Control>w" )

# Ten key la custom0..custom4. Truoc 2026-11-29 la hypr0..hypr4 (tu thoi dung
# Hyprland); doi ten khi go Hyprland. Day chi la ten key trong dconf, khong
# anh huong gi den phim tat -- nhung neu may nao con bo key hypr* cu thi phai
# xoa bang tay: dconf reset -f /org/gnome/settings-daemon/plugins/media-keys/custom-keybindings/hypr0/
danh_sach=""
for i in "${!ten[@]}"; do
    p="$root/custom$i/"
    d="org.gnome.settings-daemon.plugins.media-keys.custom-keybinding:$p"
    gsettings set "$d" name    "${ten[$i]}"
    gsettings set "$d" command "${lenh[$i]}"
    gsettings set "$d" binding "${phim[$i]}"
    danh_sach="$danh_sach'$p', "
done
# Ghi đè cả danh sách (không cộng dồn) nên chạy lại script không nhân đôi.
gsettings set $mk custom-keybindings "[${danh_sach%, }]"

echo
echo "Xong phần GNOME. Phần tiling: chạy ./tiling.sh"
