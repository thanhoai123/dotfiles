#!/usr/bin/env bash
# Tao lien ket (symlink) tu repo nay vao thu muc nha. File cu duoc doi ten thanh *.bak.<gio>.
# Chay:  ./install.sh        (chi tao lien ket, KHONG cai phan mem)
set -euo pipefail
DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
STAMP="$(date +%Y%m%d-%H%M%S)"

link() {  # link <nguon trong repo> <dich>
  local src="$1" dst="$2"
  mkdir -p "$(dirname "$dst")"
  if [ -L "$dst" ] && [ "$(readlink "$dst")" = "$src" ]; then
    echo "ok     $dst (da dung)"; return
  fi
  if [ -e "$dst" ] || [ -L "$dst" ]; then
    mv "$dst" "$dst.bak.$STAMP"; echo "backup $dst -> $dst.bak.$STAMP"
  fi
  ln -s "$src" "$dst"; echo "link   $dst -> $src"
}

CFG="${XDG_CONFIG_HOME:-$HOME/.config}"

link "$DIR/nvim"                              "$CFG/nvim"
link "$DIR/tmux/tmux.conf"                    "$HOME/.tmux.conf"
link "$DIR/markdownlint/markdownlint-cli2.yaml" "$HOME/.markdownlint-cli2.yaml"
link "$DIR/kitty"                             "$CFG/kitty"

# Phan chi danh cho Linux. Tren macOS thi bo qua.
if [ "$(uname -s)" = "Linux" ]; then
  # Hyprland: symlink nhu binh thuong (Hyprland doc file config, khac GNOME).
  link "$DIR/hypr"   "$CFG/hypr"
  link "$DIR/waybar" "$CFG/waybar"
  link "$DIR/wofi"   "$CFG/wofi"
  link "$DIR/mako"   "$CFG/mako"

  # Script rieng cho Hyprland. Phai nam trong ~/.local/bin vi cac bind goi
  # bang duong dan tuyet doi; link chu khong copy de sua trong repo la an ngay.
  mkdir -p "$HOME/.local/bin"
  for f in "$DIR"/bin/*; do
    link "$f" "$HOME/.local/bin/$(basename "$f")"
  done

  # Bo go: GNOME dung ibus (khai trong dconf, khong co file de symlink),
  # Hyprland dung fcitx5 (ibus khong implement zwp_input_method_v2 nen duoi
  # Hyprland chi go duoc trong app GTK/Qt). Hai ben doc lap nhau.
  # fcitx5 ghi nguoc lai thu muc nay khi doi cau hinh -> symlink ca thu muc.
  link "$DIR/fcitx5" "$CFG/fcitx5"

  # GNOME khong doc file config: moi thu nam trong dconf. Nen thay vi symlink
  # thi phai CHAY script de nap vao. Chay duoc nhieu lan, khong nhan doi.
  if [ "${XDG_CURRENT_DESKTOP:-}" = "GNOME" ]; then
    echo "run    gnome/keybindings.sh"; "$DIR/gnome/keybindings.sh" >/dev/null
    echo "run    gnome/tiling.sh";      "$DIR/gnome/tiling.sh"      >/dev/null
    echo "run    gnome/toc-do.sh";      "$DIR/gnome/toc-do.sh"      >/dev/null
  else
    echo "skip   cau hinh GNOME (khong o trong phien GNOME)"
  fi
else
  echo "skip   cau hinh GNOME (chi chay tren Linux)"
fi

echo "Xong. Mo nvim lan dau de LazyVim tu cai plugin."
