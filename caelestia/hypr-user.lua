-- ═══════════════════════════════════════════════════════════════
--  hypr-user.lua — phần RIÊNG của máy này trong session Caelestia
-- ═══════════════════════════════════════════════════════════════
--  Được caelestia require ở CUỐI quá trình nạp config, nên mọi thứ ở đây ghi
--  đè được lên nó. File này symlink từ ~/dotfiles/caelestia/hypr-user.lua.
--
--  Giữ lại ba thứ mà caelestia không biết:
--    1. BỘ GÕ tiếng Việt / tiếng Nhật (fcitx5) — kể cả layout bàn phím JIS
--    2. Bố trí hai màn hình (dùng chung bảng với session Hyprland kia)
--    3. Mấy script hypr-* đã thành phản xạ
-- ═══════════════════════════════════════════════════════════════

local HOME = os.getenv("HOME")
local BIN  = HOME .. "/.local/bin/"

-- Để require được module trong repo (monitors.lua). caelestia chỉ thêm
-- ~/.config/caelestia và thư mục config của nó vào package.path.
package.path = package.path .. ";" .. HOME .. "/dotfiles/hypr/?.lua"


-- ── 1. BÀN PHÍM + BỘ GÕ ────────────────────────────────────────
-- Vì sao fcitx5 chứ không phải ibus: Hyprland (wlroots) không tự làm input
-- method, nó chỉ chuyển tiếp zwp_input_method_v2. ibus không implement
-- giao thức đó nên dưới Hyprland có app không bao giờ gõ được.
--
-- CỐ Ý KHÔNG set GTK_IM_MODULE: app GTK3/GTK4 trên Wayland đã nói
-- text-input-v3 trực tiếp với fcitx5 rồi; set biến này chỉ ép chúng
-- quay về đường cũ và hay làm mất chữ.
hl.env("QT_IM_MODULE", "fcitx")   -- app Qt5 chạy qua XWayland
hl.env("XMODIFIERS", "@im=fcitx") -- app XWayland nói chung
hl.env("SDL_IM_MODULE", "fcitx")

-- caelestia đặt QT_QPA_PLATFORMTHEME=qtengine (gói của Arch, Fedora không có)
-- -> Qt sẽ cảnh báo và bỏ qua. Để trống cho Qt dùng mặc định.
hl.env("QT_QPA_PLATFORMTHEME", "")

-- Bàn phím vật lý là JIS. Bộ gõ Việt/Nhật chạy qua fcitx5 và KHÔNG đổi
-- layout xkb: fcitx5/profile đặt "Default Layout=jp" cho cả nhóm.
-- caelestia để kb_layout = "us", phải ghi đè, nếu không mọi dấu nháy/@ lệch.
hl.config({
    input = {
        kb_layout  = "jp",
        kb_variant = "",
        kb_options = "",

        touchpad = {
            tap_to_click         = true,
            drag_lock            = true,
            clickfinger_behavior = true,  -- 2 ngón = chuột phải
        },
    },
})

hl.on("hyprland.start", function()
    hl.exec_cmd("fcitx5 -d --replace")                    -- bộ gõ Việt/Nhật
    hl.exec_cmd("systemctl --user start hyprpolkitagent") -- hộp thoại xin mật khẩu
    -- (caelestia gọi polkit-gnome ở /usr/lib/... — đường dẫn của Arch, Fedora
    --  không có file đó nên lệnh đó im lặng thất bại.)
    hl.exec_cmd(BIN .. "hypr-theme -r")                   -- theme GTK sáng/tối
end)

-- Chuyển thẳng sang một ngôn ngữ, không phải đoán đang ở đâu.
-- Ctrl+Space của fcitx5 vẫn giữ nguyên.
hl.bind("SUPER + ALT + E",     hl.dsp.exec_cmd(BIN .. "hypr-im -s en"))   -- English
hl.bind("SUPER + ALT + V",     hl.dsp.exec_cmd(BIN .. "hypr-im -s vi"))   -- tiếng Việt
hl.bind("SUPER + ALT + J",     hl.dsp.exec_cmd(BIN .. "hypr-im -s ja"))   -- tiếng Nhật
hl.bind("SUPER + ALT + SPACE", hl.dsp.exec_cmd(BIN .. "hypr-im -t"))      -- xoay vòng EN > VI > JA


-- ── 2. MÀN HÌNH ────────────────────────────────────────────────
-- Cùng bảng bố trí với session Hyprland kia, nên `hypr-screen` và
-- SUPER+SHIFT+P chạy y như bên đó. caelestia chỉ khai một rule "auto" chung
-- nên rule cụ thể ở đây thắng.
require("monitors").apply()


-- ── 3. SCRIPT HYPR-* ───────────────────────────────────────────
-- Chỉ giữ những cái caelestia KHÔNG có sẵn. Ảnh chụp màn hình, clipboard,
-- âm lượng, độ sáng... thì dùng của caelestia.
hl.bind("SUPER + SHIFT + P", hl.dsp.exec_cmd(BIN .. "hypr-screen"))                      -- bố trí màn hình
hl.bind("SUPER + TAB",       hl.dsp.exec_cmd(BIN .. "hypr-map -s"))                      -- chọn cửa sổ & nhảy tới
hl.bind("SUPER + SHIFT + M", hl.dsp.exec_cmd("kitty " .. BIN .. "hypr-map -w"))          -- bản đồ cửa sổ, xem liên tục
hl.bind("SUPER + SHIFT + A", hl.dsp.exec_cmd(BIN .. "hypr-audio"))                       -- chọn nguồn phát
hl.bind("SUPER + ALT + A",   hl.dsp.exec_cmd(BIN .. "hypr-audio -t"))                    -- đảo nhanh loa <-> màn hình
hl.bind("SUPER + CTRL + A",  hl.dsp.exec_cmd(BIN .. "hypr-audio -i"))                    -- chọn micro
hl.bind("SUPER + SHIFT + T", hl.dsp.exec_cmd(BIN .. "hypr-theme -t"))                    -- GTK sáng/tối
