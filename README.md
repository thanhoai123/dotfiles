# dotfiles

Cấu hình cho bộ công cụ làm việc trong terminal: **tmux + Neovim (LazyVim) + lazygit**,
cộng với hai môi trường desktop dùng song song trên Fedora 45: **GNOME** và
**Hyprland**. Chọn cái nào ở màn hình đăng nhập GDM (bánh răng góc dưới phải).

## Có gì trong repo

| Thư mục | Nội dung | Được liên kết tới |
|---|---|---|
| `nvim/` | Cấu hình LazyVim (extras: Python, Markdown) | `~/.config/nvim` |
| `tmux/tmux.conf` | `set -g mouse on`, còn lại là mặc định | `~/.tmux.conf` |
| `markdownlint/` | Tắt các luật markdownlint gây ồn | `~/.markdownlint-cli2.yaml` |
| `kitty/` | Terminal, theme Catppuccin Mocha | `~/.config/kitty` |
| `gnome/` | Phím tắt GNOME + Tiling Shell (chạy script, xem mục dưới) | dconf |
| `hypr/` | Hyprland (`hyprland.lua`) + hyprlock + hypridle + hyprpaper | `~/.config/hypr` |
| `waybar/` | Thanh trạng thái cho Hyprland | `~/.config/waybar` |
| `wofi/` | Launcher cho Hyprland | `~/.config/wofi` |
| `mako/` | Thông báo cho Hyprland | `~/.config/mako` |
| `bin/` | `hypr-map`, `hypr-screen`, `hypr-audio`, `hypr-im`, `hypr-theme` | `~/.local/bin/` |
| `fcitx5/` | Bộ gõ cho Hyprland (unikey + mozc) | `~/.config/fcitx5` |
| `scripts/` | `wallpaper.sh` (đổi ảnh nền), `snapper-setup.sh` (snapshot btrfs) | |
| `docs/` | Hướng dẫn phím tắt và cheat sheet (tiếng Việt) | |

## Dùng

```bash
git clone https://github.com/thanhoai123/dotfiles.git ~/dotfiles
~/dotfiles/install.sh
```

`install.sh` chỉ tạo liên kết (symlink), **không cài phần mềm**. Nếu đã có file cấu hình cũ, nó được đổi tên thành `*.bak.<giờ>` trước khi liên kết.

## Cần cài trước

`git`, `tmux`, `neovim` (bản mới, LazyVim yêu cầu bản gần đây), `lazygit`, `ripgrep`, `fd`, `fzf`, `tree-sitter-cli`, và một Nerd Font ở máy bạn ngồi (để icon hiển thị).

- macOS: `brew install neovim git lazygit ripgrep fd fzf tmux tree-sitter-cli`
- Ubuntu/Debian: `apt` thường cho bản Neovim cũ; nên tải bản Neovim chính thức từ trang phát hành của họ. Kiểm tra bằng `nvim --version`.

Phần tmux/Neovim được kiểm tra trên macOS (Apple Silicon). Phần GNOME chỉ dành cho Linux
và được viết riêng cho Fedora 45 trên Surface Laptop 4 (AMD) — xem mục dưới.

## GNOME (chỉ Linux)

GNOME **không đọc file cấu hình** — mọi thiết lập nằm trong dconf, nên không
symlink được như `nvim/`. Thay vào đó `install.sh` **chạy script** khi thấy đang ở
trong phiên GNOME:

```bash
~/dotfiles/gnome/keybindings.sh   # phím tắt
~/dotfiles/gnome/tiling.sh        # chia màn hình (Tiling Shell)
~/dotfiles/gnome/toc-do.sh        # rút ngắn hoạt ảnh, bớt blur cho nhẹ GPU
```

Chạy lại bao nhiêu lần cũng được, không nhân đôi.

Chia màn hình dùng extension **Tiling Shell 18**, không phải Forge: Forge 89 chỉ
khai hỗ trợ GNOME tới 49/50, còn máy này GNOME 51 — chi tiết trong
[`docs/huong-dan-gnome.md`](docs/huong-dan-gnome.md).

### Phím tắt

| Phím | Việc |
|---|---|
| `SUPER + Return` | Terminal |
| `SUPER` (bấm lẻ) | Tìm & mở ứng dụng |
| `SUPER + B` / `E` | Brave / Nautilus |
| `SUPER + Tab` | Danh sách cửa sổ, chọn rồi nhảy tới |
| `SUPER + W` | Đóng cửa sổ |
| `SUPER + F` / `V` / `J` | Toàn màn hình / bỏ xếp / đổi layout |
| `SUPER + ←↑↓→` | Chuyển focus theo hướng |
| `SUPER + SHIFT + ←↑↓→` | Dời cửa sổ |
| `SUPER + CTRL + ←↑↓→` | Nới cửa sổ sang ô kế |
| `SUPER + 1..9` | Chuyển workspace |
| `SUPER + SHIFT + 1..9` | Ném cửa sổ sang workspace |
| `SUPER + SHIFT + ALT + ←↑↓→` | Ném cửa sổ sang màn hình khác |
| `SUPER + L` / `SHIFT + E` | Khoá máy / đăng xuất |
| `SUPER + S` | Bảng điều khiển nhanh (âm lượng, chọn loa) |
| `SUPER + C` | Lịch sử clipboard |
| `Print` / `SHIFT + Print` | Chụp vùng chọn / cả màn |
| `SUPER + SHIFT + W` / `CTRL + W` | Chọn ảnh nền / ảnh kế tiếp |
| `SUPER + SPACE` | Xoay vòng bộ gõ jp / Bamboo / mozc |

Bảng đầy đủ kèm lý do từng lựa chọn:
[`docs/huong-dan-gnome.md`](docs/huong-dan-gnome.md).

### Chỗ cần sửa nếu dùng trên máy khác

- `gnome/keybindings.sh` — ghi cứng `kitty`, `flatpak run com.brave.Browser`,
  `nautilus`. Đổi theo app bạn dùng.
- `scripts/wallpaper.sh` — đọc ảnh ở `~/Pictures/wallpapers` (đổi bằng biến
  `WALLPAPER_DIR`). Ảnh không nằm trong repo.
- Gập nắp: Surface Laptop 4 AMD **bị treo khi s2idle**, nên gập nắp chỉ khoá máy
  chứ không ngủ — `/etc/systemd/logind.conf.d/50-surface-lid.conf` đặt
  `HandleLidSwitch=lock`. File ngoài repo, phải tạo lại bằng tay.
- Bộ gõ: GNOME dùng **ibus** (`ibus-bamboo` + `ibus-mozc`), khai trong
  `org.gnome.desktop.input-sources` — khai trong dconf nên không có file để symlink.
- Một Nerd Font cho terminal. Fedora không đóng gói JetBrainsMono Nerd Font — tải
  từ [ryanoasis/nerd-fonts](https://github.com/ryanoasis/nerd-fonts/releases),
  giải nén vào `~/.local/share/fonts/`, rồi `fc-cache -f`.

## Hyprland (chỉ Linux)

Bộ này từng bị gỡ khi chuyển sang GNOME, **khôi phục ngày 2026-11-29** từ commit
`35cd911`. Giờ chạy song song với GNOME, không thay thế nhau.

`install.sh` symlink `hypr/ waybar/ wofi/ mako/ fcitx5/` và link các script trong
`bin/` vào `~/.local/bin`.

> **Bài học:** ba script `hypr-map` / `hypr-screen` / `hypr-audio` trước đây chỉ
> nằm ở `~/.local/bin`, **không** trong repo — nên lúc gỡ Hyprland là mất sạch,
> phải dựng lại từ transcript. Nay chúng nằm trong `bin/`. Đừng để script ngoài
> repo nữa.

### Phím tắt

Khác GNOME ở chỗ Hyprland tự xếp cửa sổ sẵn (dwindle) và có workspace đặc biệt.
Bảng đầy đủ: [`docs/huong-dan-hyprland.md`](docs/huong-dan-hyprland.md), trong đó
có cả cách cài lại từ đầu (bật COPR + danh sách gói).

Kiểm tra config **trước khi đăng xuất**, nếu không sẽ đăng nhập vào màn hình đen:

```bash
Hyprland --verify-config
```

### Bộ gõ khác GNOME

Hyprland dùng **fcitx5** (unikey + mozc), GNOME dùng **ibus** (bamboo + mozc).
Không phải thích thế: ibus không implement `zwp_input_method_v2` nên dưới
Hyprland chỉ gõ được trong app GTK/Qt, còn kitty và app Flatpak thì không. Hai
bên độc lập, cài cùng lúc không đụng nhau.

## Snapshot btrfs (chỉ Linux)

```bash
sudo bash ~/dotfiles/scripts/snapper-setup.sh
```

Chụp snapshot theo giờ cho `/` và `/home`, cộng với snapshot pre/post quanh mỗi
giao dịch `dnf`. Lỡ xoá file thì `cp` lại từ `/home/.snapshots/<N>/snapshot/`.

> **Bài học:** snapper đã cài từ tháng 10 nhưng **chưa bao giờ tạo config**, nên
> lúc cần khôi phục thì không có snapshot nào. Cài gói là chưa đủ — phải tạo
> config **và** bật `snapper-timeline.timer`.

Lưu ý snapshot nằm trên cùng ổ đĩa nên **không thay thế bản sao lưu**: nó chống
xoá nhầm và cập nhật hỏng, không chống hỏng ổ cứng.

Chi tiết: [`docs/huong-dan-snapper.md`](docs/huong-dan-snapper.md).

## Ghi chú

- `lazy-lock.json` ghim phiên bản plugin; chạy `:Lazy restore` trong Neovim nếu muốn đúng phiên bản đã khóa.
- Phím Ctrl+mũi tên bị macOS chiếm, nên đổi cỡ ô trong Neovim dùng `<Space> w>` `w<` `w+` `w-` `w=`.
