#!/usr/bin/env bash
# ╔══════════════════════════════════════════════════════════════════════╗
# ║  tiling.sh — Tiling Shell cấu hình theo cảm giác Hyprland            ║
# ╚══════════════════════════════════════════════════════════════════════╝
# Chạy lại được nhiều lần.
#
# Vì sao Tiling Shell mà không phải Forge: Forge 89 (cả upstream lẫn gói
# Fedora) chỉ khai hỗ trợ GNOME tới 49/50. Máy này GNOME 51 -> extension bị
# coi là lỗi thời và tắt; ép bật thì có nguy cơ sập GNOME Shell, mà trên
# Wayland sập shell là mất cả session. Tiling Shell 18 khai rõ hỗ trợ 51 và
# có đủ thứ cần: tự xếp cửa sổ, focus theo hướng, nới cửa sổ.
#
# Đối chiếu với Hyprland:
#   SUPER + mũi tên         focus theo hướng      (hl focus direction)
#   SUPER + SHIFT + mũi tên dời cửa sổ            (hl window.move direction)
#   SUPER + CTRL  + mũi tên nới cửa sổ sang ô kế  (thay cho resize bằng chuột)
#   SUPER + V               bỏ xếp 1 cửa sổ       (hl float toggle)
#   SUPER + J               đổi layout            (hl togglesplit)
set -euo pipefail

S="$HOME/.local/share/gnome-shell/extensions/tilingshell@ferrarodomenico.com/schemas"
TS=org.gnome.shell.extensions.tilingshell
g() { gsettings --schemadir "$S" set $TS "$@"; }

if [[ ! -d "$S" ]]; then
    echo "Không thấy Tiling Shell. Cài ở https://extensions.gnome.org/extension/7065/tiling-shell/" >&2
    exit 1
fi

echo "── Tự xếp cửa sổ (giống dwindle của Hyprland) ──"
# Mặc định Tiling Shell chỉ xếp khi mình kéo cửa sổ. Bật cái này thì cửa sổ
# mới tự chèn vào ô trống, không cần làm gì — đây là điểm giống Hyprland nhất.
g enable-autotiling true
g enable-tiling-system true
g enable-move-keybindings true
g enable-snap-assist true

echo "── Focus theo hướng ──"
# Để false thì focus nhảy được cả sang cửa sổ chưa xếp và sang màn hình khác
# (GNOME không có lệnh "focus sang màn bên", nên dựa vào cái này thay thế).
g enable-directional-focus-tiled-only false
g enable-wraparound-focus true
g focus-window-left  "['<Super>Left']"
g focus-window-right "['<Super>Right']"
g focus-window-up    "['<Super>Up']"
g focus-window-down  "['<Super>Down']"
# Super+Tab để nguyên cho app switcher của GNOME: nó đúng là cái thay
# `hypr-map -s` bên Hyprland (hiện danh sách cửa sổ, chọn rồi nhảy tới).
g focus-window-next  "['']"
g focus-window-prev  "['']"

echo "── Dời cửa sổ ──"
g move-window-left   "['<Super><Shift>Left']"
g move-window-right  "['<Super><Shift>Right']"
g move-window-up     "['<Super><Shift>Up']"
g move-window-down   "['<Super><Shift>Down']"
g move-window-center "['<Super><Shift>c']"

echo "── Nới cửa sổ (thay resize bằng chuột của Hyprland) ──"
g span-window-left  "['<Super><Control>Left']"
g span-window-right "['<Super><Control>Right']"
g span-window-up    "['<Super><Control>Up']"
g span-window-down  "['<Super><Control>Down']"
g span-window-all-tiles "['<Super><Control>Return']"

echo "── Bỏ xếp / đổi layout ──"
g untile-window     "['<Super>v']"    # Hyprland: SUPER+V cửa sổ nổi
g untile-all-windows "['<Super><Shift>v']"
g cycle-layouts     "['<Super>j']"    # Hyprland: SUPER+J togglesplit
g cycle-layouts-backward "['<Super><Shift>j']"

echo "── Khe hở giữa cửa sổ, cho giống bộ cũ ──"
g inner-gaps 8
g outer-gaps 4

echo "── Bật extension ──"
gnome-extensions enable tilingshell@ferrarodomenico.com

echo
echo "Xong. Phím tiling đã vào. Không cần đăng xuất."
