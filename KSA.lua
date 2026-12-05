--// V25 | KSA | 11 Dec 7:50 Makkah | ينقص حتى لو مو متصل
--// القفل ثابت ما يتغير ابدا

local TARGET = 1797007800 -- 11 ديسمبر 2026 الساعة 7:50 مساء مكة
local Players = game:GetService("Players")
local TweenService = game:GetService("TweenService")
local PathfindingService = game:GetService("PathfindingService")
local LocalPlayer = Players.LocalPlayer

--// ===== 1. القفل + العدّاد =====
local function GetRemaining()
    return TARGET - os.time()
end

local function FormatTime(sec)
    if sec <= 0 then return "مفتوح!" end
    local d = math.floor(sec / 86400)
    local h = math.floor((sec % 86400) / 3600)
    local m = math.floor((sec % 3600) / 60)
    local s = sec % 60
    return string.format("%d يوم : %02d ساعة : %02d دقيقة : %02d ثانية", d, h, m, s)
end

-- واجهة القفل
local LockGui = Instance.new("ScreenGui")
LockGui.Name = "KSALock"
LockGui.ResetOnSpawn = false
LockGui.Parent = game.CoreGui

local LockFrame = Instance.new("Frame")
LockFrame.Size = UDim2.new(0, 380, 0, 200)
LockFrame.Position = UDim2.new(0.5, -190, 0.5, -100)
LockFrame.BackgroundColor3 = Color3.fromRGB(15, 15, 20)
LockFrame.BorderSizePixel = 0
LockFrame.Parent = LockGui
Instance.new("UICorner", LockFrame).CornerRadius = UDim.new(0, 16)

local LockTitle = Instance.new("TextLabel")
LockTitle.Size = UDim2.new(1, 0, 0, 50)
LockTitle.BackgroundTransparency = 1
LockTitle.Text = "🔒 KSA - V25"
LockTitle.TextColor3 = Color3.fromRGB(255,255,255)
LockTitle.TextScaled = true
LockTitle.Font = Enum.Font.GothamBold
LockTitle.Parent = LockFrame

local LockTimer = Instance.new("TextLabel")
LockTimer.Size = UDim2.new(1, -20, 0, 60)
LockTimer.Position = UDim2.new(0, 10, 0, 60)
LockTimer.BackgroundTransparency = 1
LockTimer.TextColor3 = Color3.fromRGB(0, 255, 150)
LockTimer.TextScaled = true
LockTimer.Font = Enum.Font.GothamBold
LockTimer.Parent = LockFrame

local LockInfo = Instance.new("TextLabel")
LockInfo.Size = UDim2.new(1, -20, 0, 40)
LockInfo.Position = UDim2.new(0, 10, 0, 130)
LockInfo.BackgroundTransparency = 1
LockInfo.Text = "يفتح 11 ديسمبر 7:50 مساء مكة\nالوقت ينقص حتى لو مو متصل"
LockInfo.TextColor3 = Color3.fromRGB(200,200,200)
LockInfo.TextScaled = true
LockInfo.Font = Enum.Font.Gotham
LockInfo.Parent = LockFrame

--// اذا لسا ما جا الوقت، وقف هنا ولا تشغل اي شي
if os.time() < TARGET then
    task.spawn(function()
        while os.time() < TARGET do
            LockTimer.Text = FormatTime(GetRemaining())
            task.wait(1)
        end
        LockGui:Destroy()
    end)
    -- ننتظر لين يفتح
    repeat task.wait(1) until os.time() >= TARGET
end
LockGui:Destroy()

--// ===== 2. من هنا يبدأ السكربت الحقيقي بعد الفتح =====
local ScreenGui = Instance.new("ScreenGui")
ScreenGui.Name = "KSAV25"
ScreenGui.ResetOnSpawn = false
ScreenGui.Parent = game.CoreGui

local Main = Instance.new("Frame")
Main.Size = UDim2.new(0, 340, 0, 380)
Main.Position = UDim2.new(0.5, -170, 0.5, -190)
Main.BackgroundColor3 = Color3.fromRGB(18, 18, 25)
Main.BorderSizePixel = 0
Main.Parent = ScreenGui
Instance.new("UICorner", Main).CornerRadius = UDim.new(0, 14)

local function MakeLabel(txt, y, size)
    local l = Instance.new("TextLabel")
    l.Size = UDim2.new(1, -20, 0, size)
    l.Position = UDim2.new(0, 10, 0, y)
    l.BackgroundTransparency = 1
    l.Text = txt
    l.TextColor3 = Color3.fromRGB(255,255,255)
    l.TextScaled = true
    l.Font = Enum.Font.GothamBold
    l.Parent = Main
    return l
end

local function MakeButton(txt, y, color)
    local b = Instance.new("TextButton")
    b.Size = UDim2.new(1, -20, 0, 45)
    b.Position = UDim2.new(0, 10, 0, y)
    b.BackgroundColor3 = color
    b.Text = txt
    b.TextColor3 = Color3.fromRGB(255,255,255)
    b.TextScaled = true
    b.Font = Enum.Font.GothamBold
    b.Parent = Main
    Instance.new("UICorner", b).CornerRadius = UDim.new(0, 10)
    return b
end

MakeLabel("🌴 KSA - V25", 10, 35)

--// ===== 3. زر بيع تلقائي - مصلح =====
local AutoSell = false
local SellBtn = MakeButton("بيع تلقائي: متوقف ❌", 55, Color3.fromRGB(200, 50, 50))

local function GetBagFull()
    -- حاول تكشف الشنطة من الـ GUI حق اللعبة
    -- اذا ما لقيته، يرجع false عشان ما يبيع غلط
    local gui = LocalPlayer:FindFirstChild("PlayerGui")
    if not gui then return false end
    -- هنا نحط كشف عام: اذا الشنطة فل، اللعبة عادة تطلع 100% او Full
    -- نعتمد على الـ Backpack / قيمة Inventory اذا موجودة
    return false
end

local function DoSell()
    -- اضغط زر البيع في اللعبة - غير اسم الزر حسب لعبتك اذا اختلف
    local gui = LocalPlayer.PlayerGui
    for _, v in pairs(gui:GetDescendants()) do
        if v:IsA("TextButton") and (v.Text:lower():find("sell") or v.Text:find("بيع")) then
            pcall(function() v:Activate() end)
        end
    end
    -- اذا اللعبة فيها Remote للبيع، فعله هنا
    local remotes = game.ReplicatedStorage:GetDescendants()
    for _, r in pairs(remotes) do
        if r:IsA("RemoteEvent") and r.Name:lower():find("sell") then
            pcall(function() r:FireServer() end)
        end
    end
end

SellBtn.MouseButton1Click:Connect(function()
    AutoSell = not AutoSell
    if AutoSell then
        SellBtn.Text = "بيع تلقائي: شغال ✅"
        SellBtn.BackgroundColor3 = Color3.fromRGB(0, 180, 90)
    else
        SellBtn.Text = "بيع تلقائي: متوقف ❌"
        SellBtn.BackgroundColor3 = Color3.fromRGB(200, 50, 50)
    end
end)

--// ===== 4. خيارين تحت زر البيع =====
MakeLabel("اختر طريقة الشغل:", 115, 25)

local Mode = "تسلق نخلة" -- الافتراضي
local ModeBtn1 = MakeButton("✅ تسلق نخلة", 145, Color3.fromRGB(0, 150, 255))
local ModeBtn2 = MakeButton("إزالة السلالم", 195, Color3.fromRGB(80, 80, 90))

local function UpdateModeUI()
    if Mode == "تسلق نخلة" then
        ModeBtn1.Text = "✅ تسلق نخلة"
        ModeBtn1.BackgroundColor3 = Color3.fromRGB(0, 150, 255)
        ModeBtn2.Text = "إزالة السلالم"
        ModeBtn2.BackgroundColor3 = Color3.fromRGB(80, 80, 90)
    else
        ModeBtn1.Text = "تسلق نخلة"
        ModeBtn1.BackgroundColor3 = Color3.fromRGB(80, 80, 90)
        ModeBtn2.Text = "✅ إزالة السلالم"
        ModeBtn2.BackgroundColor3 = Color3.fromRGB(0, 150, 255)
    end
end

ModeBtn1.MouseButton1Click:Connect(function() Mode = "تسلق نخلة" UpdateModeUI() end)
ModeBtn2.MouseButton1Click:Connect(function() Mode = "إزالة السلالم" UpdateModeUI() end)

--// ===== 5. دوال النخلة =====
local function GetChar()
    return LocalPlayer.Character or LocalPlayer.CharacterAdded:Wait()
end

local function GoTo(pos)
    local char = GetChar()
    local hrp = char:FindFirstChild("HumanoidRootPart")
    if not hrp then return end
    local tween = TweenService:Create(hrp, TweenInfo.new((hrp.Position - pos).Magnitude / 25, Enum.EasingStyle.Linear), {CFrame = CFrame.new(pos)})
    tween:Play()
    tween.Completed:Wait()
end

local function FindSmallPalm()
    -- يدور على اقرب نخلة صغيرة / وسط
    local best, bestDist = nil, math.huge
    local char = GetChar()
    local hrp = char:FindFirstChild("HumanoidRootPart")
    if not hrp then return nil end
    for _, v in pairs(workspace:GetDescendants()) do
        if v:IsA("Model") and (v.Name:lower():find("palm") or v.Name:find("نخلة") or v.Name:lower():find("date")) then
            local primary = v.PrimaryPart or v:FindFirstChildWhichIsA("BasePart")
            if primary then
                local sizeY = v:GetExtentsSize().Y
                -- اهم شي: صغيرة وسط شوي، مو كبيرة مرة
                if sizeY > 8 and sizeY < 28 then
                    local d = (primary.Position - hrp.Position).Magnitude
                    if d < bestDist then bestDist = d best = v end
                end
            end
        end
    end
    return best
end

local function PressBag()
    -- يضغط زر الشنطة
    local gui = LocalPlayer.PlayerGui
    for _, v in pairs(gui:GetDescendants()) do
        if v:IsA("TextButton") or v:IsA("ImageButton") then
            if v.Name:lower():find("bag") or v.Name:lower():find("backpack") or v.Name:find("شنطة") then
                pcall(function() v:Activate() end)
                task.wait(0.5)
                return true
            end
        end
    end
    -- اذا ما فيه زر، جرب زر E
    return false
end

local function ClimbPalm(palm)
    if not palm then return end
    local primary = palm.PrimaryPart or palm:FindFirstChildWhichIsA("BasePart")
    if not primary then return end
    -- روح عند النخلة
    GoTo(primary.Position + Vector3.new(2, 0, 2))
    task.wait(0.5)
    -- اضغط شنطة واتسلق
    PressBag()
    task.wait(0.5)
    local char = GetChar()
    local hrp = char:FindFirstChild("HumanoidRootPart")
    if hrp then
        -- اطلع فوق النخلة
        local topPos = primary.Position + Vector3.new(0, palm:GetExtentsSize().Y + 2, 0)
        local tween = TweenService:Create(hrp, TweenInfo.new(2, Enum.EasingStyle.Linear), {CFrame = CFrame.new(topPos)})
        tween:Play()
        tween.Completed:Wait()
    end
    task.wait(0.5)
    -- اقطف تمر - اضغط كل ازرار القطف القريبة
    for _, v in pairs(workspace:GetDescendants()) do
        if v:IsA("ProximityPrompt") then
            local dist = (v.Parent:GetPivot().Position - primary.Position).Magnitude
            if dist < 20 then pcall(function() fireproximityprompt(v) end) end
        end
    end
    task.wait(1)
end

local function DoLadderMode()
    -- 1. روح عند السلالم وشيلها
    local ladder = nil
    for _, v in pairs(workspace:GetDescendants()) do
        if v.Name:lower():find("ladder") or v.Name:find("سلم") then
            ladder = v break
        end
    end
    if ladder then
        local part = ladder:IsA("Model") and (ladder.PrimaryPart or ladder:FindFirstChildWhichIsA("BasePart")) or ladder
        if part then GoTo(part.Position + Vector3.new(2,0,2)) end
        task.wait(0.5)
        -- اضغط E / Prompt لاخذ السلم
        for _, p in pairs(workspace:GetDescendants()) do
            if p:IsA("ProximityPrompt") then
                pcall(function() fireproximityprompt(p) end)
            end
        end
        task.wait(0.5)
    end
    -- 2. روح عند نخلة صغيرة وسط وحط السلم
    local palm = FindSmallPalm()
    if palm then
        local primary = palm.PrimaryPart or palm:FindFirstChildWhichIsA("BasePart")
        GoTo(primary.Position + Vector3.new(3,0,3))
        task.wait(0.5)
        -- حط السلم (اضغط زر وضع)
        PressBag()
        task.wait(0.5)
        ClimbPalm(palm)
    end
end

--// ===== 6. زر تشغيل =====
local Running = false
local StartBtn = MakeButton("ابدأ الشغل ▶️", 260, Color3.fromRGB(0, 200, 100))
local StatusLabel = MakeLabel("الحالة: واقف", 315, 25)

StartBtn.MouseButton1Click:Connect(function()
    Running = not Running
    if Running then
        StartBtn.Text = "إيقاف ⏹️"
        StatusLabel.Text = "الحالة: شغال - " .. Mode
        task.spawn(function()
            while Running do
                local palm = FindSmallPalm()
                if Mode == "تسلق نخلة" then
                    StatusLabel.Text = "الحالة: رايح للنخلة 🌴"
                    if palm then ClimbPalm(palm) end
                else
                    StatusLabel.Text = "الحالة: اجيب السلالم 🪜"
                    DoLadderMode()
                end
                -- اذا البيع التلقائي شغال، يبيع بعد كل نخلة
                if AutoSell then
                    StatusLabel.Text = "الحالة: يبيع... 💰"
                    DoSell()
                end
                StatusLabel.Text = "الحالة: يكمل مهماته..."
                task.wait(2)
            end
            StatusLabel.Text = "الحالة: واقف"
        end)
    else
        StartBtn.Text = "ابدأ الشغل ▶️"
        StatusLabel.Text = "الحالة: واقف"
    end
end)

print("KSA V25 Loaded - Opens 11 Dec 7:50 Makkah")
