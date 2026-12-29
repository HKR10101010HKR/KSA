--// ZYN HUB v1.7 | Date Trader - Fully Fixed
local Players = game:GetService("Players")
local LP = Players.LocalPlayer
local VIM = game:GetService("VirtualInputManager")
local RunService = game:GetService("RunService")

if game.CoreGui:FindFirstChild("ZYN_HUB_V17") then game.CoreGui.ZYN_HUB_V17:Destroy() end

local BG = Color3.fromRGB(10, 8, 18)
local PANEL = Color3.fromRGB(24, 18, 40)
local ACCENT = Color3.fromRGB(165, 80, 255)
local GREEN = Color3.fromRGB(0, 180, 100)
local RED = Color3.fromRGB(220, 50, 50)
local WHITE = Color3.fromRGB(255, 255, 255)
local GRAY = Color3.fromRGB(170, 160, 200)
local BG_IMAGE_ID = "rbxassetid://140158647701398"

local Lang = "ar"
local T = {
    ar = {
        title = "ZYN HUB | تاجر تمور",
        trader = "تاجر تمور",
        ver = "V1.7",
        home = "الرئيسية",
        sell = "البيع والسيارات",
        seeds = "البذور",
        tp = "الانتقال",
        ai = "نظام AI",
        settings = "الإعدادات",
        welcome = "مرحبا، أنا المصمم 907، أصنع سكربتات تاجر تمور",
        saveW = "حفظ المستودع",
        saveF = "حفظ المزرعة",
        saveT = "حفظ الشنطة",
        saveS = "حفظ البائع",
        saveC = "حفظ السيارة",
        startSell = "بدء البيع التلقائي",
        spawnCar = "استدعاء آخر سيارة",
        autoE = "E تلقائي عند الشنطة",
        stop = "إيقاف",
        tp20 = "انتقال 20 كم",
        tp30 = "انتقال 30 كم",
        tp40 = "انتقال 40 كم",
        tp50 = "انتقال 50 كم",
        tpSeller = "انتقال إلى بائع التمور",
        aiFollow = "تتبع بائع التمور",
        aiFly = "طيران سريع",
        aiStop = "إيقاف الحركة",
        langBtn = "تبديل اللغة",
        bgBtn = "تبديل الخلفية",
        saved = "تم الحفظ",
        stopped = "تم الإيقاف",
        noDates = "لا يوجد تمر",
        selling = "البيع: ",
        done = "انتهى البيع",
        needSave = "ثبت الأماكن أولاً",
        noSeller = "لم يتم حفظ البائع"
    },
    en = {
        title = "ZYN HUB | Date Trader",
        trader = "Date Trader",
        ver = "V1.7",
        home = "Home",
        sell = "Sell & Cars",
        seeds = "Seeds",
        tp = "Teleport",
        ai = "AI System",
        settings = "Settings",
        welcome = "Welcome, I am Designer 907, I make Date Trader scripts",
        saveW = "Save Warehouse",
        saveF = "Save Farm",
        saveT = "Save Trunk",
        saveS = "Save Seller",
        saveC = "Save Car",
        startSell = "Start Auto Sell",
        spawnCar = "Spawn Last Car",
        autoE = "Auto E at Trunk",
        stop = "Stop",
        tp20 = "Teleport 20 KM",
        tp30 = "Teleport 30 KM",
        tp40 = "Teleport 40 KM",
        tp50 = "Teleport 50 KM",
        tpSeller = "Teleport to Seller",
        aiFollow = "Follow Seller",
        aiFly = "Fast Fly",
        aiStop = "Stop Movement",
        langBtn = "Switch Language",
        bgBtn = "Toggle Background",
        saved = "Saved",
        stopped = "Stopped",
        noDates = "No dates",
        selling = "Selling: ",
        done = "Sell Finished",
        needSave = "Save locations first",
        noSeller = "Seller not saved"
    }
}

local Save = getgenv().ZYN_Save or {Warehouse=nil, Farm=nil, Trunk=nil, Seller=nil, Car=nil}
getgenv().ZYN_Save = Save

local IsRunning = false
local SellBatchCount = 0
local SellMaxBatches = 12
local TrunkAutoE = false
local AIFollow = false
local AIFly = false
local NoclipActive = false
local bgVisible = true

local Gui = Instance.new("ScreenGui")
Gui.Name = "ZYN_HUB_V17"
Gui.ResetOnSpawn = false
Gui.DisplayOrder = 999999
Gui.Parent = game.CoreGui

local Main = Instance.new("Frame")
Main.Size = UDim2.new(0, 640, 0, 440)
Main.Position = UDim2.new(0.5, -320, 0.5, -220)
Main.BackgroundColor3 = BG
Main.Active = true
Main.Draggable = true
Main.Parent = Gui
Instance.new("UICorner", Main).CornerRadius = UDim.new(0, 16)

local Stroke = Instance.new("UIStroke", Main)
Stroke.Color = ACCENT
Stroke.Thickness = 2.5

local BGImage = Instance.new("ImageLabel")
BGImage.Size = UDim2.new(1, 0, 1, 0)
BGImage.BackgroundTransparency = 1
BGImage.Image = BG_IMAGE_ID
BGImage.ScaleType = Enum.ScaleType.Crop
BGImage.ImageTransparency = 0.35
BGImage.ZIndex = 0
BGImage.Parent = Main
Instance.new("UICorner", BGImage).CornerRadius = UDim.new(0, 16)

local TitleBar = Instance.new("TextLabel")
TitleBar.Size = UDim2.new(1, -120, 0, 44)
TitleBar.Position = UDim2.new(0, 60, 0, 4)
TitleBar.BackgroundTransparency = 1
TitleBar.Text = T[Lang].title
TitleBar.TextColor3 = ACCENT
TitleBar.TextScaled = true
TitleBar.Font = Enum.Font.GothamBlack
TitleBar.ZIndex = 3
TitleBar.Parent = Main

local CloseBtn = Instance.new("TextButton")
CloseBtn.Size = UDim2.new(0, 34, 0, 34)
CloseBtn.Position = UDim2.new(1, -42, 0, 6)
CloseBtn.BackgroundColor3 = RED
CloseBtn.Text = "X"
CloseBtn.TextColor3 = WHITE
CloseBtn.TextScaled = true
CloseBtn.Font = Enum.Font.GothamBlack
CloseBtn.ZIndex = 4
CloseBtn.Parent = Main
Instance.new("UICorner", CloseBtn).CornerRadius = UDim.new(0, 8)
CloseBtn.MouseButton1Click:Connect(function() Gui:Destroy() end)

local BottomBar = Instance.new("Frame")
BottomBar.Size = UDim2.new(1, -24, 0, 24)
BottomBar.Position = UDim2.new(0, 12, 1, -30)
BottomBar.BackgroundColor3 = Color3.fromRGB(18, 12, 30)
BottomBar.BackgroundTransparency = 0.25
BottomBar.ZIndex = 2
BottomBar.Parent = Main
Instance.new("UICorner", BottomBar).CornerRadius = UDim.new(0, 8)

local VerLbl = Instance.new("TextLabel")
VerLbl.Size = UDim2.new(0, 80, 1, 0)
VerLbl.Position = UDim2.new(0, 8, 0, 0)
VerLbl.BackgroundTransparency = 1
VerLbl.Text = T[Lang].ver
VerLbl.TextColor3 = GRAY
VerLbl.TextScaled = true
VerLbl.Font = Enum.Font.GothamBold
VerLbl.TextXAlignment = Enum.TextXAlignment.Left
VerLbl.ZIndex = 3
VerLbl.Parent = BottomBar

local TraderLbl = Instance.new("TextLabel")
TraderLbl.Size = UDim2.new(0, 160, 1, 0)
TraderLbl.Position = UDim2.new(1, -168, 0, 0)
TraderLbl.BackgroundTransparency = 1
TraderLbl.Text = T[Lang].trader
TraderLbl.TextColor3 = WHITE
TraderLbl.TextScaled = true
TraderLbl.Font = Enum.Font.GothamBold
TraderLbl.TextXAlignment = Enum.TextXAlignment.Right
TraderLbl.ZIndex = 3
TraderLbl.Parent = BottomBar

local Sidebar = Instance.new("Frame")
Sidebar.Size = UDim2.new(0, 165, 1, -110)
Sidebar.Position = UDim2.new(0, 12, 0, 52)
Sidebar.BackgroundColor3 = PANEL
Sidebar.BackgroundTransparency = 0.15
Sidebar.ZIndex = 2
Sidebar.Parent = Main
Instance.new("UICorner", Sidebar).CornerRadius = UDim.new(0, 12)

local SideLayout = Instance.new("UIListLayout")
SideLayout.Padding = UDim.new(0, 6)
SideLayout.SortOrder = Enum.SortOrder.LayoutOrder
SideLayout.Parent = Sidebar

local SidePad = Instance.new("UIPadding")
SidePad.PaddingTop = UDim.new(0, 8)
SidePad.PaddingLeft = UDim.new(0, 8)
SidePad.PaddingRight = UDim.new(0, 8)
SidePad.Parent = Sidebar

local Content = Instance.new("Frame")
Content.Size = UDim2.new(1, -195, 1, -110)
Content.Position = UDim2.new(0, 185, 0, 52)
Content.BackgroundColor3 = PANEL
Content.BackgroundTransparency = 0.15
Content.ZIndex = 2
Content.Parent = Main
Instance.new("UICorner", Content).CornerRadius = UDim.new(0, 12)

local Scroll = Instance.new("ScrollingFrame")
Scroll.Size = UDim2.new(1, -12, 1, -12)
Scroll.Position = UDim2.new(0, 6, 0, 6)
Scroll.BackgroundTransparency = 1
Scroll.BorderSizePixel = 0
Scroll.ScrollBarThickness = 5
Scroll.ScrollBarImageColor3 = ACCENT
Scroll.CanvasSize = UDim2.new(0, 0, 0, 0)
Scroll.ZIndex = 3
Scroll.Parent = Content

local ContentLayout = Instance.new("UIListLayout")
ContentLayout.Padding = UDim.new(0, 6)
ContentLayout.SortOrder = Enum.SortOrder.LayoutOrder
ContentLayout.Parent = Scroll

local function Clear()
    for _, v in ipairs(Scroll:GetChildren()) do
        if v:IsA("GuiObject") then v:Destroy() end
    end
end

local function UpdateScrollSize()
    pcall(function()
        local total = 0
        for _, v in ipairs(Scroll:GetChildren()) do
            if v:IsA("GuiObject") and v ~= ContentLayout then
                total = total + 40
            end
        end
        Scroll.CanvasSize = UDim2.new(0, 0, 0, total)
    end)
end

local function AddBtn(text, color, callback)
    local btn = Instance.new("TextButton")
    btn.Size = UDim2.new(1, -8, 0, 34)
    btn.BackgroundColor3 = color or Color3.fromRGB(45, 35, 70)
    btn.Text = text
    btn.TextColor3 = WHITE
    btn.TextScaled = true
    btn.Font = Enum.Font.GothamBold
    btn.ZIndex = 4
    btn.Parent = Scroll
    Instance.new("UICorner", btn).CornerRadius = UDim.new(0, 8)
    btn.MouseButton1Click:Connect(function()
        pcall(callback)
    end)
    task.defer(UpdateScrollSize)
    return btn
end

local function AddToggle(text, default, callback)
    local state = default or false
    local row = Instance.new("Frame")
    row.Size = UDim2.new(1, -8, 0, 34)
    row.BackgroundColor3 = Color3.fromRGB(35, 25, 55)
    row.ZIndex = 4
    row.Parent = Scroll
    Instance.new("UICorner", row).CornerRadius = UDim.new(0, 8)

    local lbl = Instance.new("TextLabel")
    lbl.Size = UDim2.new(1, -56, 1, 0)
    lbl.Position = UDim2.new(0, 8, 0, 0)
    lbl.BackgroundTransparency = 1
    lbl.Text = text
    lbl.TextColor3 = WHITE
    lbl.TextScaled = true
    lbl.Font = Enum.Font.GothamBold
    lbl.TextXAlignment = Enum.TextXAlignment.Right
    lbl.ZIndex = 5
    lbl.Parent = row

    local btn = Instance.new("TextButton")
    btn.Size = UDim2.new(0, 44, 0, 20)
    btn.Position = UDim2.new(0, 8, 0.5, -10)
    btn.BackgroundColor3 = state and GREEN or Color3.fromRGB(80, 70, 110)
    btn.Text = state and "ON" or "OFF"
    btn.TextColor3 = WHITE
    btn.TextScaled = true
    btn.Font = Enum.Font.GothamBold
    btn.ZIndex = 5
    btn.Parent = row
    Instance.new("UICorner", btn).CornerRadius = UDim.new(0, 6)

    btn.MouseButton1Click:Connect(function()
        state = not state
        btn.BackgroundColor3 = state and GREEN or Color3.fromRGB(80, 70, 110)
        btn.Text = state and "ON" or "OFF"
        pcall(callback, state)
    end)
    task.defer(UpdateScrollSize)
end

local function GetHRP()
    local c = LP.Character or LP.CharacterAdded:Wait()
    return c:FindFirstChild("HumanoidRootPart")
end

local function GetHum()
    local c = LP.Character or LP.CharacterAdded:Wait()
    return c:FindFirstChild("Humanoid")
end

local function PressE()
    pcall(function()
        if type(keypress) == "function" then
            keypress(0x45)
            task.wait(0.1)
            keyrelease(0x45)
        end
    end)
end

local function WalkTo(pos)
    if not pos then return end
    local hum = GetHum()
    local hrp = GetHRP()
    if not hum or not hrp then return end
    hum:MoveTo(pos)
    local t0 = tick()
    while (hrp.Position - pos).Magnitude > 10 and tick() - t0 < 15 do
        if not IsRunning and not AIFollow then return end
        hum:MoveTo(pos)
        task.wait(0.1)
    end
end

local function FirePrompt(keyword, dist)
    local hrp = GetHRP()
    if not hrp then return false end
    for _, p in ipairs(workspace:GetDescendants()) do
        if p:IsA("ProximityPrompt") then
            local txt = (p.ActionText or "") .. " " .. (p.ObjectText or "")
            if txt:find(keyword) then
                pcall(function()
                    p.HoldDuration = 0
                    if type(fireproximityprompt) == "function" then fireproximityprompt(p)
                    else p:InputHoldBegin() task.wait(0.1) p:InputHoldEnd() end
                end)
                task.wait(0.4)
                return true
            end
        end
    end
    return false
end

local function ClickUI(keyword, timeout)
    local t0 = tick()
    while tick() - t0 < (timeout or 3) do
        for _, v in ipairs(LP.PlayerGui:GetDescendants()) do
            if (v:IsA("TextButton") or v:IsA("ImageButton")) and v.Visible then
                local match = false
                if v.Name:find(keyword) then match = true end
                if v:IsA("TextButton") and v.Text and v.Text:find(keyword) then match = true end
                for _, ch in ipairs(v:GetDescendants()) do
                    if ch:IsA("TextLabel") and ch.Text and ch.Text:find(keyword) then match = true break end
                end
                if match then
                    local x = v.AbsolutePosition.X + v.AbsoluteSize.X / 2
                    local y = v.AbsolutePosition.Y + v.AbsoluteSize.Y / 2
                    pcall(function() v:Activate() end)
                    pcall(function()
                        VIM:SendMouseButtonEvent(x, y, 0, true, game, 1)
                        task.wait(0.08)
                        VIM:SendMouseButtonEvent(x, y, 0, false, game, 1)
                    end)
                    return true
                end
            end
        end
        task.wait(0.1)
    end
    return false
end

local function HasDates()
    if not Save.Warehouse then return true end
    for _, v in ipairs(workspace:GetDescendants()) do
        if v:IsA("BasePart") then
            local n = v.Name:lower()
            if n:find("date") or n:find("تمر") or n:find("pallet") or n:find("box") or n:find("crate") then
                if (v.Position - Save.Warehouse).Magnitude < 40 then return true end
            end
        end
    end
    return false
end

local function SpawnLastCar()
    ClickUI("سياراتي", 3)
    task.wait(1)
    local carButtons = {}
    for _, g in ipairs(LP.PlayerGui:GetDescendants()) do
        if g:IsA("TextButton") or g:IsA("ImageButton") then
            local t = (g.Text or ""):lower()
            if t:find("هايلكس") or t:find("لكزس") or t:find("lexus") or t:find("hilux") or t:find("سيارة") or t:find("car") then
                table.insert(carButtons, g)
            end
        end
    end
    if #carButtons > 0 then
        local last = carButtons[#carButtons]
        local x = last.AbsolutePosition.X + last.AbsoluteSize.X / 2
        local y = last.AbsolutePosition.Y + last.AbsoluteSize.Y / 2
        pcall(function() last:Activate() end)
        pcall(function()
            VIM:SendMouseButtonEvent(x, y, 0, true, game, 1)
            task.wait(0.08)
            VIM:SendMouseButtonEvent(x, y, 0, false, game, 1)
        end)
        task.wait(1)
    end
    ClickUI("رسبنت", 3) or ClickUI("لقد رسبت", 2)
    task.wait(1)
    ClickUI("X", 2) or ClickUI("اغلاق", 2)
end

local function AutoSellLoop()
    if IsRunning then return end
    IsRunning = true
    SellBatchCount = 0
    task.spawn(function()
        while IsRunning and SellBatchCount < SellMaxBatches do
            if Save.Warehouse and not HasDates() then
                TitleBar.Text = T[Lang].title .. " | " .. T[Lang].noDates
                break
            end
            if Save.Warehouse then WalkTo(Save.Warehouse) task.wait(0.8) FirePrompt("صندوق", 20) FirePrompt("تمر", 20) end
            if Save.Farm then
                WalkTo(Save.Farm) task.wait(0.8)
                for _ = 1, 3 do FirePrompt("تمر", 20) FirePrompt("حصاد", 20) FirePrompt("أخذ", 20) task.wait(0.5) end
            end
            if Save.Trunk then
                WalkTo(Save.Trunk) task.wait(0.8)
                for _ = 1, 3 do PressE() task.wait(0.5) end
                FirePrompt("فتح الحقيبة", 20) task.wait(0.5)
                ClickUI("تحميل", 1) ClickUI("وضع", 1) ClickUI("اغلاق", 1)
            end
            if Save.Car then WalkTo(Save.Car) task.wait(0.8) end
            SpawnLastCar()
            if Save.Seller then WalkTo(Save.Seller) task.wait(0.8) end
            PressE() task.wait(0.5)
            FirePrompt("بيع", 20) ClickUI("بيع", 1) ClickUI("تسليم", 1)
            SellBatchCount = SellBatchCount + 1
            TitleBar.Text = T[Lang].title .. " | " .. T[Lang].selling .. SellBatchCount .. "/" .. SellMaxBatches
            task.wait(1)
        end
        IsRunning = false
        TitleBar.Text = T[Lang].title .. " | " .. T[Lang].done
    end)
end

RunService.Stepped:Connect(function()
    local char = LP.Character
    if char and (IsRunning or NoclipActive or AIFly) then
        for _, p in ipairs(char:GetDescendants()) do
            if p:IsA("BasePart") and p.CanCollide then p.CanCollide = false end
        end
    end
end)

local ShowHome, ShowSell, ShowSeeds, ShowTP, ShowAI, ShowSettings

local function TeleportKM(km)
    local hrp = GetHRP()
    if not hrp then return end
    local studs = km * 1000
    local look = hrp.CFrame.LookVector
    local target = hrp.Position + (look * studs)
    hrp.CFrame = CFrame.new(target + Vector3.new(0, 5, 0))
    TitleBar.Text = T[Lang].title .. " | " .. km .. " KM"
end

ShowHome = function()
    Clear()
    local msg = Instance.new("TextLabel")
    msg.Size = UDim2.new(1, -10, 0, 80)
    msg.BackgroundTransparency = 1
    msg.Text = T[Lang].welcome
    msg.TextColor3 = WHITE
    msg.TextScaled = true
    msg.TextWrapped = true
    msg.Font = Enum.Font.GothamBold
    msg.ZIndex = 4
    msg.Parent = Scroll

    AddBtn(T[Lang].saveW, nil, function() local h = GetHRP() if h then Save.Warehouse = h.Position TitleBar.Text = T[Lang].title .. " | " .. T[Lang].saved end end)
    AddBtn(T[Lang].saveF, nil, function() local h = GetHRP() if h then Save.Farm = h.Position TitleBar.Text = T[Lang].title .. " | " .. T[Lang].saved end end)
    AddBtn(T[Lang].saveT, nil, function() local h = GetHRP() if h then Save.Trunk = h.Position TitleBar.Text = T[Lang].title .. " | " .. T[Lang].saved end end)
    AddBtn(T[Lang].saveS, nil, function() local h = GetHRP() if h then Save.Seller = h.Position TitleBar.Text = T[Lang].title .. " | " .. T[Lang].saved end end)
    AddBtn(T[Lang].saveC, nil, function() local h = GetHRP() if h then Save.Car = h.Position TitleBar.Text = T[Lang].title .. " | " .. T[Lang].saved end end)
    task.defer(UpdateScrollSize)
end

ShowSell = function()
    Clear()
    AddBtn(T[Lang].startSell, GREEN, function()
        if not Save.Warehouse or not Save.Trunk or not Save.Seller or not Save.Car then
            TitleBar.Text = T[Lang].title .. " | " .. T[Lang].needSave
            return
        end
        AutoSellLoop()
    end)
    AddBtn(T[Lang].spawnCar, Color3.fromRGB(50, 110, 190), function() SpawnLastCar() end)
    AddToggle(T[Lang].autoE, TrunkAutoE, function(on) TrunkAutoE = on end)
    AddBtn(T[Lang].stop, RED, function() IsRunning = false TrunkAutoE = false TitleBar.Text = T[Lang].title .. " | " .. T[Lang].stopped end)
end

ShowSeeds = function()
    Clear()
    for _, s in ipairs({"ظلال", "صحراء", "جليدي"}) do
        AddBtn("بذرة " .. s, Color3.fromRGB(55, 40, 90), function() TitleBar.Text = T[Lang].title .. " | " .. s end)
    end
    AddBtn(T[Lang].stop, RED, function() TitleBar.Text = T[Lang].title .. " | " .. T[Lang].stopped end)
end

ShowTP = function()
    Clear()
    AddBtn(T[Lang].tp20, Color3.fromRGB(50, 110, 190), function() TeleportKM(20) end)
    AddBtn(T[Lang].tp30, Color3.fromRGB(50, 110, 190), function() TeleportKM(30) end)
    AddBtn(T[Lang].tp40, Color3.fromRGB(50, 110, 190), function() TeleportKM(40) end)
    AddBtn(T[Lang].tp50, Color3.fromRGB(50, 110, 190), function() TeleportKM(50) end)
    AddBtn(T[Lang].tpSeller, GREEN, function()
        if Save.Seller then
            local hrp = GetHRP()
            if hrp then hrp.CFrame = CFrame.new(Save.Seller + Vector3.new(0, 3, 0)) end
        else
            TitleBar.Text = T[Lang].title .. " | " .. T[Lang].noSeller
        end
    end)
end

ShowAI = function()
    Clear()
    AddBtn(T[Lang].aiFollow, Color3.fromRGB(70, 40, 120), function()
        AIFollow = true
        task.spawn(function()
            while AIFollow do
                if Save.Seller then WalkTo(Save.Seller) end
                task.wait(1)
            end
        end)
    end)
    AddBtn(T[Lang].aiFly, Color3.fromRGB(70, 40, 120), function()
        AIFly = true
        local hrp = GetHRP()
        if hrp then hrp.CFrame = hrp.CFrame + Vector3.new(0, 200, 0) end
    end)
    AddBtn(T[Lang].aiStop, RED, function()
        AIFollow = false AIFly = false
        local hum = GetHum() if hum and GetHRP() then hum:MoveTo(GetHRP().Position) end
    end)
end

ShowSettings = function()
    Clear()
    AddBtn(T[Lang].langBtn, Color3.fromRGB(60, 80, 120), function()
        Lang = (Lang == "ar") and "en" or "ar"
        TitleBar.Text = T[Lang].title
        VerLbl.Text = T[Lang].ver
        TraderLbl.Text = T[Lang].trader
        ShowSettings()
    end)
    AddBtn(T[Lang].bgBtn, Color3.fromRGB(60, 80, 120), function()
        bgVisible = not bgVisible
        BGImage.Visible = bgVisible
    end)
end

local function SideBtn(text, callback)
    local b = Instance.new("TextButton")
    b.Size = UDim2.new(1, 0, 0, 34)
    b.BackgroundColor3 = Color3.fromRGB(40, 30, 65)
    b.Text = text
    b.TextColor3 = WHITE
    b.TextScaled = true
    b.Font = Enum.Font.GothamBold
    b.ZIndex = 3
    b.Parent = Sidebar
    Instance.new("UICorner", b).CornerRadius = UDim.new(0, 8)
    b.MouseButton1Click:Connect(function()
        pcall(callback)
    end)
end

SideBtn(T[Lang].home, ShowHome)
SideBtn(T[Lang].sell, ShowSell)
SideBtn(T[Lang].seeds, ShowSeeds)
SideBtn(T[Lang].tp, ShowTP)
SideBtn(T[Lang].ai, ShowAI)
SideBtn(T[Lang].settings, ShowSettings)

ShowHome()
