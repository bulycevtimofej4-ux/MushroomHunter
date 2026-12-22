local Players = game:GetService("Players")
local UserInputService = game:GetService("UserInputService")
local TweenService = game:GetService("TweenService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Lighting = game:GetService("Lighting")
local RunService = game:GetService("RunService")
local StarterGui = game:GetService("StarterGui")

local player = Players.LocalPlayer
local playerGui = player:WaitForChild("PlayerGui")
local setLangEvent = ReplicatedStorage:FindFirstChild("SetLanguageEvent")

-- Единая тёплая воксельная палитра
local OUTLINE      = Color3.fromRGB(22, 16, 12)
local WOOD_MAIN    = Color3.fromRGB(78, 56, 38)
local WOOD_LIGHT   = Color3.fromRGB(115, 85, 58)
local WOOD_DARK    = Color3.fromRGB(48, 34, 23)
local SLOT_BG      = Color3.fromRGB(44, 32, 22)
local SLOT_INNER   = Color3.fromRGB(34, 24, 17)
local TEXT_MAIN    = Color3.fromRGB(255, 248, 232)
local TEXT_SUB     = Color3.fromRGB(205, 185, 155)
local TEXT_GOLD    = Color3.fromRGB(255, 212, 82)
local GREEN_ACTIVE = Color3.fromRGB(68, 162, 62)
local GREEN_LIGHT  = Color3.fromRGB(115, 215, 95)
local GREEN_DARK   = Color3.fromRGB(38, 98, 36)

local LOCALE = {
	EN = {
		Title = "SETTINGS",
		Subtitle = "GAME PREFERENCES & CONTROLS",
		LangLabel = "LANGUAGE / ЯЗЫК",
		LangDesc = "Switch interface language",
		ShadowsLabel = "GLOBAL SHADOWS",
		ShadowsDesc = "Disable to boost FPS on weak PCs",
		DofLabel = "DEPTH OF FIELD",
		DofDesc = "Soft background blur effect",
	},
	RU = {
		Title = "НАСТРОЙКИ",
		Subtitle = "ПАРАМЕТРЫ ИГРЫ И ГРАФИКИ",
		LangLabel = "ЯЗЫК / LANGUAGE",
		LangDesc = "Переключение языка интерфейса",
		ShadowsLabel = "ТЕНИ В МИРЕ",
		ShadowsDesc = "Отключи для повышения FPS",
		DofLabel = "РАЗМЫТИЕ ФОНА",
		DofDesc = "Мягкая глубина резкости",
	},
}

local function getLang()
	return (player:GetAttribute("Language") == "RU") and "RU" or "EN"
end

local function styleVoxelText(label, isHeader)
	label.Font = isHeader and Enum.Font.GothamBlack or Enum.Font.GothamBold
	label.ZIndex = math.max(label.ZIndex, 4)

	local stroke = Instance.new("UIStroke")
	stroke.Color = OUTLINE
	stroke.Thickness = isHeader and 2.1 or 1.5
	stroke.ApplyStrokeMode = Enum.ApplyStrokeMode.Contextual
	stroke.Parent = label

	local shadow = Instance.new("TextLabel")
	shadow.Name = "VoxelShadow"
	shadow.BackgroundTransparency = 1
	shadow.Position = UDim2.fromOffset(0, isHeader and 3 or 2)
	shadow.Size = UDim2.fromScale(1, 1)
	shadow.Font = label.Font
	shadow.TextSize = label.TextSize
	shadow.TextXAlignment = label.TextXAlignment
	shadow.TextYAlignment = label.TextYAlignment
	shadow.TextColor3 = OUTLINE
	shadow.TextTransparency = 0.2
	shadow.Text = label.Text
	shadow.ZIndex = label.ZIndex - 1
	shadow.Parent = label

	label:GetPropertyChangedSignal("Text"):Connect(function()
		shadow.Text = label.Text
	end)
end

local function addVoxelBevel(parent, lightCol, darkCol)
	local top = Instance.new("Frame")
	top.Size = UDim2.new(1, 0, 0, 3)
	top.BackgroundColor3 = lightCol or WOOD_LIGHT
	top.BorderSizePixel = 0
	top.ZIndex = 2
	top.Parent = parent

	local left = Instance.new("Frame")
	left.Size = UDim2.new(0, 3, 1, 0)
	left.BackgroundColor3 = lightCol or WOOD_LIGHT
	left.BorderSizePixel = 0
	left.ZIndex = 2
	left.Parent = parent

	local bottom = Instance.new("Frame")
	bottom.AnchorPoint = Vector2.new(0, 1)
	bottom.Position = UDim2.fromScale(0, 1)
	bottom.Size = UDim2.new(1, 0, 0, 4)
	bottom.BackgroundColor3 = darkCol or WOOD_DARK
	bottom.BorderSizePixel = 0
	bottom.ZIndex = 2
	bottom.Parent = parent

	local right = Instance.new("Frame")
	right.AnchorPoint = Vector2.new(1, 0)
	right.Position = UDim2.fromScale(1, 0)
	right.Size = UDim2.new(0, 3, 1, 0)
	right.BackgroundColor3 = darkCol or WOOD_DARK
	right.BorderSizePixel = 0
	right.ZIndex = 2
	right.Parent = parent

	return top, left, bottom, right
end

-- Пиксель-арт шестерёнка 12x12 для кнопки настроек
local GEAR_SPRITE = {
	"....OOOO....",
	"..OOLLLLOO..",
	".OLGGOOGGLO.",
	"OLGOO..OOGLO",
	"OGO..OO..OGO",
	"OGO.O..O.OGO",
	"OGO.O..O.OGO",
	"OGO..OO..OGO",
	"OLGOO..OOGLO",
	".OLGGOOGGLO.",
	"..OODDDDOO..",
	"....OOOO....",
}

local GEAR_PALETTE = {
	O = OUTLINE,
	L = Color3.fromRGB(235, 228, 212),
	G = Color3.fromRGB(185, 175, 158),
	D = Color3.fromRGB(125, 115, 102),
}

local function renderPixelGear(parent)
	local holder = Instance.new("Frame")
	holder.AnchorPoint = Vector2.new(0.5, 0.5)
	holder.Position = UDim2.fromScale(0.5, 0.5)
	holder.Size = UDim2.fromOffset(24, 24)
	holder.BackgroundTransparency = 1
	holder.ZIndex = 4
	holder.Parent = parent

	for y = 1, 12 do
		local row = GEAR_SPRITE[y]
		for x = 1, 12 do
			local ch = string.sub(row, x, x)
			local col = GEAR_PALETTE[ch]
			if col then
				local px = Instance.new("Frame")
				px.Position = UDim2.fromOffset((x - 1) * 2, (y - 1) * 2)
				px.Size = UDim2.fromOffset(2, 2)
				px.BackgroundColor3 = col
				px.BorderSizePixel = 0
				px.ZIndex = 4
				px.Parent = holder
			end
		end
	end
	return holder
end

local gui = Instance.new("ScreenGui")
gui.Name = "SettingsGui"
gui.ResetOnSpawn = false
gui.IgnoreGuiInset = true
gui.DisplayOrder = 26
gui.Parent = playerGui

-- Воксельная кнопка-шестерёнка справа сверху
local gearOuter = Instance.new("Frame")
gearOuter.Name = "SettingsGearFrame"
gearOuter.AnchorPoint = Vector2.new(1, 0)
gearOuter.Position = UDim2.new(1, -18, 0, 56)
gearOuter.Size = UDim2.fromOffset(46, 46)
gearOuter.BackgroundColor3 = OUTLINE
gearOuter.BorderSizePixel = 0
gearOuter.Parent = gui

local gearBtn = Instance.new("TextButton")
gearBtn.Name = "SettingsGearButton"
gearBtn.Position = UDim2.fromOffset(3, 3)
gearBtn.Size = UDim2.new(1, -6, 1, -6)
gearBtn.BackgroundColor3 = WOOD_MAIN
gearBtn.BorderSizePixel = 0
gearBtn.Text = ""
gearBtn.AutoButtonColor = false
gearBtn.Parent = gearOuter

addVoxelBevel(gearBtn)
local gearIcon = renderPixelGear(gearBtn)

-- Главное окно настроек
local mainFrame = Instance.new("Frame")
mainFrame.Name = "SettingsWindow"
mainFrame.AnchorPoint = Vector2.new(0.5, 0.5)
mainFrame.Position = UDim2.fromScale(0.5, 0.5)
mainFrame.Size = UDim2.fromOffset(456, 336)
mainFrame.BackgroundColor3 = OUTLINE
mainFrame.BorderSizePixel = 0
mainFrame.Visible = false
mainFrame.Parent = gui

local winScale = Instance.new("UIScale")
winScale.Scale = 1
winScale.Parent = mainFrame

local innerWin = Instance.new("Frame")
innerWin.Position = UDim2.fromOffset(4, 4)
innerWin.Size = UDim2.new(1, -8, 1, -8)
innerWin.BackgroundColor3 = WOOD_MAIN
innerWin.BorderSizePixel = 0
innerWin.Parent = mainFrame

addVoxelBevel(innerWin)

-- Верхняя шапка
local topBar = Instance.new("Frame")
topBar.Position = UDim2.fromOffset(8, 8)
topBar.Size = UDim2.new(1, -16, 0, 56)
topBar.BackgroundColor3 = SLOT_BG
topBar.BorderSizePixel = 0
topBar.Parent = innerWin
addVoxelBevel(topBar, WOOD_DARK, WOOD_LIGHT)

local header = Instance.new("TextLabel")
header.Position = UDim2.fromOffset(14, 6)
header.Size = UDim2.new(1, -64, 0, 24)
header.BackgroundTransparency = 1
header.TextXAlignment = Enum.TextXAlignment.Left
header.TextColor3 = TEXT_MAIN
header.TextSize = 18
header.Parent = topBar
styleVoxelText(header, true)

local subLabel = Instance.new("TextLabel")
subLabel.Position = UDim2.fromOffset(14, 31)
subLabel.Size = UDim2.new(1, -64, 0, 18)
subLabel.BackgroundTransparency = 1
subLabel.TextXAlignment = Enum.TextXAlignment.Left
subLabel.TextColor3 = TEXT_GOLD
subLabel.TextSize = 12
subLabel.Parent = topBar
styleVoxelText(subLabel, false)

local closeOuter = Instance.new("Frame")
closeOuter.AnchorPoint = Vector2.new(1, 0.5)
closeOuter.Position = UDim2.new(1, -10, 0.5, 0)
closeOuter.Size = UDim2.fromOffset(36, 36)
closeOuter.BackgroundColor3 = OUTLINE
closeOuter.BorderSizePixel = 0
closeOuter.Parent = topBar

local closeBtn = Instance.new("TextButton")
closeBtn.Position = UDim2.fromOffset(2, 2)
closeBtn.Size = UDim2.new(1, -4, 1, -4)
closeBtn.BackgroundColor3 = Color3.fromRGB(195, 58, 48)
closeBtn.BorderSizePixel = 0
closeBtn.Text = "X"
closeBtn.TextColor3 = Color3.new(1, 1, 1)
closeBtn.TextSize = 16
closeBtn.Parent = closeOuter
styleVoxelText(closeBtn, true)

addVoxelBevel(closeBtn, Color3.fromRGB(235, 100, 90), Color3.fromRGB(125, 30, 25))

local listFrame = Instance.new("Frame")
listFrame.Position = UDim2.fromOffset(10, 74)
listFrame.Size = UDim2.new(1, -20, 1, -84)
listFrame.BackgroundTransparency = 1
listFrame.Parent = innerWin

local listLayout = Instance.new("UIListLayout")
listLayout.Padding = UDim.new(0, 8)
listLayout.Parent = listFrame

local function createSettingRow(orderIndex)
	local rowOuter = Instance.new("Frame")
	rowOuter.LayoutOrder = orderIndex
	rowOuter.Size = UDim2.new(1, 0, 0, 72)
	rowOuter.BackgroundColor3 = OUTLINE
	rowOuter.BorderSizePixel = 0
	rowOuter.Parent = listFrame

	local row = Instance.new("Frame")
	row.Position = UDim2.fromOffset(3, 3)
	row.Size = UDim2.new(1, -6, 1, -6)
	row.BackgroundColor3 = SLOT_BG
	row.BorderSizePixel = 0
	row.Parent = rowOuter
	addVoxelBevel(row, WOOD_LIGHT, WOOD_DARK)

	local title = Instance.new("TextLabel")
	title.Position = UDim2.fromOffset(14, 10)
	title.Size = UDim2.new(0.62, 0, 0, 22)
	title.BackgroundTransparency = 1
	title.TextXAlignment = Enum.TextXAlignment.Left
	title.TextColor3 = TEXT_MAIN
	title.TextSize = 15
	title.Parent = row
	styleVoxelText(title, true)

	local desc = Instance.new("TextLabel")
	desc.Position = UDim2.fromOffset(14, 34)
	desc.Size = UDim2.new(0.62, 0, 0, 22)
	desc.BackgroundTransparency = 1
	desc.TextXAlignment = Enum.TextXAlignment.Left
	desc.TextColor3 = TEXT_SUB
	desc.TextSize = 12
	desc.Parent = row
	styleVoxelText(desc, false)

	local btnOuter = Instance.new("Frame")
	btnOuter.AnchorPoint = Vector2.new(1, 0.5)
	btnOuter.Position = UDim2.new(1, -12, 0.5, 0)
	btnOuter.Size = UDim2.fromOffset(106, 40)
	btnOuter.BackgroundColor3 = OUTLINE
	btnOuter.BorderSizePixel = 0
	btnOuter.Parent = row

	local btn = Instance.new("TextButton")
	btn.Position = UDim2.fromOffset(2, 2)
	btn.Size = UDim2.new(1, -4, 1, -4)
	btn.BackgroundColor3 = GREEN_ACTIVE
		btn.BorderSizePixel = 0
	btn.TextColor3 = TEXT_MAIN
	btn.TextSize = 13
	btn.AutoButtonColor = false
	btn.Parent = btnOuter
	styleVoxelText(btn, true)
	local bTop, bLeft, bBottom, bRight = addVoxelBevel(btn, GREEN_LIGHT, GREEN_DARK)
	return {
		Row = row,
		Title = title,
		Desc = desc,
		Button = btn,
		Bevel = { Top = bTop, Left = bLeft, Bottom = bBottom, Right = bRight },
	}
end
local langRow = createSettingRow(1)
local shadowsRow = createSettingRow(2)
local dofRow = createSettingRow(3)
local function styleToggleButton(rowUI, isActive, text)
	rowUI.Button.Text = text
	if isActive then
		rowUI.Button.BackgroundColor3 = GREEN_ACTIVE
		rowUI.Bevel.Top.BackgroundColor3 = GREEN_LIGHT
		rowUI.Bevel.Left.BackgroundColor3 = GREEN_LIGHT
		rowUI.Bevel.Bottom.BackgroundColor3 = GREEN_DARK
		rowUI.Bevel.Right.BackgroundColor3 = GREEN_DARK
	else
		rowUI.Button.BackgroundColor3 = SLOT_INNER
		rowUI.Bevel.Top.BackgroundColor3 = WOOD_LIGHT
		rowUI.Bevel.Left.BackgroundColor3 = WOOD_LIGHT
		rowUI.Bevel.Bottom.BackgroundColor3 = WOOD_DARK
		rowUI.Bevel.Right.BackgroundColor3 = WOOD_DARK
	end
end
local function refreshSettingsUI()
	local lang = getLang()
	local dict = LOCALE[lang]
	header.Text = dict.Title
	subLabel.Text = dict.Subtitle
	langRow.Title.Text = dict.LangLabel
	langRow.Desc.Text = dict.LangDesc
	styleToggleButton(langRow, true, lang == "RU" and "РУССКИЙ" or "ENGLISH")
	local shadowsOn = Lighting.GlobalShadows
	shadowsRow.Title.Text = dict.ShadowsLabel
	shadowsRow.Desc.Text = dict.ShadowsDesc
	styleToggleButton(shadowsRow, shadowsOn, shadowsOn and (lang == "RU" and "ВКЛ" or "ON") or (lang == "RU" and "ВЫКЛ" or "OFF"))
	local dof = Lighting:FindFirstChildOfClass("DepthOfFieldEffect")
	local dofOn = dof and dof.Enabled or false
	dofRow.Title.Text = dict.DofLabel
	dofRow.Desc.Text = dict.DofDesc
	styleToggleButton(dofRow, dofOn, dofOn and (lang == "RU" and "ВКЛ" or "ON") or (lang == "RU" and "ВЫКЛ" or "OFF"))
end
-- Обработчики переключателей
langRow.Button.MouseButton1Click:Connect(function()
	local nextLang = (getLang() == "RU") and "EN" or "RU"
	player:SetAttribute("Language", nextLang)
	if setLangEvent then
		setLangEvent:FireServer(nextLang)
	end
	refreshSettingsUI()
end)
shadowsRow.Button.MouseButton1Click:Connect(function()
	Lighting.GlobalShadows = not Lighting.GlobalShadows
	refreshSettingsUI()
end)
dofRow.Button.MouseButton1Click:Connect(function()
	local dof = Lighting:FindFirstChildOfClass("DepthOfFieldEffect")
	if dof then
		dof.Enabled = not dof.Enabled
	end
	refreshSettingsUI()
end)
player:GetAttributeChangedSignal("Language"):Connect(refreshSettingsUI)
refreshSettingsUI()
-- Плавное открытие / закрытие окна настроек
local isOpen = false
local scaleTween = nil
local posTween = nil
local OPEN_POS = UDim2.fromScale(0.5, 0.5)
local CLOSED_POS = UDim2.new(0.5, 0, 0.5, 24)
local function cancelTweens()
	if scaleTween then scaleTween:Cancel() scaleTween = nil end
	if posTween then posTween:Cancel() posTween = nil end
end
local function setWindowOpen(targetState)
	if isOpen == targetState then return end
	isOpen = targetState
	cancelTweens()
	if isOpen then
		refreshSettingsUI()
		if not mainFrame.Visible then
			winScale.Scale = 0.92
			mainFrame.Position = CLOSED_POS
			mainFrame.Visible = true
		end
		local openInfo = TweenInfo.new(0.18, Enum.EasingStyle.Quad, Enum.EasingDirection.Out)
		scaleTween = TweenService:Create(winScale, openInfo, { Scale = 1 })
		posTween = TweenService:Create(mainFrame, openInfo, { Position = OPEN_POS })
		scaleTween:Play()
		posTween:Play()
		TweenService:Create(gearIcon, TweenInfo.new(0.25), { Rotation = 90 }):Play()
	else
		local closeInfo = TweenInfo.new(0.14, Enum.EasingStyle.Quad, Enum.EasingDirection.In)
		scaleTween = TweenService:Create(winScale, closeInfo, { Scale = 0.92 })
		posTween = TweenService:Create(mainFrame, closeInfo, { Position = CLOSED_POS })
		scaleTween:Play()
		posTween:Play()
		TweenService:Create(gearIcon, TweenInfo.new(0.25), { Rotation = 0 }):Play()
		local closingRef = scaleTween
		closingRef.Completed:Connect(function(state)
			if state == Enum.PlaybackState.Completed and not isOpen then
				mainFrame.Visible = false
			end
		end)
	end
end
gearBtn.MouseEnter:Connect(function()
	gearBtn.BackgroundColor3 = Color3.fromRGB(94, 68, 46)
end)
gearBtn.MouseLeave:Connect(function()
	gearBtn.BackgroundColor3 = WOOD_MAIN
end)
gearBtn.MouseButton1Click:Connect(function()
	setWindowOpen(not isOpen)
end)
closeBtn.MouseButton1Click:Connect(function()
	setWindowOpen(false)
end)
UserInputService.InputBegan:Connect(function(input, processed)
	if processed then return end
	if input.KeyCode == Enum.KeyCode.Escape and isOpen then
		setWindowOpen(false)
	end
end)
-- Сдвигаем шестерёнку ниже, если открыта таблица лидеров на Tab, и прячем в стартовом меню
local function isMenuVisible()
	local startGui = playerGui:FindFirstChild("StartMenuGui") or playerGui:FindFirstChild("StartMenu")
	if startGui and startGui:IsA("ScreenGui") and startGui.Enabled then
		for _, child in ipairs(startGui:GetChildren()) do
			if child:IsA("Frame") and child.Visible and child.BackgroundTransparency < 0.8 then
				return true
			end
		end
	end
	return false
end
RunService.Heartbeat:Connect(function()
	if isMenuVisible() then
		gearOuter.Visible = false
		if isOpen then setWindowOpen(false) end
		return
	end
	gearOuter.Visible = true
	local playerListOpen = true
	pcall(function()
		playerListOpen = StarterGui:GetCoreGuiEnabled(Enum.CoreGuiType.PlayerList)
	end)
	local targetY = playerListOpen and 148 or 56
	if gearOuter.Position.Y.Offset ~= targetY then
		gearOuter.Position = UDim2.new(1, -18, 0, targetY)
	end
end)
