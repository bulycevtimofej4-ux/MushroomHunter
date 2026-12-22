local Players = game:GetService("Players")
local TweenService = game:GetService("TweenService")
local RunService = game:GetService("RunService")
local Lighting = game:GetService("Lighting")
local Workspace = game:GetService("Workspace")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local player = Players.LocalPlayer
local playerGui = player:WaitForChild("PlayerGui")
if not player:GetAttribute("Language") then player:SetAttribute("Language", "EN") end
local function isRU() return player:GetAttribute("Language") == "RU" end

-- Каменно-мшистая воксельная палитра
local OUTLINE      = Color3.fromRGB(18, 20, 22)
local STONE_MAIN   = Color3.fromRGB(92, 98, 106)
local STONE_LIGHT  = Color3.fromRGB(136, 144, 154)
local STONE_DARK   = Color3.fromRGB(54, 58, 64)
local STONE_DEEP   = Color3.fromRGB(36, 39, 44)
local MOSS_LIGHT   = Color3.fromRGB(108, 186, 68)
local MOSS_MAIN    = Color3.fromRGB(72, 142, 46)
local MOSS_DARK    = Color3.fromRGB(44, 92, 30)
local TEXT_MAIN    = Color3.fromRGB(246, 248, 250)
local TEXT_GOLD    = Color3.fromRGB(255, 214, 78)

-- Объёмная каменная фаска
local function addStoneBevel(parent, lightCol, darkCol, bottomThickness)
	local top = Instance.new("Frame")
	top.Size = UDim2.new(1, 0, 0, 4)
	top.BackgroundColor3 = lightCol or STONE_LIGHT
	top.BorderSizePixel = 0
	top.ZIndex = parent.ZIndex + 1
	top.Parent = parent

	local left = Instance.new("Frame")
	left.Size = UDim2.new(0, 4, 1, 0)
	left.BackgroundColor3 = lightCol or STONE_LIGHT
	left.BorderSizePixel = 0
	left.ZIndex = parent.ZIndex + 1
	left.Parent = parent

	local bottom = Instance.new("Frame")
	bottom.AnchorPoint = Vector2.new(0, 1)
	bottom.Position = UDim2.fromScale(0, 1)
	bottom.Size = UDim2.new(1, 0, 0, bottomThickness or 6)
	bottom.BackgroundColor3 = darkCol or STONE_DARK
	bottom.BorderSizePixel = 0
	bottom.ZIndex = parent.ZIndex + 1
	bottom.Parent = parent

	local right = Instance.new("Frame")
	right.AnchorPoint = Vector2.new(1, 0)
	right.Position = UDim2.fromScale(1, 0)
	right.Size = UDim2.new(0, 4, 1, 0)
	right.BackgroundColor3 = darkCol or STONE_DARK
	right.BorderSizePixel = 0
	right.ZIndex = parent.ZIndex + 1
	right.Parent = parent
end

-- Пиксельный мох в правом верхнем углу
local function addTopRightMoss(parent, scalePx)
	local s = scalePx or 4
	local patches = {
		{ x = 0,  y = 0,  w = 10, h = 2, c = MOSS_LIGHT },
		{ x = 2,  y = 2,  w = 8,  h = 2, c = MOSS_MAIN },
		{ x = 0,  y = 2,  w = 2,  h = 5, c = MOSS_MAIN },
		{ x = 0,  y = 7,  w = 2,  h = 2, c = MOSS_DARK },
		{ x = 5,  y = 4,  w = 3,  h = 2, c = MOSS_DARK },
		{ x = 10, y = 0,  w = 4,  h = 1, c = MOSS_MAIN },
	}
	for _, p in patches do
		local block = Instance.new("Frame")
		block.AnchorPoint = Vector2.new(1, 0)
		block.Position = UDim2.new(1, -p.x * s, 0, p.y * s)
		block.Size = UDim2.fromOffset(p.w * s, p.h * s)
		block.BackgroundColor3 = p.c
		block.BorderSizePixel = 0
		block.ZIndex = parent.ZIndex + 2
		block.Parent = parent
	end
end

-- Текст с 3D-экструзией (глубокая тень как в логотипе Minecraft)
local function styleBlockText(label, fontEnum, shadowDepth)
	local depth = shadowDepth or 4
	label.Font = fontEnum
	label.ZIndex = math.max(label.ZIndex, 6)

	local stroke = Instance.new("UIStroke")
	stroke.Color = OUTLINE
	stroke.Thickness = depth >= 5 and 3.4 or 2.2
	stroke.ApplyStrokeMode = Enum.ApplyStrokeMode.Contextual
	stroke.Parent = label

	local shadow = Instance.new("TextLabel")
	shadow.Name = "DeepShadow"
	shadow.BackgroundTransparency = 1
	shadow.Position = UDim2.fromOffset(0, depth)
	shadow.Size = UDim2.fromScale(1, 1)
	shadow.Font = fontEnum
	shadow.TextSize = label.TextSize
	shadow.TextScaled = label.TextScaled
	shadow.TextXAlignment = label.TextXAlignment
	shadow.TextYAlignment = label.TextYAlignment
	shadow.TextColor3 = OUTLINE
	shadow.Text = label.Text
	shadow.ZIndex = label.ZIndex - 1
	shadow.Parent = label

	label:GetPropertyChangedSignal("Text"):Connect(function()
		shadow.Text = label.Text
	end)
end

local gui = Instance.new("ScreenGui")
gui.Name = "MainMenuGui"
gui.IgnoreGuiInset = true
gui.ResetOnSpawn = false
gui.DisplayOrder = 100
gui.Parent = playerGui

local overlay = Instance.new("Frame")
overlay.Size = UDim2.fromScale(1, 1)
overlay.BackgroundColor3 = Color3.fromRGB(14, 17, 15)
overlay.BackgroundTransparency = 0.42
overlay.BorderSizePixel = 0
overlay.Parent = gui

-- Каменный переключатель языка EN / RU справа сверху
local langOuter = Instance.new("Frame")
langOuter.AnchorPoint = Vector2.new(1, 0)
langOuter.Position = UDim2.new(1, -24, 0, 24)
langOuter.Size = UDim2.fromOffset(146, 50)
langOuter.BackgroundColor3 = OUTLINE
langOuter.BorderSizePixel = 0
langOuter.ZIndex = 3
langOuter.Parent = overlay

local langBox = Instance.new("Frame")
langBox.Position = UDim2.fromOffset(3, 3)
langBox.Size = UDim2.new(1, -6, 1, -6)
langBox.BackgroundColor3 = STONE_DEEP
langBox.BorderSizePixel = 0
langBox.ZIndex = 3
langBox.Parent = langOuter
addStoneBevel(langBox, STONE_DARK, STONE_LIGHT, 3)

local enBtn = Instance.new("TextButton")
enBtn.Position = UDim2.fromOffset(4, 4)
enBtn.Size = UDim2.fromOffset(64, 36)
enBtn.BorderSizePixel = 0
enBtn.AutoButtonColor = false
enBtn.Text = "EN"
enBtn.TextSize = 16
enBtn.ZIndex = 5
enBtn.Parent = langBox
styleBlockText(enBtn, Enum.Font.GothamBlack, 2)

local ruBtn = Instance.new("TextButton")
ruBtn.Position = UDim2.fromOffset(72, 4)
ruBtn.Size = UDim2.fromOffset(64, 36)
ruBtn.BorderSizePixel = 0
ruBtn.AutoButtonColor = false
ruBtn.Text = "RU"
ruBtn.TextSize = 16
ruBtn.ZIndex = 5
ruBtn.Parent = langBox
styleBlockText(ruBtn, Enum.Font.GothamBlack, 2)

-- Центральный контейнер меню (укрупнённый)
local centerBox = Instance.new("Frame")
centerBox.AnchorPoint = Vector2.new(0.5, 0.5)
centerBox.Position = UDim2.fromScale(0.5, 0.48)
centerBox.Size = UDim2.fromOffset(880, 340)
centerBox.BackgroundTransparency = 1
centerBox.ZIndex = 4
centerBox.Parent = overlay

local menuScale = Instance.new("UIScale")
menuScale.Scale = 1.15
menuScale.Parent = centerBox

-- Главный заголовок в стиле Minecraft
local titleHolder = Instance.new("Frame")
titleHolder.AnchorPoint = Vector2.new(0.5, 0)
titleHolder.Position = UDim2.fromScale(0.5, 0)
titleHolder.Size = UDim2.fromOffset(860, 126)
titleHolder.BackgroundTransparency = 1
titleHolder.ZIndex = 5
titleHolder.Parent = centerBox

local titleLbl = Instance.new("TextLabel")
titleLbl.Size = UDim2.fromScale(1, 1)
titleLbl.BackgroundTransparency = 1
titleLbl.Text = "MUSHROOM HUNTER"
titleLbl.TextColor3 = Color3.fromRGB(238, 243, 248)
titleLbl.TextScaled = true
titleLbl.ZIndex = 7
titleLbl.Parent = titleHolder
styleBlockText(titleLbl, Enum.Font.Arcade, 8)

-- Пиксельный мох прижат к правому верхнему углу буквы R
local titleMoss = Instance.new("Frame")
titleMoss.AnchorPoint = Vector2.new(1, 0)
titleMoss.Position = UDim2.new(1, -24, 0, 24)
titleMoss.Size = UDim2.fromOffset(60, 40)
titleMoss.BackgroundTransparency = 1
titleMoss.ZIndex = 8
titleMoss.Parent = titleHolder
addTopRightMoss(titleMoss, 4)

-- Чистый золотой слоган без рамки (не похож на кнопку)
local subLbl = Instance.new("TextLabel")
subLbl.AnchorPoint = Vector2.new(0.5, 0)
subLbl.Position = UDim2.new(0.5, 0, 0, 134)
subLbl.Size = UDim2.fromOffset(620, 34)
subLbl.BackgroundTransparency = 1
subLbl.Text = "FIND, HARVEST, SELL"
subLbl.TextColor3 = TEXT_GOLD
subLbl.TextSize = 21
subLbl.ZIndex = 6
subLbl.Parent = centerBox
styleBlockText(subLbl, Enum.Font.GothamBlack, 3)

-- Массивная каменно-замшелая кнопка PLAY
local playOuter = Instance.new("Frame")
playOuter.AnchorPoint = Vector2.new(0.5, 0)
playOuter.Position = UDim2.new(0.5, 0, 0, 198)
playOuter.Size = UDim2.fromOffset(310, 84)
playOuter.BackgroundColor3 = OUTLINE
playOuter.BorderSizePixel = 0
playOuter.ZIndex = 4
playOuter.Parent = centerBox

local playBtn = Instance.new("TextButton")
playBtn.Position = UDim2.fromOffset(4, 4)
playBtn.Size = UDim2.new(1, -8, 1, -8)
playBtn.BackgroundColor3 = STONE_MAIN
playBtn.BorderSizePixel = 0
playBtn.Text = "PLAY"
playBtn.TextColor3 = TEXT_MAIN
playBtn.TextSize = 32
playBtn.AutoButtonColor = false
playBtn.ZIndex = 5
playBtn.Parent = playOuter
styleBlockText(playBtn, Enum.Font.GothamBlack, 4)

addStoneBevel(playBtn, STONE_LIGHT, STONE_DARK, 8)
addTopRightMoss(playBtn, 4)

-- Каменная фактура на кнопке
for _, spot in {
	{ x = 20,  y = 16, w = 16, h = 6, c = STONE_DARK },
	{ x = 36,  y = 50, w = 22, h = 6, c = STONE_DARK },
	{ x = 220, y = 48, w = 18, h = 6, c = STONE_LIGHT },
	} do
	local cr = Instance.new("Frame")
	cr.Position = UDim2.fromOffset(spot.x, spot.y)
	cr.Size = UDim2.fromOffset(spot.w, spot.h)
	cr.BackgroundColor3 = spot.c
	cr.BackgroundTransparency = 0.45
	cr.BorderSizePixel = 0
	cr.ZIndex = 5
	cr.Parent = playBtn
end

-- Анимация наведения и нажатия
playBtn.MouseEnter:Connect(function()
	playBtn.BackgroundColor3 = Color3.fromRGB(108, 115, 124)
end)
playBtn.MouseLeave:Connect(function()
	playBtn.BackgroundColor3 = STONE_MAIN
	playBtn.Position = UDim2.fromOffset(4, 4)
end)
playBtn.MouseButton1Down:Connect(function()
	playBtn.Position = UDim2.fromOffset(4, 8)
end)
playBtn.MouseButton1Up:Connect(function()
	playBtn.Position = UDim2.fromOffset(4, 4)
end)

local blackFade = Instance.new("Frame")
blackFade.Size = UDim2.fromScale(1, 1)
blackFade.BackgroundColor3 = Color3.fromRGB(8, 9, 11)
blackFade.BackgroundTransparency = 1
blackFade.BorderSizePixel = 0
blackFade.ZIndex = 20
blackFade.Parent = gui

local blur = Instance.new("BlurEffect", Lighting)
blur.Size = 14

local inMenu, transitioning, controls, orbitConn = true, false, nil, nil
task.spawn(function()
	local pm = player:WaitForChild("PlayerScripts", 5) and player.PlayerScripts:WaitForChild("PlayerModule", 5)
	if pm and inMenu then controls = require(pm):GetControls(); controls:Disable() end
end)

task.spawn(function()
	local root = (player.Character or player.CharacterAdded:Wait()):WaitForChild("HumanoidRootPart")
	if not inMenu then return end
	local cam = Workspace.CurrentCamera
	cam.CameraType = Enum.CameraType.Scriptable
	local a = 0
		orbitConn = RunService.RenderStepped:Connect(function(dt)
			if not inMenu then return end
			a += dt * 0.18
			local tp = root.Position + Vector3.new(0, 3, 0)
			cam.CFrame = CFrame.lookAt(tp + Vector3.new(math.cos(a) * 26, 13, math.sin(a) * 26), tp)
		end)
end)
task.spawn(function()
	local ev = ReplicatedStorage:WaitForChild("PortalTeleportEvent", 15)
	if ev then
		ev.OnClientEvent:Connect(function(status)
			if status == "Finish" and transitioning then
				if controls then controls:Enable() end
				local f = TweenService:Create(blackFade, TweenInfo.new(0.85), { BackgroundTransparency = 1 })
				f:Play(); f.Completed:Wait()
				transitioning = false
			end
		end)
	end
end)
local function enterSunsetWoods()
	if inMenu or transitioning then return end
	transitioning = true
	if controls then controls:Disable() end
	local f = TweenService:Create(blackFade, TweenInfo.new(0.45), { BackgroundTransparency = 0 })
	f:Play(); f.Completed:Wait()
	local ev = ReplicatedStorage:FindFirstChild("PortalTeleportEvent")
	if ev then
		ev:FireServer("SunsetWoods")
	else
		task.wait(1)
		if controls then controls:Enable() end
		TweenService:Create(blackFade, TweenInfo.new(0.5), { BackgroundTransparency = 1 }):Play()
		transitioning = false
	end
end
playBtn.MouseButton1Click:Connect(function()
	if not inMenu then return end
	inMenu = false
	local f1 = TweenService:Create(blackFade, TweenInfo.new(0.55), { BackgroundTransparency = 0 })
	f1:Play(); f1.Completed:Wait()
	if orbitConn then orbitConn:Disconnect() end
	overlay.Visible = false
	blur:Destroy()
	Workspace.CurrentCamera.CameraType = Enum.CameraType.Custom
	task.wait(0.35)
	if controls then controls:Enable() end
	TweenService:Create(blackFade, TweenInfo.new(0.85), { BackgroundTransparency = 1 }):Play()
end)
local pTitle, pSub, pPrompt = nil, nil, nil
local function updateTexts()
	local ru = isRU()
	subLbl.Text = ru and "НАЙДИ, СОБЕРИ, ПРОДАЙ" or "FIND, HARVEST, SELL"
	playBtn.Text = ru and "ИГРАТЬ" or "PLAY"
	ruBtn.BackgroundColor3 = ru and MOSS_MAIN or STONE_DARK
	ruBtn.TextColor3 = ru and TEXT_MAIN or Color3.fromRGB(165, 172, 180)
	enBtn.BackgroundColor3 = ru and STONE_DARK or MOSS_MAIN
	enBtn.TextColor3 = ru and Color3.fromRGB(165, 172, 180) or TEXT_MAIN
	if pTitle and pSub and pPrompt then
		pTitle.Text = ru and "ЗАКАТНЫЙ ЛЕС" or "SUNSET WOODS"
		pSub.Text = ru and "[ Войди или нажми E ]" or "[ Walk in or press E ]"
		pPrompt.ObjectText = ru and "Закатный лес" or "Sunset Woods"
		pPrompt.ActionText = ru and "Войти" or "Enter"
	end
end
local function setLang(l)
	player:SetAttribute("Language", l)
	local ev = ReplicatedStorage:FindFirstChild("SetLanguageEvent")
	if ev then ev:FireServer(l) end
	updateTexts()
end
enBtn.MouseButton1Click:Connect(function() setLang("EN") end)
ruBtn.MouseButton1Click:Connect(function() setLang("RU") end)
updateTexts()
task.spawn(function()
	local portalObj = Workspace:WaitForChild("Portal_SunsetWoods", 20)
	if not portalObj then return end
	for _, old in portalObj:GetDescendants() do
		if old:IsA("BillboardGui") or old:IsA("ProximityPrompt") or old.Name == "PortalCenterAnchor" then old:Destroy() end
	end
	local cf, size = portalObj:GetBoundingBox()
	local anchor = Instance.new("Part", portalObj)
	anchor.Name = "PortalCenterAnchor"
	anchor.Size = Vector3.new(1, 1, 1)
	anchor.Position = cf.Position + Vector3.new(0, size.Y * 0.5 + 1.2, 0)
	anchor.Anchored = true; anchor.CanCollide = false; anchor.Transparency = 1
	local bb = Instance.new("BillboardGui", anchor)
	bb.Size = UDim2.fromOffset(260, 58)
	bb.StudsOffset = Vector3.new(0, 0.8, 0)
	bb.MaxDistance = 55
	pTitle = Instance.new("TextLabel", bb)
	pTitle.Size = UDim2.fromScale(1, 0.55); pTitle.BackgroundTransparency = 1
	pTitle.TextColor3 = Color3.fromRGB(245, 175, 70); pTitle.TextScaled = true; pTitle.Font = Enum.Font.GothamBlack
	local st = Instance.new("UIStroke", pTitle); st.Color = Color3.fromRGB(25, 20, 15); st.Thickness = 2
	pSub = Instance.new("TextLabel", bb)
	pSub.Position = UDim2.fromScale(0, 0.55); pSub.Size = UDim2.fromScale(1, 0.45); pSub.BackgroundTransparency = 1
	pSub.TextColor3 = Color3.fromRGB(245, 245, 245); pSub.TextScaled = true; pSub.Font = Enum.Font.GothamBold
	pPrompt = Instance.new("ProximityPrompt", anchor)
	pPrompt.KeyboardKeyCode = Enum.KeyCode.E; pPrompt.HoldDuration = 0.15; pPrompt.MaxActivationDistance = 12; pPrompt.RequiresLineOfSight = false
	updateTexts()
	pPrompt.Triggered:Connect(enterSunsetWoods)
	for _, d in portalObj:GetDescendants() do
		if d:IsA("BasePart") then
			d.Touched:Connect(function(hit) if hit and hit.Parent == player.Character then enterSunsetWoods() end end)
		end
	end
end)
