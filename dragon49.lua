--// DRAGON HUB - UI ONLY
--// หน้าต่าง UI + ปุ่มเปิด/ปิดแบบแคปซูล (โลโก้ D สีแดง + ชื่อ DRAGONHUB)

local LOGO_URL = "https://raw.githubusercontent.com/dragon2012y-create/effective-potato/refs/heads/main/file_00000000a6049211a704ea35deee5948.png"
local LOGO_FILE = "DragonHub_logo.png"

-- โหลดรูปโลโก้ลงเครื่องครั้งแรก แล้วใช้ซ้ำ (ต้องมี writefile / getcustomasset ในตัวรัน)
local function getLogo()
    local ok, asset = pcall(function()
        if not (isfile and isfile(LOGO_FILE)) then
            writefile(LOGO_FILE, game:HttpGet(LOGO_URL))
        end
        local loader = getcustomasset or getsynasset
        return loader(LOGO_FILE)
    end)
    if ok and asset and asset ~= "" then
        return asset, true
    end
    return LOGO_URL, false
end

local logo, logoLoaded = getLogo()

local WindUI = loadstring(game:HttpGet(
    "https://github.com/Footagesus/WindUI/releases/latest/download/main.lua"
))()

local Window = WindUI:CreateWindow({
    Title = "DRAGON HUB",
    Icon = logoLoaded and logo or "",
    IconSize = 40,
    Folder = "MyTestHub",
    Size = UDim2.fromOffset(720, 400),
    SideBarWidth = 160,
    Theme = "Dark",
    Transparent = true,
})

-- ปุ่มเปิด/ปิดแบบแคปซูล (โลโก้ + ชื่อ + ไอคอนย่อ) ลากย้ายตำแหน่งได้
pcall(function()
    Window:EditOpenButton({
        Title = "DRAGONHUB",
        Icon = logo,
        CornerRadius = UDim.new(0, 16),
        StrokeThickness = 3,
        Color = ColorSequence.new(Color3.fromRGB(255, 255, 255)),
        OnlyMobile = false,
        Enabled = true,
        Draggable = true,
    })
end)

local MainTab = Window:Tab({
    Title = "หน้าหลัก",
    Icon = "house",
})

--------------------------------------------------
-- วิ่งเร็ว: เปิด/ปิด + ช่องพิมพ์ความเร็ว (ไม่จำกัดค่า)
--------------------------------------------------
local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local LocalPlayer = Players.LocalPlayer

local speedEnabled = false
local speedValue = 50
local DEFAULT_SPEED = 16
local originalSpeed = setmetatable({}, { __mode = "k" })   -- ความเร็วเดิมของแต่ละตัวละคร

local function getHumanoid()
    local char = LocalPlayer.Character
    return char and char:FindFirstChildOfClass("Humanoid")
end

-- เกมมักรีเซ็ตความเร็วกลับ จึงตั้งซ้ำทุกเฟรมขณะเปิดอยู่ (ตัวละครเกิดใหม่ก็ทำงานต่อเอง)
RunService.Heartbeat:Connect(function()
    if not speedEnabled then return end
    local hum = getHumanoid()
    if not hum then return end
    if originalSpeed[hum] == nil then
        originalSpeed[hum] = hum.WalkSpeed
    end
    if hum.WalkSpeed ~= speedValue then
        hum.WalkSpeed = speedValue
    end
end)

local function restoreSpeed()
    local hum = getHumanoid()
    if hum then
        hum.WalkSpeed = originalSpeed[hum] or DEFAULT_SPEED
    end
end

MainTab:Section({
    Title = "วิ่งเร็ว",
})

-- แถวเดียวแบ่ง 2 ฝั่งเท่ากัน: ซ้าย = สวิตช์เปิด/ปิด, ขวา = ช่องพิมพ์ความเร็ว
-- (ฟีเจอร์ถัดไปเพิ่มเป็นแถวใหม่แบบ MainTab:Group({}) ได้เลย แถวละ 2 ฝั่ง)
local SpeedRow = MainTab:Group({})

SpeedRow:Toggle({
    Title = "เปิดวิ่งเร็ว",
    Desc = "วิ่งตามความเร็วที่ตั้งไว้",
    Default = false,
    Callback = function(state)
        speedEnabled = state
        if not state then
            restoreSpeed()
        end
    end,
})

SpeedRow:Input({
    Title = "ความเร็ว",
    Desc = "พิมพ์ได้ไม่จำกัด (ปกติ 16)",
    Value = tostring(speedValue),
    Placeholder = "50",
    Callback = function(text)
        local n = tonumber(text)
        -- รับทุกค่าไม่จำกัดเพดาน แต่ไม่รับค่าที่ไม่ใช่ตัวเลข / ติดลบ / อินฟินิตี้
        if n and n == n and n >= 0 and n ~= math.huge then
            speedValue = n
        end
    end,
})

pcall(function()
    Window:SelectTab(1)
end)
