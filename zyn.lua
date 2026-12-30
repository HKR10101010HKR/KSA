-- ============================================
-- ZYN AI v7 | Chat + Memory + Auto-Reply + OSINT
-- يدعم: Groq / Grok / Claude / OpenAI
-- ============================================

local Players = game:GetService("Players")
local HttpService = game:GetService("HttpService")
local LP = Players.LocalPlayer

-- ===== نظام الملفات =====
local wf, rf, fe
pcall(function() wf = writefile end)
pcall(function() if not wf and syn then wf = syn.write_file end end)
pcall(function() rf = readfile end)
pcall(function() if not rf and syn then rf = syn.read_file end end)
pcall(function() fe = isfile end)
pcall(function() if not fe and syn then fe = syn.is_file end end)

local function saveCfg(d) pcall(function() if wf then wf("zynai.json", HttpService:JSONEncode(d)) end end) end
local function loadCfg()
    local ok, r = pcall(function()
        if fe and rf and fe("zynai.json") then return HttpService:JSONDecode(rf("zynai.json")) end
    end)
    return ok and r or {}
end
local function saveMem(m) pcall(function() if wf then wf("zynai_memory.json", HttpService:JSONEncode(m)) end end) end
local function loadMem()
    local ok, r = pcall(function()
        if fe and rf and fe("zynai_memory.json") then return HttpService:JSONDecode(rf("zynai_memory.json")) end
    end)
    return ok and r or {}
end

local cfg = loadCfg()
local API_KEY = cfg.key or ""
local AUTO_REPLY = cfg.autoReply or false
local memory = loadMem()
if not memory.facts then memory.facts = {} end

-- ===== طلب HTTP =====
local httpReq
pcall(function() if syn then httpReq = syn.request end end)
pcall(function() if not httpReq and http then httpReq = http.request end end)
pcall(function() if not httpReq then httpReq = http_request end end)
pcall(function() if not httpReq and fluxus then httpReq = fluxus.request end end)
pcall(function() if not httpReq then httpReq = request end end)

-- ===== اختيار المزود =====
local function getProv()
    if API_KEY == "" then
        return "Groq", "https://api.groq.com/openai/v1/chat/completions", "llama-3.3-70b-versatile"
    end
    local k = API_KEY
    if k:sub(1,4) == "xai-" then
        return "Grok", "https://api.x.ai/v1/chat/completions", "grok-3-mini"
    elseif k:find("ant") then
        return "Claude", "https://api.anthropic.com/v1/messages", "claude-sonnet-4-20250514"
    elseif k:sub(1,3) == "sk-" then
        return "OpenAI", "https://api.openai.com/v1/chat/completions", "gpt-4o-mini"
    else
        return "Groq", "https://api.groq.com/openai/v1/chat/completions", "llama-3.3-70b-versatile"
    end
end

-- ===== استدعاء API =====
local function callRaw(msgs, sys)
    if not httpReq then return false, "لا يوجد HTTP" end
    if API_KEY == "" then return false, "لا يوجد مفتاح API. اضبطه من الإعدادات." end

    local pN, url, model = getProv()
    local body, hdr

    if pN == "Claude" then
        body = HttpService:JSONEncode({model = model, max_tokens = 512, messages = msgs, system = sys})
        hdr = {["Content-Type"] = "application/json", ["x-api-key"] = API_KEY, ["anthropic-version"] = "2023-06-01"}
    else
        local ms = {{role = "system", content = sys}}
        for _, m in ipairs(msgs) do ms[#ms+1] = m end
        body = HttpService:JSONEncode({model = model, messages = ms, max_tokens = 512, temperature = 0.7})
        hdr = {["Content-Type"] = "application/json", ["Authorization"] = "Bearer " .. API_KEY}
    end

    local ok, res = pcall(function()
        return httpReq({Url = url, Method = "POST", Headers = hdr, Body = body})
    end)
    if not ok then return false, "فشل HTTP" end

    if res.StatusCode ~= 200 then
        local e = "خطأ " .. res.StatusCode
        pcall(function()
            local p = HttpService:JSONDecode(res.Body)
            if p.error and p.error.message then e = p.error.message end
        end)
        return false, e
    end

    local pO, pa = pcall(function() return HttpService:JSONDecode(res.Body) end)
    if not pO then return false, "فشل التحليل" end

    if pN == "Claude" then
        return true, pa.content and pa.content[1] and pa.content[1].text or "?"
    else
        return true, pa.choices and pa.choices[1] and pa.choices[1].message and pa.choices[1].message.content or "?"
    end
end

-- ===== استخراج الذاكرة =====
local function extractMemory(response)
    local clean = response
    for fact in response:gmatch("%[REMEMBER:%s*(.-)%]") do
        local exists = false
        for _, f in ipairs(memory.facts) do
            if f:lower() == fact:lower() then exists = true break end
        end
        if not exists then
            table.insert(memory.facts, fact)
            while #memory.facts > 20 do table.remove(memory.facts, 1) end
            saveMem(memory)
        end
        clean = clean:gsub("%[REMEMBER:%s*" .. fact:gsub("([%(%)%.%%%+%-%*%?%[%]%^%$])", "%%%1") .. "%]", "")
    end
    return clean:match("^%s*(.-)%s*$")
end

-- ===== رسالة النظام =====
local function buildSystemPrompt()
    local memStr = ""
    if #memory.facts > 0 then
        memStr = "\n\nالذاكرة — أشياء تتذكرها عن المستخدم:\n"
        for i, f in ipairs(memory.facts) do
            if i > 15 then break end
            memStr = memStr .. "- " .. f .. "\n"
        end
    end
    return "أنت ZYN، مساعد ذكاء اصطناعي في Roblox. رد بالعربية باختصار وود." .. memStr
end

-- ===== الدردشة =====
local recentChat = {}
local fullChatLog = {}
local proxChat = {}
local playerChatLogs = {}
local lastMsg = {}

local function isNear(p, r)
    r = r or 50
    local mc, tc = LP.Character, p.Character
    if not mc or not tc then return false end
    local mr, tr = mc:FindFirstChild("HumanoidRootPart"), tc:FindFirstChild("HumanoidRootPart")
    if not mr or not tr then return false end
    return (mr.Position - tr.Position).Magnitude <= r
end

local function logChat(who, msg)
    local key = who .. ":" .. msg
    local now = tick()
    if lastMsg[key] and (now - lastMsg[key]) < 1.5 then return end
    lastMsg[key] = now

    table.insert(recentChat, 1, {w = who, m = msg, t = os.date("%H:%M")})
    while #recentChat > 50 do table.remove(recentChat) end

    table.insert(fullChatLog, {w = who, m = msg, t = os.date("%H:%M:%S")})
    while #fullChatLog > 500 do table.remove(fullChatLog, 1) end

    if not playerChatLogs[who] then playerChatLogs[who] = {} end
    table.insert(playerChatLogs[who], 1, {m = msg, t = os.date("%H:%M")})
    while #playerChatLogs[who] > 30 do table.remove(playerChatLogs[who]) end

    local sender = Players:FindFirstChild(who)
    if sender and sender ~= LP and isNear(sender) then
        table.insert(proxChat, 1, {w = who, m = msg, t = tick()})
        while #proxChat > 10 do table.remove(proxChat) end
    end
end

local function hookPC(p)
    pcall(function() p.Chatted:Connect(function(m) logChat(p.Name, m) end) end)
end
for _, p in ipairs(Players:GetPlayers()) do hookPC(p) end
Players.PlayerAdded:Connect(hookPC)
pcall(function()
    game:GetService("TextChatService").MessageReceived:Connect(function(m)
        local w = m.TextSource and m.TextSource.Name
        if w then logChat(w, m.Text or "") end
    end)
end)

-- ===== إرسال للدردشة (مضاد فلتر) =====
local function sendGameChat(msg)
    local chunks = {}
    if #msg <= 90 then
        chunks = {msg}
    else
        local current = ""
        for sentence in msg:gmatch("[^%.!?]+[%.!?]?") do
            sentence = sentence:match("^%s*(.-)%s*$")
            if #current + #sentence + 1 > 90 then
                if current ~= "" then table.insert(chunks, current) end
                current = sentence
            else
                current = current == "" and sentence or (current .. " " .. sentence)
            end
        end
        if current ~= "" then table.insert(chunks, current) end
    end

    local sent = false
    for i, chunk in ipairs(chunks) do
        if i > 1 then task.wait(1.5) end
        pcall(function()
            local tcs = game:GetService("TextChatService")
            local ch = tcs:FindFirstChild("TextChannels")
            if ch then
                local g = ch:FindFirstChild("RBXGeneral")
                if g then g:SendAsync(chunk) sent = true end
            end
        end)
        if not sent then
            pcall(function()
                local re = game:GetService("ReplicatedStorage"):FindFirstChild("DefaultChatSystemChatEvents")
                if re then
                    local f = re:FindFirstChild("SayMessageRequest")
                    if f then f:FireServer(chunk, "All") sent = true end
                end
            end)
        end
    end
    return sent
end

-- ===== OSINT =====
local function osint(tn)
    local t
    for _, p in ipairs(Players:GetPlayers()) do
        if p.Name:lower() == tn:lower() or p.DisplayName:lower() == tn:lower()
            or p.Name:lower():find(tn:lower(), 1, true) then
            t = p break
        end
    end
    if not t then return "غير موجود." end
    local r = {"=== OSINT: "..t.Name.." ===", "المستخدم: "..t.Name, "الاسم: "..t.DisplayName, "المعرف: "..t.UserId}
    pcall(function()
        local a = t.AccountAge
        r[#r+1] = "العمر: "..a.." يوم ("..math.floor(a/365).." سنة)"
    end)
    pcall(function()
        r[#r+1] = "Premium: "..(t.MembershipType == Enum.MembershipType.Premium and "نعم" or "لا")
    end)
    pcall(function()
        local c = t.Character
        if c then
            local h = c:FindFirstChildOfClass("Humanoid")
            if h then r[#r+1] = "الصحة: "..math.floor(h.Health).."/"..math.floor(h.MaxHealth).." السرعة: "..h.WalkSpeed end
            local hr = c:FindFirstChild("HumanoidRootPart")
            if hr then
                local p = hr.Position
                r[#r+1] = "الموقع: "..math.floor(p.X)..","..math.floor(p.Y)..","..math.floor(p.Z)
            end
        end
    end)
    return table.concat(r, "\n")
end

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
title.Size = UDim2.new(1, -80, 0, 36)
title.Position = UDim2.new(0, 8, 0, 0)
title.BackgroundTransparency = 1
title.Text = "ZYN AI"
title.TextColor3 = Color3.fromRGB(165, 80, 255)
title.TextScaled = true
title.Font = Enum.Font.GothamBold
title.Parent = frame

local autoBtn = Instance.new("TextButton")
autoBtn.Size = UDim2.new(0, 70, 0, 22)
autoBtn.Position = UDim2.new(1, -78, 0, 7)
autoBtn.BackgroundColor3 = AUTO_REPLY and Color3.fromRGB(0, 180, 100) or Color3.fromRGB(80, 70, 110)
autoBtn.Text = AUTO_REPLY and "AUTO: ON" or "AUTO: OFF"
autoBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
autoBtn.TextSize = 10
autoBtn.Font = Enum.Font.GothamBold
autoBtn.Parent = frame
Instance.new("UICorner", autoBtn).CornerRadius = UDim.new(0, 6)

autoBtn.MouseButton1Click:Connect(function()
    AUTO_REPLY = not AUTO_REPLY
    cfg.autoReply = AUTO_REPLY
    saveCfg(cfg)
    autoBtn.Text = AUTO_REPLY and "AUTO: ON" or "AUTO: OFF"
    autoBtn.BackgroundColor3 = AUTO_REPLY and Color3.fromRGB(0, 180, 100) or Color3.fromRGB(80, 70, 110)
end)

-- زر الإعدادات (مفتاح API)
local keyBtn = Instance.new("TextButton")
keyBtn.Size = UDim2.new(0, 40, 0, 22)
keyBtn.Position = UDim2.new(1, -122, 0, 7)
keyBtn.BackgroundColor3 = Color3.fromRGB(60, 50, 90)
keyBtn.Text = "⚙"
keyBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
keyBtn.TextSize = 14
keyBtn.Parent = frame
Instance.new("UICorner", keyBtn).CornerRadius = UDim.new(0, 6)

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

-- ===== إعدادات المفتاح =====
local keyFrame = Instance.new("Frame")
keyFrame.Size = UDim2.new(0, 300, 0, 120)
keyFrame.Position = UDim2.new(0.5, -150, 0.5, -60)
keyFrame.BackgroundColor3 = Color3.fromRGB(25, 20, 38)
keyFrame.Visible = false
keyFrame.Parent = gui
Instance.new("UICorner", keyFrame).CornerRadius = UDim.new(0, 10)

local keyTitle = Instance.new("TextLabel")
keyTitle.Size = UDim2.new(1, 0, 0, 24)
keyTitle.Position = UDim2.new(0, 0, 0, 6)
keyTitle.BackgroundTransparency = 1
keyTitle.Text = "ضع مفتاح API"
keyTitle.TextColor3 = Color3.fromRGB(255, 255, 255)
keyTitle.TextScaled = true
keyTitle.Font = Enum.Font.GothamBold
keyTitle.Parent = keyFrame

local keyBox = Instance.new("TextBox")
keyBox.Size = UDim2.new(1, -20, 0, 32)
keyBox.Position = UDim2.new(0, 10, 0, 36)
keyBox.BackgroundColor3 = Color3.fromRGB(40, 34, 54)
keyBox.PlaceholderText = "gsk_... أو sk-... أو xai-..."
keyBox.Text = API_KEY ~= "" and string.rep("*", 12) or ""
keyBox.TextColor3 = Color3.fromRGB(255, 255, 255)
keyBox.TextScaled = true
keyBox.Parent = keyFrame
Instance.new("UICorner", keyBox).CornerRadius = UDim.new(0, 6)

local keySave = Instance.new("TextButton")
keySave.Size = UDim2.new(0, 80, 0, 28)
keySave.Position = UDim2.new(0.5, -85, 0, 80)
keySave.BackgroundColor3 = Color3.fromRGB(120, 60, 200)
keySave.Text = "حفظ"
keySave.TextColor3 = Color3.fromRGB(255, 255, 255)
keySave.TextScaled = true
keySave.Parent = keyFrame
Instance.new("UICorner", keySave).CornerRadius = UDim.new(0, 6)

local keyClose = Instance.new("TextButton")
keyClose.Size = UDim2.new(0, 80, 0, 28)
keyClose.Position = UDim2.new(0.5, 5, 0, 80)
keyClose.BackgroundColor3 = Color3.fromRGB(80, 70, 110)
keyClose.Text = "إغلاق"
keyClose.TextColor3 = Color3.fromRGB(255, 255, 255)
keyClose.TextScaled = true
keyClose.Parent = keyFrame
Instance.new("UICorner", keyClose).CornerRadius = UDim.new(0, 6)

keyBtn.MouseButton1Click:Connect(function()
    keyFrame.Visible = not keyFrame.Visible
end)
keyClose.MouseButton1Click:Connect(function()
    keyFrame.Visible = false
end)
keySave.MouseButton1Click:Connect(function()
    local k = keyBox.Text
    if k ~= "" and k ~= string.rep("*", 12) then
        API_KEY = k
        cfg.key = k
        saveCfg(cfg)
        keyBox.Text = string.rep("*", 12)
        addMsg("✅ تم حفظ المفتاح. المزود: " .. getProv(), false)
    end
    keyFrame.Visible = false
end)

-- ===== إرسال =====
local history = {}
local isBusy = false

local function askAI(userText, callback)
    table.insert(history, {role = "user", content = userText})
    local ok, reply = callRaw(history, buildSystemPrompt())
    if ok then
        reply = extractMemory(reply)
        table.insert(history, {role = "assistant", content = reply})
        callback(reply)
    else
        callback("❌ " .. reply)
    end
end

sendBtn.MouseButton1Click:Connect(function()
    local text = input.Text
    if text == "" or isBusy then return end
    isBusy = true
    addMsg(text, true)
    input.Text = ""
    task.spawn(function()
        askAI(text, function(reply)
            addMsg(reply, false)
            isBusy = false
        end)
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
if API_KEY == "" then
    addMsg("⚠️ لا يوجد مفتاح API. اضغط ⚙ وأضف مفتاح Groq المجاني من https://console.groq.com/keys", false)
else
    addMsg("مرحباً! أنا ZYN. المزود: " .. getProv(), false)
end

-- ===== ترحيب =====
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
