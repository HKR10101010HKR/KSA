--// KSA | 907 | النسخة الذهبية (يفتح 8 ديسمبر، وينتهي فبراير 2027)
local Players = game:GetService("Players")
local LocalPlayer = Players.LocalPlayer
local RunService = game:GetService("RunService")
local VirtualUser = game:GetService("VirtualUser")
local TextChatService = game:GetService("TextChatService")
local VirtualInputManager = game:GetService("VirtualInputManager")

local DISCORD_LINK = "https://discord.gg/sqCaucchg"
local GOLD = Color3.fromRGB(255, 215, 0)

--// ================= إعدادات التاريخ =================
-- 1. تاريخ الفتح: 8 ديسمبر 2026، الساعة 12:00 ظهراً
local UNLOCK_TIME = os.time({year = 2026, month = 12, day = 8, hour = 12, min = 0, sec = 0})

-- 2. تاريخ القفل: 31 فبراير 2027، الساعة 12:00 ظهراً (نظام الوقت يحسبها 3 مارس)
local EXPIRE_TIME = os.time({year = 2027, month = 2, day = 31, hour = 12, min = 0, sec = 0})

if game.CoreGui:FindFirstChild("KSA_Lock") then game.CoreGui.KSA_Lock:Destroy() end
if game.CoreGui:FindFirstChild("KSA") then game.CoreGui.KSA:Destroy() end

local CurrentTime = os.time()

--// ================= 1. مرحلة ما قبل الفتح (قبل 8 ديسمبر) =================
if CurrentTime < UNLOCK_TIME then
    local WarnGui = Instance.new("ScreenGui")
    WarnGui.Name = "KSA_Lock" WarnGui.ResetOnSpawn = false WarnGui.Parent = game.CoreGui

    local Main = Instance.new("Frame")
    Main.Size = UDim2.new(0, 420, 0, 260)
    Main.Position = UDim2.new(0.5, -210, 0.5, -130)
    Main.BackgroundColor3 = Color3.fromRGB(15, 10, 5)
    Main.Parent = WarnGui
    Instance.new("UICorner", Main).CornerRadius = UDim.new(0, 10)
    
    local Stroke = Instance.new("UIStroke", Main)
    Stroke.Color = GOLD
    Stroke.Thickness = 3

    --// تم تعديل النص هنا (إشاعة -> والساعة)
    local Title = Instance.new("TextLabel")
    Title.Size = UDim2.new(1, -20, 0, 80)
    Title.Position = UDim2.new(0, 10, 0, 15)
    Title.BackgroundTransparency = 1
    Title.Text = "⚠️ سكربت ما يشتغل، لازم عضو سيرفر يزيد واحد والساعة ١٢ ظهر ٨ ديسمبر يفتح ‼️"
    Title.TextColor3 = Color3.fromRGB(255, 255, 255)
    Title.TextScaled = true
    Title.Font = Enum.Font.GothamBold
    Title.TextWrapped = true
    Title.Parent = Main

    local MemberStatus = Instance.new("TextLabel")
    MemberStatus.Size = UDim2.new(1, -20, 0, 30)
    MemberStatus.Position = UDim2.new(0, 10, 0, 100)
    MemberStatus.BackgroundTransparency = 1
    MemberStatus.Text = "أعضاء السيرفر: 59 / 60 (ينقص عضو واحد)"
    MemberStatus.TextColor3 = GOLD
    MemberStatus.TextScaled = true
    MemberStatus.Font = Enum.Font.GothamBold
    MemberStatus.Parent = Main

    local TimerLbl = Instance.new("TextLabel")
    TimerLbl.Size = UDim2.new(1, -20, 0, 30)
    TimerLbl.Position = UDim2.new(0, 10, 0, 135)
    TimerLbl.BackgroundTransparency = 1
    TimerLbl.Text = "جاري حساب الوقت..."
    TimerLbl.TextColor3 = Color3.fromRGB(255, 100, 100)
    TimerLbl.TextScaled = true
    TimerLbl.Font = Enum.Font.GothamBold
    TimerLbl.Parent = Main

    local JoinBtn = Instance.new("TextButton")
    JoinBtn.Size = UDim2.new(0, 250, 0, 40)
    JoinBtn.Position = UDim2.new(0.5, -125, 0, 190)
    JoinBtn.BackgroundColor3 = Color3.fromRGB(88, 101, 242)
    JoinBtn.Text = "📋 انسخ رابط سيرفر KSA"
    JoinBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
    JoinBtn.TextScaled = true
    JoinBtn.Font = Enum.Font.GothamBold
    JoinBtn.Parent = Main
    Instance.new("UICorner", JoinBtn).CornerRadius = UDim.new(0, 8)

    JoinBtn.MouseButton1Click:Connect(function()
        pcall(function() setclipboard(DISCORD_LINK) end)
        JoinBtn.Text = "✅ تم النسخ!"
        task.wait(2)
        JoinBtn.Text = "📋 انسخ رابط سيرفر KSA"
    end)

    -- حلقة المؤقت
    task.spawn(function()
        while WarnGui.Parent do
            local now = os.time()
            if now >= UNLOCK_TIME then
                WarnGui:Destroy()
                break
            end
            local timeLeft = UNLOCK_TIME - now
            local days = math.floor(timeLeft / 86400)
            local hours = math.floor((timeLeft % 86400) / 3600)
            local mins = math.floor((timeLeft % 3600) / 60)
            local secs = timeLeft % 60
            TimerLbl.Text = string.format("⏳ يفتح بعد: %d يوم و %02d:%02d:%02d", days, hours, mins, secs)
            task.wait(1)
        end
    end)

    return -- يوقف هنا وما يفتح السكربت
end

--// ================= 2. مرحلة القفل النهائي (بعد 31 فبراير 2027) =================
if CurrentTime >= EXPIRE_TIME then
    local LockGui = Instance.new("ScreenGui")
    LockGui.Name = "KSA_Lock" LockGui.ResetOnSpawn = false LockGui.Parent = game.CoreGui

    local F = Instance.new("Frame")
    F.Size = UDim2.new(0, 420, 0, 180)
    F.Position = UDim2.new(0.5, -210, 0.5, -90)
    F.BackgroundColor3 = Color3.fromRGB(20, 10, 10)
    F.Parent = LockGui
    Instance.new("UICorner", F).CornerRadius = UDim.new(0, 10)
    
    local S = Instance.new("UIStroke", F) S.Color = Color3.fromRGB(255, 50, 50) S.Thickness = 3

    local T = Instance.new("TextLabel")
    T.Size = UDim2.new(1, -20, 0, 60)
    T.Position = UDim2.new(0, 10, 0, 15)
    T.BackgroundTransparency = 1
    T.Text = "⛔ انتهت صلاحية السكربت. يرجى التوجه للسيرفر لطلب نسخة جديدة."
    T.TextColor3 = Color3.fromRGB(255, 50, 50)
    T.TextScaled = true
    T.Font = Enum.Font.GothamBold
    T.TextWrapped = true
    T.Parent = F

    local CopyBtn = Instance.new("TextButton")
    CopyBtn.Size = UDim2.new(0, 250, 0, 45)
    CopyBtn.Position = UDim2.new(0.5, -125, 0, 100)
    CopyBtn.BackgroundColor3 = Color3.fromRGB(200, 50, 50)
    CopyBtn.Text = "📋 انسخ رابط السيرفر"
    CopyBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
    CopyBtn.TextScaled = true
    CopyBtn.Font = Enum.Font.GothamBold
    CopyBtn.Parent = F
    Instance.new("UICorner", CopyBtn).CornerRadius = UDim.new(0, 8)

    CopyBtn.MouseButton1Click:Connect(function()
        pcall(function() setclipboard(DISCORD_LINK) end)
        CopyBtn.Text = "✅ تم النسخ!"
        task.wait(2)
        CopyBtn.Text = "📋 انسخ رابط السيرفر"
    end)

    return -- يوقف هنا
end

--// ================= 3. مرحلة الفتح (من 8 ديسمبر إلى فبراير 2027) =================
local Gui = Instance.new("ScreenGui") Gui.Name="KSA" Gui.ResetOnSpawn=false Gui.Parent=game.CoreGui

getgenv().KSA_Save = getgenv().KSA_Save or {Warehouse=nil, Trunk=nil, Seller=nil, Driver=nil, Car=nil}
local Save = getgenv().KSA_Save
local IsRunning = false
local SeedActive = nil
local SeedToggles = {}
local FINAL_DISTANCE = 25000
local DARK_BG = Color3.fromRGB(15, 10, 5)
local DARK_FRAME = Color3.fromRGB(25, 18, 10)

-- تصميم الواجهة الذهبية
local Main = Instance.new("Frame") Main.Size = UDim2.new(0, 620, 0, 380) Main.Position = UDim2.new(0.5, -310, 0.5, -190) Main.BackgroundColor3 = DARK_BG Main.Active = true Main.Draggable = true Main.Parent = Gui Instance.new("UICorner", Main).CornerRadius = UDim.new(0, 15)
local Stroke = Instance.new("UIStroke", Main) Stroke.Color = GOLD Stroke.Thickness = 3
local Title = Instance.new("TextLabel") Title.Size = UDim2.new(1, 0, 0, 50) Title.BackgroundTransparency = 1 Title.Text = "KSA | 907" Title.TextColor3 = GOLD Title.TextScaled = true Title.Font = Enum.Font.GothamBlack Title.Parent = Main

local MinimizeBtn = Instance.new("TextButton") MinimizeBtn.Size = UDim2.new(0, 30, 0, 30) MinimizeBtn.Position = UDim2.new(1, -80, 0, 10) MinimizeBtn.BackgroundColor3 = GOLD MinimizeBtn.Text = "_" MinimizeBtn.TextColor3 = Color3.fromRGB(0, 0, 0) MinimizeBtn.TextScaled = true MinimizeBtn.Font = Enum.Font.GothamBlack MinimizeBtn.Parent = Main Instance.new("UICorner", MinimizeBtn).CornerRadius = UDim.new(0, 6)
local CloseBtn = Instance.new("TextButton") CloseBtn.Size = UDim2.new(0, 30, 0, 30) CloseBtn.Position = UDim2.new(1, -40, 0, 10) CloseBtn.BackgroundColor3 = Color3.fromRGB(200, 50, 50) CloseBtn.Text = "X" CloseBtn.TextColor3 = Color3.new(1,1,1) CloseBtn.TextScaled = true CloseBtn.Font = Enum.Font.GothamBlack CloseBtn.Parent = Main Instance.new("UICorner", CloseBtn).CornerRadius = UDim.new(0, 6)
CloseBtn.MouseButton1Click:Connect(function() Gui:Destroy() end)

local Mini = Instance.new("TextButton") Mini.Size = UDim2.new(0, 50, 0, 50) Mini.Position = UDim2.new(0, 20, 0, 100) Mini.BackgroundColor3 = DARK_BG Mini.Text = "KSA" Mini.TextColor3 = GOLD Mini.TextScaled = true Mini.Font = Enum.Font.GothamBlack Mini.Active = true Mini.Draggable = true Mini.Visible = false Mini.Parent = Gui Instance.new("UICorner", Mini).CornerRadius = UDim.new(0, 10)
local MiniStroke = Instance.new("UIStroke", Mini) MiniStroke.Color = GOLD MiniStroke.Thickness = 2
MinimizeBtn.MouseButton1Click:Connect(function() Main.Visible = false Mini.Visible = true end) Mini.MouseButton1Click:Connect(function() Mini.Visible = false Main.Visible = true end)

local Left = Instance.new("Frame") Left.Size = UDim2.new(0, 180, 0, 320) Left.Position = UDim2.new(0, 10, 0, 50) Left.BackgroundTransparency = 1 Left.Parent = Main
local Right = Instance.new("Frame") Right.Size = UDim2.new(0, 410, 0, 320) Right.Position = UDim2.new(0, 200, 0, 50) Right.BackgroundColor3 = DARK_FRAME Right.Parent = Main Instance.new("UICorner", Right).CornerRadius = UDim.new(0, 10) local RightStroke = Instance.new("UIStroke", Right) RightStroke.Color = GOLD RightStroke.Thickness = 2 RightStroke.Transparency = 0.3
local Content = Instance.new("Frame") Content.Size = UDim2.new(1, -20, 1, -20) Content.Position = UDim2.new(0, 10, 0, 10) Content.BackgroundTransparency = 1 Content.Parent = Right

local function ClearContent() for _,v in pairs(Content:GetChildren()) do v:Destroy() end end
local function MakeLeftBtn(txt, y, func) local b = Instance.new("TextButton") b.Size = UDim2.new(1, 0, 0, 45) b.Position = UDim2.new(0, 0, 0, y) b.BackgroundColor3 = Color3.fromRGB(30, 20, 10) b.Text = txt b.TextColor3 = GOLD b.TextScaled = true b.Font = Enum.Font.GothamBold b.Parent = Left Instance.new("UICorner", b).CornerRadius = UDim.new(0, 8) local bStroke = Instance.new("UIStroke", b) bStroke.Color = GOLD bStroke.Thickness = 1.5 bStroke.Transparency = 0.5 b.MouseButton1Click:Connect(func) return b end
local function MakeBtn(parent, txt, y, color, func) local b = Instance.new("TextButton") b.Size = UDim2.new(1, 0, 0, 35) b.Position = UDim2.new(0, 0, 0, y) b.BackgroundColor3 = color b.Text = txt b.TextColor3 = Color3.fromRGB(0, 0, 0) b.TextScaled = true b.Font = Enum.Font.GothamBold b.Parent = parent Instance.new("UICorner", b).CornerRadius = UDim.new(0, 8) b.MouseButton1Click:Connect(func) return b end
local function MakeToggle(parent, txt, y, defaultOn, onChange) local state = defaultOn or false local Row = Instance.new("Frame") Row.Size = UDim2.new(1, 0, 0, 40) Row.Position = UDim2.new(0, 0, 0, y) Row.BackgroundColor3 = Color3.fromRGB(40, 30, 15) Row.Parent = parent Instance.new("UICorner", Row).CornerRadius = UDim.new(0, 8) local Lbl = Instance.new("TextLabel") Lbl.Size = UDim2.new(1, -70, 0, 40) Lbl.Position = UDim2.new(0, 10, 0, 0) Lbl.BackgroundTransparency = 1 Lbl.Text = txt Lbl.TextColor3 = Color3.new(1,1,1) Lbl.TextScaled = true Lbl.Font = Enum.Font.GothamBold Lbl.TextXAlignment = Enum.TextXAlignment.Left Lbl.Parent = Row local ToggleBg = Instance.new("TextButton") ToggleBg.Size = UDim2.new(0, 50, 0, 24) ToggleBg.Position = UDim2.new(1, -60, 0.5, -12) ToggleBg.BackgroundColor3 = state and GOLD or Color3.fromRGB(100, 100, 100) ToggleBg.Text = "" ToggleBg.Parent = Row Instance.new("UICorner", ToggleBg).CornerRadius = UDim.new(0, 12) local Circle = Instance.new("Frame") Circle.Size = UDim2.new(0, 20, 0, 20) Circle.Position = state and UDim2.new(1, -22, 0.5, -10) or UDim2.new(0, 2, 0.5, -10) Circle.BackgroundColor3 = Color3.new(1,1,1) Circle.Parent = ToggleBg Instance.new("UICorner", Circle).CornerRadius = UDim.new(0, 10) local function SetState(ns, call) state = ns ToggleBg.BackgroundColor3 = state and GOLD or Color3.fromRGB(100, 100, 100) Circle.Position = state and UDim2.new(1, -22, 0.5, -10) or UDim2.new(0, 2, 0.5, -10) if call ~= false and onChange then onChange(state) end end ToggleBg.MouseButton1Click:Connect(function() SetState(not state) end) return {Set=SetState, Get=function() return state end} end

--// الكود الأساسي للسكربت
local function GetChar() return LocalPlayer.Character or LocalPlayer.CharacterAdded:Wait() end
local function GetHRP() local c=GetChar() return c:FindFirstChild("HumanoidRootPart") end
local function GetHum() local c=GetChar() return c:FindFirstChild("Humanoid") end
local function WalkTo(pos) local hum = GetHum() if not hum then return end hum:MoveTo(pos) local t0 = tick() while (GetHRP().Position - pos).Magnitude > 8 and tick() - t0 < 15 do if not IsRunning and SeedActive == nil then return end hum:MoveTo(pos) task.wait(0.1) end end
local function FirePrompt(txt, dist) local hrp = GetHRP() for _, p in pairs(workspace:GetDescendants()) do if p:IsA("ProximityPrompt") then local full = (p.ActionText or "") .. " " .. (p.ObjectText or "") if full:find(txt) then local part = p.Parent local pp = part.Position if part:IsA("Model") then local main = part.PrimaryPart or part:FindFirstChildWhichIsA("BasePart") if main then pp = main.Position end end if pp and (pp - hrp.Position).Magnitude < (dist or 35) then pcall(function() p.HoldDuration = 0 fireproximityprompt(p) end) task.wait(0.5) return true end end end end return false end
RunService.Stepped:Connect(function() local char = LocalPlayer.Character if char and (IsRunning or SeedActive) then for _, p in pairs(char:GetDescendants()) do if p:IsA("BasePart") then p.CanCollide = false end end end end)
local function StopAll(reason) if IsRunning or SeedActive then IsRunning = false SeedActive = nil local hum = GetHum() if hum then hum.WalkSpeed = 16 hum:MoveTo(GetHRP().Position) end for _, t in pairs(SeedToggles) do if t and t.Set then pcall(function() t.Set(false,false) end) end end end end

--// البذور
local function DriveCar25Km(carSeat) local hum = GetHum() if not hum or not carSeat then return end carSeat:Sit(hum) task.wait(2) if not hum.SeatPart then return end local gasBtn = nil for _,v in pairs(LocalPlayer.PlayerGui:GetDescendants()) do if v:IsA("TextButton") or v:IsA("ImageButton") then local txt = v:IsA("TextButton") and (v.Text or "") or "" if txt:find("بنزين") or v.Name:find("Gas") then gasBtn = v break end end end if gasBtn then local x, y = gasBtn.AbsolutePosition.X + (gasBtn.AbsoluteSize.X / 2), gasBtn.AbsolutePosition.Y + (gasBtn.AbsoluteSize.Y / 2) pcall(function() VirtualInputManager:SendMouseButtonEvent(x, y, 0, true, game, 1) end) end local startPos = GetHRP().Position local carRoot = carSeat.Parent.PrimaryPart or carSeat.Parent:FindFirstChildWhichIsA("BasePart") while SeedActive do if hum.SeatPart and hum.SeatPart:IsA("VehicleSeat") then hum.SeatPart.Throttle = 1 end if carRoot then local dist = (carRoot.Position - startPos).Magnitude if dist >= FINAL_DISTANCE then break end end task.wait(0.2) end if gasBtn then local x, y = gasBtn.AbsolutePosition.X + (gasBtn.AbsoluteSize.X / 2), gasBtn.AbsolutePosition.Y + (gasBtn.AbsoluteSize.Y / 2) pcall(function() VirtualInputManager:SendMouseButtonEvent(x, y, 0, false, game, 1) end) end if hum.SeatPart then hum.Sit = false end end
local function SeedLoop(seedName) task.spawn(function() if not Save.Car then return end WalkTo(Save.Car) task.wait(0.5) local bestSeat, bestDist = nil, 20 for _,v in pairs(workspace:GetDescendants()) do if v:IsA("VehicleSeat") then local d = (v.Position - Save.Car).Magnitude if d < bestDist then bestDist = d bestSeat = v end end end if bestSeat then if SeedActive then DriveCar25Km(bestSeat) end end if SeedActive then SeedActive = nil if SeedToggles[seedName] then SeedToggles[seedName].Set(false,false) end end end) end
local function ShowSeeds() ClearContent() MakeBtn(Content, "📌 تثبيت مكان السيارة (قف عندها)", 0, GOLD, function() local hrp = GetHRP() if hrp then Save.Car = hrp.Position Title.Text = "KSA | تم تثبيت السيارة" end end) local function MakeSeedToggle(name, emoji, y) SeedToggles[name] = MakeToggle(Content, emoji.." "..name, y, SeedActive==name, function(on) if on then SeedActive=name for k,t in pairs(SeedToggles) do if k~=name then t.Set(false,false) end end SeedLoop(name) else if SeedActive==name then StopAll("إيقاف") end end end) end MakeSeedToggle("ظلال", "🌑", 50) MakeSeedToggle("صحراء", "🏜️", 95) MakeSeedToggle("جليدي", "🐅", 140) end

--// البيع
local function DriveToSeller() WalkTo(Save.Driver) task.wait(1) FirePrompt("قيادة", 20) task.wait(3) local gasBtn = nil for _, v in pairs(LocalPlayer.PlayerGui:GetDescendants()) do if v:IsA("TextButton") or v:IsA("ImageButton") then local txt = v:IsA("TextButton") and (v.Text or "") or "" if txt:find("بنزين") or v.Name:find("Gas") then gasBtn = v break end end end if gasBtn then local x, y = gasBtn.AbsolutePosition.X + (gasBtn.AbsoluteSize.X / 2), gasBtn.AbsolutePosition.Y + (gasBtn.AbsoluteSize.Y / 2) pcall(function() VirtualInputManager:SendMouseButtonEvent(x, y, 0, true, game, 1) end) local t0 = tick() while (GetHRP().Position - Save.Seller).Magnitude > 30 and tick() - t0 < 25 do if not IsRunning then break end task.wait(0.5) end pcall(function() VirtualInputManager:SendMouseButtonEvent(x, y, 0, false, game, 1) end) end local hum = GetHum() if hum and hum.SeatPart then hum.Jump = true end task.wait(2) end
local function FarmLoop() local boxCount = 0 while boxCount < 8 and IsRunning do WalkTo(Save.Warehouse) task.wait(0.5) FirePrompt("خذ صندوق", 35) task.wait(1) WalkTo(Save.Trunk) task.wait(0.5) FirePrompt("فتح", 35) task.wait(1.5) FirePrompt("كرتون", 35) FirePrompt("ضع", 35) task.wait(1.5) boxCount = boxCount + 1 end if IsRunning then DriveToSeller() WalkTo(Save.Seller) task.wait(1) for i = 1, 5 do FirePrompt("بيع", 35) FirePrompt("تسليم", 35) task.wait(1) end end IsRunning = false end
local function ShowFarm() ClearContent() MakeBtn(Content,"📌 1. تثبيت المستودع", 0, GOLD, function() local hrp=GetHRP() if hrp then Save.Warehouse=hrp.Position Title.Text = "KSA | تم تثبيت المستودع" end end) MakeBtn(Content,"📌 2. تثبيت الشنطة", 40, GOLD, function() local hrp=GetHRP() if hrp then Save.Trunk=hrp.Position Title.Text = "KSA | تم تثبيت الشنطة" end end) MakeBtn(Content,"📌 3. تثبيت البائع", 80, GOLD, function() local hrp=GetHRP() if hrp then Save.Seller=hrp.Position Title.Text = "KSA | تم تثبيت البائع" end end) MakeBtn(Content,"📌 4. تثبيت القيادة", 120, GOLD, function() local hrp=GetHRP() if hrp then Save.Driver=hrp.Position Title.Text = "KSA | تم تثبيت القيادة" end end) MakeBtn(Content,"🚀 ابدأ التحميل والبيع", 170, GOLD, function() if IsRunning or SeedActive then return end if not Save.Warehouse or not Save.Trunk or not Save.Seller or not Save.Driver then Title.Text = "KSA | ثبت الأماكن أول!" return end IsRunning = true task.spawn(FarmLoop) end) end

--// التعريف
local function ShowAbout() ClearContent() local TitleLbl = Instance.new("TextLabel") TitleLbl.Size = UDim2.new(1, 0, 0, 40) TitleLbl.BackgroundTransparency = 1 TitleLbl.Text = "مصمم ٩٠٧ (907)" TitleLbl.TextColor3 = GOLD TitleLbl.TextScaled = true TitleLbl.Font = Enum.Font.GothamBlack TitleLbl.Parent = Content local VerLbl = Instance.new("TextLabel") VerLbl.Size = UDim2.new(1, 0, 0, 25) VerLbl.Position = UDim2.new(0, 0, 0, 40) VerLbl.BackgroundTransparency = 1 VerLbl.Text = "النسخة الذهبية - V1.0" VerLbl.TextColor3 = Color3.fromRGB(200, 200, 200) VerLbl.TextScaled = true VerLbl.Font = Enum.Font.Gotham VerLbl.Parent = Content MakeBtn(Content, "💬 سيرفر KSA", 80, GOLD, function() pcall(function() setclipboard(DISCORD_LINK) end) Title.Text = "KSA | تم نسخ الرابط!" end) TimerLabel = Instance.new("TextLabel") TimerLabel.Size = UDim2.new(1, 0, 0, 30) TimerLabel.Position = UDim2.new(0, 0, 0, 130) TimerLabel.BackgroundTransparency = 1 TimerLabel.Text = "الوقت شغال ✅" TimerLabel.TextColor3 = GOLD TimerLabel.TextScaled = true TimerLabel.Font = Enum.Font.GothamBold TimerLabel.Parent = Content end

MakeLeftBtn("📜 تعريف بالسكربت", 10, ShowAbout) MakeLeftBtn("🌰 بذور", 65, ShowSeeds) MakeLeftBtn("🌱 زرع / بيع حصاد", 120, ShowFarm) MakeLeftBtn("🔒 قريباً 4", 175, function() end) MakeLeftBtn("🔒 قريباً 5", 230, function() end) MakeLeftBtn("🔒 قريباً 6", 285, function() end)
ShowAbout()
print("KSA Golden Loaded - Unlocked & Expiry Set to Feb 2027")
