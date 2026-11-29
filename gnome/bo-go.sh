#!/usr/bin/env bash
# ╔══════════════════════════════════════════════════════════════════════╗
# ║  bo-go.sh — GNOME: một layout JIS duy nhất cho mọi kiểu gõ           ║
# ╚══════════════════════════════════════════════════════════════════════╝
# Chạy lại được nhiều lần. Phía Hyprland đã lo ở hypr/hyprland.lua
# (kb_layout=jp) và fcitx5 (Default Layout=jp, IM keyboard-jp) — file này
# CHỈ cho GNOME, vì GNOME không đọc file config: mọi thứ trong dconf.
#
# Bàn phím vật lý là JIS. Trên GNOME, layout đi THEO input source đang
# chọn, nên có ba chỗ âm thầm kéo về US; cả ba phải khớp jp:
#
#   1) Nguồn nhập nền: ('xkb','jp')              -> gsettings, ở dưới
#   2) Engine mozc:    ibus khai <layout>        -> gnome/mozc-ibus_config.textproto
#   3) Engine Bamboo:  khai cứng layout us       -> gnome/ibus-component/bamboo.xml
#                                                   + environment.d (IBUS_COMPONENT_PATH)
#
# (2) và (3) không sửa được bằng gsettings, và GNOME bỏ qua tuỳ chọn
# "use-system-keyboard-layout" của ibus — gnome-shell không tham chiếu khoá
# đó, nên đừng mất thời gian với nó.
#
# Hậu quả nếu lệch: trên bàn phím JIS thì @ [ ] : ; ^ \ ¥ nhảy chỗ so với
# mặt phím ngay khi đổi kiểu gõ.
set -euo pipefail

IS=org.gnome.desktop.input-sources

echo "── Nguồn nhập: JIS + Bamboo + Mozc ──"
# Thứ tự = thứ tự Super+Space cuộn qua. ('xkb','jp') là tiếng Nhật/Anh thuần.
gsettings set $IS sources "[('xkb','jp'),('ibus','Bamboo::Us'),('ibus','mozc-jp')]"
# mru-sources là bộ nhớ "vừa dùng gần nhất"; để sót nguồn cũ trong đó thì
# GNOME vẫn quay lại layout cũ. Xoá cho GNOME dựng lại từ sources.
gsettings reset $IS mru-sources
gsettings set $IS xkb-options "@as []"

echo "── Trạng thái bộ gõ dùng chung cho mọi cửa sổ ──"
# Khớp với fcitx5 bên Hyprland (ShareInputState=All): đổi kiểu gõ một lần,
# mọi cửa sổ theo hết, không phải bật lại từng app.
gsettings set $IS per-window false

echo "── Nạp lại cache engine của ibus ──"
# ibus đọc layout của engine từ cache dựng lúc đăng ký, nên sửa component
# hay ibus_config.textproto xong phải ghi lại cache mới có hiệu lực.
# Truyền thẳng IBUS_COMPONENT_PATH vì phiên đang chạy có thể chưa có biến
# này (environment.d chỉ áp dụng cho phiên đăng nhập sau).
ICP="$HOME/.config/ibus-component:/usr/local/share/ibus/component:/usr/share/ibus/component"
if command -v ibus > /dev/null; then
    IBUS_COMPONENT_PATH="$ICP" ibus write-cache > /dev/null 2>&1 || true
    IBUS_COMPONENT_PATH="$ICP" ibus restart      > /dev/null 2>&1 \
        || echo "   (ibus chưa chạy — sẽ áp dụng ở phiên GNOME sau)"
fi

echo
echo "── Kiểm tra ──"
printf '   sources      : %s\n' "$(gsettings get $IS sources)"
printf '   per-window   : %s\n' "$(gsettings get $IS per-window)"
printf '   layout mozc  : %s\n' \
    "$(/usr/libexec/ibus-engine-mozc --xml 2>/dev/null | grep -oE '<layout>[^<]*' | sed 's|<layout>||')"
printf '   layout bamboo: %s\n' \
    "$(grep -oE '<layout>[^<]*' "$HOME/.config/ibus-component/bamboo.xml" 2>/dev/null | sed 's|<layout>||')"
echo
echo "Đăng xuất GNOME rồi vào lại để ibus nạp engine với layout mới."
