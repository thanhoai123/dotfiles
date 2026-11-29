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

  # GTK3 settings.ini KHONG symlink nua: hypr-theme SINH file do tu
  # theme/settings.ini.in moi lan doi sang/toi (xem buoc "hypr-theme -r" duoi).

  # Script rieng cho Hyprland. Phai nam trong ~/.local/bin vi cac bind goi
  # bang duong dan tuyet doi; link chu khong copy de sua trong repo la an ngay.
  mkdir -p "$HOME/.local/bin"
  for f in "$DIR"/bin/*; do
    link "$f" "$HOME/.local/bin/$(basename "$f")"
  done

  # Drop-in cho unit systemd user. Hien co 1 cai: xoa trang thai failed con
  # sot tu phien truoc (portal/hyprpolkitagent chet luc logout) truoc khi
  # fumon quet, neu khong thi moi lan login bi bao "Failed unit detected".
  for d in "$DIR"/systemd/user/*.service.d; do
    link "$d" "$CFG/systemd/user/$(basename "$d")"
  done

  # Giao dien sang/toi. Chay cho CA hai phien: gsettings dung chung, con css
  # gtk4 thi libadwaita doc bat ke dang o GNOME hay Hyprland. Buoc nay cung tao
  # cac symlink mau.css / mau.conf ma waybar, wofi, kitty, mako doc -> phai
  # chay sau khi symlink cac thu muc config o tren.
  echo "run    bin/hypr-theme -r"; "$DIR/bin/hypr-theme" -r > /dev/null

  # Session Hyprland (Caelestia) — chi phan RIENG cua minh. Ban than config
  # cua caelestia nam o ~/.config/hypr-caelestia va do
  # scripts/caelestia-setup.sh dung (khong symlink tu repo: do la code
  # upstream, moi lan cap nhat lai copy + va lai).
  if [ -d "$CFG/hypr-caelestia" ]; then
    link "$DIR/caelestia/hypr-vars.lua" "$CFG/caelestia/hypr-vars.lua"
    link "$DIR/caelestia/hypr-user.lua" "$CFG/caelestia/hypr-user.lua"
  else
    echo "skip   caelestia (chua cai — chay scripts/caelestia-setup.sh)"
  fi

  # Bo go: GNOME dung ibus (khai trong dconf, khong co file de symlink),
  # Hyprland dung fcitx5 (ibus khong implement zwp_input_method_v2 nen duoi
  # Hyprland chi go duoc trong app GTK/Qt). Hai ben doc lap nhau.
  # fcitx5 ghi nguoc lai thu muc nay khi doi cau hinh -> symlink ca thu muc.
  link "$DIR/fcitx5" "$CFG/fcitx5"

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
