#!/usr/bin/env bash
# ╔══════════════════════════════════════════════════════════════════════╗
# ║  toc-do.sh — làm GNOME phản hồi nhanh gần bằng Hyprland              ║
# ╚══════════════════════════════════════════════════════════════════════╝
# Chạy lại được nhiều lần.
#
# Hai thứ quyết định cảm giác "nhanh", đo trên chính máy này:
#
# 1) ĐỘ DÀI HOẠT ẢNH. Mắt đánh giá nhanh/chậm gần như hoàn toàn theo cái này,
#    không theo FPS. GNOME mặc định 250-400ms cho Overview và đổi workspace;
#    cấu hình Hyprland cũ để ~100ms. Just Perfection có sẵn hệ số nhân, bảng
#    hệ số nằm trong lib/Manager.js của nó:
#       0 = tắt hẳn     1 = mặc định (x1.0)
#       2 = x0.01       3 = x0.2      4 = x0.6     5 = x0.8
#       6 = x1.3        7 = x1.6      8 = x2.8
#    Chọn 3 (x0.2): còn đủ chuyển cảnh để không mất phương hướng khi đổi
#    workspace, nhưng ngắn tới mức coi như tức thì.
#
# 2) BLUR. Blur My Shell làm mờ nền Overview = một lượt blur TOÀN MÀN HÌNH mỗi
#    lần bấm SUPER. Máy này GPU tích hợp (Ryzen 5 Renoir) kéo 3440x1440 cộng
#    2256x1504, nên đó là việc thật chứ không nhẹ. Tắt blur ở Overview và popup
#    (hai chỗ nặng và hay bấm nhất), giữ ở panel và dock vì chúng mờ sẵn một
#    lần rồi đứng yên, không tốn gì thêm.
#
# Phần KHÔNG sửa được: GNOME Shell viết bằng JavaScript (GJS) nên có dừng gom
# rác, còn Hyprland là C++ chạy thẳng. Khoảng cách đó thu hẹp chứ không xoá.
set -euo pipefail

JP="$HOME/.local/share/gnome-shell/extensions/just-perfection-desktop@just-perfection/schemas"
BMS="$HOME/.local/share/gnome-shell/extensions/blur-my-shell@aunetx/schemas"

echo "── Hoạt ảnh: x0.2 ──"
if [[ -d "$JP" ]]; then
    gsettings set org.gnome.desktop.interface enable-animations true
    gsettings --schemadir "$JP" set org.gnome.shell.extensions.just-perfection animation 3
else
    echo "   (bỏ qua: chưa cài Just Perfection)"
fi

echo "── Tắt blur ở Overview và popup ──"
if [[ -d "$BMS" ]]; then
    B=org.gnome.shell.extensions.blur-my-shell
    gsettings --schemadir "$BMS" set $B.overview  blur false
    gsettings --schemadir "$BMS" set $B.popup     blur false
    gsettings --schemadir "$BMS" set $B.appfolder blur false   # nằm trong Overview
    # Giữ nguyên: panel, dash-to-dock, lockscreen, screenshot.
else
    echo "   (bỏ qua: chưa cài Blur My Shell)"
fi

echo
echo "Xong. Có hiệu lực ngay, không cần đăng xuất."
