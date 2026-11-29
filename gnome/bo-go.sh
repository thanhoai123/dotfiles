#!/usr/bin/env bash
# ╔══════════════════════════════════════════════════════════════════════╗
# ║  bo-go.sh — GNOME: một layout US duy nhất cho mọi kiểu gõ            ║
# ╚══════════════════════════════════════════════════════════════════════╝
# Chạy lại được nhiều lần. Phần Hyprland đã lo ở hypr/hyprland.lua
# (kb_layout=us) và fcitx5/profile (Default Layout=us) — file này CHỈ cho
# GNOME, vì GNOME không đọc file config: mọi thứ nằm trong dconf.
#
# Vì sao có file này: trên GNOME, layout bàn phím đi THEO input source
# đang chọn, nên có hai chỗ âm thầm kéo về JIS:
#
#   1) Nguồn nhập đầu tiên là ('xkb','jp') — tức layout nền đã là JIS.
#   2) Engine mozc của ibus mặc định khai <layout>jp</layout>, nên mỗi lần
#      chuyển sang tiếng Nhật ibus đổi luôn bàn phím vật lý sang JIS.
#      Sửa ở gnome/mozc-ibus_config.textproto (install.sh symlink vào
#      ~/.config/mozc/), không sửa được bằng gsettings.
#
# Hậu quả của JIS trên bàn phím US: @ [ ] : ; _ ¥ nhảy chỗ so với mặt phím.
#
# Bamboo::Us đã tự khai layout us nên không cần làm gì.
set -euo pipefail

IS=org.gnome.desktop.input-sources

echo "── Nguồn nhập: US + Bamboo + Mozc ──"
# Thứ tự = thứ tự Super+Space cuộn qua. ('xkb','us') là tiếng Anh thuần.
gsettings set $IS sources "[('xkb','us'),('ibus','Bamboo::Us'),('ibus','mozc-jp')]"
# mru-sources là bộ nhớ "vừa dùng gần nhất"; để sót ('xkb','jp') trong đó thì
# GNOME vẫn quay lại JIS. Xoá cho GNOME dựng lại từ sources.
gsettings reset $IS mru-sources
gsettings set $IS xkb-options "@as []"

echo "── Trạng thái bộ gõ dùng chung cho mọi cửa sổ ──"
# Khớp với fcitx5 bên Hyprland (ShareInputState=All): đổi kiểu gõ một lần,
# mọi cửa sổ theo hết, không phải bật lại từng app.
gsettings set $IS per-window false

echo "── Nạp lại cache engine của ibus ──"
# ibus đọc layout của mozc từ XML sinh lúc đăng ký engine, nên sửa
# ibus_config.textproto xong phải ghi lại cache mới có hiệu lực.
if command -v ibus > /dev/null; then
    ibus write-cache > /dev/null 2>&1 || true
    ibus restart        > /dev/null 2>&1 || echo "   (ibus chưa chạy — sẽ áp dụng ở phiên GNOME sau)"
fi

echo
echo "── Kiểm tra ──"
printf '   sources     : %s\n' "$(gsettings get $IS sources)"
printf '   per-window  : %s\n' "$(gsettings get $IS per-window)"
printf '   layout mozc : %s\n' \
    "$(/usr/libexec/ibus-engine-mozc --xml 2>/dev/null | grep -oE '<layout>[^<]*' | sed 's|<layout>||')"
echo
echo "Xong. Đăng xuất GNOME rồi vào lại để ibus nạp engine với layout mới."
