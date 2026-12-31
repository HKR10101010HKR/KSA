--// SR7 AI | Developed by Qadh 🇵🇹
local Players = game:GetService("Players")
local LP = Players.LocalPlayer
local HttpService = game:GetService("HttpService")

if game.CoreGui:FindFirstChild("SR7_AI") then game.CoreGui.SR7_AI:Destroy() end

local BG = Color3.fromRGB(12, 12, 18)
local PANEL = Color3.fromRGB(22, 22, 32)
local WHITE = Color3.fromRGB(255, 255, 255)
local YELLOW = Color3.fromRGB(255, 220, 80)
local RED = Color3.fromRGB(255, 80, 80)
local GREEN = Color3.fromRGB(0, 220, 120)
local GRAY = Color3.fromRGB(160, 160, 170)

local Gui = Instance.new("ScreenGui")
Gui.Name = "SR7_AI"
Gui.ResetOnSpawn = false
Gui.DisplayOrder = 999999
Gui.Parent = game.CoreGui

local Main = Instance.new("Frame")
Main.Size = UDim2.new(0, 470, 0, 620)
Main.Position = UDim2.new(0.5, -235, 0.5, -310)
Main.BackgroundColor3 = BG
Main.Active = true
Main.Draggable = true
Main.Parent = Gui
Instance.new("UICorner", Main).CornerRadius = UDim.new(0, 14)

local TopBar = Instance.new("Frame")
TopBar.Size = UDim2.new(1, 0, 0, 42)
TopBar.BackgroundColor3 = PANEL
TopBar.Parent = Main
Instance.new("UICorner", TopBar).CornerRadius = UDim.new(0, 14)

local Title = Instance.new("TextLabel")
Title.Size = UDim2.new(1, -120, 1, 0)
Title.Position = UDim2.new(0, 105, 0, 0)
Title.BackgroundTransparency = 1
Title.Text = "SR7 AI"
Title.TextColor3 = WHITE
Title.TextScaled = true
Title.Font = Enum.Font.GothamBold
Title.Parent = TopBar

local CloseBtn = Instance.new("TextButton")
CloseBtn.Size = UDim2.new(0, 30, 0, 30)
CloseBtn.Position = UDim2.new(1, -38, 0, 6)
CloseBtn.BackgroundColor3 = Color3.fromRGB(180, 50, 50)
CloseBtn.Text = "X"
CloseBtn.TextColor3 = WHITE
CloseBtn.TextScaled = true
CloseBtn.Parent = TopBar
Instance.new("UICorner", CloseBtn).CornerRadius = UDim.new(0, 8)
CloseBtn.MouseButton1Click:Connect(function() Gui:Destroy() end)

local ChatArea = Instance.new("ScrollingFrame")
ChatArea.Size = UDim2.new(1, -16, 1, -120)
ChatArea.Position = UDim2.new(0, 8, 0, 50)
ChatArea.BackgroundColor3 = Color3.fromRGB(18, 18, 26)
ChatArea.BorderSizePixel = 0
ChatArea.AutomaticCanvasSize = Enum.AutomaticSize.Y
ChatArea.CanvasSize = UDim2.new(0, 0, 0, 0)
ChatArea.Parent = Main
Instance.new("UICorner", ChatArea).CornerRadius = UDim.new(0, 10)

local Layout = Instance.new("UIListLayout", ChatArea)
Layout.Padding = UDim.new(0, 8)
Layout.SortOrder = Enum.SortOrder.LayoutOrder

local Input = Instance.new("TextBox")
Input.Size = UDim2.new(1, -110, 0, 44)
Input.Position = UDim2.new(0, 8, 1, -110)
Input.BackgroundColor3 = Color3.fromRGB(30, 30, 42)
Input.PlaceholderText = "اكتب رسالتك..."
Input.Text = ""
Input.TextColor3 = WHITE
Input.TextScaled = true
Input.Parent = Main
Instance.new("UICorner", Input).CornerRadius = UDim.new(0, 10)

local SendBtn = Instance.new("TextButton")
SendBtn.Size = UDim2.new(0, 92, 0, 44)
SendBtn.Position = UDim2.new(1, -100, 1, -110)
SendBtn.BackgroundColor3 = Color3.fromRGB(65, 75, 110)
SendBtn.Text = "إرسال"
SendBtn.TextColor3 = WHITE
SendBtn.TextScaled = true
SendBtn.Parent = Main
Instance.new("UICorner", SendBtn).CornerRadius = UDim.new(0, 10)

local Footer = Instance.new("TextLabel")
Footer.Size = UDim2.new(1, 0, 0, 30)
Footer.Position = UDim2.new(0, 0, 1, -34)
Footer.BackgroundTransparency = 1
Footer.Text = "مطور قادح 🇵🇹"
Footer.TextColor3 = WHITE
Footer.TextScaled = true
Footer.Font = Enum.Font.GothamBold
Footer.TextXAlignment = Enum.TextXAlignment.Right
Footer.Parent = Main

local replies = {
    "أهلاً بك، أنا SR7",
    "تم تنفيذ طلبك",
    "أبشر، وش تبي؟",
    "تفضل، أنا جاهز",
    "تم!",
    "طيب",
    "ما فهمت قصدك، وضح أكثر",
    "SR7 من تطوير قادح 🇵🇹",
    "كيف أقدر أساعدك؟",
    "السلام عليكم",
    "كيف حالك؟",
    "الحمد لله بخير",
    "شكراً لك",
    "العفو",
    "أنا هنا معك"
}
for i = 1, 20 do
    for _, r in ipairs(replies) do
        table.insert(replies, r)
    end
end

local function GetReply()
    return replies[math.random(1, #replies)]
end

local function AddMsg(txt, isPlayer)
    local b = Instance.new("TextLabel")
    b.Size = UDim2.new(0.85, 0, 0, 26)
    b.AutomaticSize = Enum.AutomaticSize.Y
    b.BackgroundTransparency = 1
    b.Text = (isPlayer and "أنت: " or "SR7: ") .. txt
    b.TextColor3 = isPlayer and YELLOW or RED
    b.TextScaled = true
    b.TextWrapped = true
    b.Font = Enum.Font.GothamBold
    b.TextXAlignment = isPlayer and Enum.TextXAlignment.Right or Enum.TextXAlignment.Left
    b.Parent = ChatArea
end

local API_URL = "https://fragrant-breeze-cbe2.hythmthany51-36f.workers.dev"
local Connected = false

local function TestConnection()
    local req = (syn and syn.request) or (http and http.request) or http_request or request
    local ok, res = pcall(function()
        if req then
            return req({Url = API_URL, Method = "GET"})
        elseif HttpService then
            return HttpService:GetAsync(API_URL)
        end
    end)
    if ok and res and (res.Success or res.StatusCode == 200 or type(res) == "string") then
        Connected = true
    else
        Connected = false
    end
end

local function AskAI(text, onReply)
    if not Connected then
        onReply(GetReply())
        return
    end
    local body = HttpService:JSONEncode({
        model = "llama3-8b-8192",
        messages = {
            {role="system", content="أنت SR7، مساعد ذكي مطور من قادح. رد بالعربي باختصار."},
            {role="user", content=text}
        }
    })
    local req = (syn and syn.request) or (http and http.request) or http_request or request
    if req then
        task.spawn(function()
            local ok, res = pcall(function()
                return req({Url=API_URL, Method="POST", Headers={["Content-Type"]="application/json"}, Body=body})
            end)
            if ok and res and res.Body then
                local data = pcall(function() return HttpService:JSONDecode(res.Body) end)
                local reply = data and data.choices and data.choices[1] and data.choices[1].message and data.choices[1].message.content
                if reply then onReply(reply) return end
            end
            onReply(GetReply())
        end)
    elseif HttpService then
        task.spawn(function()
            local ok, res = pcall(function()
                return HttpService:PostAsync(API_URL, body, Enum.HttpContentType.ApplicationJson)
            end)
            if ok and res then
                local data = pcall(function() return HttpService:JSONDecode(res) end)
                local reply = data and data.choices and data.choices[1] and data.choices[1].message and data.choices[1].message.content
                if reply then onReply(reply) return end
            end
            onReply(GetReply())
        end)
    else
        onReply(GetReply())
    end
end

AddMsg("مرحباً، أنا SR7. مطور قادح 🇵🇹", false)
task.spawn(TestConnection)

SendBtn.MouseButton1Click:Connect(function()
    local text = Input.Text
    if text == "" then return end
    AddMsg(text, true)
    Input.Text = ""
    AskAI(text, function(reply)
        AddMsg(reply, false)
    end)
end)
