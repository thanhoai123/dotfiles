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
  # Ban phim la JIS, nhung engine cua ibus khai layout rieng va keo nguoc ve
  # US moi lan doi kieu go. Hai file duoi ghim ca hai engine ve jp.
  # Chi symlink 1 file cho mozc: thu muc mozc con chua database nhi phan.
  link "$DIR/gnome/mozc-ibus_config.textproto" "$CFG/mozc/ibus_config.textproto"
  link "$DIR/gnome/ibus-component" "$CFG/ibus-component"
  link "$DIR/gnome/environment.d-10-ibus-component-path.conf" \
       "$CFG/environment.d/10-ibus-component-path.conf"

  # GNOME khong doc file config: moi thu nam trong dconf. Nen thay vi symlink
  # thi phai CHAY script de nap vao. Chay duoc nhieu lan, khong nhan doi.
  if [ "${XDG_CURRENT_DESKTOP:-}" = "GNOME" ]; then
    echo "run    gnome/keybindings.sh"; "$DIR/gnome/keybindings.sh" >/dev/null
    echo "run    gnome/tiling.sh";      "$DIR/gnome/tiling.sh"      >/dev/null
    echo "run    gnome/toc-do.sh";      "$DIR/gnome/toc-do.sh"      >/dev/null
    echo "run    gnome/bo-go.sh";       "$DIR/gnome/bo-go.sh"       >/dev/null
  else
    echo "skip   cau hinh GNOME (khong o trong phien GNOME)"
  fi
else
  echo "skip   cau hinh GNOME (chi chay tren Linux)"
fi

echo "Xong. Mo nvim lan dau de LazyVim tu cai plugin."
