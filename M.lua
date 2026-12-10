--// KSA | V1.9 | Neon Blue Edition (Auto E Presser)
local Players = game:GetService("Players")
local LocalPlayer = Players.LocalPlayer
local RunService = game:GetService("RunService")
local VirtualInputManager = game:GetService("VirtualInputManager")
local UserInputService = game:GetService("UserInputService")

local DISCORD_LINK = "https://discord.gg/sqCaucchg"

--// الألوان
local NEON_BLUE = Color3.fromRGB(0, 200, 255)
local NEON_CYAN = Color3.fromRGB(0, 255, 255)
local DARK_BG = Color3.fromRGB(2, 10, 20)
local LIGHT_BG = Color3.fromRGB(5, 25, 45)

if game.CoreGui:FindFirstChild("KSA_V1") then game.CoreGui.KSA_V1:Destroy() end
local Gui = Instance.new("ScreenGui") Gui.Name="KSA_V1" Gui.ResetOnSpawn=false Gui.Parent=game.CoreGui

getgenv().KSA_Save = getgenv().KSA_Save or {Warehouse=nil, Trunk=nil, Seller=nil, Car=nil, Farm=nil}
local Save = getgenv().KSA_Save
local IsRunning = false
local SeedActive = nil
local SeedToggles = {}
local FINAL_DISTANCE = 25000
local TrunkAutoE = false -- متغير لتفعيل زر E التلقائي

--// ================= 1. التصميم =================
local Main = Instance.new("Frame")
Main.Size = UDim2.new(0, 600, 0, 420)
Main.Position = UDim2.new(0.5, -300, 0.5, -210)
Main.BackgroundColor3 = DARK_BG
Main.BackgroundTransparency = 0.1
Main.Active = true
Main.Draggable = true
Main.Parent = Gui
Instance.new("UICorner", Main).CornerRadius = UDim.new(0, 15)

local MainStroke = Instance.new("UIStroke", Main)
MainStroke.Color = NEON_BLUE
MainStroke.Thickness = 4
MainStroke.Transparency = 0.2

local MainGradient = Instance.new("UIGradient", Main)
MainGradient.Color = ColorSequence.new{
    ColorSequenceKeypoint.new(0, Color3.fromRGB(0, 40, 70)),
    ColorSequenceKeypoint.new(1, Color3.fromRGB(0, 10, 20))
}
MainGradient.Rotation = 90

local UIScale = Instance.new("UIScale", Main)
if UserInputService.TouchEnabled and not UserInputService.KeyboardEnabled then UIScale.Scale = 0.75 end

local Title = Instance.new("TextLabel") 
Title.Size = UDim2.new(1, 0, 0, 60) 
Title.BackgroundTransparency = 1 
Title.Text = "K S A" 
Title.TextColor3 = NEON_CYAN 
Title.TextScaled = true 
Title.Font = Enum.Font.GothamBlack 
Title.Parent = Main
local TitleStroke = Instance.new("UIStroke", Title)
TitleStroke.Color = NEON_BLUE
TitleStroke.Thickness = 3

local CloseBtn = Instance.new("TextButton") 
CloseBtn.Size = UDim2.new(0, 35, 0, 35) 
CloseBtn.Position = UDim2.new(1, -45, 0, 15) 
CloseBtn.BackgroundColor3 = Color3.fromRGB(255, 60, 60) 
CloseBtn.Text = "X" 
CloseBtn.TextColor3 = Color3.new(1,1,1) 
CloseBtn.TextScaled = true 
CloseBtn.Font = Enum.Font.GothamBlack 
CloseBtn.Parent = Main 
Instance.new("UICorner", CloseBtn).CornerRadius = UDim.new(0, 8)
CloseBtn.MouseButton1Click:Connect(function() Gui:Destroy() end)

local Left = Instance.new("Frame") 
Left.Size = UDim2.new(0, 190, 0, 340) 
Left.Position = UDim2.new(0, 15, 0, 70) 
Left.BackgroundTransparency = 1 
Left.Parent = Main

local Right = Instance.new("Frame") 
Right.Size = UDim2.new(0, 375, 0, 340) 
Right.Position = UDim2.new(0, 215, 0, 70) 
Right.BackgroundColor3 = LIGHT_BG
Right.BackgroundTransparency = 0.1
Right.Parent = Main 
Instance.new("UICorner", Right).CornerRadius = UDim.new(0, 12) 

local RightStroke = Instance.new("UIStroke", Right) 
RightStroke.Color = NEON_BLUE
RightStroke.Thickness = 3
RightStroke.Transparency = 0.2

local RightGradient = Instance.new("UIGradient", Right)
RightGradient.Color = ColorSequence.new{
    ColorSequenceKeypoint.new(0, Color3.fromRGB(0, 30, 60)),
    ColorSequenceKeypoint.new(1, Color3.fromRGB(0, 15, 30))
}
RightGradient.Rotation = 90

local Content = Instance.new("Frame") 
Content.Size = UDim2.new(1, -20, 1, -20) 
Content.Position = UDim2.new(0, 10, 0, 10) 
Content.BackgroundTransparency = 1 
Content.Parent = Right

local function ClearContent() for _,v in pairs(Content:GetChildren()) do v:Destroy() end end

local function MakeLeftBtn(txt, icon, y, func) 
    local b = Instance.new("TextButton") 
    b.Size = UDim2.new(1, 0, 0, 45) 
    b.Position = UDim2.new(0, 0, 0, y) 
    b.BackgroundColor3 = Color3.fromRGB(0, 40, 70)
    b.BackgroundTransparency = 0.2
    b.Text = "" 
    b.Parent = Left 
    Instance.new("UICorner", b).CornerRadius = UDim.new(0, 10) 
    
    local bStroke = Instance.new("UIStroke", b) 
    bStroke.Color = NEON_BLUE
    bStroke.Thickness = 2 
    bStroke.Transparency = 0.1
    
    local bGradient = Instance.new("UIGradient", b)
    bGradient.Color = ColorSequence.new{
        ColorSequenceKeypoint.new(0, Color3.fromRGB(0, 50, 90)),
        ColorSequenceKeypoint.new(1, Color3.fromRGB(0, 20, 40))
    }
    
    local IconLbl = Instance.new("TextLabel")
    IconLbl.Size = UDim2.new(0, 35, 1, 0)
    IconLbl.Position = UDim2.new(1, -40, 0, 0)
    IconLbl.BackgroundTransparency = 1
    IconLbl.Text = icon
    IconLbl.TextColor3 = NEON_CYAN
    IconLbl.TextScaled = true
    IconLbl.Font = Enum.Font.GothamBold
    IconLbl.Parent = b
    
    local TxtLbl = Instance.new("TextLabel")
    TxtLbl.Size = UDim2.new(1, -45, 1, 0)
    TxtLbl.Position = UDim2.new(0, 5, 0, 0)
    TxtLbl.BackgroundTransparency = 1
    TxtLbl.Text = txt
    TxtLbl.TextColor3 = Color3.fromRGB(255, 255, 255)
    TxtLbl.TextScaled = true
    TxtLbl.Font = Enum.Font.GothamBold
    TxtLbl.TextXAlignment = Enum.TextXAlignment.Right
    TxtLbl.Parent = b
    
    local TxtStroke = Instance.new("UIStroke", TxtLbl)
    TxtStroke.Color = NEON_BLUE
    TxtStroke.Thickness = 1
    TxtStroke.Transparency = 0.5

    b.MouseButton1Click:Connect(func) 
    return b 
end

local function MakeBtn(parent, txt, y, color, func) 
    local b = Instance.new("TextButton") 
    b.Size = UDim2.new(1, 0, 0, 35) 
    b.Position = UDim2.new(0, 0, 0, y) 
    b.BackgroundColor3 = color 
    b.Text = txt 
    b.TextColor3 = Color3.fromRGB(255,255,255) 
    b.TextScaled = true 
    b.Font = Enum.Font.GothamBold 
    b.Parent = parent 
    Instance.new("UICorner", b).CornerRadius = UDim.new(0, 8) 
    local bStroke = Instance.new("UIStroke", b)
    bStroke.Color = NEON_BLUE
    bStroke.Thickness = 1.5
    bStroke.Transparency = 0.3
    b.MouseButton1Click:Connect(func) 
    return b 
end

local function MakeToggle(parent, txt, y, defaultOn, onChange) 
    local state = defaultOn or false 
    local Row = Instance.new("Frame") 
    Row.Size = UDim2.new(1, 0, 0, 35) 
    Row.Position = UDim2.new(0, 0, 0, y) 
    Row.BackgroundColor3 = Color3.fromRGB(0, 30, 50) 
    Row.Parent = parent 
    Instance.new("UICorner", Row).CornerRadius = UDim.new(0, 8) 
    
    local Lbl = Instance.new("TextLabel") 
    Lbl.Size = UDim2.new(1, -70, 0, 35) 
    Lbl.Position = UDim2.new(0, 10, 0, 0) 
    Lbl.BackgroundTransparency = 1 
    Lbl.Text = txt 
    Lbl.TextColor3 = Color3.new(1,1,1) 
    Lbl.TextScaled = true 
    Lbl.Font = Enum.Font.GothamBold 
    Lbl.TextXAlignment = Enum.TextXAlignment.Right 
    Lbl.Parent = Row 
    
    local ToggleBg = Instance.new("TextButton") 
    ToggleBg.Size = UDim2.new(0, 50, 0, 22) 
    ToggleBg.Position = UDim2.new(0, 10, 0.5, -11) 
    ToggleBg.BackgroundColor3 = state and NEON_BLUE or Color3.fromRGB(100, 100, 100) 
    ToggleBg.Text = "" 
    ToggleBg.Parent = Row 
    Instance.new("UICorner", ToggleBg).CornerRadius = UDim.new(0, 11) 
    
    local Circle = Instance.new("Frame") 
    Circle.Size = UDim2.new(0, 18, 0, 18) 
    Circle.Position = state and UDim2.new(1, -20, 0.5, -9) or UDim2.new(0, 2, 0.5, -9) 
    Circle.BackgroundColor3 = Color3.new(1,1,1) 
    Circle.Parent = ToggleBg 
    Instance.new("UICorner", Circle).CornerRadius = UDim.new(0, 9) 
    
    local function SetState(ns, call) 
        state = ns 
        ToggleBg.BackgroundColor3 = state and NEON_BLUE or Color3.fromRGB(100, 100, 100) 
        Circle.Position = state and UDim2.new(1, -20, 0.5, -9) or UDim2.new(0, 2, 0.5, -9) 
        if call ~= false and onChange then onChange(state) end 
    end 
    
    ToggleBg.MouseButton1Click:Connect(function() SetState(not state) end) 
    return {Set=SetState, Get=function() return state end} 
end

--// ================= 2. الدوال الأساسية =================
local function GetChar() return LocalPlayer.Character or LocalPlayer.CharacterAdded:Wait() end
local function GetHRP() local c=GetChar() return c:FindFirstChild("HumanoidRootPart") end
local function GetHum() local c=GetChar() return c:FindFirstChild("Humanoid") end
local function WalkTo(pos) local hum = GetHum() if not hum then return end hum:MoveTo(pos) local t0 = tick() while (GetHRP().Position - pos).Magnitude > 8 and tick() - t0 < 20 do if not IsRunning and SeedActive == nil then return end hum:MoveTo(pos) task.wait(0.1) end end

local function FirePrompt(txt, dist) 
    local hrp = GetHRP() 
    local closestPrompt = nil
    local minDist = dist or 20
    
    for _, p in pairs(workspace:GetDescendants()) do 
        if p:IsA("ProximityPrompt") then 
            local full = (p.ActionText or "") .. " " .. (p.ObjectText or "") 
            if full:find(txt) then 
                local part = p.Parent 
                local pp = part.Position 
                if part:IsA("Model") then 
                    local main = part.PrimaryPart or part:FindFirstChildWhichIsA("BasePart") 
                    if main then pp = main.Position end 
                end 
                if pp then 
                    local d = (pp - hrp.Position).Magnitude
                    if d <= minDist then 
                        closestPrompt = p
                        minDist = d
                    end 
                end 
            end 
        end 
    end 
    
    if closestPrompt then
        pcall(function() 
            closestPrompt.HoldDuration = 0 
            fireproximityprompt(closestPrompt) 
        end) 
        task.wait(1)
        return true
    end
    return false
end

-- دالة ضغط زر E (كيبورد)
local function PressE()
    pcall(function()
        keypress(0x45) -- 0x45 هو كود زر E في الروبوكس
        task.wait(0.1)
        keyrelease(0x45)
    end)
end

local function ClickUI(txt, timeout)
    local t0 = tick()
    while tick() - t0 < (timeout or 3) do
        for _, v in pairs(LocalPlayer.PlayerGui:GetDescendants()) do
            if (v:IsA("TextButton") or v:IsA("ImageButton")) and v.Visible then
                local found = false
                if v.Name:find(txt) then found = true end
                if v:IsA("TextButton") and v.Text:find(txt) then found = true end
                for _, child in pairs(v:GetDescendants()) do
                    if child:IsA("TextLabel") and child.Text:find(txt) then
                        found = true
                        break
                    end
                end

                if found then
                    local x = v.AbsolutePosition.X + (v.AbsoluteSize.X / 2)
                    local y = v.AbsolutePosition.Y + (v.AbsoluteSize.Y / 2)
                    pcall(function() v:Activate() end)
                    pcall(function() 
                        VirtualInputManager:SendMouseButtonEvent(x, y, 0, true, game, 1) 
                        task.wait(0.1)
                        VirtualInputManager:SendMouseButtonEvent(x, y, 0, false, game, 1) 
                    end)
                    return true
                end
            end
        end
        task.wait(0.1)
    end
    return false
end

RunService.Stepped:Connect(function() 
    local char = LocalPlayer.Character 
    if char and IsRunning then 
        for _, p in pairs(char:GetDescendants()) do 
            if p:IsA("BasePart") and p.CanCollide then p.CanCollide = false end 
        end
    end 
end)

local function StopAll() 
    if IsRunning or SeedActive then 
        IsRunning = false SeedActive = nil 
        local hum = GetHum() if hum then hum.WalkSpeed = 16 hum:MoveTo(GetHRP().Position) end 
        pcall(function() keyrelease(0x57) end) 
        for _, t in pairs(SeedToggles) do if t and t.Set then pcall(function() t.Set(false,false) end) end end 
    end 
end

--// ================= 3. قسم البذور =================
local function SeedLoop(seedName) 
    task.spawn(function() 
        if not Save.Car then return end WalkTo(Save.Car) task.wait(0.5) 
        local bestSeat, bestDist = nil, 20 
        for _,v in pairs(workspace:GetDescendants()) do if v:IsA("VehicleSeat") then local d = (v.Position - Save.Car).Magnitude if d < bestDist then bestDist = d bestSeat = v end end end 
        if bestSeat then 
            bestSeat:Sit(GetHum()) task.wait(2)
            local gasBtn = nil for _,v in pairs(LocalPlayer.PlayerGui:GetDescendants()) do if v:IsA("TextButton") then local txt = v.Text or "" if txt:find("بنزين") then gasBtn = v break end end end 
            if gasBtn then local x, y = gasBtn.AbsolutePosition.X + (gasBtn.AbsoluteSize.X / 2), gasBtn.AbsolutePosition.Y + (gasBtn.AbsoluteSize.Y / 2) pcall(function() VirtualInputManager:SendMouseButtonEvent(x, y, 0, true, game, 1) end) end 
            pcall(function() keypress(0x57) end)
            local startPos = GetHRP().Position local carRoot = bestSeat.Parent.PrimaryPart or bestSeat.Parent:FindFirstChildWhichIsA("BasePart") 
            while SeedActive do if carRoot and (carRoot.Position - startPos).Magnitude >= FINAL_DISTANCE then break end task.wait(0.2) end 
            if gasBtn then local x, y = gasBtn.AbsolutePosition.X + (gasBtn.AbsoluteSize.X / 2), gasBtn.AbsolutePosition.Y + (gasBtn.AbsoluteSize.Y / 2) pcall(function() VirtualInputManager:SendMouseButtonEvent(x, y, 0, false, game, 1) end) end 
            pcall(function() keyrelease(0x57) end)
            if GetHum().SeatPart then GetHum().Sit = false end
        end 
        if SeedActive then SeedActive = nil end 
    end) 
end

local function ShowSeeds() 
    ClearContent() 
    MakeBtn(Content, "📌 تثبيت مكان السيارة", 0, Color3.fromRGB(255, 170, 0), function() local hrp = GetHRP() if hrp then Save.Car = hrp.Position Title.Text = "KSA | تم تثبيت السيارة" end end) 
    local function MakeSeedToggle(name, emoji, y) SeedToggles[name] = MakeToggle(Content, emoji.." "..name, y, SeedActive==name, function(on) if on then SeedActive=name for k,t in pairs(SeedToggles) do if k~=name then t.Set(false,false) end end SeedLoop(name) else if SeedActive==name then StopAll() end end end) end 
    MakeSeedToggle("ظلال", "🌑", 45) MakeSeedToggle("صحراء", "🏜️", 85) MakeSeedToggle("جليدي", "🐅", 125) 
end

--// ================= 4. قسم البيع التلقائي =================
local function FarmLoop() 
    while IsRunning do
        local boxCount = 0 
        
        while boxCount < 8 and IsRunning do 
            Title.Text = "جاري التحميل: " .. boxCount .. "/8"
            
            -- 1. المستودع
            WalkTo(Save.Warehouse) task.wait(1) 
            FirePrompt("خذ صندوق", 15) 
            ClickUI("خذ صندوق", 1) 
            task.wait(1.5) 
            
            -- 2. المزرعة
            if Save.Farm then
                Title.Text = "جاري حصاد التمر..."
                WalkTo(Save.Farm) task.wait(1)
                for i = 1, 3 do
                    FirePrompt("تمر", 15) 
                    FirePrompt("حصاد", 15) 
                    FirePrompt("أخذ", 15)
                    ClickUI("تمر", 1) 
                    task.wait(1.5)
                end
            end
            
            -- 3. الشنطة (مع ضغط E)
            Title.Text = "جاري تحميل الشنطة..."
            WalkTo(Save.Trunk) task.wait(1.5) 
            
            -- ضغط زر E تلقائي
            PressE()
            task.wait(1)
            
            -- محاولة الضغط على البرومبت أو الأزرار
            FirePrompt("فتح الحقيبة", 15) 
            task.wait(1)
            
            for attempt = 1, 3 do
                ClickUI("كرتون", 1)
                ClickUI("تحميل", 1)
                ClickUI("ضع", 1)
                ClickUI("وضع", 1)
                task.wait(1)
            end
            
            ClickUI("X", 1)
            ClickUI("اغلاق", 1)
            task.wait(1)
            
            boxCount = boxCount + 1 
        end 
        
        -- 4. البيع ورسبن السيارة
        if IsRunning then 
            Title.Text = "KSA | جاري التوجه للبائع..."
            WalkTo(Save.Seller) task.wait(2) 
            
            Title.Text = "KSA | استدعاء السيارة..."
            ClickUI("سيارتي", 3)
            task.wait(1.5)
            ClickUI("لكزس", 3)
            task.wait(1.5)
            ClickUI("لقد رسبت", 3)
            task.wait(3)
            ClickUI("X", 2)
            ClickUI("اغلاق", 2)
            ClickUI("إغلاق", 2)
            task.wait(2)
            
            Title.Text = "KSA | جاري البيع..."
            for i = 1, 5 do 
                FirePrompt("بيع", 15) 
                ClickUI("بيع", 1) 
                FirePrompt("تسليم", 15) 
                task.wait(1.5) 
            end 
        end 
        
        task.wait(3) 
    end 
end

local function ShowFarm() 
    ClearContent() 
    MakeBtn(Content,"📌 1. المستودع (الصندوق)", 0, Color3.fromRGB(0, 150, 255), function() local hrp=GetHRP() if hrp then Save.Warehouse=hrp.Position Title.Text = "KSA | تم التثبيت" end end) 
    MakeBtn(Content,"📌 2. المزرعة (التمر)", 35, Color3.fromRGB(0, 200, 100), function() local hrp=GetHRP() if hrp then Save.Farm=hrp.Position Title.Text = "KSA | تم التثبيت" end end) 
    MakeBtn(Content,"📌 3. الشنطة", 70, Color3.fromRGB(0, 150, 255), function() local hrp=GetHRP() if hrp then Save.Trunk=hrp.Position Title.Text = "KSA | تم التثبيت" end end) 
    MakeBtn(Content,"📌 4. البائع", 105, Color3.fromRGB(0, 150, 255), function() local hrp=GetHRP() if hrp then Save.Seller=hrp.Position Title.Text = "KSA | تم التثبيت" end end) 
    
    -- زر E التلقائي
    MakeToggle(Content, "🤖 زر E تلقائي عند الشنطة", 145, TrunkAutoE, function(on)
        TrunkAutoE = on
        if on then
            task.spawn(function()
                while TrunkAutoE do
                    task.wait(1)
                    if Save.Trunk and GetHRP() then
                        if (GetHRP().Position - Save.Trunk).Magnitude < 15 then
                            PressE()
                        end
                    end
                end
            end)
        end
    end)
    
    MakeBtn(Content,"🚀 ابدأ التحميل والبيع", 190, Color3.fromRGB(0, 170, 90), function() 
        if IsRunning or SeedActive then return end 
        if not Save.Warehouse or not Save.Trunk or not Save.Seller then Title.Text = "KSA | ثبت الأماكن أول!" return end 
        IsRunning = true task.spawn(FarmLoop) 
    end) 
    MakeBtn(Content,"🛑 إيقاف البيع", 235, Color3.fromRGB(200, 50, 50), function() IsRunning = false Title.Text = "KSA | تم الإيقاف" end) 
end

--// ================= 5. دالة فتح المتجر عن بعد =================
local function OpenSeedStoreRemote()
    Title.Text = "KSA | جاري البحث عن متجر التمور..."
    local found = false
    
    for _, v in pairs(workspace:GetDescendants()) do
        if v:IsA("ProximityPrompt") then
            local fullText = (v.ActionText or "") .. " " .. (v.ObjectText or "")
            if fullText:find("تسوق") or fullText:find("بذور") or fullText:find("تمر") or fullText:find("متجر") then
                pcall(function()
                    v.HoldDuration = 0
                    fireproximityprompt(v)
                end)
                found = true
                task.wait(0.5)
                break
            end
        end
    end

    if found then
        Title.Text = "KSA | تم فتح المتجر بنجاح"
    else
        Title.Text = "KSA | تعذر العثور على المتجر!"
    end
end

local function ShowTeleport()
    ClearContent()
    local TitleLbl = Instance.new("TextLabel") 
    TitleLbl.Size = UDim2.new(1, 0, 0, 40) 
    TitleLbl.BackgroundTransparency = 1 
    TitleLbl.Text = "🌀 قسم الانتقال" 
    TitleLbl.TextColor3 = NEON_CYAN
    TitleLbl.TextScaled = true 
    TitleLbl.Font = Enum.Font.GothamBlack 
    TitleLbl.Parent = Content 
    
    MakeBtn(Content, "🛒 فتح متجر التمور (عن بعد)", 60, Color3.fromRGB(255, 170, 0), function() 
        OpenSeedStoreRemote() 
    end)
    
    local InfoLbl = Instance.new("TextLabel") 
    InfoLbl.Size = UDim2.new(1, 0, 0, 30) 
    InfoLbl.Position = UDim2.new(0, 0, 0, 110) 
    InfoLbl.BackgroundTransparency = 1 
    InfoLbl.Text = "* يفتح المتجر بدون الحاجة للتحرك" 
    InfoLbl.TextColor3 = Color3.fromRGB(150, 150, 150) 
    InfoLbl.TextScaled = true 
    InfoLbl.Font = Enum.Font.Gotham 
    InfoLbl.Parent = Content 
end

--// ================= 6. قسم التعريف والإعدادات =================
local function ShowAbout() 
    ClearContent() 
    local TitleLbl = Instance.new("TextLabel") 
    TitleLbl.Size = UDim2.new(1, 0, 0, 40) 
    TitleLbl.BackgroundTransparency = 1 
    TitleLbl.Text = "مصمم ٩٠٧ (907)" 
    TitleLbl.TextColor3 = NEON_CYAN
    TitleLbl.TextScaled = true 
    TitleLbl.Font = Enum.Font.GothamBlack 
    TitleLbl.Parent = Content 
    
    local VerLbl = Instance.new("TextLabel") 
    VerLbl.Size = UDim2.new(1, 0, 0, 25) 
    VerLbl.Position = UDim2.new(0, 0, 0, 40) 
    VerLbl.BackgroundTransparency = 1 
    VerLbl.Text = "النسخة V1.9 - زر E تلقائي" 
    VerLbl.TextColor3 = Color3.fromRGB(200, 200, 200) 
    VerLbl.TextScaled = true 
    VerLbl.Font = Enum.Font.Gotham 
    VerLbl.Parent = Content 
    
    MakeBtn(Content, "💬 سيرفر KSA (ديسكورد)", 80, Color3.fromRGB(88, 101, 242), function() pcall(function() setclipboard(DISCORD_LINK) end) Title.Text = "KSA | تم نسخ الرابط!" end) 
end

local function ShowSettings()
    ClearContent()
    local TitleLbl = Instance.new("TextLabel") 
    TitleLbl.Size = UDim2.new(1, 0, 0, 40) 
    TitleLbl.BackgroundTransparency = 1 
    TitleLbl.Text = "⚙️ الإعدادات" 
    TitleLbl.TextColor3 = NEON_CYAN
    TitleLbl.TextScaled = true 
    TitleLbl.Font = Enum.Font.GothamBlack 
    TitleLbl.Parent = Content 
    
    MakeBtn(Content, "🛑 إيقاف الكل (Stop All)", 60, Color3.fromRGB(200, 50, 50), function() StopAll() Title.Text = "KSA | تم إيقاف الكل" end)
end

--// ================= 7. بناء القائمة =================
MakeLeftBtn("تعريف بالسكربت", "📜", 0, ShowAbout) 
MakeLeftBtn("بذور", "🌰", 55, ShowSeeds) 
MakeLeftBtn("زرع / بيع حصاد", "🌱", 110, ShowFarm) 
MakeLeftBtn("الانتقال", "🌀", 165, ShowTeleport)
MakeLeftBtn("قريباً", "🔒", 220, function() Title.Text = "KSA | قريباً..." end) 
MakeLeftBtn("الإعدادات", "⚙️", 275, ShowSettings)

ShowAbout()
print("KSA Loaded - V1.9 Auto E Added")
