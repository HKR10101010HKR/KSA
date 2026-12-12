--[[ مفتاح 🔑 — Delta Executor | Android / iOS / PC ]]

local Players           = game:GetService("Players")
local RunService        = game:GetService("RunService")
local UserInputService  = game:GetService("UserInputService")
local TweenService      = game:GetService("TweenService")

local player    = Players.LocalPlayer
local playerGui = player:WaitForChild("PlayerGui")

-- حذف النسخة القديمة
local old = playerGui:FindFirstChild("MiftahGUI")
if old then old:Destroy() end

--------------------------------------------------------------------------
-- أدوات
--------------------------------------------------------------------------
local function new(class, props)
	local inst = Instance.new(class)
	local parent
	for k, v in pairs(props) do
		if k == "Parent" then parent = v else inst[k] = v end
	end
	if parent then inst.Parent = parent end
	return inst
end

local function truncateUtf8(s, n)
	local len = utf8.len(s)
	if not len or len <= n then return s end
	local offset = utf8.offset(s, n + 1)
	if not offset then return s end
	return s:sub(1, offset - 1)
end

local function normalize(str)
	str = str:gsub("%s+", "")
	local map = {
		["أ"]="ا", ["إ"]="ا", ["آ"]="ا", ["ٱ"]="ا",
		["ى"]="ي", ["ة"]="ه",
	}
	for a, b in pairs(map) do str = str:gsub(a, b) end
	return string.lower(str)
end

--------------------------------------------------------------------------
-- ألوان
--------------------------------------------------------------------------
local C = {
	bg        = Color3.fromRGB(6, 10, 8),
	card      = Color3.fromRGB(14, 22, 18),
	border    = Color3.fromRGB(38, 58, 48),
	green     = Color3.fromRGB(46, 224, 106),
	greenDark = Color3.fromRGB(21, 163, 74),
	holdDark  = Color3.fromRGB(16, 26, 21),
	white     = Color3.fromRGB(255, 255, 255),
	whiteDim  = Color3.fromRGB(217, 227, 222),
	text      = Color3.fromRGB(232, 245, 238),
	sub       = Color3.fromRGB(143, 179, 160),
	err       = Color3.fromRGB(255, 122, 122),
	ink       = Color3.fromRGB(12, 21, 18),
}

--------------------------------------------------------------------------
-- واجهة أساسية
--------------------------------------------------------------------------
local gui = new("ScreenGui", {
	Name = "MiftahGUI",
	ResetOnSpawn = false,
	IgnoreGuiInset = true,
	ZIndexBehavior = Enum.ZIndexBehavior.Sibling,
	Parent = playerGui,
})

-- خلفية معتمة
new("Frame", {
	Name = "Backdrop",
	Size = UDim2.fromScale(1, 1),
	BackgroundColor3 = Color3.new(0, 0, 0),
	BackgroundTransparency = 0.45,
	BorderSizePixel = 0,
	ZIndex = 1,
	Parent = gui,
})

local card = new("Frame", {
	Name = "Card",
	Size = UDim2.fromOffset(360, 580),
	Position = UDim2.fromScale(0.5, 0.5),
	AnchorPoint = Vector2.new(0.5, 0.5),
	BackgroundColor3 = C.card,
	BorderSizePixel = 0,
	ZIndex = 2,
	Parent = gui,
})
new("UICorner", { CornerRadius = UDim.new(0, 22), Parent = card })
new("UIStroke", { Color = C.border, Thickness = 1, Transparency = 0.35, Parent = card })

-- زر إغلاق
local closeBtn = new("TextButton", {
	Text = "✕",
	Font = Enum.Font.GothamBold,
	TextSize = 16,
	TextColor3 = C.sub,
	BackgroundColor3 = C.holdDark,
	AutoButtonColor = false,
	Size = UDim2.fromOffset(32, 32),
	Position = UDim2.new(1, -14, 0, 14),
	AnchorPoint = Vector2.new(1, 0),
	ZIndex = 5,
	Parent = card,
})
new("UICorner", { CornerRadius = UDim.new(1, 0), Parent = closeBtn })
closeBtn.MouseButton1Click:Connect(function() gui:Destroy() end)

--------------------------------------------------------------------------
-- توست (إشعار صغير)
--------------------------------------------------------------------------
local toast = new("TextLabel", {
	Text = "",
	Font = Enum.Font.GothamBold,
	TextSize = 14,
	TextColor3 = C.text,
	BackgroundColor3 = C.holdDark,
	BackgroundTransparency = 1,
	Size = UDim2.fromOffset(280, 40),
	Position = UDim2.new(0.5, 0, 1, -76),
	AnchorPoint = Vector2.new(0.5, 0),
	ZIndex = 20,
	Visible = false,
	Parent = card,
})
new("UICorner", { CornerRadius = UDim.new(0, 12), Parent = toast })

local toastToken = 0
local function notify(msg)
	toastToken += 1
	local myToken = toastToken
	toast.Text = msg
	toast.Visible = true
	toast.BackgroundTransparency = 0.1
	toast.TextTransparency = 0
	task.delay(2.2, function()
		if myToken ~= toastToken then return end
		TweenService:Create(toast, TweenInfo.new(0.35), {
			BackgroundTransparency = 1,
			TextTransparency = 1,
		}):Play()
		task.wait(0.4)
		if myToken == toastToken then toast.Visible = false end
	end)
end

--------------------------------------------------------------------------
-- فتح الروابط (محاولة فتح المتصفح / وإلا نسخ الرابط)
--------------------------------------------------------------------------
local function copyText(t)
	if type(setclipboard) == "function" then
		if pcall(setclipboard, t) then return true end
	end
	if type(toClipboard) == "function" then
		if pcall(toClipboard, t) then return true end
	end
	return false
end

local function openLink(url)
	local opened = false
	pcall(function()
		if type(openbrowser) == "function" then
			openbrowser(url)
			opened = true
		end
	end)
	if not opened then
		copyText(url)
		notify("تم نسخ الرابط، افتحه في المتصفح 📋")
	end
end

--------------------------------------------------------------------------
-- شاشات
--------------------------------------------------------------------------
local function makeScreen()
	local f = new("Frame", {
		Size = UDim2.fromScale(1, 1),
		BackgroundTransparency = 1,
		Visible = false,
		ZIndex = 3,
		Parent = card,
	})
	new("UIPadding", {
		PaddingLeft = UDim.new(0, 22),
		PaddingRight = UDim.new(0, 22),
		PaddingTop = UDim.new(0, 22),
		PaddingBottom = UDim.new(0, 22),
		Parent = f,
	})
	new("UIListLayout", {
		Padding = UDim.new(0, 10),
		SortOrder = Enum.SortOrder.LayoutOrder,
		HorizontalAlignment = Enum.HorizontalAlignment.Center,
		Parent = f,
	})
	return f
end

local screens = {}
local function showScreen(name)
	for n, f in pairs(screens) do
		f.Visible = (n == name)
	end
end

-- عناصر واجهة مساعدة
local function makeSpacer(h, order)
	return new("Frame", {
		Size = UDim2.new(1, 0, 0, h),
		BackgroundTransparency = 1,
		LayoutOrder = order,
		Parent = nil,
	})
end

local function makeLabel(text, size, textSize, color, order, bold)
	return new("TextLabel", {
		Text = text,
		Font = bold and Enum.Font.GothamBold or Enum.Font.GothamMedium,
		TextSize = textSize,
		TextColor3 = color or C.text,
		BackgroundTransparency = 1,
		TextWrapped = true,
		TextXAlignment = Enum.TextXAlignment.Center,
		Size = size,
		LayoutOrder = order,
		Parent = nil,
	})
end

local function makeGreenButton(text, size, order)
	local b = new("TextButton", {
		Text = text,
		Font = Enum.Font.GothamBold,
		TextSize = 18,
		TextColor3 = Color3.fromRGB(3, 19, 10),
		BackgroundColor3 = C.green,
		AutoButtonColor = false,
		Size = size,
		LayoutOrder = order,
		Parent = nil,
	})
	new("UICorner", { CornerRadius = UDim.new(0, 15), Parent = b })
	local stroke = new("UIStroke", { Color = C.greenDark, Thickness = 1, Transparency = 0.4, Parent = b })
	b.MouseEnter:Connect(function() b.BackgroundColor3 = C.green:Lerp(Color3.new(1,1,1), 0.08) end)
	b.MouseLeave:Connect(function() b.BackgroundColor3 = C.green end)
	return b
end

local function makeStageTag(text, order)
	local f = new("Frame", {
		Size = UDim2.fromOffset(150, 26),
		BackgroundColor3 = Color3.fromRGB(34, 197, 94),
		BackgroundTransparency = 0.88,
		LayoutOrder = order,
		Parent = nil,
	})
	new("UICorner", { CornerRadius = UDim.new(1, 0), Parent = f })
	new("UIStroke", { Color = C.green, Thickness = 1, Transparency = 0.7, Parent = f })
	new("TextLabel", {
		Text = text,
		Font = Enum.Font.GothamBold,
		TextSize = 12,
		TextColor3 = C.green,
		BackgroundTransparency = 1,
		Size = UDim2.fromScale(1, 1),
		Parent = f,
	})
	return f
end

--------------------------------------------------------------------------
-- 1) شاشة البداية
--------------------------------------------------------------------------
screens.start = makeScreen()
local s1 = screens.start

makeSpacer(70, 1).Parent = s1
makeLabel("🔑", UDim2.new(1, 0, 0, 50), 40, C.text, 2, true).Parent = s1
makeLabel("مفتاح", UDim2.new(1, 0, 0, 40), 28, C.text, 3, true).Parent = s1
makeLabel("لغز من ثلاث مراحل…\nمن يصل للنهاية يأخذ مفتاحه.", UDim2.new(1, 0, 0, 60), 14, C.sub, 4, false).Parent = s1
local startBtn = makeGreenButton("ابــدا", UDim2.new(1, 0, 0, 54), 5)
startBtn.Parent = s1

--------------------------------------------------------------------------
-- 2) شاشة الضغط الطويل 13 ثانية
--------------------------------------------------------------------------
screens.hold = makeScreen()
local s2 = screens.hold

makeStageTag("المرحلة ١ من ٣", 1).Parent = s2
makeLabel("تحقق أنك لست بوت 🤖", UDim2.new(1, 0, 0, 34), 21, C.text, 2, true).Parent = s2
makeLabel("اضغط مطوّلاً على الزر الأخضر لمدة ١٣ ثانية كاملة بدون ما ترفع إصبعك.", UDim2.new(1, 0, 0, 52), 13, C.sub, 3, false).Parent = s2

-- زر الدائرة
local holdHolder = new("Frame", {
	Size = UDim2.fromOffset(190, 190),
	BackgroundTransparency = 1,
	LayoutOrder = 4,
	Parent = s2,
})
local holdBtn = new("TextButton", {
	Text = "",
	BackgroundColor3 = C.holdDark,
	AutoButtonColor = false,
	Size = UDim2.fromScale(1, 1),
	Parent = holdHolder,
})
new("UICorner", { CornerRadius = UDim.new(1, 0), Parent = holdBtn })
local holdStroke = new("UIStroke", { Color = C.border, Thickness = 2, Parent = holdBtn })

local holdKey = new("TextLabel", {
	Text = "🔒",
	Font = Enum.Font.GothamBold,
	TextSize = 30,
	TextColor3 = C.text,
	BackgroundTransparency = 1,
	Size = UDim2.new(1, 0, 0, 40),
	Position = UDim2.new(0, 0, 0.5, -46),
	AnchorPoint = Vector2.new(0, 0),
	Parent = holdBtn,
})
local holdTxt = new("TextLabel", {
	Text = "اضغط باستمرار",
	Font = Enum.Font.GothamMedium,
	TextSize = 13,
	TextColor3 = C.sub,
	BackgroundTransparency = 1,
	Size = UDim2.new(1, 0, 0, 20),
	Position = UDim2.new(0, 0, 0.5, 22),
	Parent = holdBtn,
})
local holdTimer = new("TextLabel", {
	Text = "13",
	Font = Enum.Font.GothamBold,
	TextSize = 26,
	TextColor3 = C.green,
	BackgroundTransparency = 1,
	Size = UDim2.new(1, 0, 0, 34),
	Position = UDim2.new(0, 0, 0.5, -10),
	Parent = holdBtn,
})

-- شريط تقدم
local progressBg = new("Frame", {
	Size = UDim2.new(1, 0, 0, 8),
	BackgroundColor3 = C.holdDark,
	BorderSizePixel = 0,
	LayoutOrder = 5,
	Parent = s2,
})
new("UICorner", { CornerRadius = UDim.new(1, 0), Parent = progressBg })
local progressFill = new("Frame", {
	Size = UDim2.new(0, 0, 1, 0),
	BackgroundColor3 = C.green,
	BorderSizePixel = 0,
	Parent = progressBg,
})
new("UICorner", { CornerRadius = UDim.new(1, 0), Parent = progressFill })

makeLabel("إذا رفعت إصبعك… يرجع من الصفر 😅", UDim2.new(1, 0, 0, 22), 12, C.sub, 6, false).Parent = s2

-- منطق الضغط الطويل
local HOLD_TIME = 13
local holding = false
local holdDone = false
local holdConn = nil
local holdStart = 0

local function resetHoldVisual()
	holdTimer.Text = tostring(HOLD_TIME)
	holdBtn.BackgroundColor3 = C.holdDark
	holdStroke.Color = C.border
	progressFill.Size = UDim2.new(0, 0, 1, 0)
end

local function endHold()
	if holdConn then
		holdConn:Disconnect()
		holdConn = nil
	end
	holding = false
	if holdDone then return end
	resetHoldVisual()
end

local function completeHold()
	if holdDone then return end
	holdDone = true
	if holdConn then holdConn:Disconnect(); holdConn = nil end
	holding = false
	holdTimer.Text = "✓"
	holdBtn.BackgroundColor3 = C.green
	holdStroke.Color = C.greenDark
	progressFill.Size = UDim2.new(1, 0, 1, 0)
	task.wait(0.6)
	showScreen("buttons")
end

local function beginHold()
	if holdDone or holding then return end
	holding = true
	holdStart = os.clock()
	holdConn = RunService.RenderStepped:Connect(function()
		if not holding then return end
		local elapsed = os.clock() - holdStart
		local p = math.clamp(elapsed / HOLD_TIME, 0, 1)
		holdTimer.Text = tostring(math.max(0, math.ceil(HOLD_TIME - elapsed)))
		holdBtn.BackgroundColor3 = C.holdDark:Lerp(C.green, p)
		holdStroke.Color = C.border:Lerp(C.greenDark, p)
		progressFill.Size = UDim2.new(p, 0, 1, 0)
		if p >= 1 then
			completeHold()
		end
	end)
end

holdBtn.MouseButton1Down:Connect(beginHold)
holdBtn.MouseButton1Up:Connect(endHold)
UserInputService.InputEnded:Connect(function(input)
	if input.UserInputType == Enum.UserInputType.MouseButton1
	or input.UserInputType == Enum.UserInputType.Touch then
		endHold()
	end
end)

--------------------------------------------------------------------------
-- 3) شاشة الأزرار الأربعة
--------------------------------------------------------------------------
screens.buttons = makeScreen()
local s3 = screens.buttons

makeStageTag("المرحلة ٢ من ٣", 1).Parent = s3
makeLabel("تحقق", UDim2.new(1, 0, 0, 34), 21, C.text, 2, true).Parent = s3
makeLabel("اضغط الأزرار بالترتيب وانتظر انتهاء العدّاد في كل زر.", UDim2.new(1, 0, 0, 44), 13, C.sub, 3, false).Parent = s3

local steps = {
	{ wait = 30, link = "https://discord.gg/QUnZGGkZm",     label = "زر أبيض ١ — افتح الديسكورد وانتظر" },
	{ wait = 3,  link = nil,                                  label = "زر أبيض ٢ — انتظر قليلاً" },
	{ wait = 10, link = "https://www.tiktok.com/@mohhmad130", label = "زر أبيض ٣ — تابع @mohhmad130" },
	{ wait = 30, link = nil,                                  label = "زر أبيض ٤ — الأخير، انتظر" },
}

local stepButtons = {}

local function makeWhiteButton(index)
	local b = new("TextButton", {
		Text = "",
		BackgroundColor3 = C.white,
		AutoButtonColor = false,
		Size = UDim2.new(1, 0, 0, 52),
		LayoutOrder = 10 + index,
		Parent = s3,
	})
	new("UICorner", { CornerRadius = UDim.new(0, 14), Parent = b })

	local lbl = new("TextLabel", {
		Text = steps[index].label,
		Font = Enum.Font.GothamBold,
		TextSize = 13,
		TextColor3 = C.ink,
		BackgroundTransparency = 1,
		TextXAlignment = Enum.TextXAlignment.Right,
		Size = UDim2.new(1, -80, 1, 0),
		Position = UDim2.fromOffset(10, 0),
		Parent = b,
	})
	local badge = new("TextLabel", {
		Text = (index == 1) and "اضغط" or "🔒",
		Font = Enum.Font.GothamBold,
		TextSize = 12,
		TextColor3 = C.ink,
		BackgroundColor3 = Color3.fromRGB(0, 0, 0),
		BackgroundTransparency = 0.85,
		Size = UDim2.fromOffset(66, 24),
		Position = UDim2.new(1, -76, 0.5, 0),
		AnchorPoint = Vector2.new(0, 0.5),
		Parent = b,
	})
	new("UICorner", { CornerRadius = UDim.new(1, 0), Parent = badge })

	b:SetAttribute("Enabled", index == 1)

	b.MouseButton1Click:Connect(function()
		if not b:GetAttribute("Enabled") then return end
		b:SetAttribute("Enabled", false)

		local step = steps[index]
		if step.link then
			openLink(step.link)
		end

		local left = step.wait
		badge.Text = "⏳ " .. left

		task.spawn(function()
			while left > 0 do
				task.wait(1)
				left -= 1
				if left > 0 then
					badge.Text = "⏳ " .. left
				end
			end

			b.BackgroundColor3 = C.green
			badge.Text = "✓"

			if stepButtons[index + 1] then
				local nx = stepButtons[index + 1]
				nx:SetAttribute("Enabled", true)
				nx:FindFirstChildWhichIsA("TextLabel", true)
				for _, c in ipairs(nx:GetChildren()) do
					if c:IsA("TextLabel") and c.Text:find("🔒") then
						c.Text = "اضغط"
					end
				end
			else
				task.wait(0.7)
				showScreen("question")
			end
		end)
	end)

	return b
end

for i = 1, 4 do
	stepButtons[i] = makeWhiteButton(i)
end

--------------------------------------------------------------------------
-- 4) شاشة السؤال
--------------------------------------------------------------------------
screens.question = makeScreen()
local s4 = screens.question

makeStageTag("المرحلة ٣ من ٣", 1).Parent = s4
makeLabel("السؤال الأخير", UDim2.new(1, 0, 0, 34), 21, C.text, 2, true).Parent = s4
makeLabel("من هو أول شخص وُلد في العالم؟", UDim2.new(1, 0, 0, 30), 14, C.sub, 3, false).Parent = s4

local answerBox = new("TextBox", {
	Text = "",
	PlaceholderText = "•••",
	Font = Enum.Font.GothamBold,
	TextSize = 22,
	TextColor3 = C.white,
	PlaceholderColor3 = C.sub,
	BackgroundColor3 = Color3.fromRGB(255, 255, 255),
	BackgroundTransparency = 0.94,
	ClearTextOnFocus = false,
	TextXAlignment = Enum.TextXAlignment.Center,
	Size = UDim2.new(1, 0, 0, 54),
	LayoutOrder = 4,
	Parent = s4,
})
new("UICorner", { CornerRadius = UDim.new(0, 14), Parent = answerBox })
local answerStroke = new("UIStroke", {
	Color = C.border, Thickness = 1, Transparency = 0.5, Parent = answerBox,
})

answerBox:GetPropertyChangedSignal("Text"):Connect(function()
	if utf8.len(answerBox.Text) and utf8.len(answerBox.Text) > 3 then
		answerBox.Text = truncateUtf8(answerBox.Text, 3)
	end
end)

local errLabel = makeLabel("", UDim2.new(1, 0, 0, 20), 13, C.err, 5, true)
errLabel.Parent = s4

local checkBtn = makeGreenButton("تحقق", UDim2.new(1, 0, 0, 54), 6)
checkBtn.Parent = s4

--------------------------------------------------------------------------
-- 5) شاشة الفوز
--------------------------------------------------------------------------
screens.win = makeScreen()
local s5 = screens.win

makeSpacer(20, 1).Parent = s5
makeLabel("🎉", UDim2.new(1, 0, 0, 55), 46, C.text, 2, true).Parent = s5
makeLabel("مبروك!", UDim2.new(1, 0, 0, 36), 24, C.text, 3, true).Parent = s5
makeLabel("تم حل جميع الألغاز ✅\nتفضل مفتاحك:", UDim2.new(1, 0, 0, 55), 14, C.sub, 4, false).Parent = s5

local keyBox = new("Frame", {
	Size = UDim2.new(1, 0, 0, 72),
	BackgroundColor3 = Color3.fromRGB(34, 197, 94),
	BackgroundTransparency = 0.92,
	LayoutOrder = 5,
	Parent = s5,
})
new("UICorner", { CornerRadius = UDim.new(0, 14), Parent = keyBox })
new("UIStroke", { Color = C.green, Thickness = 1, Transparency = 0.5, Parent = keyBox })

local keyText = new("TextLabel", {
	Text = "—",
	Font = Enum.Font.Code,
	TextSize = 13,
	TextColor3 = C.green,
	BackgroundTransparency = 1,
	TextWrapped = true,
	Size = UDim2.fromScale(1, 1),
	Parent = keyBox,
})

local copyBtn = new("TextButton", {
	Text = "📋 نسخ المفتاح",
	Font = Enum.Font.GothamBold,
	TextSize = 15,
	TextColor3 = C.text,
	BackgroundColor3 = Color3.fromRGB(255, 255, 255),
	BackgroundTransparency = 0.94,
	AutoButtonColor = false,
	Size = UDim2.new(1, 0, 0, 50),
	LayoutOrder = 6,
	Parent = s5,
})
new("UICorner", { CornerRadius = UDim.new(0, 14), Parent = copyBtn })
new("UIStroke", { Color = C.border, Thickness = 1, Transparency = 0.4, Parent = copyBtn })

--------------------------------------------------------------------------
-- المفاتيح
--------------------------------------------------------------------------
local KEYS = {
	"FREE_ede0f9bdcc78b2de8450b3c8d3d81890",
	"FREE_ede0f9bdcc78b2de8450b3c8d3d80727",
	"FREE_ede0f9bdcc78b2de8450b3c8d3d9900",
	"FREE_ede0f9bdcc78b2de8450b3c8d3d8KSA",
	"FREE_ede0f9bdcc78b2de8450b3c8d3dKSA7880",
	"FREE_ede0f9bdcc78b2de8450b3c8d3d",
	"FREE_ede0f9bdcc78b2de8450b399190",
	"FREE_ede0f9bdcc78b2de8450b3c8d3d9039",
}

local function giveKey()
	local k = KEYS[math.random(1, #KEYS)]
	keyText.Text = k
	return k
end

--------------------------------------------------------------------------
-- منطق التحقق
--------------------------------------------------------------------------
local currentKey = nil

local function checkAnswer()
	local val = normalize(answerBox.Text)
	if val == "ادم" or val == "adam" then
		errLabel.Text = ""
		currentKey = giveKey()
		showScreen("win")
	else
		errLabel.Text = "❌ إجابة خاطئة، فكّر مرة ثانية…"
		answerBox.Text = ""
		answerBox:CaptureFocus()
	end
end

checkBtn.MouseButton1Click:Connect(checkAnswer)
answerBox.FocusLost:Connect(function(enterPressed)
	if enterPressed then checkAnswer() end
end)

copyBtn.MouseButton1Click:Connect(function()
	local t = currentKey or keyText.Text
	if copyText(t) then
		notify("✅ تم نسخ المفتاح!")
	else
		notify("تعذّر النسخ، اسحب النص يدوياً")
	end
end)

--------------------------------------------------------------------------
-- ربط الأزرار
--------------------------------------------------------------------------
startBtn.MouseButton1Click:Connect(function()
	showScreen("hold")
	resetHoldVisual()
end)

--------------------------------------------------------------------------
-- بدء
--------------------------------------------------------------------------
showScreen("start")
