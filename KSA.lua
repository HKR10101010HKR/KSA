--// ZYN HUB v1.2 | Full + AI Chat From GitHub
local Players = game:GetService("Players")
local LP = Players.LocalPlayer
local RunService = game:GetService("RunService")
local SoundService = game:GetService("SoundService")

if game.CoreGui:FindFirstChild("ZYN_HUB_V12") then game.CoreGui.ZYN_HUB_V12:Destroy() end
if game.CoreGui:FindFirstChild("ZYN_AI") then game.CoreGui.ZYN_AI:Destroy() end

local BG = Color3.fromRGB(8, 4, 16)
local WHITE = Color3.fromRGB(255, 255, 255)
local GREEN = Color3.fromRGB(0, 190, 100)
local RED = Color3.fromRGB(220, 50, 50)
local GOLD = Color3.fromRGB(255, 200, 60)
local GRAY = Color3.fromRGB(170, 155, 200)
local BG_IMG = "rbxassetid://140158647701398"
local DISCORD_URL = "https://discord.gg/zwp8JcyXH"
local AI_CHAT_URL = "https://raw.githubusercontent.com/HKR10101010HKR/KSA/main/zyn.lua"

local AuroraColors = ColorSequence.new{
    ColorSequenceKeypoint.new(0.00, Color3.fromRGB(70, 40, 150)),
    ColorSequenceKeypoint.new(0.25, Color3.fromRGB(90, 50, 210)),
    ColorSequenceKeypoint.new(0.50, Color3.fromRGB(45, 80, 200)),
    ColorSequenceKeypoint.new(0.75, Color3.fromRGB(120, 60, 230)),
    ColorSequenceKeypoint.new(1.00, Color3.fromRGB(60, 110, 220))
}

local T = {
    home = "الرئيسية", sell = "تلفيل", tp = "الانتقال",
    seeds = "البذور", ai = "ايم بوت", settings = "الإعدادات",
    vip = "نظام VIP", chatAI = "دردشة ZYN",
    confirm = "هل متأكد؟", yes = "نعم", no = "لا",
    shrink = "تصغير الشاشة", langBtn = "تغيير اللغة",
    discord = "خش سيرفرنا ديسكورد الجديد",
    copied = "تم نسخ رابط الديسكورد"
}

local AI = {
    running = false, leveling = false, afk = false,
    state = "IDLE", errors = 0, maxErrors = 3,
    bag = 0, maxBag = 12,
    saved = {pick=nil, car=nil, sell=nil}
}

local UIScaleVal = 1
local AimEnabled = false
local NotificationsEnabled = true

local Gui = Instance.new("ScreenGui")
Gui.Name = "ZYN_HUB_V12"
Gui.ResetOnSpawn = false
Gui.DisplayOrder = 999999
Gui.Parent = game.CoreGui

local function Notify(txt)
    if not NotificationsEnabled then return end
    pcall(function()
        game:GetService("StarterGui"):SetCore("SendNotification", {Title = "ZYN", Text = txt, Duration = 3})
    end)
end

local function PlayWelcome()
    pcall(function()
        local s = Instance.new("Sound")
        s.SoundId = "rbxassetid://6895079853"
        s.Volume = 1
        s.Parent = SoundService
        s:Play()
        game:GetService("Debris"):AddItem(s, 2)
    end)
end

local function SectionNotif(name)
    Notify("تم الانتقال إلى قسم " .. name)
end

local Main = Instance.new("Frame")
Main.Size = UDim2.new(0, 860, 0, 560)
Main.Position = UDim2.new(0.5, -430, 0.5, -280)
Main.BackgroundColor3 = BG
Main.Active = true
Main.Draggable = true
Main.Parent = Gui
Instance.new("UICorner", Main).CornerRadius = UDim.new(0, 18)

local MStroke = Instance.new("UIStroke", Main)
MStroke.Thickness = 2.5
Instance.new("UIGradient", MStroke).Color = AuroraColors

local MGrad = Instance.new("UIGradient", Main)
MGrad.Color = AuroraColors
MGrad.Rotation = 45

local BgImg = Instance.new("ImageLabel")
BgImg.Size = UDim2.new(1, 0, 1, 0)
BgImg.BackgroundTransparency = 1
BgImg.Image = BG_IMG
BgImg.ScaleType = Enum.ScaleType.Crop
BgImg.ImageTransparency = 0.45
BgImg.ZIndex = 0
BgImg.Parent = Main
Instance.new("UICorner", BgImg).CornerRadius = UDim.new(0, 18)

local Logo = Instance.new("TextLabel")
Logo.Size = UDim2.new(0, 220, 0, 50)
Logo.Position = UDim2.new(0, 18, 0, 6)
Logo.BackgroundTransparency = 1
Logo.Text = "ZYN"
Logo.TextColor3 = WHITE
Logo.TextScaled = true
Logo.Font = Enum.Font.GothamBlack
Logo.TextXAlignment = Enum.TextXAlignment.Left
Logo.Parent = Main
Instance.new("UIGradient", Logo).Color = AuroraColors

local CloseBtn = Instance.new("TextButton")
CloseBtn.Size = UDim2.new(0, 34, 0, 34)
CloseBtn.Position = UDim2.new(1, -46, 0, 14)
CloseBtn.BackgroundColor3 = Color3.fromRGB(40, 10, 60)
CloseBtn.Text = "✕"
CloseBtn.TextColor3 = WHITE
CloseBtn.TextScaled = true
CloseBtn.Parent = Main
Instance.new("UICorner", CloseBtn).CornerRadius = UDim.new(0, 8)
CloseBtn.MouseButton1Click:Connect(function() Gui:Destroy() end)

local Sidebar = Instance.new("Frame")
Sidebar.Size = UDim2.new(0, 180, 1, -110)
Sidebar.Position = UDim2.new(0, 12, 0, 60)
Sidebar.BackgroundColor3 = Color3.fromRGB(12, 6, 24)
Sidebar.BackgroundTransparency = 0.15
Sidebar.Parent = Main
Instance.new("UICorner", Sidebar).CornerRadius = UDim.new(0, 12)

local SideLayout = Instance.new("UIListLayout")
SideLayout.Padding = UDim.new(0, 8)
SideLayout.SortOrder = Enum.SortOrder.LayoutOrder
SideLayout.Parent = Sidebar

local SidePad = Instance.new("UIPadding")
SidePad.PaddingTop = UDim.new(0, 10)
SidePad.PaddingLeft = UDim.new(0, 10)
SidePad.PaddingRight = UDim.new(0, 10)
SidePad.Parent = Sidebar

local RightArea = Instance.new("Frame")
RightArea.Size = UDim2.new(1, -204, 1, -110)
RightArea.Position = UDim2.new(0, 192, 0, 60)
RightArea.BackgroundTransparency = 1
RightArea.Parent = Main

local BottomBar = Instance.new("Frame")
BottomBar.Size = UDim2.new(1, -24, 0, 28)
BottomBar.Position = UDim2.new(0, 12, 1, -34)
BottomBar.BackgroundColor3 = Color3.fromRGB(18, 10, 34)
BottomBar.BackgroundTransparency = 0.25
BottomBar.Parent = Main
Instance.new("UICorner", BottomBar).CornerRadius = UDim.new(0, 8)

local VerLbl = Instance.new("TextLabel")
VerLbl.Size = UDim2.new(0, 80, 1, 0)
VerLbl.Position = UDim2.new(0, 10, 0, 0)
VerLbl.BackgroundTransparency = 1
VerLbl.Text = "V1.2"
VerLbl.TextColor3 = WHITE
VerLbl.TextScaled = true
VerLbl.Font = Enum.Font.GothamBold
VerLbl.TextXAlignment = Enum.TextXAlignment.Left
VerLbl.Parent = BottomBar

local TraderLbl = Instance.new("TextLabel")
TraderLbl.Size = UDim2.new(0, 180, 1, 0)
TraderLbl.Position = UDim2.new(1, -190, 0, 0)
TraderLbl.BackgroundTransparency = 1
TraderLbl.Text = "تاجر تمور 🌴"
TraderLbl.TextColor3 = WHITE
TraderLbl.TextScaled = true
TraderLbl.Font = Enum.Font.GothamBold
TraderLbl.TextXAlignment = Enum.TextXAlignment.Right
TraderLbl.Parent = BottomBar

local function clearRight()
    for _, v in ipairs(RightArea:GetChildren()) do
        if v:IsA("GuiObject") then v:Destroy() end
    end
end

local function makeBtn(txt, x, y, w, col, fn)
    local b = Instance.new("TextButton")
    b.Size = UDim2.new(w, -10, 0, 40)
    b.Position = UDim2.new(x, 5, 0, y)
    b.BackgroundColor3 = col or Color3.fromRGB(28, 14, 52)
    b.Text = txt
    b.TextColor3 = WHITE
    b.TextScaled = true
    b.Font = Enum.Font.GothamBold
    b.Parent = RightArea
    Instance.new("UICorner", b).CornerRadius = UDim.new(0, 10)
    b.MouseButton1Click:Connect(function() pcall(fn) end)
    return b
end

local function GetHRP()
    local c = LP.Character or LP.CharacterAdded:Wait()
    return c:FindFirstChild("HumanoidRootPart")
end

local function FindPrompt(maxDist)
    local hrp = GetHRP()
    if not hrp then return nil end
    local best, bd = nil, maxDist
    for _, o in ipairs(workspace:GetDescendants()) do
        if o:IsA("ProximityPrompt") and o.Enabled then
            local p = o.Parent
            if p and p:IsA("BasePart") then
                local d = (p.Position - hrp.Position).Magnitude
                if d < bd then best = o bd = d end
            end
        end
    end
    return best
end

local function Fire(p)
    if p and p:IsA("ProximityPrompt") then
        pcall(function() fireproximityprompt(p) end)
        return true
    end
    return false
end

local function MoveTo(pos)
    if not pos then return false end
    local hrp = GetHRP()
    if not hrp then return false end
    local t0 = tick()
    while (Vector3.new(hrp.Position.X, 0, hrp.Position.Z) - Vector3.new(pos.X, 0, pos.Z)).Magnitude > 8 do
        if not AI.running or AI.afk then return false end
        if tick() - t0 > 15 then return false end
        local dir = (Vector3.new(pos.X, hrp.Position.Y, pos.Z) - hrp.Position).Unit
        hrp.CFrame = hrp.CFrame + dir * 1.5
        task.wait(0.05)
    end
    return true
end

local function AI_Decide()
    if AI.errors >= AI.maxErrors then
        AI.running = false
        Notify("تجاوز حد الأخطاء")
        return "STOP"
    end
    if AI.bag >= AI.maxBag then return "SELL" end
    if AI.bag < AI.maxBag and AI.saved.pick then return "PICK" end
    return "IDLE"
end

local function AI_Execute(state)
    AI.state = state
    if state == "PICK" then
        if MoveTo(AI.saved.pick) then
            local p = FindPrompt(25)
            if p then Fire(p) task.wait(2) Fire(p) AI.bag = AI.bag + 1 AI.errors = 0 else AI.errors = AI.errors + 1 end
        else
            AI.errors = AI.errors + 1
        end
    elseif state == "SELL" then
        if MoveTo(AI.saved.sell) then
            local p = FindPrompt(25)
            if p then Fire(p) AI.bag = 0 AI.errors = 0 else AI.errors = AI.errors + 1 end
        else
            AI.errors = AI.errors + 1
        end
    end
end

task.spawn(function()
    while true do
        task.wait(1)
        if AI.running and not AI.afk and AI.leveling then
            local decision = AI_Decide()
            if decision == "STOP" then break end
            if decision ~= "IDLE" then AI_Execute(decision) end
        end
    end
end)

local ShowHome, ShowSell, ShowSeeds, ShowTP, ShowAI, ShowSettings

ShowHome = function()
    clearRight()
    SectionNotif(T.home)
    local msg = Instance.new("TextLabel")
    msg.Size = UDim2.new(1, -10, 0, 50)
    msg.Position = UDim2.new(0, 5, 0, 10)
    msg.BackgroundTransparency = 1
    msg.Text = "أهلاً بك، مصمم 907"
    msg.TextColor3 = WHITE
    msg.TextScaled = true
    msg.Font = Enum.Font.GothamBlack
    msg.Parent = RightArea

    makeBtn(T.discord, 0, 70, 1, Color3.fromRGB(80, 60, 160), function()
        pcall(function() setclipboard(DISCORD_URL) end)
        Notify(T.copied)
    end)
end

ShowSell = function()
    clearRight()
    SectionNotif(T.sell)
    local bPick = makeBtn("📍 حفظ الجمع", 0, 15, 1, nil, function()
        local h = GetHRP()
        if h then AI.saved.pick = h.Position bPick.BackgroundColor3 = GREEN Notify("تم حفظ الجمع") end
    end)
    local bCar = makeBtn("🚗 حفظ السيارة", 0, 60, 1, nil, function()
        local h = GetHRP()
        if h then AI.saved.car = h.Position bCar.BackgroundColor3 = GREEN Notify("تم حفظ السيارة") end
    end)
    local bSell = makeBtn("💰 حفظ البيع", 0, 105, 1, nil, function()
        local h = GetHRP()
        if h then AI.saved.sell = h.Position bSell.BackgroundColor3 = GREEN Notify("تم حفظ البيع") end
    end)
    local runBtn = makeBtn("▶ تشغيل AI", 0, 155, 1, GREEN, function()
        AI.running = not AI.running
        runBtn.Text = AI.running and "⏸ إيقاف AI" or "▶ تشغيل AI"
        runBtn.BackgroundColor3 = AI.running and GREEN or RED
        Notify(AI.running and "تم تفعيل AI" or "تم إغلاق AI")
    end)

    local row = Instance.new("Frame")
    row.Size = UDim2.new(1, -10, 0, 40)
    row.Position = UDim2.new(0, 5, 0, 205)
    row.BackgroundColor3 = Color3.fromRGB(25, 35, 55)
    row.Parent = RightArea
    Instance.new("UICorner", row).CornerRadius = UDim.new(0, 10)

    local lbl = Instance.new("TextLabel")
    lbl.Size = UDim2.new(1, -70, 1, 0)
    lbl.Position = UDim2.new(0, 10, 0, 0)
    lbl.BackgroundTransparency = 1
    lbl.Text = "وضع التلفيل"
    lbl.TextColor3 = WHITE
    lbl.TextScaled = true
    lbl.TextXAlignment = Enum.TextXAlignment.Right
    lbl.Font = Enum.Font.GothamBold
    lbl.Parent = row

    local sw = Instance.new("Frame")
    sw.Size = UDim2.new(0, 56, 0, 28)
    sw.Position = UDim2.new(1, -66, 0.5, -14)
    sw.BackgroundColor3 = Color3.fromRGB(80, 90, 120)
    sw.Parent = row
    Instance.new("UICorner", sw).CornerRadius = UDim.new(0, 14)

    local knob = Instance.new("Frame")
    knob.Size = UDim2.new(0, 22, 0, 22)
    knob.Position = UDim2.new(0, 3, 0.5, -11)
    knob.BackgroundColor3 = WHITE
    knob.Parent = sw
    Instance.new("UICorner", knob).CornerRadius = UDim.new(0, 11)

    local click = Instance.new("TextButton")
    click.Size = UDim2.new(1, 0, 1, 0)
    click.BackgroundTransparency = 1
    click.Text = ""
    click.Parent = row

    click.MouseButton1Click:Connect(function()
        AI.leveling = not AI.leveling
        sw.BackgroundColor3 = AI.leveling and GREEN or Color3.fromRGB(80, 90, 120)
        knob.Position = AI.leveling and UDim2.new(1, -25, 0.5, -11) or UDim2.new(0, 3, 0.5, -11)
        Notify(AI.leveling and "تم تفعيل وضع التلفيل" or "تم إغلاق وضع التلفيل")
    end)

    local afkBtn = makeBtn("AFK", 0, 255, 1, Color3.fromRGB(90, 70, 180), function()
        AI.afk = not AI.afk
        afkBtn.BackgroundColor3 = AI.afk and GREEN or Color3.fromRGB(90, 70, 180)
        Notify(AI.afk and "تم تفعيل AFK" or "تم إغلاق AFK")
    end)

    local status = Instance.new("TextLabel")
    status.Size = UDim2.new(1, 0, 0, 30)
    status.Position = UDim2.new(0, 5, 0, 305)
    status.BackgroundTransparency = 1
    status.Text = "AI: IDLE"
    status.TextColor3 = GRAY
    status.TextScaled = true
    status.Parent = RightArea

    task.spawn(function()
        while status.Parent do
            status.Text = "AI: " .. AI.state .. " | الحقيبة: " .. AI.bag .. "/" .. AI.maxBag
            task.wait(0.5)
        end
    end)
end

ShowTP = function()
    clearRight()
    SectionNotif(T.tp)
    for i, km in ipairs({20, 30, 40, 50}) do
        makeBtn("انتقال " .. km .. " كم", 0, 20 + (i - 1) * 50, 1, Color3.fromRGB(40, 80, 180), function()
            local h = GetHRP()
            if h then
                h.CFrame = CFrame.new(h.Position + h.CFrame.LookVector * (km * 1000) + Vector3.new(0, 5, 0))
                Notify("تم الانتقال " .. km .. " كم")
            end
        end)
    end
end

ShowSeeds = function()
    clearRight()
    SectionNotif(T.seeds)
    for i, s in ipairs({"ظلال", "صحراء", "جليدي"}) do
        makeBtn("بذرة " .. s, 0, 20 + (i - 1) * 50, 1, Color3.fromRGB(55, 40, 90), function()
            Notify("تم تفعيل بذرة " .. s)
        end)
    end
end

ShowAI = function()
    clearRight()
    SectionNotif(T.ai)
    local b
    b = makeBtn("AI Aim: OFF", 0, 20, 1, Color3.fromRGB(28, 14, 52), function()
        AimEnabled = not AimEnabled
        if AimEnabled then
            b.Text = "AI Aim: ON"
            b.BackgroundColor3 = GREEN
            Notify("تم تفعيل ايم بوت")
        else
            b.Text = "AI Aim: OFF"
            b.BackgroundColor3 = Color3.fromRGB(28, 14, 52)
            Notify("تم إغلاق ايم بوت")
        end
    end)
end

ShowSettings = function()
    clearRight()
    SectionNotif(T.settings)
    local title = Instance.new("TextLabel")
    title.Size = UDim2.new(1, 0, 0, 34)
    title.BackgroundTransparency = 1
    title.Text = T.settings
    title.TextColor3 = WHITE
    title.TextScaled = true
    title.Font = Enum.Font.GothamBlack
    title.Parent = RightArea

    makeBtn(T.shrink, 0, 45, 1, nil, function()
        UIScaleVal = (UIScaleVal == 1) and 0.8 or 1
        Main.Size = UDim2.new(0, 860 * UIScaleVal, 0, 560 * UIScaleVal)
    end)

    makeBtn(T.langBtn, 0, 95, 1, nil, function() Notify("Language Toggle") end)

    makeBtn(T.vip, 0, 145, 1, Color3.fromRGB(60, 40, 20), function() end)

    local notifBtn = makeBtn(NotificationsEnabled and "إيقاف رسائل AI" or "تشغيل رسائل AI", 0, 195, 1, Color3.fromRGB(80, 50, 120), function()
        NotificationsEnabled = not NotificationsEnabled
        notifBtn.Text = NotificationsEnabled and "إيقاف رسائل AI" or "تشغيل رسائل AI"
        if NotificationsEnabled then Notify("تم تفعيل الرسائل") end
    end)

    makeBtn(T.chatAI, 0, 245, 1, Color3.fromRGB(40, 20, 70), function()
        clearRight()
        local q = Instance.new("TextLabel")
        q.Size = UDim2.new(1, 0, 0, 34)
        q.BackgroundTransparency = 1
        q.Text = T.confirm
        q.TextColor3 = WHITE
        q.TextScaled = true
        q.Parent = RightArea

        makeBtn(T.yes, 0, 60, 0.45, GREEN, function()
            pcall(function()
                loadstring(game:HttpGet(AI_CHAT_URL))()
            end)
            Notify("تم تشغيل دردشة ZYN")
        end)

        makeBtn(T.no, 0.5, 60, 0.45, RED, function()
            ShowSettings()
        end)
    end)
end

local function makeSide(text, callback)
    local b = Instance.new("TextButton")
    b.Size = UDim2.new(1, 0, 0, 40)
    b.BackgroundColor3 = Color3.fromRGB(20, 10, 38)
    b.Text = text
    b.TextColor3 = WHITE
    b.TextScaled = true
    b.Font = Enum.Font.GothamBold
    b.TextXAlignment = Enum.TextXAlignment.Right
    b.Parent = Sidebar
    Instance.new("UICorner", b).CornerRadius = UDim.new(0, 10)
    b.MouseButton1Click:Connect(function()
        pcall(callback)
    end)
end

makeSide(T.home, ShowHome)
makeSide(T.sell, ShowSell)
makeSide(T.tp, ShowTP)
makeSide(T.seeds, ShowSeeds)
makeSide(T.ai, ShowAI)
makeSide(T.settings, ShowSettings)

Notify("مرحباً بك في ZYN HUB | مصمم 907")
PlayWelcome()
ShowHome()
