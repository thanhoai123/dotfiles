-- ═══════════════════════════════════════════════════════════════
--  Hyprland — Surface Laptop 4 AMD / Fedora 45
--  Phong cách Omarchy (Catppuccin Mocha)
--  Tài liệu: https://wiki.hypr.land/
--
--  ⚠ Hyprland 0.57 CHỈ đọc hyprland.lua, KHÔNG đọc hyprland.conf nữa.
--    File hyprland.conf.bak là bản cũ, giữ lại để tham khảo thôi.
-- ═══════════════════════════════════════════════════════════════

-- ── MÀN HÌNH ───────────────────────────────────────────────────
-- Bố trí màn hình KHÔNG cố định trong file này. Tên bố trí đang dùng được
-- đọc từ ~/.config/hypr/monitor-preset, đổi bằng:
--   • SUPER + SHIFT + P   -> hiện menu chọn
--   • hypr-screen tren|phai|trai|chi-ngoai|chi-laptop|guong
--   • hypr-screen         -> cũng hiện menu
-- Sau khi đổi, script ghi file rồi gọi `hyprctl reload`, config này đọc lại.
--
-- CÁCH HYPRLAND XẾP MÀN HÌNH: mọi màn nằm trên MỘT mặt phẳng toạ độ logic
-- (toạ độ sau khi chia scale). Chuột đi từ màn này sang màn kia chỉ khi hai
-- mép thực sự chạm nhau trên mặt phẳng đó. Vậy nên để chuột đi "tự nhiên",
-- việc duy nhất cần làm là đặt `position` sao cho khớp bàn làm việc thật.
--
--   eDP-1 (laptop) : 2256x1504 ÷ scale 1.6 = 1410 x 940 logic
--   DP-2  (Xiaomi) : 3440x1440 ÷ scale 1   = 3440 x 1440 logic
--
-- Bố trí "tren" (màn 34" kê cao phía sau, laptop ở dưới, canh giữa):
--        x=0                                          x=3440
--   y=0  ┌──────────────────────────────────────────────┐
--        │              DP-2  3440x1440                 │
-- y=1440 └───────────────┬──────────────┬───────────────┘
--                        │ eDP-1 1410x940│  ← chuột đi LÊN là qua màn 34"
-- y=2380                 └──────────────┘
--                      x=1015        x=2425
--   x = (3440 - 1410) / 2 = 1015  (canh giữa)   y = 1440 (ngay dưới DP-2)

local HOME = os.getenv("HOME")

-- GDM khởi động Hyprland với PATH chỉ có /usr/local/bin:/usr/bin, nên các
-- script tự viết trong ~/.local/bin KHÔNG được tìm thấy khi gọi bằng tên.
-- Dùng BIN .. "<tên script>" cho chắc, và cũng vá PATH ở khối môi trường.
local BIN = HOME .. "/.local/bin/"

-- Thông số 2 màn. Đổi scale ở đây thì mọi bố trí dưới tự tính lại vị trí.
local LAPTOP      = "eDP-1"
local LAPTOP_MODE = "2256x1504@60"
local LAPTOP_SCL  = 1.6
local LAPTOP_W    = 2256 / LAPTOP_SCL   -- 1410 logic
local LAPTOP_H    = 1504 / LAPTOP_SCL   --  940 logic

-- Khớp theo description nên cắm cổng nào (DP-2 / HDMI-A-1...) cũng đúng
local EXT      = "desc:Xiaomi Corporation Mi monitor"
local EXT_MODE = "3440x1440@60"
local EXT_SCL  = 1
local EXT_W    = 3440 / EXT_SCL
local EXT_H    = 1440 / EXT_SCL

local function pos(x, y) return string.format("%dx%d", math.floor(x), math.floor(y)) end

-- Mỗi bố trí trả về danh sách spec màn hình, áp dụng theo thứ tự.
local LAYOUTS = {
    -- Màn ngoài ở TRÊN / SAU laptop, canh giữa ngang
    ["tren"] = {
        nhan = 'Màn 34" ở TRÊN laptop (canh giữa)',
        { output = EXT,    mode = EXT_MODE,    scale = EXT_SCL,    position = pos(0, 0) },
        { output = LAPTOP, mode = LAPTOP_MODE, scale = LAPTOP_SCL,
          position = pos((EXT_W - LAPTOP_W) / 2, EXT_H) },
    },

    -- Màn ngoài bên PHẢI laptop, canh giữa dọc
    ["phai"] = {
        nhan = 'Màn 34" bên PHẢI laptop (canh giữa)',
        { output = LAPTOP, mode = LAPTOP_MODE, scale = LAPTOP_SCL,
          position = pos(0, (EXT_H - LAPTOP_H) / 2) },
        { output = EXT,    mode = EXT_MODE,    scale = EXT_SCL, position = pos(LAPTOP_W, 0) },
    },

    -- Màn ngoài bên TRÁI laptop, canh giữa dọc
    ["trai"] = {
        nhan = 'Màn 34" bên TRÁI laptop (canh giữa)',
        { output = EXT,    mode = EXT_MODE,    scale = EXT_SCL, position = pos(0, 0) },
        { output = LAPTOP, mode = LAPTOP_MODE, scale = LAPTOP_SCL,
          position = pos(EXT_W, (EXT_H - LAPTOP_H) / 2) },
    },

    -- Chỉ dùng màn ngoài (gập laptop lại vẫn chạy)
    ["chi-ngoai"] = {
        nhan = 'CHỈ màn 34" (tắt màn laptop)',
        { output = EXT,    mode = EXT_MODE, scale = EXT_SCL, position = pos(0, 0) },
        { output = LAPTOP, disabled = true },
    },

    -- Chỉ dùng màn laptop (rút cáp / tắt màn ngoài)
    ["chi-laptop"] = {
        nhan = "CHỈ màn laptop (tắt màn ngoài)",
        { output = LAPTOP, mode = LAPTOP_MODE, scale = LAPTOP_SCL, position = pos(0, 0) },
        { output = EXT,    disabled = true },
    },

    -- Soi gương: màn ngoài chiếu lại y nội dung màn laptop (để trình chiếu)
    ["guong"] = {
        nhan = "SOI GƯƠNG màn laptop lên màn 34\"",
        { output = LAPTOP, mode = LAPTOP_MODE, scale = LAPTOP_SCL, position = pos(0, 0) },
        { output = EXT,    mode = EXT_MODE,    scale = EXT_SCL,
          position = pos(0, 0), mirror = LAPTOP },
    },
}

local MAC_DINH = "tren"

local function doc_preset()
    local f = io.open(HOME .. "/.config/hypr/monitor-preset", "r")
    if not f then return MAC_DINH end
    local ten = f:read("*l") or ""
    f:close()
    ten = ten:gsub("%s+", "")
    if LAYOUTS[ten] then return ten end
    return MAC_DINH
end

local PRESET = doc_preset()
for _, spec in ipairs(LAYOUTS[PRESET]) do
    hl.monitor(spec)
end

-- Màn lạ khác cắm vào: Hyprland tự xếp, không phá bố trí trên
hl.monitor({ output = "", mode = "preferred", position = "auto", scale = 1 })


-- ── GIAO DIỆN SÁNG / TỐI ───────────────────────────────────────
-- Cùng cách làm như bố trí màn hình: tên preset nằm ở ~/.config/hypr/theme-preset,
-- đổi bằng SUPER + SHIFT + T (hoặc `hypr-theme sang|toi`), script ghi file rồi
-- gọi `hyprctl reload` để file này đọc lại. Ở đây CHỈ có màu viền cửa sổ; màu
-- của waybar/wofi/kitty/mako/GTK do hypr-theme lo, xem bin/hypr-theme.
local function doc_theme()
    local f = io.open(HOME .. "/.config/hypr/theme-preset", "r")
    if not f then return "toi" end
    local ten = (f:read("*l") or ""):gsub("%s+", "")
    f:close()
    if ten == "sang" then return "sang" end
    return "toi"
end

local THEME = doc_theme()

-- Viền cửa sổ phải đổi theo: gradient tím-xanh của Mocha đặt trên nền sáng thì
-- gần như không thấy, còn viền xám đậm của bản tối thì nhìn như bẩn.
local VIEN = {
    toi = {
        active   = { colors = { "rgba(cba6f7ee)", "rgba(89b4faee)" }, angle = 45 },  -- Mocha: mauve -> blue
        inactive = "rgba(45475aaa)",
        shadow   = "rgba(11111baa)",
    },
    sang = {
        active   = { colors = { "rgba(1e66f5ee)", "rgba(7287fdee)" }, angle = 45 },  -- Latte: blue -> lavender
        inactive = "rgba(bcc0ccaa)",
        shadow   = "rgba(9ca0b055)",
    },
}


-- ── BIẾN MÔI TRƯỜNG ────────────────────────────────────────────
-- PATH: thêm ~/.local/bin và ~/bin (GDM không source ~/.bash_profile)
hl.env("PATH", HOME .. "/.local/bin:" .. HOME .. "/bin:/usr/local/bin:/usr/bin")

hl.env("XCURSOR_SIZE", "24")
hl.env("HYPRCURSOR_SIZE", "24")
hl.env("XDG_CURRENT_DESKTOP", "Hyprland")
hl.env("XDG_SESSION_TYPE", "wayland")
hl.env("XDG_SESSION_DESKTOP", "Hyprland")
hl.env("QT_QPA_PLATFORM", "wayland;xcb")
hl.env("QT_WAYLAND_DISABLE_WINDOWDECORATION", "1")
hl.env("MOZ_ENABLE_WAYLAND", "1")
hl.env("ELECTRON_OZONE_PLATFORM_HINT", "auto")

-- AMD Renoir / Vega — tăng tốc giải mã video
hl.env("LIBVA_DRIVER_NAME", "radeonsi")

-- ── FLATPAK ────────────────────────────────────────────────────
-- /etc/profile.d/flatpak.sh set biến này, nhưng GDM khởi động Hyprland
-- không chắc source nó -> Brave / VS Code / Obsidian sẽ biến mất khỏi
-- launcher. Khai báo tay cho chắc.
hl.env("XDG_DATA_DIRS",
    "/home/thanhoai123/.local/share/flatpak/exports/share:" ..
    "/var/lib/flatpak/exports/share:/usr/local/share:/usr/share")

-- ── GÕ TIẾNG VIỆT / NHẬT (fcitx5) ──────────────────────────────
-- Vì sao fcitx5 chứ không phải ibus: Hyprland (wlroots) không tự làm
-- input-method server như mutter/GNOME, và ibus KHÔNG implement
-- zwp_input_method_v2. Hệ quả: ibus chỉ đến được app GTK/Qt/XWayland,
-- còn alacritty, kitty và các app Flatpak (Brave/VS Code/Obsidian) thì
-- không bao giờ gõ được. fcitx5 implement input-method-v2 native.
--
-- CỐ Ý KHÔNG set GTK_IM_MODULE: app GTK3/GTK4 trên Wayland đã nói
-- text-input-v3 trực tiếp với fcitx5 rồi; set biến này chỉ ép chúng
-- đi đường X11 cũ và dễ sinh lỗi preedit trên GTK4.
hl.env("QT_IM_MODULE", "fcitx")   -- app Qt5 chạy qua XWayland
hl.env("XMODIFIERS", "@im=fcitx") -- app XWayland noi chung
hl.env("SDL_IM_MODULE", "fcitx")


-- ── KHỞI ĐỘNG CÙNG PHIÊN ───────────────────────────────────────
hl.on("hyprland.start", function()
    hl.exec_cmd("fcitx5 -d --replace")                    -- bộ gõ Việt/Nhật
    hl.exec_cmd("systemctl --user start hyprpolkitagent") -- hộp thoại xin mật khẩu
    hl.exec_cmd("waybar")                                 -- thanh trạng thái
    hl.exec_cmd("mako")                                   -- thông báo
    -- wallpaper.sh init tạo symlink ảnh đang chọn; phải xong TRƯỚC khi
    -- hyprpaper đọc config, nên gộp một lệnh — exec_cmd không bảo đảm thứ tự.
    hl.exec_cmd("bash -c '~/dotfiles/scripts/wallpaper.sh init; hyprpaper'")  -- ảnh nền
    hl.exec_cmd("hypridle")                               -- tự khoá / tắt màn
    hl.exec_cmd("nm-applet --indicator")                  -- wifi ở khay
    hl.exec_cmd("blueman-applet")                         -- bluetooth ở khay
    hl.exec_cmd("/usr/libexec/gsd-xsettings")             -- đồng bộ theme GTK
    -- Áp lại preset sáng/tối: mako KHÔNG nhớ gì qua các lần chạy, và gsettings
    -- có thể bị phiên GNOME đổi mất. -r là không gọi hyprctl reload (config
    -- vừa nạp xong rồi, reload ở đây là nạp hai lần vô ích).
    hl.exec_cmd(BIN .. "hypr-theme -r")
    hl.exec_cmd("wl-paste --watch cliphist store")        -- lịch sử clipboard
end)


-- ── NHẬP LIỆU ──────────────────────────────────────────────────
hl.config({
    input = {
        -- Mot layout duy nhat cho moi ngon ngu: ban phim vat ly la JIS (jp).
        -- Bo go tieng Viet/Nhat chay qua fcitx5 va KHONG doi layout xkb:
        -- fcitx5/profile dat "Default Layout=jp" cho ca nhom.
        kb_layout    = "jp",
        kb_variant   = "",
        kb_options   = "",
        follow_mouse = 1,
        sensitivity  = 0,

        touchpad = {
            natural_scroll       = true,
            tap_to_click         = true,
            drag_lock            = true,
            disable_while_typing = true,
            clickfinger_behavior = true,  -- 2 ngón = chuột phải
            scroll_factor        = 0.5,   -- touchpad Surface nhạy, giảm lại
        },
    },
})

-- ── CỬ CHỈ TRACKPAD ────────────────────────────────────────────
-- (0.57 bỏ gestures:workspace_swipe, thay bằng hl.gesture)
-- direction chỉ nhận CẢ TRỤC: horizontal/horiz, vertical, swipe,
-- pinch, pinchin/zoomin, pinchout/zoomout. Không tách được lên/xuống
-- riêng, nên mỗi (fingers, direction) chỉ gán được 1 action.

-- Cảm giác quẹt (touchpad Surface nhạy nên rút ngắn khoảng quẹt)
hl.config({
    gestures = {
        workspace_swipe_distance   = 200,
        workspace_swipe_create_new = false,  -- đừng sinh workspace rỗng khi quẹt quá
        workspace_swipe_forever    = true,   -- quẹt tiếp không cần nhấc tay
    },
})

-- 3 ngón ngang: đổi workspace
hl.gesture({
    fingers   = 3,
    direction = "horizontal",
    action    = "workspace",
})

-- 4 ngón dọc: toggle fullscreen cửa sổ đang focus
hl.gesture({
    fingers   = 4,
    direction = "vertical",
    action    = "fullscreen",
})

-- 4 ngón ngang: mở/đóng special workspace (scratchpad)
hl.gesture({
    fingers        = 4,
    direction      = "horizontal",
    action         = "special",
    workspace_name = "magic",
})

-- SUPER + 2 ngón quẹt: di chuyển cửa sổ floating
hl.gesture({
    fingers   = 2,
    direction = "swipe",
    mods      = "SUPER",
    action    = "move",
})

-- SUPER + 2 ngón pinch: resize cửa sổ floating
hl.gesture({
    fingers   = 2,
    direction = "pinch",
    mods      = "SUPER",
    action    = "resize",
})


-- ── GIAO DIỆN ──────────────────────────────────────────────────
hl.config({
    general = {
        gaps_in     = 4,
        gaps_out    = 8,
        border_size = 2,

        -- Màu theo preset sáng/tối (bảng VIEN ở phần GIAO DIỆN SÁNG / TỐI trên)
        col = {
            active_border   = VIEN[THEME].active,
            inactive_border = VIEN[THEME].inactive,
        },

        resize_on_border = true,
        allow_tearing    = false,
        layout           = "dwindle",
    },

    decoration = {
        rounding         = 10,
        active_opacity   = 1.0,
        inactive_opacity = 1.0,

        blur = {
            enabled           = true,
            size              = 6,
            passes            = 2,
            new_optimizations = true,
            ignore_opacity    = true,
        },

        shadow = {
            enabled      = true,
            range        = 12,
            render_power = 3,
            color        = VIEN[THEME].shadow,
        },
    },

    animations = {
        enabled = true,
    },

    dwindle = {
        preserve_split = true,
        -- Lưu ý: 0.57 bỏ dwindle:pseudotile. Pseudotile giờ chỉ là
        -- phím tắt từng cửa sổ (SUPER+P bên dưới).
    },

    misc = {
        disable_hyprland_logo   = true,
        disable_splash_rendering = true,
        force_default_wallpaper = 0,
        vrr                     = 0,
        -- ⚠ QUAN TRỌNG: luôn để true. Nếu false thì khi màn hình đã tắt
        -- (dpms off) bấm phím / lắc chuột KHÔNG bật lại được, màn đen y
        -- như máy đã tắt -> dễ bấm nút nguồn làm mất việc đang làm.
        key_press_enables_dpms  = true,
        mouse_move_enables_dpms = true,
    },

    debug = {
        vfr = true,  -- tiết kiệm pin — quan trọng trên laptop (0.57: chuyển từ misc sang debug)
    },
})

-- ── HOẠT ẢNH ───────────────────────────────────────────────────
hl.curve("omarchy", { type = "bezier", points = { { 0.05, 0.9 }, { 0.1, 1.05 } } })
hl.curve("quick",   { type = "bezier", points = { { 0.15, 0 },   { 0.1, 1 } } })

hl.animation({ leaf = "windows",    enabled = true, speed = 4, bezier = "omarchy", style = "slide" })
hl.animation({ leaf = "windowsOut", enabled = true, speed = 3, bezier = "quick",   style = "popin 80%" })
hl.animation({ leaf = "border",     enabled = true, speed = 6, bezier = "default" })
hl.animation({ leaf = "fade",       enabled = true, speed = 4, bezier = "default" })
hl.animation({ leaf = "workspaces", enabled = true, speed = 4, bezier = "omarchy", style = "slidevert" })


-- ── BIẾN TẮT ───────────────────────────────────────────────────
local mod      = "SUPER"
local terminal = "kitty"   -- alacritty đã gỡ 2026-11-29; GNOME cũng dùng kitty
local browser  = "flatpak run com.brave.Browser"   -- Brave bản flatpak
local files    = "nautilus"
local menu     = "wofi --show drun"


-- ── PHÍM TẮT: ỨNG DỤNG ─────────────────────────────────────────
hl.bind(mod .. " + Return", hl.dsp.exec_cmd(terminal))
hl.bind(mod .. " + B",      hl.dsp.exec_cmd(browser))
hl.bind(mod .. " + E",      hl.dsp.exec_cmd(files))
hl.bind(mod .. " + SPACE",  hl.dsp.exec_cmd(menu))
hl.bind(mod .. " + W",      hl.dsp.window.close())
hl.bind(mod .. " + V",      hl.dsp.window.float({ action = "toggle" }))
hl.bind(mod .. " + F",      hl.dsp.window.fullscreen())
hl.bind(mod .. " + P",      hl.dsp.window.pseudo())
hl.bind(mod .. " + J",      hl.dsp.layout("togglesplit"))
hl.bind(mod .. " + L",      hl.dsp.exec_cmd("loginctl lock-session"))
hl.bind(mod .. " + SHIFT + E", hl.dsp.exit())

-- Lịch sử clipboard
hl.bind(mod .. " + C", hl.dsp.exec_cmd("cliphist list | wofi --dmenu | cliphist decode | wl-copy"))

-- Ảnh nền: thả ảnh vào ~/Pictures/wallpapers/ là dùng được ngay.
-- Lựa chọn được nhớ qua các lần đăng nhập (xem scripts/wallpaper.sh).
local wallpaper = "~/dotfiles/scripts/wallpaper.sh"
hl.bind(mod .. " + SHIFT + W", hl.dsp.exec_cmd(wallpaper .. " pick"))   -- chọn, có xem trước
hl.bind(mod .. " + CTRL + W",  hl.dsp.exec_cmd(wallpaper .. " next"))   -- ảnh kế tiếp


-- ── ĐỔI NGÔN NGỮ (fcitx5) ──────────────────────────────────────
-- KHÔNG bind phím ở đây nữa. fcitx5 là input-method server thật, nó nhận
-- phím qua giao thức Wayland nên phím tắt của chính nó hoạt động:
--   CTRL + SPACE          -> bật/tắt bộ gõ (Anh <-> bộ gõ đang dùng)
--   SUPER + SHIFT + SPACE -> xoay vòng us / unikey / mozc
--   CTRL + SHIFT + SPACE  -> xoay vòng ngược
-- Nếu Hyprland bind CTRL+SPACE thì nó sẽ cướp phím trước fcitx5 ->
-- bộ gõ không bao giờ nhận được. Cấu hình ở ~/.config/fcitx5/config.
-- Đổi kiểu gõ Telex/VNI: ~/.config/fcitx5/conf/unikey.conf hoặc fcitx5-configtool


-- ── PHÍM TẮT: CHỤP ẢNH ─────────────────────────────────────────
hl.bind("Print",               hl.dsp.exec_cmd("hyprshot -m region --clipboard-only"))
hl.bind("SHIFT + Print",       hl.dsp.exec_cmd("hyprshot -m output --clipboard-only"))
hl.bind(mod .. " + Print",     hl.dsp.exec_cmd("hyprshot -m region -o ~/Pictures"))
hl.bind(mod .. " + X",         hl.dsp.exec_cmd("hyprpicker -a"))  -- lấy mã màu


-- ── PHÍM TẮT: DI CHUYỂN ────────────────────────────────────────
hl.bind(mod .. " + left",  hl.dsp.focus({ direction = "left" }))
hl.bind(mod .. " + right", hl.dsp.focus({ direction = "right" }))
hl.bind(mod .. " + up",    hl.dsp.focus({ direction = "up" }))
hl.bind(mod .. " + down",  hl.dsp.focus({ direction = "down" }))

hl.bind(mod .. " + SHIFT + left",  hl.dsp.window.move({ direction = "left" }))
hl.bind(mod .. " + SHIFT + right", hl.dsp.window.move({ direction = "right" }))
hl.bind(mod .. " + SHIFT + up",    hl.dsp.window.move({ direction = "up" }))
hl.bind(mod .. " + SHIFT + down",  hl.dsp.window.move({ direction = "down" }))


-- ── PHÍM TẮT: WORKSPACE ────────────────────────────────────────
for i = 1, 9 do
    hl.bind(mod .. " + " .. i,           hl.dsp.focus({ workspace = i }))
    hl.bind(mod .. " + SHIFT + " .. i,   hl.dsp.window.move({ workspace = i }))
end

hl.bind(mod .. " + S",         hl.dsp.workspace.toggle_special("magic"))
hl.bind(mod .. " + SHIFT + S", hl.dsp.window.move({ workspace = "special:magic" }))
hl.bind(mod .. " + mouse_down", hl.dsp.focus({ workspace = "e+1" }))
hl.bind(mod .. " + mouse_up",   hl.dsp.focus({ workspace = "e-1" }))
hl.bind(mod .. " + mouse:272",  hl.dsp.window.drag(),   { mouse = true })
hl.bind(mod .. " + mouse:273",  hl.dsp.window.resize(), { mouse = true })


-- ── PHÍM TẮT: NHIỀU MÀN HÌNH ───────────────────────────────────
-- Chọn màn hình bằng HƯỚNG HÌNH HỌC, khớp với bố trí thật ở đầu file:
--   "u" = màn ở trên (DP-2 34")   "d" = màn ở dưới (eDP-1 laptop)
--   "l" / "r" = bên trái / phải   (dùng khi xếp cạnh nhau)
-- Cũng có thể chỉ tên cụ thể: hl.dsp.focus({ monitor = "eDP-1" })
-- hoặc tương đối theo thứ tự: { monitor = "+1" } / { monitor = "-1" }

-- SUPER + ALT + mũi tên : chuyển FOCUS sang màn hình theo hướng
hl.bind(mod .. " + ALT + up",    hl.dsp.focus({ monitor = "u" }))
hl.bind(mod .. " + ALT + down",  hl.dsp.focus({ monitor = "d" }))
hl.bind(mod .. " + ALT + left",  hl.dsp.focus({ monitor = "l" }))
hl.bind(mod .. " + ALT + right", hl.dsp.focus({ monitor = "r" }))

-- SUPER + SHIFT + ALT + mũi tên : NÉM CỬA SỔ đang focus sang màn hình đó
hl.bind(mod .. " + SHIFT + ALT + up",    hl.dsp.window.move({ monitor = "u" }))
hl.bind(mod .. " + SHIFT + ALT + down",  hl.dsp.window.move({ monitor = "d" }))
hl.bind(mod .. " + SHIFT + ALT + left",  hl.dsp.window.move({ monitor = "l" }))
hl.bind(mod .. " + SHIFT + ALT + right", hl.dsp.window.move({ monitor = "r" }))

-- SUPER + CTRL + ALT + mũi tên : KÉO CẢ WORKSPACE sang màn hình đó
hl.bind(mod .. " + CTRL + ALT + up",    hl.dsp.workspace.move({ monitor = "u" }))
hl.bind(mod .. " + CTRL + ALT + down",  hl.dsp.workspace.move({ monitor = "d" }))
hl.bind(mod .. " + CTRL + ALT + left",  hl.dsp.workspace.move({ monitor = "l" }))
hl.bind(mod .. " + CTRL + ALT + right", hl.dsp.workspace.move({ monitor = "r" }))

-- Cách gõ nhanh một tay: dấu phẩy / dấu chấm = màn trước / màn sau
hl.bind(mod .. " + comma",          hl.dsp.focus({ monitor = "-1" }))
hl.bind(mod .. " + period",         hl.dsp.focus({ monitor = "+1" }))
hl.bind(mod .. " + SHIFT + comma",  hl.dsp.window.move({ monitor = "-1" }))
hl.bind(mod .. " + SHIFT + period", hl.dsp.window.move({ monitor = "+1" }))
hl.bind(mod .. " + CTRL + comma",   hl.dsp.workspace.move({ monitor = "-1" }))
hl.bind(mod .. " + CTRL + period",  hl.dsp.workspace.move({ monitor = "+1" }))

-- Đổi BỐ TRÍ màn hình (trên / phải / trái / chỉ một màn / soi gương)
hl.bind(mod .. " + SHIFT + P", hl.dsp.exec_cmd(BIN .. "hypr-screen"))

-- Đổi GIAO DIỆN sáng / tối (~/.local/bin/hypr-theme)
hl.bind(mod .. " + SHIFT + T", hl.dsp.exec_cmd(BIN .. "hypr-theme -t"))

-- Bản đồ cửa sổ: app nào đang ở màn hình / workspace nào (~/.local/bin/hypr-map)
hl.bind(mod .. " + TAB",        hl.dsp.exec_cmd(BIN .. "hypr-map -s"))        -- chọn & nhảy tới
hl.bind(mod .. " + SHIFT + M",  hl.dsp.exec_cmd("kitty " .. BIN .. "hypr-map -w"))  -- xem liên tục


-- ── PHÍM CHỨC NĂNG SURFACE ─────────────────────────────────────
-- Surface Laptop 4 cần Fn+F1..F3 cho âm lượng; mã phím chuẩn vẫn nhận
hl.bind("XF86AudioRaiseVolume",  hl.dsp.exec_cmd("wpctl set-volume -l 1.5 @DEFAULT_AUDIO_SINK@ 5%+"), { locked = true, repeating = true })
hl.bind("XF86AudioLowerVolume",  hl.dsp.exec_cmd("wpctl set-volume @DEFAULT_AUDIO_SINK@ 5%-"),        { locked = true, repeating = true })
hl.bind("XF86AudioMute",         hl.dsp.exec_cmd("wpctl set-mute @DEFAULT_AUDIO_SINK@ toggle"),       { locked = true })
hl.bind("XF86AudioMicMute",      hl.dsp.exec_cmd("wpctl set-mute @DEFAULT_AUDIO_SOURCE@ toggle"),     { locked = true })

-- ── CHỌN NGUỒN PHÁT / MICRO (~/.local/bin/hypr-audio) ──────────
-- Mỗi màn hình HDMI/DP mang theo một "sink" riêng; PipeWire KHÔNG tự chuyển
-- sang khi cắm màn. Dùng các phím dưới để chuyển, có kéo theo app đang phát.
hl.bind(mod .. " + SHIFT + A", hl.dsp.exec_cmd(BIN .. "hypr-audio"))      -- menu nguồn phát
hl.bind(mod .. " + ALT + A",   hl.dsp.exec_cmd(BIN .. "hypr-audio -t"))   -- đảo nhanh loa <-> màn hình
hl.bind(mod .. " + CTRL + A",  hl.dsp.exec_cmd(BIN .. "hypr-audio -i"))   -- menu micro

-- ── BỘ GÕ (~/.local/bin/hypr-im) ───────────────────────────────
-- Chuyển thẳng sang một ngôn ngữ, không phải đoán đang ở đâu. Ctrl+Space của fcitx5 giữ nguyên.
hl.bind(mod .. " + ALT + E",     hl.dsp.exec_cmd(BIN .. "hypr-im -s en"))   -- English
hl.bind(mod .. " + ALT + V",     hl.dsp.exec_cmd(BIN .. "hypr-im -s vi"))   -- tiếng Việt
hl.bind(mod .. " + ALT + J",     hl.dsp.exec_cmd(BIN .. "hypr-im -s ja"))   -- tiếng Nhật
hl.bind(mod .. " + ALT + SPACE", hl.dsp.exec_cmd(BIN .. "hypr-im -t"))      -- xoay vòng EN > VI > JA
hl.bind("XF86MonBrightnessUp",   hl.dsp.exec_cmd("brightnessctl set 10%+"),                           { locked = true, repeating = true })
hl.bind("XF86MonBrightnessDown", hl.dsp.exec_cmd("brightnessctl set 10%-"),                           { locked = true, repeating = true })

hl.bind("XF86AudioNext",  hl.dsp.exec_cmd("playerctl next"),       { locked = true })
hl.bind("XF86AudioPause", hl.dsp.exec_cmd("playerctl play-pause"), { locked = true })
hl.bind("XF86AudioPlay",  hl.dsp.exec_cmd("playerctl play-pause"), { locked = true })
hl.bind("XF86AudioPrev",  hl.dsp.exec_cmd("playerctl previous"),   { locked = true })


-- ── QUY TẮC CỬA SỔ ─────────────────────────────────────────────
hl.window_rule({
    name  = "suppress-maximize",
    match = { class = ".*" },
    suppress_event = "maximize",
})

-- Sửa lỗi kéo-thả của XWayland
hl.window_rule({
    name  = "fix-xwayland-drags",
    match = {
        class      = "^$",
        title      = "^$",
        xwayland   = true,
        float      = true,
        fullscreen = false,
        pin        = false,
    },
    no_focus = true,
})

hl.window_rule({
    name  = "float-settings-apps",
    match = { class = "^(pavucontrol|blueman-manager|nm-connection-editor)$" },
    float = true,
})

hl.window_rule({
    name  = "float-nautilus-properties",
    match = { class = "^(org.gnome.Nautilus)$", title = "^(.*Properties)$" },
    float = true,
})

hl.window_rule({
    name  = "pip",
    match = { title = "^(Picture-in-Picture)$" },
    float = true,
    pin   = true,
})

-- Bảng gợi ý / bảng chọn của fcitx5 không được tô viền
hl.window_rule({
    name        = "fcitx5-no-border",
    match       = { class = "^(fcitx5?)$" },
    border_size = 0,
})


-- ── LƯU Ý QUAN TRỌNG (lỗi gập nắp Surface) ─────────────────────
-- Gập nắp được logind xử lý ở /etc/systemd/logind.conf.d/50-surface-lid.conf
--   HandleLidSwitch=lock  -> chỉ KHOÁ, không ngủ (tránh lỗi treo s2idle AMD)
-- Vì vậy KHÔNG thêm `suspend` vào hypridle.conf. Xem file đó để biết thêm.
