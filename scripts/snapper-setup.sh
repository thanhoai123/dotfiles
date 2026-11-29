#!/usr/bin/env bash
# ╔══════════════════════════════════════════════════════════════════════╗
# ║  snapper-setup.sh — dựng snapshot btrfs tự động (Fedora + snapper)   ║
# ╚══════════════════════════════════════════════════════════════════════╝
#   sudo bash ~/dotfiles/scripts/snapper-setup.sh
#
# Chạy lại được nhiều lần.
#
# Vì sao có file này: ngày 2026-11-29 ba script tự viết trong ~/.local/bin bị
# xoá mất. snapper ĐÃ được cài từ tháng 10 nhưng CHƯA BAO GIỜ tạo config, nên
# không có snapshot nào để khôi phục. Cài gói không đủ — phải tạo config và bật
# timer thì mới thật sự có snapshot.
#
# Dựng hai thứ:
#   1. Snapshot theo giờ cho / và /home  (timer snapper-timeline)
#   2. Snapshot pre/post quanh mỗi giao dịch dnf cho /
#
# Lưu ý về dnf: Fedora 45 dùng dnf5, mà `python3-dnf-plugin-snapper` là plugin
# cho dnf4 nên KHÔNG ăn. Đường đúng là `libdnf5-plugin-actions`.
set -euo pipefail

[[ $EUID -eq 0 ]] || { echo "Cần chạy bằng root: sudo bash $0" >&2; exit 1; }
U="${SUDO_USER:-${PKEXEC_UID:+$(id -nu "$PKEXEC_UID")}}"
[[ -n "$U" ]] || { echo "Không xác định được user thường" >&2; exit 1; }

echo "── Kiểm tra btrfs ──"
findmnt -n -t btrfs / >/dev/null || { echo "/ không phải btrfs, dừng" >&2; exit 1; }

echo "── Gói cần có ──"
rpm -q snapper >/dev/null            || dnf install -y snapper
rpm -q libdnf5-plugin-actions >/dev/null || dnf install -y libdnf5-plugin-actions

echo "── Tạo config ──"
snapper list-configs | grep -qw root || snapper -c root create-config /
snapper list-configs | grep -qw home || snapper -c home create-config /home

# ALLOW_USERS + SYNC_ACL để xem/tạo snapshot không cần sudo.
echo "── Chỉnh config root (dựa vào hook dnf là chính) ──"
snapper -c root set-config \
  ALLOW_USERS="$U" SYNC_ACL="yes" \
  TIMELINE_CREATE="yes" \
  TIMELINE_LIMIT_HOURLY="5"  TIMELINE_LIMIT_DAILY="7" \
  TIMELINE_LIMIT_WEEKLY="0"  TIMELINE_LIMIT_MONTHLY="0" \
  TIMELINE_LIMIT_QUARTERLY="0" TIMELINE_LIMIT_YEARLY="0" \
  NUMBER_LIMIT="20" NUMBER_LIMIT_IMPORTANT="8"

echo "── Chỉnh config home (nơi chứa dữ liệu thật, giữ dày hơn) ──"
snapper -c home set-config \
  ALLOW_USERS="$U" SYNC_ACL="yes" \
  TIMELINE_CREATE="yes" \
  TIMELINE_LIMIT_HOURLY="12" TIMELINE_LIMIT_DAILY="14" \
  TIMELINE_LIMIT_WEEKLY="4"  TIMELINE_LIMIT_MONTHLY="2" \
  TIMELINE_LIMIT_QUARTERLY="0" TIMELINE_LIMIT_YEARLY="0" \
  NUMBER_LIMIT="10" NUMBER_LIMIT_IMPORTANT="5"

echo "── Hook dnf5: snapshot pre/post quanh mỗi giao dịch ──"
# Ba dòng dưới lấy từ ví dụ chính thức trong `man 8 libdnf5-actions`, thêm
# `-c root` (tên config) và `-c number` (thuật toán dọn).
# Định dạng: callback:package_filter:direction:options:command
# Dấu cách BÊN TRONG một tham số phải escape bằng \.
install -d -m 0755 /etc/dnf/libdnf5-plugins/actions.d
cat > /etc/dnf/libdnf5-plugins/actions.d/snapper.actions <<'ACT'
pre_transaction::::/usr/bin/sh -c echo\ "tmp.snapper_descr=$(ps\ -o\ command\ --no-headers\ -p\ '${pid}')"
pre_transaction::::/usr/bin/sh -c echo\ "tmp.snapper_pre_number=$(snapper\ -c\ root\ create\ -t\ pre\ -p\ -c\ number\ -d\ '${tmp.snapper_descr}')"
post_transaction::::/usr/bin/sh -c [\ -n\ "${tmp.snapper_pre_number}"\ ]\ &&\ snapper\ -c\ root\ create\ -t\ post\ --pre-number\ "${tmp.snapper_pre_number}"\ -c\ number\ -d\ "${tmp.snapper_descr}"\ ;\ echo\ tmp.snapper_pre_number\ ;\ echo\ tmp.snapper_descr
ACT
chmod 0644 /etc/dnf/libdnf5-plugins/actions.d/snapper.actions

echo "── Bật timer ──"
# Không bật là KHÔNG có snapshot nào tự chụp cả — đây là bước hay bị quên.
systemctl enable --now snapper-timeline.timer snapper-cleanup.timer
systemctl enable --now snapper-boot.timer 2>/dev/null || true

echo
echo "Xong."
snapper list-configs
systemctl list-timers 'snapper*' --no-pager | head -5
