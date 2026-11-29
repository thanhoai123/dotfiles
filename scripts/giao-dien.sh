#!/usr/bin/env bash
# giao-dien.sh — GIỮ LẠI CHO QUEN TAY. Việc thật nằm ở bin/hypr-theme.
#
# Trước đây file này bật cứng theme tối WhiteSur. Từ khi có hypr-theme thì mọi
# lớp giao diện (gsettings, GTK3, css GTK4, waybar, wofi, kitty, mako, viền
# Hyprland) do một script đó lo, và đổi được cả sáng lẫn tối.
#
#   hypr-theme sang | toi | -t | -s      ← dùng cái này
#
# Chạy file này = áp lại preset đang dùng.
set -euo pipefail
DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
echo "giao-dien.sh giờ chỉ gọi hypr-theme (đổi sáng/tối: hypr-theme -t)"
exec "$DIR/bin/hypr-theme" -r
