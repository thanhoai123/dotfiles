-- ═══════════════════════════════════════════════════════════════
--  hypr-vars.lua — ghi đè biến của caelestia  (session Hyprland (Caelestia))
-- ═══════════════════════════════════════════════════════════════
--  File này được symlink vào ~/.config/caelestia/hypr-vars.lua. Upstream KHÔNG
--  bao giờ ghi lên nó, nên mọi chỉnh của mình để ở đây chứ không sửa file trong
--  ~/.config/hypr-caelestia (sửa ở đó là lần cập nhật sau mất sạch).
--
--  Danh sách biến đầy đủ + giá trị mặc định: ~/.config/hypr-caelestia/variables.lua
-- ═══════════════════════════════════════════════════════════════
return {
    -- ── Ứng dụng ──
    -- Mặc định của caelestia là foot/firefox/codium/thunar/pwvucontrol — máy này
    -- không có cái nào trong số đó. Dùng đúng thứ đang cài:
    terminal      = "kitty",
    browser       = "flatpak run com.brave.Browser",
    editor        = "kitty nvim",
    fileExplorer  = "nautilus",
    audioSettings = "pavucontrol",  -- hypr-audio -a cũng gọi cái này

    -- ── Con trỏ ──
    -- sweet-cursors là bộ của Arch, máy này không có -> con trỏ sẽ về mặc định
    -- và lệch size. Bibata là bộ đang dùng ở cả GNOME và session Hyprland kia.
    cursorTheme = "Bibata-Modern-Classic",
    cursorSize  = 24,

    -- ── Phím: nhường hai tổ hợp cho BỘ GÕ ──
    -- SUPER+ALT+SPACE của caelestia là "cửa sổ nổi", nhưng ở máy này nó là
    -- xoay vòng EN > VI > JA (hypr-im -t) và đã thành phản xạ; SUPER+ALT+V là
    -- "xoá mục clipboard" nhưng ở đây là chuyển sang tiếng Việt.
    -- Hai phím thay thế dưới đây đã kiểm là caelestia chưa dùng.
    kbToggleWindowFloating = "SUPER + SHIFT + Space",
    kbClipboardDel         = "SUPER + ALT + Delete",
}
