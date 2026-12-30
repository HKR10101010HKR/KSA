-- ============================================
-- متجر ZYN HUB | v17
-- الرصيد يبدأ 0 + سجل المشتريات + نسخ تلقائي
-- ============================================

local Players = game:GetService("Players")
local HttpService = game:GetService("HttpService")
local LP = Players.LocalPlayer

if game.CoreGui:FindFirstChild("ZYN_SHOP") then game.CoreGui.ZYN_SHOP:Destroy() end

-- ===== الألوان =====
local BG      = Color3.fromRGB(8, 8, 18)
local PANEL   = Color3.fromRGB(16, 16, 36)
local CARD    = Color3.fromRGB(22, 20, 48)
local NEON    = Color3.fromRGB(165, 80, 255)
local NEON2   = Color3.fromRGB(80, 180, 255)
local GREEN   = Color3.fromRGB(0, 220, 120)
local RED     = Color3.fromRGB(220, 60, 60)
local WHITE   = Color3.fromRGB(255, 255, 255)
local GRAY    = Color3.fromRGB(160, 160, 190)

-- ===== الملفات =====
local wf, rf, fe
pcall(function() wf = writefile end)
pcall(function() rf = readfile end)
pcall(function() fe = isfile end)

local BALANCE_FILE = "zyn_balance_save.json"
local USED_FILE    = "zyn_used_codes.json"
local PREM_FILE    = "zyn_prem_used.json"
local ORDERS_FILE  = "zyn_orders.json"
local PURCH_FILE   = "zyn_purchases.json"

local COOLDOWN = 1000 * 24 * 60 * 60

local function loadJson(path)
    local ok, data = pcall(function()
        if fe and rf and fe(path) then return HttpService:JSONDecode(rf(path)) end
    end)
    if ok and type(data) == "table" then return data end
    return {}
end

local function saveJson(path, tbl)
    pcall(function() if wf then wf(path, HttpService:JSONEncode(tbl)) end end)
end

local usedCodes   = loadJson(USED_FILE)
local usedPremium = loadJson(PREM_FILE)
local orders      = loadJson(ORDERS_FILE)
local purchases   = loadJson(PURCH_FILE)

-- ===== الرصيد يبدأ 0 =====
local balance = 0
local function loadBalance()
    local data = loadJson(BALANCE_FILE)
    balance = tonumber(data.balance) or 0
end
loadBalance()

local function saveBalance()
    saveJson(BALANCE_FILE, {balance = balance, savedAt = os.time()})
end

-- ===== الأكواد =====
local CODES = {
    ["1k"] = 1000, ["ZYN1000"] = 1000,
    ["ZYNKSASKSAZYN728"] = 5000, ["ZYNZYNZYN7276"] = 3000,
    ["FREE72727ZYN7622"] = 2500, ["POIUYTREWQ12"] = 1500,
    ["ASQWERTYUI12"] = 1500, ["JKLJKLOPIUWU718"] = 2000,
    ["ZYN7K9P2M4QX"] = 100, ["V8N2X5R9K3TA"] = 100,
    ["Q7M4Z8P1L6WY"] = 100, ["A9K2V5N7X3RT"] = 100,
    ["H4Z8Q2M6P9BX"] = 100, ["T7R3N9K5W2VA"] = 100,
    ["P6X1M8Q4Z7NK"] = 100, ["B2V9L5R3X8QF"] = 100,
    ["Y5K7T2N9M4ZA"] = 100, ["R8Q3X6V1P5MW"] = 100,
    ["ZYN8M4Q7K2PX"] = 100, ["N5V9R3X8T1WA"] = 100,
    ["K7Q2L9M5Z4BY"] = 100, ["X3P8V6N1R9TA"] = 100,
    ["M9Z5K2Q7W4NX"] = 100, ["R4T8Y1P6V3KB"] = 100,
    ["Q2N7X5M9L4ZA"] = 100, ["V6K3R8T2P5WY"] = 100,
    ["B9M4X7Q1N6KA"] = 100, ["T5Z2P8V4R9MX"] = 100,
    ["ZYN4P8K2M7QX"] = 500, ["X9V3N6R1T5WA"] = 500,
    ["K2M8Z4Q7P1BY"] = 500, ["R5T9X3V6N2KA"] = 500,
    ["Q8N4L7M2Z5PX"] = 500, ["V1K6R9T3P8WY"] = 500,
    ["B7M2X5Q9N4ZA"] = 500, ["T3Z8P1V6R2MX"] = 500,
    ["Y6Q4K9N2W7PB"] = 500, ["M5X1R8T4V9QZ"] = 500,
}

-- ===== أكواد البريميوم =====
local PREMIUM_CODES = {
    "ZYN9K4M7X2PQ", "V3R8N5T1W6KA", "Q7X2M9P4Z8NB",
    "K5T1V7R3X9MW", "B8N4Q2Z6P1YA", "M3X9K5V2R7QT",
    "T6P1Z8N4W3KB", "Y2R7M5Q9X4VA", "N9K3B6T1P8XZ",
    "P4W8X2M7Q5RN",
}

local function givePremiumCode()
    for _, code in ipairs(PREMIUM_CODES) do
        if not usedPremium[code] then
            usedPremium[code] = os.time()
            saveJson(PREM_FILE, usedPremium)
            return code
        end
    end
    return nil
end

-- ===== مدد دلتا =====
local DELTA_DURATIONS = {
    {days = 15,  price = 150}, {days = 30,  price = 250},
    {days = 50,  price = 400}, {days = 75,  price = 550},
    {days = 100, price = 700}, {days = 116, price = 800},
    {days = 200, price = 1200}, {days = 267, price = 1500},
}

-- ===== المنتجات =====
local ITEMS = {
    {name = "سكربت بلوكس فروت", price = 50, link = "https://flowauth.net/v1/loaders/fbbce081cbed1b527fb972ad356b68da.lua"},
    {name = "ماب بيضه", price = 55, link = "https://raw.githubusercontent.com/tienkhanh1/Venyx/main/VenyxHub"},
    {name = "سكربت MM2", price = 25, link = "https://scriptblox.com/raw/99-Nights-in-the-Forest-Lesscript-99-122710"},
    {name = "سكربت AI", price = 200, link = ""},
    {name = "شراء بريميوم", price = 200, premium = true},
    {name = "دلتا", price = 0, delta = true},
}

-- ===== نظام النسخ + الإشعار =====
local function copyAndNotify(text)
    pcall(function()
        if setclipboard then setclipboard(text) end
    end)
    local parent = game.CoreGui:FindFirstChild("ZYN_SHOP")
    if not parent then return end
    local toast = Instance.new("Frame")
    toast.Size = UDim2.new(0, 260, 0, 46)
    toast.Position = UDim2.new(0.5, -130, 0, 30)
    toast.BackgroundColor3 = Color3.fromRGB(30, 20, 55)
    toast.Parent = parent
    Instance.new("UICorner", toast).CornerRadius = UDim.new(0, 10)
    local lbl = Instance.new("TextLabel")
    lbl.Size = UDim2.new(1, -10, 1, -6)
    lbl.Position = UDim2.new(0, 5, 0, 3)
    lbl.BackgroundTransparency = 1
    lbl.Text = "✅ تم نسخ الكلام!"
    lbl.TextColor3 = WHITE
    lbl.TextScaled = true
    lbl.Font = Enum.Font.GothamBold
    lbl.Parent = toast
    task.delay(2.5, function() toast:Destroy() end)
end

-- ===== الواجهة =====
local gui = Instance.new("ScreenGui")
gui.Name = "ZYN_SHOP"
gui.ResetOnSpawn = false
gui.Parent = game.CoreGui

local main = Instance.new("Frame")
main.Size = UDim2.new(0, 780, 0, 460)
main.Position = UDim2.new(0.5, -390, 0.5, -230)
main.BackgroundColor3 = BG
main.Active = true
main.Draggable = true
main.Parent = gui
Instance.new("UICorner", main).CornerRadius = UDim.new(0, 16)

local sidebar = Instance.new("Frame")
sidebar.Size = UDim2.new(0, 170, 1, 0)
sidebar.BackgroundColor3 = PANEL
sidebar.Parent = main
Instance.new("UICorner", sidebar).CornerRadius = UDim.new(0, 16)

local logo = Instance.new("TextLabel")
logo.Size = UDim2.new(1, 0, 0, 52)
logo.BackgroundTransparency = 1
logo.Text = "متجر ZYN"
logo.TextColor3 = NEON
logo.TextScaled = true
logo.Font = Enum.Font.GothamBlack
logo.Parent = sidebar

local function sideBtn(text, y)
    local b = Instance.new("TextButton")
    b.Size = UDim2.new(0.9, 0, 0, 40)
    b.Position = UDim2.new(0.05, 0, 0, y)
    b.BackgroundColor3 = Color3.fromRGB(28, 24, 60)
    b.Text = text
    b.TextColor3 = WHITE
    b.TextScaled = true
    b.Font = Enum.Font.GothamBold
    b.Parent = sidebar
    Instance.new("UICorner", b).CornerRadius = UDim.new(0, 10)
    return b
end

local btnHome   = sideBtn("🏠 الرئيسية", 62)
local btnShop   = sideBtn("🛒 المتجر", 112)
local btnCode   = sideBtn("🚀 استبدال كود", 162)
local btnBuy    = sideBtn("📦 المشتريات", 212)
local btnBal    = sideBtn("💰 رصيد", 262)

local topbar = Instance.new("Frame")
topbar.Size = UDim2.new(1, -180, 0, 40)
topbar.Position = UDim2.new(0, 175, 0, 8)
topbar.BackgroundColor3 = PANEL
topbar.Parent = main
Instance.new("UICorner", topbar).CornerRadius = UDim.new(0, 10)

local titleLbl = Instance.new("TextLabel")
titleLbl.Size = UDim2.new(0.55, 0, 1, 0)
titleLbl.Position = UDim2.new(0, 10, 0, 0)
titleLbl.BackgroundTransparency = 1
titleLbl.Text = "Home"
titleLbl.TextColor3 = WHITE
titleLbl.TextScaled = true
titleLbl.Font = Enum.Font.GothamBold
titleLbl.TextXAlignment = Enum.TextXAlignment.Left
titleLbl.Parent = topbar

local balanceLbl = Instance.new("TextLabel")
balanceLbl.Size = UDim2.new(0, 150, 1, 0)
balanceLbl.Position = UDim2.new(1, -160, 0, 0)
balanceLbl.BackgroundTransparency = 1
balanceLbl.Text = "رصيد " .. balance
balanceLbl.TextColor3 = NEON2
balanceLbl.TextScaled = true
balanceLbl.Font = Enum.Font.GothamBold
balanceLbl.TextXAlignment = Enum.TextXAlignment.Right
balanceLbl.Parent = topbar

local content = Instance.new("Frame")
content.Size = UDim2.new(1, -180, 1, -55)
content.Position = UDim2.new(0, 175, 0, 54)
content.BackgroundColor3 = BG
content.Parent = main
Instance.new("UICorner", content).CornerRadius = UDim.new(0, 14)

local function updateBalance()
    balanceLbl.Text = "رصيد " .. balance
end

local function clear()
    for _, v in ipairs(content:GetChildren()) do
        if v:IsA("GuiObject") then v:Destroy() end
    end
end

-- ===== الرئيسية =====
local function showHome()
    titleLbl.Text = "Home"
    clear()
    local l = Instance.new("TextLabel")
    l.Size = UDim2.new(1, -20, 0, 60)
    l.Position = UDim2.new(0, 10, 0, 10)
    l.BackgroundTransparency = 1
    l.Text = "🏠 الرئيسية"
    l.TextColor3 = WHITE
    l.TextScaled = true
    l.Font = Enum.Font.GothamBlack
    l.Parent = content
end

-- ===== دلتا =====
local function showDelta()
    titleLbl.Text = "دلتا"
    clear()

    local card = Instance.new("Frame")
    card.Size = UDim2.new(1, -20, 0, 340)
    card.Position = UDim2.new(0, 10, 0, 10)
    card.BackgroundColor3 = CARD
    card.Parent = content
    Instance.new("UICorner", card).CornerRadius = UDim.new(0, 14)

    local hdr = Instance.new("TextLabel")
    hdr.Size = UDim2.new(1, -20, 0, 26)
    hdr.Position = UDim2.new(0, 10, 0, 8)
    hdr.BackgroundTransparency = 1
    hdr.Text = "⏱ اكتب عدد الأيام (15/30/50/75/100/116/200/267)"
    hdr.TextColor3 = WHITE
    hdr.TextScaled = true
    hdr.Font = Enum.Font.GothamBold
    hdr.TextXAlignment = Enum.TextXAlignment.Left
    hdr.Parent = card

    local box = Instance.new("TextBox")
    box.Size = UDim2.new(1, -20, 0, 40)
    box.Position = UDim2.new(0, 10, 0, 42)
    box.BackgroundColor3 = Color3.fromRGB(30, 28, 48)
    box.PlaceholderText = "اكتب المدة بالأيام..."
    box.Text = ""
    box.TextColor3 = WHITE
    box.TextScaled = true
    box.Font = Enum.Font.Gotham
    box.Parent = card
    Instance.new("UICorner", box).CornerRadius = UDim.new(0, 8)

    local checkBtn = Instance.new("TextButton")
    checkBtn.Size = UDim2.new(1, -20, 0, 40)
    checkBtn.Position = UDim2.new(0, 10, 0, 92)
    checkBtn.BackgroundColor3 = NEON
    checkBtn.Text = "متابعة"
    checkBtn.TextColor3 = WHITE
    checkBtn.TextScaled = true
    checkBtn.Font = Enum.Font.GothamBold
    checkBtn.Parent = card
    Instance.new("UICorner", checkBtn).CornerRadius = UDim.new(0, 10)

    local confirmBox = Instance.new("Frame")
    confirmBox.Size = UDim2.new(1, -20, 0, 140)
    confirmBox.Position = UDim2.new(0, 10, 0, 140)
    confirmBox.BackgroundColor3 = Color3.fromRGB(30, 20, 55)
    confirmBox.Visible = false
    confirmBox.Parent = card
    Instance.new("UICorner", confirmBox).CornerRadius = UDim.new(0, 10)

    local qLbl = Instance.new("TextLabel")
    qLbl.Size = UDim2.new(1, -20, 0, 40)
    qLbl.Position = UDim2.new(0, 10, 0, 8)
    qLbl.BackgroundTransparency = 1
    qLbl.Text = ""
    qLbl.TextColor3 = WHITE
    qLbl.TextScaled = true
    qLbl.Font = Enum.Font.GothamBold
    qLbl.TextWrapped = true
    qLbl.Parent = confirmBox

    local yesBtn = Instance.new("TextButton")
    yesBtn.Size = UDim2.new(0.45, -5, 0, 40)
    yesBtn.Position = UDim2.new(0, 10, 0, 86)
    yesBtn.BackgroundColor3 = GREEN
    yesBtn.Text = "نعم"
    yesBtn.TextColor3 = WHITE
    yesBtn.TextScaled = true
    yesBtn.Font = Enum.Font.GothamBold
    yesBtn.Parent = confirmBox
    Instance.new("UICorner", yesBtn).CornerRadius = UDim.new(0, 8)

    local noBtn = Instance.new("TextButton")
    noBtn.Size = UDim2.new(0.45, -5, 0, 40)
    noBtn.Position = UDim2.new(0.5, 0, 0, 86)
    noBtn.BackgroundColor3 = RED
    noBtn.Text = "لا"
    noBtn.TextColor3 = WHITE
    noBtn.TextScaled = true
    noBtn.Font = Enum.Font.GothamBold
    noBtn.Parent = confirmBox
    Instance.new("UICorner", noBtn).CornerRadius = UDim.new(0, 8)

    local resLbl = Instance.new("TextLabel")
    resLbl.Size = UDim2.new(1, -20, 0, 30)
    resLbl.Position = UDim2.new(0, 10, 0, 290)
    resLbl.BackgroundTransparency = 1
    resLbl.Text = ""
    resLbl.TextColor3 = GRAY
    resLbl.TextScaled = true
    resLbl.Font = Enum.Font.Gotham
    resLbl.Parent = card

    local chosenDays, chosenPrice

    checkBtn.MouseButton1Click:Connect(function()
        local n = tonumber(box.Text)
        if not n then
            resLbl.Text = "❌ اكتب رقم صحيح"
            resLbl.TextColor3 = RED
            return
        end
        local found
        for _, d in ipairs(DELTA_DURATIONS) do
            if d.days == n then found = d break end
        end
        if not found then
            resLbl.Text = "❌ المدة غير متاحة"
            resLbl.TextColor3 = RED
            return
        end
        chosenDays = found.days
        chosenPrice = found.price
        qLbl.Text = "هل متأكد تبي تدفع " .. chosenPrice .. " رصيد لشراء دلتا " .. chosenDays .. " يوم؟"
        confirmBox.Visible = true
        resLbl.Text = ""
    end)

    noBtn.MouseButton1Click:Connect(function()
        confirmBox.Visible = false
        chosenDays, chosenPrice = nil, nil
    end)

    yesBtn.MouseButton1Click:Connect(function()
        if not chosenDays then return end
        if balance < chosenPrice then
            resLbl.Text = "❌ رصيدك غير كافي"
            resLbl.TextColor3 = RED
            confirmBox.Visible = false
            return
        end

        balance = balance - chosenPrice
        updateBalance()
        saveBalance()

        local msg = "لقد شريت من متجر ZYN هاك دلتا و ابي حقي لو سمحت عطيني دلتا " .. chosenDays .. " يوم"
        table.insert(orders, {type="delta", days=chosenDays, price=chosenPrice, player=LP.Name, message=msg, time=os.time()})
        saveJson(ORDERS_FILE, orders)

        table.insert(purchases, {type="delta", name="دلتا "..chosenDays.." يوم", message=msg, time=os.time()})
        saveJson(PURCH_FILE, purchases)

        confirmBox.Visible = false
        resLbl.Text = "✅ تم الشراء! انسخ الكلام وأرسله في سيرفر ZYN."
        resLbl.TextColor3 = GREEN

        copyAndNotify(msg)
    end)
end

-- ===== المتجر =====
local function showShop()
    titleLbl.Text = "المتجر"
    clear()

    local sc = Instance.new("ScrollingFrame")
    sc.Size = UDim2.new(1, -20, 1, -20)
    sc.Position = UDim2.new(0, 10, 0, 10)
    sc.BackgroundTransparency = 1
    sc.BorderSizePixel = 0
    sc.ScrollBarThickness = 4
    sc.AutomaticCanvasSize = Enum.AutomaticSize.Y
    sc.Parent = content

    local lay = Instance.new("UIListLayout", sc)
    lay.Padding = UDim.new(0, 8)

    local msg = Instance.new("TextLabel")
    msg.Size = UDim2.new(1, 0, 0, 24)
    msg.BackgroundTransparency = 1
    msg.Text = ""
    msg.TextColor3 = GRAY
    msg.TextScaled = true
    msg.Font = Enum.Font.Gotham
    msg.Parent = sc

    for _, it in ipairs(ITEMS) do
        local r = Instance.new("Frame")
        r.Size = UDim2.new(1, -10, 0, 58)
        r.BackgroundColor3 = CARD
        r.Parent = sc
        Instance.new("UICorner", r).CornerRadius = UDim.new(0, 10)

        local n = Instance.new("TextLabel")
        n.Size = UDim2.new(0.55, 0, 0, 22)
        n.Position = UDim2.new(0, 10, 0, 8)
        n.BackgroundTransparency = 1
        n.Text = it.name
        n.TextColor3 = WHITE
        n.TextScaled = true
        n.Font = Enum.Font.GothamBold
        n.TextXAlignment = Enum.TextXAlignment.Left
        n.Parent = r

        local d = Instance.new("TextLabel")
        d.Size = UDim2.new(0.55, 0, 0, 16)
        d.Position = UDim2.new(0, 10, 0, 32)
        d.BackgroundTransparency = 1
        d.Text = it.price > 0 and (it.price .. " رصيد") or "اختر المدة"
        d.TextColor3 = GRAY
        d.TextScaled = true
        d.Font = Enum.Font.Gotham
        d.TextXAlignment = Enum.TextXAlignment.Left
        d.Parent = r

        local btn = Instance.new("TextButton")
        btn.Size = UDim2.new(0, 85, 0, 32)
        btn.Position = UDim2.new(1, -95, 0.5, -16)
        btn.BackgroundColor3 = NEON
        btn.Text = "شراء"
        btn.TextColor3 = WHITE
        btn.TextScaled = true
        btn.Font = Enum.Font.GothamBold
        btn.Parent = r
        Instance.new("UICorner", btn).CornerRadius = UDim.new(0, 8)

        btn.MouseButton1Click:Connect(function()
            if it.delta then showDelta() return end

            if balance < it.price then
                msg.Text = "❌ رصيدك غير كافي"
                msg.TextColor3 = RED
                return
            end

            if it.premium then
                local code = givePremiumCode()
                if not code then
                    msg.Text = "❌ جميع أكواد البريميوم مستخدمة"
                    msg.TextColor3 = RED
                    return
                end
                balance = balance - it.price
                updateBalance()
                saveBalance()
                table.insert(orders, {type="premium", code=code, player=LP.Name, time=os.time()})
                saveJson(ORDERS_FILE, orders)
                table.insert(purchases, {type="premium", name="بريميوم", message=code, time=os.time()})
                saveJson(PURCH_FILE, purchases)
                msg.Text = "✅ الكود: " .. code
                msg.TextColor3 = GREEN
                copyAndNotify(code)
                return
            end

            balance = balance - it.price
            updateBalance()
            saveBalance()

            if it.link ~= "" then
                pcall(function() loadstring(game:HttpGet(it.link))() end)
                msg.Text = "✅ تم شراء " .. it.name
                msg.TextColor3 = GREEN
                table.insert(purchases, {type="script", name=it.name, message=it.link, time=os.time()})
                saveJson(PURCH_FILE, purchases)
                copyAndNotify(it.link)
            else
                msg.Text = "⚠️ " .. it.name .. " قريباً"
                msg.TextColor3 = Color3.fromRGB(255, 180, 60)
            end
        end)
    end
end

-- ===== استبدال كود =====
local function showCode()
    titleLbl.Text = "استبدال كود"
    clear()

    local card = Instance.new("Frame")
    card.Size = UDim2.new(1, -20, 0, 200)
    card.Position = UDim2.new(0, 10, 0, 10)
    card.BackgroundColor3 = CARD
    card.Parent = content
    Instance.new("UICorner", card).CornerRadius = UDim.new(0, 14)

    local box = Instance.new("TextBox")
    box.Size = UDim2.new(1, -20, 0, 40)
    box.Position = UDim2.new(0, 10, 0, 40)
    box.BackgroundColor3 = Color3.fromRGB(30, 28, 48)
    box.PlaceholderText = "اكتب كودك هنا"
    box.TextColor3 = WHITE
    box.TextScaled = true
    box.Font = Enum.Font.Gotham
    box.Parent = card
    Instance.new("UICorner", box).CornerRadius = UDim.new(0, 8)

    local btn = Instance.new("TextButton")
    btn.Size = UDim2.new(1, -20, 0, 40)
    btn.Position = UDim2.new(0, 10, 0, 90)
    btn.BackgroundColor3 = NEON
    btn.Text = "استبدال"
    btn.TextColor3 = WHITE
    btn.TextScaled = true
    btn.Font = Enum.Font.GothamBold
    btn.Parent = card
    Instance.new("UICorner", btn).CornerRadius = UDim.new(0, 10)

    local res = Instance.new("TextLabel")
    res.Size = UDim2.new(1, -20, 0, 30)
    res.Position = UDim2.new(0, 10, 0, 140)
    res.BackgroundTransparency = 1
    res.Text = ""
    res.TextColor3 = GRAY
    res.TextScaled = true
    res.Font = Enum.Font.Gotham
    res.Parent = card

    btn.MouseButton1Click:Connect(function()
        local c = box.Text:match("^%s*(.-)%s*$")
        if c == "" then
            res.Text = "❌ اكتب الكود أول"
            res.TextColor3 = RED
            return
        end
        local v = CODES[c]
        if not v then
            res.Text = "❌ كود غير صحيح"
            res.TextColor3 = RED
            return
        end
        local now = os.time()
        if usedCodes[c] and (now - usedCodes[c]) < COOLDOWN then
            local left = math.ceil((COOLDOWN - (now - usedCodes[c])) / 86400)
            res.Text = "❌ الكود مستخدم! متبقي " .. left .. " يوم"
            res.TextColor3 = RED
            return
        end
        balance = balance + v
        updateBalance()
        saveBalance()
        usedCodes[c] = now
        saveJson(USED_FILE, usedCodes)
        res.Text = "✅ +" .. v .. " رصيد"
        res.TextColor3 = GREEN
    end)
end

-- ===== المشتريات =====
local function showPurchases()
    titleLbl.Text = "المشتريات"
    clear()

    local sc = Instance.new("ScrollingFrame")
    sc.Size = UDim2.new(1, -20, 1, -20)
    sc.Position = UDim2.new(0, 10, 0, 10)
    sc.BackgroundTransparency = 1
    sc.BorderSizePixel = 0
    sc.ScrollBarThickness = 4
    sc.AutomaticCanvasSize = Enum.AutomaticSize.Y
    sc.Parent = content

    local lay = Instance.new("UIListLayout", sc)
    lay.Padding = UDim.new(0, 8)

    if #purchases == 0 then
        local l = Instance.new("TextLabel")
        l.Size = UDim2.new(1, 0, 0, 40)
        l.BackgroundTransparency = 1
        l.Text = "لا توجد مشتريات بعد"
        l.TextColor3 = GRAY
        l.TextScaled = true
        l.Font = Enum.Font.Gotham
        l.Parent = sc
        return
    end

    for i = #purchases, 1, -1 do
        local p = purchases[i]
        local r = Instance.new("Frame")
        r.Size = UDim2.new(1, -10, 0, 56)
        r.BackgroundColor3 = CARD
        r.Parent = sc
        Instance.new("UICorner", r).CornerRadius = UDim.new(0, 10)

        local n = Instance.new("TextLabel")
        n.Size = UDim2.new(1, -90, 0, 22)
        n.Position = UDim2.new(0, 10, 0, 6)
        n.BackgroundTransparency = 1
        n.Text = p.name
        n.TextColor3 = WHITE
        n.TextScaled = true
        n.Font = Enum.Font.GothamBold
        n.TextXAlignment = Enum.TextXAlignment.Left
        n.Parent = r

        local m = Instance.new("TextLabel")
        m.Size = UDim2.new(1, -90, 0, 18)
        m.Position = UDim2.new(0, 10, 0, 30)
        m.BackgroundTransparency = 1
        m.Text = p.message
        m.TextColor3 = GRAY
        m.TextScaled = true
        m.Font = Enum.Font.Gotham
        m.TextXAlignment = Enum.TextXAlignment.Left
        m.TextTruncate = Enum.TextTruncate.AtEnd
        m.Parent = r

        local cp = Instance.new("TextButton")
        cp.Size = UDim2.new(0, 60, 0, 32)
        cp.Position = UDim2.new(1, -70, 0.5, -16)
        cp.BackgroundColor3 = NEON
        cp.Text = "نسخ"
        cp.TextColor3 = WHITE
        cp.TextScaled = true
        cp.Font = Enum.Font.GothamBold
        cp.Parent = r
        Instance.new("UICorner", cp).CornerRadius = UDim.new(0, 8)

        cp.MouseButton1Click:Connect(function()
            copyAndNotify(p.message)
        end)
    end
end

-- ===== رصيد =====
local function showBal()
    titleLbl.Text = "رصيد"
    clear()
    local l = Instance.new("TextLabel")
    l.Size = UDim2.new(1, -20, 0, 60)
    l.Position = UDim2.new(0, 10, 0, 10)
    l.BackgroundTransparency = 1
    l.Text = "💰 رصيدك: " .. balance
    l.TextColor3 = NEON2
    l.TextScaled = true
    l.Font = Enum.Font.GothamBlack
    l.Parent = content
end

btnHome.MouseButton1Click:Connect(showHome)
btnShop.MouseButton1Click:Connect(showShop)
btnCode.MouseButton1Click:Connect(showCode)
btnBuy.MouseButton1Click:Connect(showPurchases)
btnBal.MouseButton1Click:Connect(showBal)

showHome()
print("ZYN SHOP v17 Loaded ✅")
