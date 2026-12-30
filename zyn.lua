-- ============================================
-- ZYN AI | مجاني بدون مفتاح (Kilo AI Gateway)
-- Executor: Delta | Device: iPad
-- ============================================

local Players = game:GetService("Players")
local HttpService = game:GetService("HttpService")
local LP = Players.LocalPlayer

-- ===== الإعدادات =====
local API_URL = "https://ai-gateway.kilo.ai/api/v1/chat/completions"
local MODEL = "nvidia/nemotron-3.5-lightning:free"
local SYSTEM_PROMPT = "أنت ZYN، مساعد ذكاء اصطناعي في Roblox. رد بالعربية باختصار وود."

-- ===== الحالة =====
local history = {}
local isBusy = false
local memory = {facts = {}}

-- ===== طلب HTTP =====
local httpReq
pcall(function() if syn then httpReq = syn.request end end)
pcall(function() if not httpReq and http then httpReq = http.request end end)
pcall(function() if not httpReq then httpReq = http_request end end)
pcall(function() if not httpReq and fluxus then httpReq = fluxus.request end end)
pcall(function() if not httpReq then httpReq = request end end)

-- ===== واجهة المستخدم =====
if game.CoreGui:FindFirstChild("ZYN_AI") then game.CoreGui.ZYN_AI:Destroy() end
local gui = Instance.new("ScreenGui")
gui.Name = "ZYN_AI"
gui.ResetOnSpawn = false
gui.Parent = game.CoreGui

local frame = Instance.new("Frame")
frame.Size = UDim2.new(0, 340, 0, 480)
frame.Position = UDim2.new(0, 20, 0, 100)
frame.BackgroundColor3 = Color3.fromRGB(20, 18, 28)
frame.Active = true
frame.Draggable = true
frame.Parent = gui
Instance.new("UICorner", frame).CornerRadius = UDim.new(0, 12)

local title = Instance.new("TextLabel")
title.Size = UDim2.new(1, 0, 0, 36)
title.BackgroundTransparency = 1
title.Text = "ZYN AI"
title.TextColor3 = Color3.fromRGB(165, 80, 255)
title.TextScaled = true
title.Font = Enum.Font.GothamBold
title.Parent = frame

local chatArea = Instance.new("ScrollingFrame")
chatArea.Size = UDim2.new(1, -16, 1, -100)
chatArea.Position = UDim2.new(0, 8, 0, 40)
chatArea.BackgroundColor3 = Color3.fromRGB(14, 14, 20)
chatArea.BorderSizePixel = 0
chatArea.AutomaticCanvasSize = Enum.AutomaticSize.Y
chatArea.CanvasSize = UDim2.new(0, 0, 0, 0)
chatArea.Parent = frame
Instance.new("UICorner", chatArea).CornerRadius = UDim.new(0, 8)

local layout = Instance.new("UIListLayout", chatArea)
layout.Padding = UDim.new(0, 6)
layout.SortOrder = Enum.SortOrder.LayoutOrder

local input = Instance.new("TextBox")
input.Size = UDim2.new(1, -80, 0, 36)
input.Position = UDim2.new(0, 8, 1, -44)
input.BackgroundColor3 = Color3.fromRGB(30, 28, 42)
input.PlaceholderText = "اكتب رسالتك..."
input.Text = ""
input.TextColor3 = Color3.fromRGB(255, 255, 255)
input.TextScaled = true
input.Parent = frame
Instance.new("UICorner", input).CornerRadius = UDim.new(0, 8)

local sendBtn = Instance.new("TextButton")
sendBtn.Size = UDim2.new(0, 64, 0, 36)
sendBtn.Position = UDim2.new(1, -72, 1, -44)
sendBtn.BackgroundColor3 = Color3.fromRGB(120, 60, 200)
sendBtn.Text = "إرسال"
sendBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
sendBtn.TextScaled = true
sendBtn.Parent = frame
Instance.new("UICorner", sendBtn).CornerRadius = UDim.new(0, 8)

-- ===== إضافة رسالة =====
local function addMsg(text, isUser)
    local lbl = Instance.new("TextLabel")
    lbl.Size = UDim2.new(0.9, 0, 0, 20)
    lbl.AutomaticSize = Enum.AutomaticSize.Y
    lbl.BackgroundTransparency = 1
    lbl.Text = (isUser and "أنت: " or "ZYN: ") .. text
    lbl.TextColor3 = isUser and Color3.fromRGB(255, 220, 100) or Color3.fromRGB(180, 220, 255)
    lbl.TextSize = 14
    lbl.TextWrapped = true
    lbl.Font = Enum.Font.Gotham
    lbl.TextXAlignment = isUser and Enum.TextXAlignment.Right or Enum.TextXAlignment.Left
    lbl.Parent = chatArea
end

-- ===== استدعاء API =====
local function askAI(userText, callback)
    if not httpReq then
        callback("❌ الـ Executor لا يدعم HTTP")
        return
    end

    table.insert(history, {role = "user", content = userText})
    local body = HttpService:JSONEncode({
        model = MODEL,
        messages = {
            {role = "system", content = SYSTEM_PROMPT},
            table.unpack(history)
        },
        max_tokens = 300,
        temperature = 0.7
    })

    task.spawn(function()
        local ok, res = pcall(function()
            return httpReq({
                Url = API_URL,
                Method = "POST",
                Headers = {
                    ["Content-Type"] = "application/json",
                    ["Authorization"] = "Bearer not-needed"
                },
                Body = body
            })
        end)

        if ok and res and res.Body then
            local parsed = HttpService:JSONDecode(res.Body)
            local reply = parsed.choices and parsed.choices[1] and parsed.choices[1].message and parsed.choices[1].message.content
            if reply then
                table.insert(history, {role = "assistant", content = reply})
                callback(reply)
                return
            end
            if parsed.error then
                callback("❌ " .. (parsed.error.message or "خطأ غير معروف"))
                return
            end
        end

        callback("⚠️ فشل الاتصال. حاول مرة ثانية.")
    end)
end

-- ===== إرسال =====
sendBtn.MouseButton1Click:Connect(function()
    local text = input.Text
    if text == "" or isBusy then return end
    isBusy = true
    addMsg(text, true)
    input.Text = ""
    askAI(text, function(reply)
        addMsg(reply, false)
        isBusy = false
    end)
end)

-- ===== الأذكار =====
local adhkar = {"لا إله إلا الله", "سبحان الله وبحمده", "أستغفر الله العظيم", "الحمد لله", "الله أكبر"}
task.spawn(function()
    while true do
        task.wait(300)
        local lbl = Instance.new("TextLabel")
        lbl.Size = UDim2.new(0, 300, 0, 40)
        lbl.Position = UDim2.new(0.5, -150, 0.85, 0)
        lbl.BackgroundTransparency = 1
        lbl.Text = adhkar[math.random(#adhkar)]
        lbl.TextColor3 = Color3.fromRGB(255, 255, 255)
        lbl.TextScaled = true
        lbl.Font = Enum.Font.GothamBold
        lbl.Parent = LP:WaitForChild("PlayerGui")
        task.wait(6)
        lbl:Destroy()
    end
end)

-- ===== بدء =====
addMsg("مرحباً! أنا ZYN. اسألني أي شيء.", false)

task.spawn(function()
    local w = Instance.new("TextLabel")
    w.Size = UDim2.new(0, 400, 0, 60)
    w.Position = UDim2.new(0.5, -200, 0.1, 0)
    w.BackgroundColor3 = Color3.fromRGB(30, 15, 60)
    w.BackgroundTransparency = 0.15
    w.Text = "🤖 منور سكربت ZYN AI مطور 907 🤖"
    w.TextColor3 = Color3.fromRGB(255, 220, 255)
    w.TextScaled = true
    w.Font = Enum.Font.GothamBlack
    w.Parent = LP:WaitForChild("PlayerGui")
    Instance.new("UICorner", w).CornerRadius = UDim.new(0, 12)
    task.wait(5)
    w:Destroy()
end)

print("ZYN AI Loaded ✅")
