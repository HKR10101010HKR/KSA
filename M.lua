--// KSA | 24H Lock Edition
local Players = game:GetService("Players") local LP = Players.LocalPlayer local Run = game:GetService("RunService") local VIM = game:GetService("VirtualInputManager") local UIS = game:GetService("UserInputService")
local DISCORD="https://discord.gg/sqCaucchg"
local BLUE=Color3.fromRGB(0,200,255) local CYAN=Color3.fromRGB(0,255,255) local BG=Color3.fromRGB(2,10,20) local L_BG=Color3.fromRGB(5,25,45)

--// ================= 1. نظام القفل 24 ساعة =================
local hasFileSystem = (typeof(isfile) == "function" and typeof(writefile) == "function" and typeof(readfile) == "function")
if hasFileSystem then
    local file = "KSA_24H_License.txt"
    if isfile(file) then
        local savedTime = tonumber(readfile(file))
        if savedTime and os.time() > savedTime then
            local lockedGui = Instance.new("ScreenGui") lockedGui.Name="KSA_Locked" lockedGui.Parent=game.CoreGui
            local f = Instance.new("Frame") f.Size=UDim2.new(0,300,0,100) f.Position=UDim2.new(0.5,-150,0.5,-50) f.BackgroundColor3=BG f.Parent=lockedGui Instance.new("UICorner",f).CornerRadius=UDim.new(0,10) Instance.new("UIStroke",f).Color=Color3.fromRGB(255,50,50)
            local t = Instance.new("TextLabel") t.Size=UDim2.new(1,0,1,0) t.BackgroundTransparency=1 t.Text="انتهت مدة 24 ساعة!" t.TextColor3=Color3.fromRGB(255,50,50) t.TextScaled=true t.Font=Enum.Font.GothamBlack t.Parent=f
            return -- إيقاف السكربت هنا
        end
    else
        pcall(function() writefile(file, tostring(os.time() + 86400)) end) -- حفظ وقت الانتهاء (24 ساعة)
    end
end
--// =========================================================

if game.CoreGui:FindFirstChild("KSA_V1") then game.CoreGui.KSA_V1:Destroy() end
local Gui=Instance.new("ScreenGui") Gui.Name="KSA_V1" Gui.ResetOnSpawn=false Gui.Parent=game.CoreGui
getgenv().KSA_Save=getgenv().KSA_Save or {Warehouse=nil,Trunk=nil,Seller=nil,Car=nil,Farm=nil} local Save=getgenv().KSA_Save local IsRunning=false local SeedActive=nil local SeedToggles={} local TrunkAutoE=false

local Main=Instance.new("Frame") Main.Size=UDim2.new(0,600,0,420) Main.Position=UDim2.new(0.5,-300,0.5,-210) Main.BackgroundColor3=BG Main.BackgroundTransparency=0.1 Main.Active=true Main.Draggable=true Main.Parent=Gui Instance.new("UICorner",Main).CornerRadius=UDim.new(0,15)
local MS=Instance.new("UIStroke",Main) MS.Color=BLUE MS.Thickness=4 MS.Transparency=0.2
local MG=Instance.new("UIGradient",Main) MG.Color=ColorSequence.new{ColorSequenceKeypoint.new(0,Color3.fromRGB(0,40,70)),ColorSequenceKeypoint.new(1,Color3.fromRGB(0,10,20))} MG.Rotation=90
local Scale=Instance.new("UIScale",Main) if UIS.TouchEnabled and not UIS.KeyboardEnabled then Scale.Scale=0.75 end
local Title=Instance.new("TextLabel") Title.Size=UDim2.new(1,0,0,60) Title.BackgroundTransparency=1 Title.Text="KSA" Title.TextColor3=CYAN Title.TextScaled=true Title.Font=Enum.Font.GothamBlack Title.Parent=Main Instance.new("UIStroke",Title).Color=BLUE

local CB=Instance.new("TextButton") CB.Size=UDim2.new(0,35,0,35) CB.Position=UDim2.new(1,-45,0,15) CB.BackgroundColor3=Color3.fromRGB(255,60,60) CB.Text="X" CB.TextColor3=Color3.new(1,1,1) CB.TextScaled=true CB.Font=Enum.Font.GothamBlack CB.Parent=Main Instance.new("UICorner",CB).CornerRadius=UDim.new(0,8) CB.MouseButton1Click:Connect(function() Gui:Destroy() end)

local Left=Instance.new("Frame") Left.Size=UDim2.new(0,190,0,340) Left.Position=UDim2.new(0,15,0,70) Left.BackgroundTransparency=1 Left.Parent=Main
local Right=Instance.new("Frame") Right.Size=UDim2.new(0,375,0,340) Right.Position=UDim2.new(0,215,0,70) Right.BackgroundColor3=L_BG Right.BackgroundTransparency=0.1 Right.Parent=Main Instance.new("UICorner",Right).CornerRadius=UDim.new(0,12)
local RS=Instance.new("UIStroke",Right) RS.Color=BLUE RS.Thickness=3 RS.Transparency=0.2
local RG=Instance.new("UIGradient",Right) RG.Color=ColorSequence.new{ColorSequenceKeypoint.new(0,Color3.fromRGB(0,30,60)),ColorSequenceKeypoint.new(1,Color3.fromRGB(0,15,30))} RG.Rotation=90
local Content=Instance.new("Frame") Content.Size=UDim2.new(1,-20,1,-20) Content.Position=UDim2.new(0,10,0,10) Content.BackgroundTransparency=1 Content.Parent=Right
local function Clear() for _,v in pairs(Content:GetChildren()) do v:Destroy() end end

local function MakeLBtn(txt,icon,y,func) local b=Instance.new("TextButton") b.Size=UDim2.new(1,0,0,45) b.Position=UDim2.new(0,0,0,y) b.BackgroundColor3=Color3.fromRGB(0,40,70) b.BackgroundTransparency=0.2 b.Text="" b.Parent=Left Instance.new("UICorner",b).CornerRadius=UDim.new(0,10) Instance.new("UIStroke",b).Color=BLUE
local G=Instance.new("UIGradient",b) G.Color=ColorSequence.new{ColorSequenceKeypoint.new(0,Color3.fromRGB(0,50,90)),ColorSequenceKeypoint.new(1,Color3.fromRGB(0,20,40))}
local I=Instance.new("TextLabel") I.Size=UDim2.new(0,35,1,0) I.Position=UDim2.new(1,-40,0,0) I.BackgroundTransparency=1 I.Text=icon I.TextColor3=CYAN I.TextScaled=true I.Font=Enum.Font.GothamBold I.Parent=b
local T=Instance.new("TextLabel") T.Size=UDim2.new(1,-45,1,0) T.Position=UDim2.new(0,5,0,0) T.BackgroundTransparency=1 T.Text=txt T.TextColor3=Color3.new(1,1,1) T.TextScaled=true T.Font=Enum.Font.GothamBold T.TextXAlignment=Enum.TextXAlignment.Right T.Parent=b Instance.new("UIStroke",T).Color=BLUE
b.MouseButton1Click:Connect(func) return b end

local function MakeBtn(parent,txt,y,color,func) local b=Instance.new("TextButton") b.Size=UDim2.new(1,0,0,35) b.Position=UDim2.new(0,0,0,y) b.BackgroundColor3=color b.Text=txt b.TextColor3=Color3.new(1,1,1) b.TextScaled=true b.Font=Enum.Font.GothamBold b.Parent=parent Instance.new("UICorner",b).CornerRadius=UDim.new(0,8) Instance.new("UIStroke",b).Color=BLUE
b.MouseButton1Click:Connect(func) return b end

local function MakeToggle(parent,txt,y,def,onChange) local state=def or false local R=Instance.new("Frame") R.Size=UDim2.new(1,0,0,35) R.Position=UDim2.new(0,0,0,y) R.BackgroundColor3=Color3.fromRGB(0,30,50) R.Parent=parent Instance.new("UICorner",R).CornerRadius=UDim.new(0,8)
local L=Instance.new("TextLabel") L.Size=UDim2.new(1,-70,0,35) L.Position=UDim2.new(0,10,0,0) L.BackgroundTransparency=1 L.Text=txt L.TextColor3=Color3.new(1,1,1) L.TextScaled=true L.Font=Enum.Font.GothamBold L.TextXAlignment=Enum.TextXAlignment.Right L.Parent=R
local TB=Instance.new("TextButton") TB.Size=UDim2.new(0,50,0,22) TB.Position=UDim2.new(0,10,0.5,-11) TB.BackgroundColor3=state and BLUE or Color3.fromRGB(100,100,100) TB.Text="" TB.Parent=R Instance.new("UICorner",TB).CornerRadius=UDim.new(0,11)
local C=Instance.new("Frame") C.Size=UDim2.new(0,18,0,18) C.Position=state and UDim2.new(1,-20,0.5,-9) or UDim2.new(0,2,0.5,-9) C.BackgroundColor3=Color3.new(1,1,1) C.Parent=TB Instance.new("UICorner",C).CornerRadius=UDim.new(0,9)
local function SetState(ns,call) state=ns TB.BackgroundColor3=state and BLUE or Color3.fromRGB(100,100,100) C.Position=state and UDim2.new(1,-20,0.5,-9) or UDim2.new(0,2,0.5,-9) if call~=false and onChange then onChange(state) end end
TB.MouseButton1Click:Connect(function() SetState(not state) end) return {Set=SetState,Get=function() return state end} end

local function GetHRP() local c=LP.Character or LP.CharacterAdded:Wait() return c:FindFirstChild("HumanoidRootPart") end
local function GetHum() local c=LP.Character or LP.CharacterAdded:Wait() return c:FindFirstChild("Humanoid") end
local function WalkTo(pos) local hum=GetHum() if not hum then return end hum:MoveTo(pos) local t0=tick() while (GetHRP().Position-pos).Magnitude>8 and tick()-t0<20 do if not IsRunning and SeedActive==nil then return end hum:MoveTo(pos) task.wait(0.1) end end

local function FirePrompt(txt,dist) local hrp=GetHRP() local cp=nil local md=dist or 20
for _,p in pairs(workspace:GetDescendants()) do if p:IsA("ProximityPrompt") then local ft=(p.ActionText or "").." "..(p.ObjectText or "") if ft:find(txt) then local part=p.Parent local pp=part.Position if part:IsA("Model") then local m=part.PrimaryPart or part:FindFirstChildWhichIsA("BasePart") if m then pp=m.Position end end if pp then local d=(pp-hrp.Position).Magnitude if d<=md then cp=p md=d end end end end end
if cp then pcall(function() cp.HoldDuration=0 fireproximityprompt(cp) end) task.wait(1) return true end return false end

local function PressE() pcall(function() keypress(0x45) task.wait(0.1) keyrelease(0x45) end) end

local function ClickUI(txt,timeout) local t0=tick() while tick()-t0<(timeout or 3) do for _,v in pairs(LP.PlayerGui:GetDescendants()) do if (v:IsA("TextButton") or v:IsA("ImageButton")) and v.Visible then local f=false if v.Name:find(txt) then f=true end if v:IsA("TextButton") and v.Text:find(txt) then f=true end for _,ch in pairs(v:GetDescendants()) do if ch:IsA("TextLabel") and ch.Text:find(txt) then f=true break end end if f then local x=v.AbsolutePosition.X+(v.AbsoluteSize.X/2) local y=v.AbsolutePosition.Y+(v.AbsoluteSize.Y/2) pcall(function() v:Activate() end) pcall(function() VIM:SendMouseButtonEvent(x,y,0,true,game,1) task.wait(0.1) VIM:SendMouseButtonEvent(x,y,0,false,game,1) end) return true end end end task.wait(0.1) end return false end

Run.Stepped:Connect(function() local char=LP.Character if char and IsRunning then for _,p in pairs(char:GetDescendants()) do if p:IsA("BasePart") and p.CanCollide then p.CanCollide=false end end end end)

local function StopAll() if IsRunning or SeedActive then IsRunning=false SeedActive=nil local hum=GetHum() if hum then hum.WalkSpeed=16 hum:MoveTo(GetHRP().Position) end pcall(function() keyrelease(0x57) end) for _,t in pairs(SeedToggles) do if t and t.Set then pcall(function() t.Set(false,false) end) end end end end

local function SeedLoop(name) task.spawn(function() if not Save.Car then return end WalkTo(Save.Car) task.wait(0.5) local bs,bd=nil,20 for _,v in pairs(workspace:GetDescendants()) do if v:IsA("VehicleSeat") then local d=(v.Position-Save.Car).Magnitude if d<bd then bd=d bs=v end end end
if bs then bs:Sit(GetHum()) task.wait(2) local gb=nil for _,v in pairs(LP.PlayerGui:GetDescendants()) do if v:IsA("TextButton") and (v.Text or ""):find("بنزين") then gb=v break end end if gb then local x,y=gb.AbsolutePosition.X+(gb.AbsoluteSize.X/2),gb.AbsolutePosition.Y+(gb.AbsoluteSize.Y/2) pcall(function() VIM:SendMouseButtonEvent(x,y,0,true,game,1) end) end pcall(function() keypress(0x57) end)
local sp=GetHRP().Position local cr=bs.Parent.PrimaryPart or bs.Parent:FindFirstChildWhichIsA("BasePart") while SeedActive do if cr and (cr.Position-sp).Magnitude>=25000 then break end task.wait(0.2) end
if gb then local x,y=gb.AbsolutePosition.X+(gb.AbsoluteSize.X/2),gb.AbsolutePosition.Y+(gb.AbsoluteSize.Y/2) pcall(function() VIM:SendMouseButtonEvent(x,y,0,false,game,1) end) end pcall(function() keyrelease(0x57) end) if GetHum().SeatPart then GetHum().Sit=false end end if SeedActive then SeedActive=nil end end) end

local function ShowSeeds() Clear() MakeBtn(Content,"📌 تثبيت مكان السيارة",0,Color3.fromRGB(255,170,0),function() local hrp=GetHRP() if hrp then Save.Car=hrp.Position Title.Text="KSA | تم التثبيت" end end)
local function MST(n,e,y) SeedToggles[n]=MakeToggle(Content,e.." "..n,y,SeedActive==n,function(on) if on then SeedActive=n for k,t in pairs(SeedToggles) do if k~=n then t.Set(false,false) end end SeedLoop(n) else if SeedActive==n then StopAll() end end end) end
MST("ظلال","🌑",45) MST("صحراء","🏜️",85) MST("جليدي","🐅",125) end

local function FarmLoop() while IsRunning do local bc=0 while bc<8 and IsRunning do Title.Text="التحميل: "..bc.."/8"
WalkTo(Save.Warehouse) task.wait(1) FirePrompt("خذ صندوق",15) ClickUI("خذ صندوق",1) task.wait(1.5)
if Save.Farm then Title.Text="حصاد التمر..." WalkTo(Save.Farm) task.wait(1) for i=1,3 do FirePrompt("تمر",15) FirePrompt("حصاد",15) FirePrompt("أخذ",15) ClickUI("تمر",1) task.wait(1.5) end end
Title.Text="تحميل الشنطة..." WalkTo(Save.Trunk) task.wait(1.5) PressE() task.wait(1) FirePrompt("فتح الحقيبة",15) task.wait(1)
for a=1,3 do ClickUI("كرتون",1) ClickUI("تحميل",1) ClickUI("ضع",1) ClickUI("وضع",1) task.wait(1) end
ClickUI("X",1) ClickUI("اغلاق",1) task.wait(1) bc=bc+1 end
if IsRunning then Title.Text="التوجه للبائع..." WalkTo(Save.Seller) task.wait(2) Title.Text="استدعاء السيارة..." ClickUI("سيارتي",3) task.wait(1.5) ClickUI("لكزس",3) task.wait(1.5) ClickUI("لقد رسبت",3) task.wait(3) ClickUI("X",2) ClickUI("اغلاق",2) task.wait(2)
Title.Text="البيع..." for i=1,5 do FirePrompt("بيع",15) ClickUI("بيع",1) FirePrompt("تسليم",15) task.wait(1.5) end end task.wait(3) end end

local function ShowFarm() Clear()
MakeBtn(Content,"📌 1. المستودع",0,Color3.fromRGB(0,150,255),function() local hrp=GetHRP() if hrp then Save.Warehouse=hrp.Position Title.Text="تم التثبيت" end end)
MakeBtn(Content,"📌 2. المزرعة",35,Color3.fromRGB(0,200,100),function() local hrp=GetHRP() if hrp then Save.Farm=hrp.Position Title.Text="تم التثبيت" end end)
MakeBtn(Content,"📌 3. الشنطة",70,Color3.fromRGB(0,150,255),function() local hrp=GetHRP() if hrp then Save.Trunk=hrp.Position Title.Text="تم التثبيت" end end)
MakeBtn(Content,"📌 4. البائع",105,Color3.fromRGB(0,150,255),function() local hrp=GetHRP() if hrp then Save.Seller=hrp.Position Title.Text="تم التثبيت" end end)
MakeToggle(Content,"🤖 E تلقائي عند الشنطة",145,TrunkAutoE,function(on) TrunkAutoE=on if on then task.spawn(function() while TrunkAutoE do task.wait(1) if Save.Trunk and GetHRP() and (GetHRP().Position-Save.Trunk).Magnitude<15 then PressE() end end end) end end)
MakeBtn(Content,"🚀 ابدأ",190,Color3.fromRGB(0,170,90),function() if IsRunning or SeedActive then return end if not Save.Warehouse or not Save.Trunk or not Save.Seller then Title.Text="ثبت الأماكن!" return end IsRunning=true task.spawn(FarmLoop) end)
MakeBtn(Content,"🛑 إيقاف",235,Color3.fromRGB(200,50,50),function() IsRunning=false Title.Text="تم الإيقاف" end) end

local function ShowTP() Clear() local t=Instance.new("TextLabel") t.Size=UDim2.new(1,0,0,40) t.BackgroundTransparency=1 t.Text="🌀 الانتقال" t.TextColor3=CYAN t.TextScaled=true t.Font=Enum.Font.GothamBlack t.Parent=Content
MakeBtn(Content,"🛒 فتح متجر التمور",60,Color3.fromRGB(255,170,0),function() Title.Text="جاري البحث..." local f=false for _,v in pairs(workspace:GetDescendants()) do if v:IsA("ProximityPrompt") and ((v.ActionText or "").." "..(v.ObjectText or "")):find("تسوق") then pcall(function() v.HoldDuration=0 fireproximityprompt(v) end) f=true task.wait(0.5) break end end if f then Title.Text="تم الفتح" else Title.Text="لم يتم العثور" end end) end

local function ShowAbout() Clear() local t=Instance.new("TextLabel") t.Size=UDim2.new(1,0,0,40) t.BackgroundTransparency=1 t.Text="مصمم 907" t.TextColor3=CYAN t.TextScaled=true t.Font=Enum.Font.GothamBlack t.Parent=Content
local v=Instance.new("TextLabel") v.Size=UDim2.new(1,0,0,25) v.Position=UDim2.new(0,0,0,40) v.BackgroundTransparency=1 v.Text="V2.0 - 24H Lock" v.TextColor3=Color3.fromRGB(200,200,200) v.TextScaled=true v.Parent=Content
MakeBtn(Content,"💬 ديسكورد",80,Color3.fromRGB(88,101,242),function() pcall(function() setclipboard(DISCORD) end) Title.Text="تم النسخ" end) end

local function ShowSettings() Clear() local t=Instance.new("TextLabel") t.Size=UDim2.new(1,0,0,40) t.BackgroundTransparency=1 t.Text="⚙️ الإعدادات" t.TextColor3=CYAN t.TextScaled=true t.Font=Enum.Font.GothamBlack t.Parent=Content
MakeBtn(Content,"🛑 إيقاف الكل",60,Color3.fromRGB(200,50,50),function() StopAll() Title.Text="تم الإيقاف" end) end

MakeLBtn("تعريف","📜",0,ShowAbout) MakeLBtn("بذور","🌰",55,ShowSeeds) MakeLBtn("زرع / بيع","🌱",110,ShowFarm) MakeLBtn("الانتقال","🌀",165,ShowTP) MakeLBtn("قريباً","🔒",220,function() Title.Text="قريباً" end) MakeLBtn("الإعدادات","⚙️",275,ShowSettings)
ShowAbout()
