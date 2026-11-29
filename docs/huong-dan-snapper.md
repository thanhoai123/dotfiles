# Snapshot btrfs với snapper

Dựng ngày **2026-11-29**, sau khi ba script tự viết trong `~/.local/bin` bị xoá
mất mà **không có snapshot nào để khôi phục** — snapper đã cài từ tháng 10 nhưng
chưa bao giờ tạo config. Cài gói là chưa đủ: phải tạo config **và** bật timer.

Dựng lại từ đầu: `sudo bash ~/dotfiles/scripts/snapper-setup.sh`

## Đang có gì

| Config | Subvolume | Snapshot theo giờ | Snapshot quanh dnf |
|---|---|---|---|
| `root` | `/` | 5 giờ gần nhất, 7 ngày | ✓ pre/post mỗi giao dịch |
| `home` | `/home` | 12 giờ gần nhất, 14 ngày, 4 tuần, 2 tháng | — |

`home` giữ dày hơn vì đó là nơi chứa dữ liệu thật. `root` thưa hơn vì phần lớn
thay đổi của `/` đến từ dnf, mà cái đó đã có snapshot pre/post riêng.

Timer: `snapper-timeline.timer` (chụp, mỗi giờ), `snapper-cleanup.timer` (dọn
bản cũ, mỗi giờ), `snapper-boot.timer` (chụp lúc khởi động).

Có `ALLOW_USERS` + `SYNC_ACL=yes` nên **xem và tạo snapshot không cần sudo**.

## Dùng hàng ngày

```bash
snapper -c home list            # xem các snapshot của /home
snapper -c root list            # của /
snapper -c home create -d "truoc khi nghich X" -c number   # chụp tay
```

### Lỡ xoá mất file

Snapshot là thư mục chỉ-đọc, cứ `cp` ra là xong — không cần lệnh đặc biệt:

```bash
snapper -c home list                       # tìm số snapshot còn file
ls /home/.snapshots/<N>/snapshot/thanhoai123/duong/dan/file
cp /home/.snapshots/<N>/snapshot/thanhoai123/duong/dan/file ~/duong/dan/
```

### Xem một snapshot đã đổi những gì

```bash
snapper -c root status 2..3      # 2 và 3 là cặp pre/post của một lệnh dnf
snapper -c root diff  2..3 /etc/foo.conf
```

### Hoàn tác một lần cập nhật dnf

```bash
snapper -c root list             # tìm cặp pre/post, ví dụ 2 và 3
snapper -c root undochange 2..3  # trả các file về như lúc trước giao dịch
```

> `undochange` trả lại **file**, không gỡ gói khỏi cơ sở dữ liệu rpm. Với một
> bản cập nhật hỏng thì nên `dnf downgrade <gói>` trước; `undochange` để dành cho
> trường hợp file cấu hình trong `/etc` bị thay mà muốn lấy lại.

## Những chỗ cần biết

**Không phải bản sao lưu.** Snapshot nằm trên **cùng ổ đĩa**. Hỏng ổ, mất máy,
xoá nhầm cả phân vùng thì mất hết. Nó chống xoá nhầm và cập nhật hỏng, không
chống hỏng phần cứng. Dữ liệu quan trọng vẫn phải đẩy lên git / ổ ngoài.

**Tốn ít chỗ, nhưng không miễn phí.** btrfs chỉ lưu phần khác biệt, nhưng file
lớn hay đổi (máy ảo, `node_modules`, `~/.cache`) sẽ làm snapshot phình. Xem bằng:

```bash
sudo btrfs filesystem usage /
snapper -c home list --columns number,date,used-space
```

**dnf5 chứ không phải dnf4.** Fedora 45 dùng dnf5, nên `python3-dnf-plugin-snapper`
(plugin của dnf4) **không chạy**. Hook nằm ở
`/etc/dnf/libdnf5-plugins/actions.d/snapper.actions`, định dạng tả trong
`man 8 libdnf5-actions`.

**Chưa có rollback lúc khởi động.** Bố trí btrfs của Fedora khác openSUSE nên
`snapper rollback` không dùng thẳng được, và chưa cài `grub-btrfs` để chọn
snapshot ở màn hình GRUB. Hiện tại là khôi phục ở mức file và `undochange` —
đủ cho hầu hết trường hợp. Muốn rollback cả hệ thống thì phải dựng thêm.
