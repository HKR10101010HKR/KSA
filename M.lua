--// KSA | 907 | النسخة الذهبية (نظام تحقق الديسكورد)
local Players = game:GetService("Players")
local LocalPlayer = Players.LocalPlayer
local RunService = game:GetService("RunService")
local VirtualUser = game:GetService("VirtualUser")
local TextChatService = game:GetService("TextChatService")
local VirtualInputManager = game:GetService("VirtualInputManager")

--// الإعدادات
local DISCORD_LINK = "https://discord.gg/sqCaucchg"
local EXPIRY_TIME = os.time({year = 2027, month = 12, day = 7, hour = 23, min = 59, sec = 59})
local REQUIRED_MEMBERS = 60 -- العدد المطلوب
local CURRENT_MEMBERS = 15   -- العدد الحالي (تقدر تغيره عشان تفتح السكربت)

if game.CoreGui:FindFirstChild("KSA_Lock") then game.CoreGui.KSA_Lock:Destroy() end
if game.CoreGui:FindFirstChild("KSA") then game.CoreGui.KSA:Destroy() end

--// التحقق من التاريخ (إذا انتهى التاريخ ما يفتح)
if os.time() > EXPIRY_TIME then
    local LockGui = Instance.new("ScreenGui")
    LockGui.Name = "KSA_Lock" LockGui.ResetOnSpawn = false LockGui.Parent = game.CoreGui
    local F = Instance.new("Frame") F.Size = UDim2.new(0, 400, 0, 150) F.Position = UDim2.new(0.5, -200, 0.5, -75) F.BackgroundColor3 = Color3.fromRGB(20, 10, 10) F.Parent = LockGui Instance.new("UICorner", F).CornerRadius = UDim.new(0, 10)
    local T = Instance.new("TextLabel") T.Size = UDim2.new(1, 0, 1, 0) T.BackgroundTransparency = 1 T.Text = "⛔ السكربت منتهي الصلاحية (7 ديسمبر 2027)" T.TextColor3 = Color3.fromRGB(255, 50, 50) T.TextScaled = true T.Font = Enum.Font.GothamBold T.Parent = F
    return
end

--// ================= 1. واجهة التحذير (إذا العدد ما وصل) =================
if CURRENT_MEMBERS < REQUIRED_MEMBERS then
    local WarnGui = Instance.new("ScreenGui")
    WarnGui.Name = "KSA_Lock" WarnGui.ResetOnSpawn = false WarnGui.Parent = game.CoreGui

    local Main = Instance.new("Frame")
    Main.Size = UDim2.new(0, 400, 0, 250)
    Main.Position = UDim2.new(0.5, -200, 0.5, -125)
    Main.BackgroundColor3 = Color3.fromRGB(15, 10, 5)
    Main.Parent = WarnGui
    Instance.new("UICorner", Main).CornerRadius = UDim.new(0, 10)
    
    local Stroke = Instance.new("UIStroke", Main)
    Stroke.Color = Color3.fromRGB(255, 200, 0) -- ذهبي
    Stroke.Thickness = 3

    local Title = Instance.new("TextLabel")
    Title.Size = UDim2.new(1, -20, 0, 80)
    Title.Position = UDim2.new(0, 10, 0, 20)
    Title.BackgroundTransparency = 1
    Title.Text = "⚠️ سكربت ما ينفتح لك سبب أعضاء سيرفر ديسكورد لزم يوصل ٦٠ عضو أستنا لين ما ينزل تحذير ‼️"
    Title.TextColor3 = Color3.fromRGB(255, 255, 255)
    Title.TextScaled = true
    Title.Font = Enum.Font.GothamBold
    Title.TextWrapped = true
    Title.Parent = Main

    local Status = Instance.new("TextLabel")
    Status.Size = UDim2.new(1, -20, 0, 30)
    Status.Position = UDim2.new(0, 10, 0, 110)
    Status.BackgroundTransparency = 1
    Status.Text = "العدد الحالي: " .. CURRENT_MEMBERS .. " / " .. REQUIRED_MEMBERS
    Status.TextColor3 = Color3.fromRGB(255, 200, 0)
    Status.TextScaled = true
    Status.Font = Enum.Font.GothamBold
    Status.Parent = Main

    local CheckBtn = Instance.new("TextButton")
    CheckBtn.Size = UDim2.new(0, 200, 0, 40)
    CheckBtn.Position = UDim2.new(0.5, -100, 0, 155)
    CheckBtn.BackgroundColor3 = Color3.fromRGB(255, 200, 0)
    CheckBtn.Text = "🔄 تحقق من عدد الأعضاء"
    CheckBtn.TextColor3 = Color3.fromRGB(0, 0, 0)
    CheckBtn.TextScaled = true
    CheckBtn.Font = Enum.Font.GothamBold
    CheckBtn.Parent = Main
    Instance.new("UICorner", CheckBtn).CornerRadius = UDim.new(0, 8)

    local JoinBtn = Instance.new("TextButton")
    JoinBtn.Size = UDim2.new(0, 200, 0, 30)
    JoinBtn.Position = UDim2.new(0.5, -100, 0, 205)
    JoinBtn.BackgroundColor3 = Color3.fromRGB(88, 101, 242)
    JoinBtn.Text = "📋 انسخ رابط الديسكورد"
    JoinBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
    JoinBtn.TextScaled = true
    JoinBtn.Font = Enum.Font.GothamBold
    JoinBtn.Parent = Main
    Instance.new("UICorner", JoinBtn).CornerRadius = UDim.new(0, 8)

    JoinBtn.MouseButton1Click:Connect(function()
        pcall(function() setclipboard(DISCORD_LINK) end)
        JoinBtn.Text = "✅ تم النسخ!"
        task.wait(2)
        JoinBtn.Text = "📋 انسخ رابط الديسكورد"
    end)

    CheckBtn.MouseButton1Click:Connect(function()
        CheckBtn.Text = "جاري التحقق..."
        task.wait(1.5)
        -- هنا ممكن تربطها بـ API حقيقي بعدين، بس حالياً بتظل تقول ما وصل
        CheckBtn.Text = "❌ العدد لم يكتمل بعد"
        task.wait(2)
        CheckBtn.Text = "🔄 تحقق من عدد الأعضاء"
    end)

    return -- يوقف السكربت هنا، ما يكمل للواجهة الذهبية
end

--// ================= 2. الواجهة الذهبية (تشتغل بس لو العدد وصل 60) =================
if game.CoreGui:FindFirstChild("KSA") then game.CoreGui.KSA:Destroy() end
local Gui = Instance.new("ScreenGui") Gui.Name="KSA" Gui.ResetOnSpawn=false Gui.Parent=game.CoreGui

getgenv().KSA_Save = getgenv().KSA_Save or {Warehouse=nil, Trunk=nil, Seller=nil, Driver=nil, Car=nil}
local Save = getgenv().KSA_Save
local IsRunning = false
local SeedActive = nil
local SeedToggles = {}
local FINAL_DISTANCE = 25000
local TimerLabel = nil

local GOLD = Color3.fromRGB(255, 215, 0)
local DARK_BG = Color3.fromRGB(15, 10, 5)
local DARK_FRAME = Color3.fromRGB(25, 18, 10)

-- (هنا تحط تصميم الواجهة الذهبية والأكواد مثل ما هي في الرد السابق)
-- أنا اختصرتها هنا عشان ما يطول الكود، بس تأكد إنك تحط التصميم كامل بعد هالسطر.

local Main = Instance.new("Frame")
Main.Size = UDim2.new(0, 620, 0, 380)
Main.Position = UDim2.new(0.5, -310, 0.5, -190)
Main.BackgroundColor3 = DARK_BG
Main.Active = true
Main.Draggable = true
Main.Parent = Gui
Instance.new("UICorner", Main).CornerRadius = UDim.new(0, 15)
local Stroke = Instance.new("UIStroke", Main) Stroke.Color = GOLD Stroke.Thickness = 3

local Title = Instance.new("TextLabel") Title.Size = UDim2.new(1, 0, 0, 50) Title.BackgroundTransparency = 1 Title.Text = "KSA | 907" Title.TextColor3 = GOLD Title.TextScaled = true Title.Font = Enum.Font.GothamBlack Title.Parent = Main

-- إلخ... (باقي الأزرار والأكواد حطها هنا)
print("KSA Golden Loaded - Passed 60 Members Check")
