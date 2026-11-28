#!/usr/bin/env bash
# ═══════════════════════════════════════════════════════════════════════
#  Đổi ảnh nền Hyprland (hyprpaper 0.8+)
#
#    wallpaper.sh pick     chọn ảnh bằng wofi, có xem trước   SUPER+SHIFT+W
#    wallpaper.sh next     ảnh kế tiếp                        SUPER+CTRL+W
#    wallpaper.sh prev     ảnh trước đó
#    wallpaper.sh random   ảnh ngẫu nhiên
#    wallpaper.sh set <ảnh>
#    wallpaper.sh init     dùng lúc khởi động, trước khi chạy hyprpaper
#
#  Ảnh đang dùng được nhớ bằng symlink ~/.local/state/hyprpaper/current —
#  hyprpaper.conf trỏ vào symlink đó, nên đăng nhập lại vẫn đúng ảnh.
#  Lệnh IPC của hyprpaper KHÔNG ghi vào config, tự nó không nhớ gì cả.
# ═══════════════════════════════════════════════════════════════════════
set -euo pipefail

DIR="${WALLPAPER_DIR:-$HOME/Pictures/wallpapers}"
STATE_DIR="$HOME/.local/state/hyprpaper"
LINK="$STATE_DIR/current"

msg() { command -v notify-send >/dev/null 2>&1 && notify-send -a "Ảnh nền" -t 2500 "$1" "${2:-}" || true; }

list() {
  find -L "$DIR" -maxdepth 2 -type f \
    \( -iname '*.jpg' -o -iname '*.jpeg' -o -iname '*.png' \
       -o -iname '*.webp' -o -iname '*.bmp' \) 2>/dev/null | LC_ALL=C sort
}

current() { readlink -f "$LINK" 2>/dev/null || true; }

apply() {
  local img; img="$(readlink -f "$1" 2>/dev/null || true)"
  [ -n "$img" ] && [ -f "$img" ] || { msg "Không mở được ảnh" "${1:-}"; exit 1; }
  mkdir -p "$STATE_DIR"
  ln -sfn "$img" "$LINK"
  # Gửi ĐƯỜNG DẪN THẬT, không gửi symlink: hyprpaper nhận diện ảnh theo đường
  # dẫn, đưa đi đưa lại cùng một symlink thì nó tưởng ảnh không đổi.
  hyprctl hyprpaper wallpaper ",$img" >/dev/null 2>&1 || true
  msg "$(basename "$img")"
}

step() {
  local dir="$1" cur i=-1 n
  mapfile -t all < <(list)
  [ "${#all[@]}" -gt 0 ] || { msg "Thư mục ảnh trống" "$DIR"; exit 1; }
  cur="$(current)"
  for n in "${!all[@]}"; do [ "${all[$n]}" = "$cur" ] && { i=$n; break; }; done
  apply "${all[$(( (i + dir + ${#all[@]}) % ${#all[@]} ))]}"
}

pick() {
  local sel f entries=""
  mapfile -t all < <(list)
  [ "${#all[@]}" -gt 0 ] || { msg "Thư mục ảnh trống" "$DIR"; exit 1; }
  for f in "${all[@]}"; do entries+="img:$f:text:$(basename "$f")"$'\n'; done
  sel="$(printf '%s' "$entries" | wofi --dmenu --allow-images --no-actions \
          --prompt "Ảnh nền" --width 980 --height 660 --columns 3 \
          --define image_size=170 --define dmenu-parse_action=true)" || exit 0
  [ -n "$sel" ] || exit 0
  sel="${sel##*:text:}"   # phòng trường hợp wofi trả về cả escape img:...
  for f in "${all[@]}"; do
    [ "$(basename "$f")" = "$sel" ] && { apply "$f"; return; }
  done
  msg "Không khớp ảnh nào" "$sel"
}

case "${1:-pick}" in
  pick)   pick ;;
  next)   step 1 ;;
  prev)   step -1 ;;
  random) mapfile -t all < <(list)
          [ "${#all[@]}" -gt 0 ] || { msg "Thư mục ảnh trống" "$DIR"; exit 1; }
          apply "${all[$((RANDOM % ${#all[@]}))]}" ;;
  set)    apply "${2:?cần đường dẫn ảnh}" ;;
  init)   # chạy trước hyprpaper: nếu chưa có lựa chọn nào thì lấy ảnh đầu tiên
          if [ ! -f "$LINK" ]; then
            mapfile -t all < <(list)
            [ "${#all[@]}" -gt 0 ] || exit 0
            mkdir -p "$STATE_DIR"; ln -sfn "${all[0]}" "$LINK"
          fi ;;
  list)   list ;;
  *)      sed -n '3,16p' "$0"; exit 1 ;;
esac
