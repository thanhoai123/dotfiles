# dotfiles

Cấu hình cho bộ công cụ làm việc trong terminal: **tmux + Neovim (LazyVim) + lazygit**.

## Có gì trong repo

| Thư mục | Nội dung | Được liên kết tới |
|---|---|---|
| `nvim/` | Cấu hình LazyVim (extras: Python, Markdown) | `~/.config/nvim` |
| `tmux/tmux.conf` | `set -g mouse on`, còn lại là mặc định | `~/.tmux.conf` |
| `markdownlint/` | Tắt các luật markdownlint gây ồn | `~/.markdownlint-cli2.yaml` |
| `alacritty/` | Terminal, theme Catppuccin Mocha | `~/.config/alacritty` |
| `gnome/` | Phím tắt GNOME + Tiling Shell (chạy script, xem mục dưới) | dconf |
| `fcitx5/` | Bộ gõ tiếng Việt (unikey) + tiếng Nhật (mozc) — máy này không dùng | `~/.config/fcitx5` |
| `scripts/` | `wallpaper.sh` (đổi ảnh nền) | |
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

- `gnome/keybindings.sh` — ghi cứng `alacritty`, `flatpak run com.brave.Browser`,
  `nautilus`. Đổi theo app bạn dùng.
- `scripts/wallpaper.sh` — đọc ảnh ở `~/Pictures/wallpapers` (đổi bằng biến
  `WALLPAPER_DIR`). Ảnh không nằm trong repo.
- Gập nắp: Surface Laptop 4 AMD **bị treo khi s2idle**, nên gập nắp chỉ khoá máy
  chứ không ngủ — `/etc/systemd/logind.conf.d/50-surface-lid.conf` đặt
  `HandleLidSwitch=lock`. File ngoài repo, phải tạo lại bằng tay.
- Bộ gõ: GNOME dùng **ibus** (`ibus-bamboo` + `ibus-mozc`), khai trong
  `org.gnome.desktop.input-sources`. Thư mục `fcitx5/` giữ lại cho máy khác.
- Một Nerd Font cho terminal. Fedora không đóng gói JetBrainsMono Nerd Font — tải
  từ [ryanoasis/nerd-fonts](https://github.com/ryanoasis/nerd-fonts/releases),
  giải nén vào `~/.local/share/fonts/`, rồi `fc-cache -f`.

## Ghi chú

- `lazy-lock.json` ghim phiên bản plugin; chạy `:Lazy restore` trong Neovim nếu muốn đúng phiên bản đã khóa.
- Phím Ctrl+mũi tên bị macOS chiếm, nên đổi cỡ ô trong Neovim dùng `<Space> w>` `w<` `w+` `w-` `w=`.
