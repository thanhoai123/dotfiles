#!/usr/bin/env bash
# ═══════════════════════════════════════════════════════════════════════
#  Đổi ảnh nền GNOME
#
#    wallpaper.sh next     ảnh kế tiếp                        SUPER+CTRL+W
#    wallpaper.sh prev     ảnh trước đó
#    wallpaper.sh random   ảnh ngẫu nhiên
#    wallpaper.sh set <ảnh>
#    wallpaper.sh pick     mở trang Giao diện của Cài đặt      SUPER+SHIFT+W
#
#  GNOME nhớ ảnh nền giúp mình (trong dconf), nên script này KHÔNG cần
#  symlink trạng thái như bản hyprpaper cũ. Vị trí hiện tại suy ra bằng cách
#  tìm ảnh đang đặt trong danh sách đã sắp thứ tự.
#
#  Đặt cả 3 khoá: nền sáng, nền tối và màn hình khoá — nếu chỉ đặt một cái
#  thì đổi sang chủ đề tối là ảnh nhảy về cũ.
# ═══════════════════════════════════════════════════════════════════════
set -euo pipefail

DIR="${WALLPAPER_DIR:-$HOME/Pictures/wallpapers}"
BG=org.gnome.desktop.background
LOCK=org.gnome.desktop.screensaver

[[ -d "$DIR" ]] || { echo "Không có thư mục ảnh: $DIR" >&2; exit 1; }

# Danh sách ảnh, sắp thứ tự cho ổn định giữa các lần chạy.
mapfile -t anh < <(find "$DIR" -maxdepth 1 -type f \
    \( -iname '*.jpg' -o -iname '*.jpeg' -o -iname '*.png' \
       -o -iname '*.webp' -o -iname '*.jxl' \) | sort)
(( ${#anh[@]} )) || { echo "Không tìm thấy ảnh nào trong $DIR" >&2; exit 1; }

dat() {  # dat <đường dẫn ảnh>
    local uri="file://$1"
    gsettings set $BG   picture-uri      "$uri"
    gsettings set $BG   picture-uri-dark "$uri"
    gsettings set $LOCK picture-uri      "$uri"
    command -v notify-send >/dev/null && \
        notify-send -i "$1" -t 2000 "Ảnh nền" "$(basename "$1")" || true
}

vi_tri_hien_tai() {  # in ra chỉ số ảnh đang dùng, hoặc -1
    local cur; cur="$(gsettings get $BG picture-uri)"
    cur="${cur#\'file://}"; cur="${cur%\'}"
    local i
    for i in "${!anh[@]}"; do
        [[ "${anh[$i]}" == "$cur" ]] && { echo "$i"; return; }
    done
    echo -1
}

case "${1:-next}" in
    next)
        i=$(vi_tri_hien_tai)
        dat "${anh[$(( (i + 1) % ${#anh[@]} ))]}"
        ;;
    prev)
        i=$(vi_tri_hien_tai)
        (( i < 0 )) && i=0
        dat "${anh[$(( (i - 1 + ${#anh[@]}) % ${#anh[@]} ))]}"
        ;;
    random)
        dat "${anh[$(( RANDOM % ${#anh[@]} ))]}"
        ;;
    set)
        [[ -f "${2:-}" ]] || { echo "Dùng: wallpaper.sh set <ảnh>" >&2; exit 1; }
        dat "$(realpath "$2")"
        ;;
    pick)
        # GNOME có sẵn trang chọn ảnh nền kèm xem trước — dùng luôn, khỏi
        # dựng lại picker như hồi còn wofi.
        gnome-control-center background &
        ;;
    *)
        sed -n '3,12p' "$0" >&2; exit 1
        ;;
esac
