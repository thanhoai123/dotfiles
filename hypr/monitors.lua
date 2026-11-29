-- ═══════════════════════════════════════════════════════════════
--  monitors.lua — bố trí màn hình, DÙNG CHUNG cho hai session Hyprland
-- ═══════════════════════════════════════════════════════════════
--  Tách ra khỏi hyprland.lua để session caelestia dùng lại được cùng một
--  bảng bố trí (hypr-user.lua của nó require file này). Nếu để trong
--  hyprland.lua thì bên caelestia màn 34" bị xếp theo "auto" và hypr-screen
--  không còn chỗ nào đọc bảng LAYOUTS.
--
--  Dùng:
--      local monitors = require("monitors")
--      monitors.apply()
--
--  hypr-screen đọc bảng LAYOUTS trong CHÍNH file này (nó tìm file có chữ
--  LAYOUTS), và ghi tên bố trí đang chọn vào monitor-preset cạnh đó.
-- ═══════════════════════════════════════════════════════════════

local M = {}

local HOME = os.getenv("HOME")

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

M.LAYOUTS  = LAYOUTS
M.MAC_DINH = MAC_DINH
M.preset   = doc_preset

-- Áp bố trí đang chọn. Gọi từ hyprland.lua (session thường) và từ
-- hypr-user.lua (session caelestia).
function M.apply()
    local preset = doc_preset()
    for _, spec in ipairs(LAYOUTS[preset]) do
        hl.monitor(spec)
    end
    -- Màn lạ khác cắm vào: Hyprland tự xếp, không phá bố trí trên
    hl.monitor({ output = "", mode = "preferred", position = "auto", scale = 1 })
    return preset
end

return M
