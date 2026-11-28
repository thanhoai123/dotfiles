-- ═══════════════════════════════════════════════════════════════
--  Hyprland — Surface Laptop 4 AMD / Fedora 45
--  Phong cách Omarchy (Catppuccin Mocha)
--  Tài liệu: https://wiki.hypr.land/
--
--  ⚠ Hyprland 0.57 CHỈ đọc hyprland.lua, KHÔNG đọc hyprland.conf nữa.
--    File hyprland.conf.bak là bản cũ, giữ lại để tham khảo thôi.
-- ═══════════════════════════════════════════════════════════════

-- ── MÀN HÌNH ───────────────────────────────────────────────────
-- Surface Laptop 4 13.5" = 2256x1504 (3:2, ~201 PPI)
-- scale 1.6 -> 1410x940 logic (cả 2 chiều chia hết, Hyprland không cảnh báo)
-- Muốn chữ TO hơn: đổi 1.6 thành 1.5 (Hyprland sẽ tự làm tròn nhẹ)
-- Muốn chữ NHỎ hơn: đổi thành 1.333333
hl.monitor({
    output   = "eDP-1",
    mode     = "2256x1504@60",
    position = "0x0",
    scale    = 1.6,
})

-- Màn ngoài cắm vào tự nhận, đặt bên phải
hl.monitor({
    output   = "",
    mode     = "preferred",
    position = "auto",
    scale    = 1,
})


-- ── BIẾN MÔI TRƯỜNG ────────────────────────────────────────────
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
    hl.exec_cmd("wl-paste --watch cliphist store")        -- lịch sử clipboard
end)


-- ── NHẬP LIỆU ──────────────────────────────────────────────────
hl.config({
    input = {
        kb_layout    = "us",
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

-- Quẹt 3 ngón đổi workspace
-- (0.57 bỏ gestures:workspace_swipe, thay bằng hl.gesture)
hl.gesture({
    fingers   = 3,
    direction = "horizontal",
    action    = "workspace",
})


-- ── GIAO DIỆN ──────────────────────────────────────────────────
hl.config({
    general = {
        gaps_in     = 4,
        gaps_out    = 8,
        border_size = 2,

        -- Catppuccin Mocha: mauve -> blue
        col = {
            active_border   = { colors = { "rgba(cba6f7ee)", "rgba(89b4faee)" }, angle = 45 },
            inactive_border = "rgba(45475aaa)",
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
            color        = "rgba(11111baa)",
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
local terminal = "alacritty"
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


-- ── PHÍM CHỨC NĂNG SURFACE ─────────────────────────────────────
-- Surface Laptop 4 cần Fn+F1..F3 cho âm lượng; mã phím chuẩn vẫn nhận
hl.bind("XF86AudioRaiseVolume",  hl.dsp.exec_cmd("wpctl set-volume -l 1.5 @DEFAULT_AUDIO_SINK@ 5%+"), { locked = true, repeating = true })
hl.bind("XF86AudioLowerVolume",  hl.dsp.exec_cmd("wpctl set-volume @DEFAULT_AUDIO_SINK@ 5%-"),        { locked = true, repeating = true })
hl.bind("XF86AudioMute",         hl.dsp.exec_cmd("wpctl set-mute @DEFAULT_AUDIO_SINK@ toggle"),       { locked = true })
hl.bind("XF86AudioMicMute",      hl.dsp.exec_cmd("wpctl set-mute @DEFAULT_AUDIO_SOURCE@ toggle"),     { locked = true })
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
