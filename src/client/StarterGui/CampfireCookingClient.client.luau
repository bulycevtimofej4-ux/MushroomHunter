local Players = game:GetService("Players")
local UserInputService = game:GetService("UserInputService")
local TweenService = game:GetService("TweenService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")

local player = Players.LocalPlayer
local playerGui = player:WaitForChild("PlayerGui")

local invFolder = player:WaitForChild("MushroomInventory")
local russulaVal = invFolder:WaitForChild("Russula")
local deathCapVal = invFolder:WaitForChild("DeathCap")

local cookingEvents = ReplicatedStorage:WaitForChild("CampfireCookingEvents")
local openMenuEvent = cookingEvents:WaitForChild("OpenCookingMenu")
local cookRecipeEvent = cookingEvents:WaitForChild("CookRecipeEvent")

-- Единая тёплая воксельная палитра
local OUTLINE      = Color3.fromRGB(22, 16, 12)
local WOOD_MAIN    = Color3.fromRGB(78, 56, 38)
local WOOD_LIGHT   = Color3.fromRGB(115, 85, 58)
local WOOD_DARK    = Color3.fromRGB(48, 34, 23)
local SLOT_BG      = Color3.fromRGB(44, 32, 22)
local SLOT_INNER   = Color3.fromRGB(30, 21, 15)
local TEXT_MAIN    = Color3.fromRGB(255, 248, 232)
local TEXT_SUB     = Color3.fromRGB(205, 185, 155)
local TEXT_GOLD    = Color3.fromRGB(255, 212, 82)
local GREEN_ACTIVE = Color3.fromRGB(68, 162, 62)
local GREEN_HOVER  = Color3.fromRGB(82, 184, 74)
local GREEN_LIGHT  = Color3.fromRGB(115, 215, 95)
local GREEN_DARK   = Color3.fromRGB(38, 98, 36)
local FIRE_ACCENT  = Color3.fromRGB(235, 130, 48)

-- Пиксель-арт 16x16 для блюд на костре
local COOK_PALETTE = {
	O = OUTLINE,
	S = Color3.fromRGB(210, 168, 112), -- Шпажка
	R = Color3.fromRGB(218, 68, 112),  -- Сыроежка
	r = Color3.fromRGB(168, 42, 82),
	G = Color3.fromRGB(92, 175, 65),   -- Зелень
	D = Color3.fromRGB(148, 166, 118), -- Жареная поганка
	d = Color3.fromRGB(96, 112, 74),   -- Подгорелый край поганки
	W = Color3.fromRGB(224, 228, 214), -- Ножка поганки
	F = Color3.fromRGB(245, 145, 45),  -- Огонёк
}

local DISH_SPRITES = {
	ForestSkewer = {
		".............OO.",
		"............OSSO",
		"..........OORRO.",
		".........ORRRRRO",
		"........OORrrRO.",
		".......OOGGO.OO.",
		".....OORRO......",
		"....ORRRRRO.....",
		"...OORrrRO......",
		"..OOGGO.OO......",
		".OSSO...........",
		"OSSO............",
		".OO.............",
		"................",
		"................",
		"................",
	},
	FriedDeathCap = {
		"................",
		".....OOOOOO.....",
		"...OODDDDDDOO...",
		"..ODdDDDDDDdDO..",
		"..OddddddddddO..",
		"...OOOOOOOOOO...",
		"......OWWO......",
		".....OOWWOO.....",
		"......OWWO......",
		"....FFOOOOFF....",
		"...FFFFFFFFFF...",
		"................",
		"................",
		"................",
		"................",
		"................",
	},
}

local function renderDishSprite(parent, key)
	local rows = DISH_SPRITES[key]
	if not rows then return end

	local holder = Instance.new("Frame")
	holder.AnchorPoint = Vector2.new(0.5, 0.5)
	holder.Position = UDim2.new(0.5, 0, 0.5, 4)
	holder.Size = UDim2.fromOffset(48, 48)
	holder.BackgroundTransparency = 1
	holder.ZIndex = 5
	holder.Parent = parent

	for y = 1, 16 do
		local row = rows[y]
		for x = 1, 16 do
			local ch = string.sub(row, x, x)
			local col = COOK_PALETTE[ch]
			if col then
				local px = Instance.new("Frame")
				px.Position = UDim2.fromOffset((x - 1) * 3, (y - 1) * 3)
				px.Size = UDim2.fromOffset(3, 3)
				px.BackgroundColor3 = col
				px.BorderSizePixel = 0
				px.ZIndex = 5
				px.Parent = holder
			end
		end
	end
end

local function styleVoxelText(label, isHeader)
	label.Font = isHeader and Enum.Font.GothamBlack or Enum.Font.GothamBold
	label.ZIndex = math.max(label.ZIndex, 5)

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
	label:GetPropertyChangedSignal("TextTransparency"):Connect(function()
		shadow.TextTransparency = math.clamp(label.TextTransparency + 0.2, 0, 1)
		stroke.Transparency = label.TextTransparency
	end)
end

local function addVoxelBevel(parent, lightCol, darkCol, bottomSize)
	local top = Instance.new("Frame")
	top.Size = UDim2.new(1, 0, 0, 3)
	top.BackgroundColor3 = lightCol or WOOD_LIGHT
	top.BorderSizePixel = 0
	top.ZIndex = parent.ZIndex + 1
	top.Parent = parent

	local left = Instance.new("Frame")
	left.Size = UDim2.new(0, 3, 1, 0)
	left.BackgroundColor3 = lightCol or WOOD_LIGHT
	left.BorderSizePixel = 0
	left.ZIndex = parent.ZIndex + 1
	left.Parent = parent

	local bottom = Instance.new("Frame")
	bottom.AnchorPoint = Vector2.new(0, 1)
	bottom.Position = UDim2.fromScale(0, 1)
	bottom.Size = UDim2.new(1, 0, 0, bottomSize or 4)
	bottom.BackgroundColor3 = darkCol or WOOD_DARK
	bottom.BorderSizePixel = 0
	bottom.ZIndex = parent.ZIndex + 1
	bottom.Parent = parent

	local right = Instance.new("Frame")
	right.AnchorPoint = Vector2.new(1, 0)
	right.Position = UDim2.fromScale(1, 0)
	right.Size = UDim2.new(0, 3, 1, 0)
	right.BackgroundColor3 = darkCol or WOOD_DARK
	right.BorderSizePixel = 0
	right.ZIndex = parent.ZIndex + 1
	right.Parent = parent

	return top, left, bottom, right
end

local LOCALE = {
	EN = {
		PromptAction = "Cook",
		PromptObject = "Campfire",
		Title = "CAMPFIRE",
		Subtitle = "COOK MUSHROOMS OVER THE FIRE",
		CookBtn = "COOK",
		BuffHud = "SKEWER +20%% EXP (%02d:%02d)",
		Recipes = {
			ForestSkewer = {
				Name = "RUSSULA SKEWER",
				Buff = "+20% EXP GAIN  •  10 MINUTES",
				BuffColor = Color3.fromRGB(95, 225, 105),
				ReqFormat = "NEED: %d / %d RUSSULA",
				NotEnough = "NEED 3 RUSSULA",
				Toast = "COOKED: RUSSULA SKEWER (IN ITEMS [L])",
			},
			FriedDeathCap = {
				Name = "FRIED DEATH CAP",
				Buff = "DOES NOTHING  •  JUST CRISPY",
				BuffColor = Color3.fromRGB(185, 195, 165),
				ReqFormat = "NEED: %d / %d DEATH CAP",
				NotEnough = "NEED 1 DEATH CAP",
				Toast = "FRIED A DEATH CAP... IT DOES NOTHING!",
			},
		},
	},
	RU = {
		PromptAction = "Готовить",
		PromptObject = "Костёр",
		Title = "КОСТЁР",
		Subtitle = "ЖАРЬ ГРИБЫ НА ОГНЕ",
		CookBtn = "ГОТОВИТЬ",
		BuffHud = "ШАШЛЫК +20%% EXP (%02d:%02d)",
		Recipes = {
			ForestSkewer = {
				Name = "ШАШЛЫК ИЗ СЫРОЕЖЕК",
				Buff = "+20% К ОПЫТУ  •  10 МИНУТ",
				BuffColor = Color3.fromRGB(95, 225, 105),
				ReqFormat = "НУЖНО: %d / %d СЫРОЕЖЕК",
				NotEnough = "НУЖНО 3 СЫРОЕЖКИ",
				Toast = "ПРИГОТОВЛЕНО: ШАШЛЫК ИЗ СЫРОЕЖЕК (В ПРЕДМЕТАХ [L])",
			},
			FriedDeathCap = {
				Name = "ЖАРЕНАЯ ПОГАНКА",
				Buff = "НИЧЕГО НЕ ДАЁТ  •  ПРОСТО ХРУСТИТ",
				BuffColor = Color3.fromRGB(185, 195, 165),
				ReqFormat = "НУЖНО: %d / %d ПОГАНКА",
				NotEnough = "НУЖНА 1 ПОГАНКА",
				Toast = "ПОЖАРЕНА ПОГАНКА... ОНА НИЧЕГО НЕ ДАЁТ!",
			},
		},
	},
}

local RECIPE_DEFS = {
	{ Id = "ForestSkewer",  Val = russulaVal,  Need = 3 },
	{ Id = "FriedDeathCap", Val = deathCapVal, Need = 1 },
}

local function getLang()
	return (player:GetAttribute("Language") == "RU") and "RU" or "EN"
end

local gui = Instance.new("ScreenGui")
gui.Name = "CampfireCookingGui"
gui.ResetOnSpawn = false
gui.IgnoreGuiInset = true
gui.DisplayOrder = 25
gui.Parent = playerGui

-- Воксельный бейдж таймера баффа над панелью уровня/монет
local buffOuter = Instance.new("Frame")
buffOuter.Name = "ExpBuffBadge"
buffOuter.AnchorPoint = Vector2.new(1, 1)
buffOuter.Position = UDim2.new(1, -22, 1, -100)
buffOuter.Size = UDim2.fromOffset(244, 34)
buffOuter.BackgroundColor3 = OUTLINE
buffOuter.BorderSizePixel = 0
buffOuter.Visible = false
buffOuter.Parent = gui

local buffInner = Instance.new("Frame")
buffInner.Position = UDim2.fromOffset(2, 2)
buffInner.Size = UDim2.new(1, -4, 1, -4)
buffInner.BackgroundColor3 = GREEN_ACTIVE
buffInner.BorderSizePixel = 0
buffInner.ZIndex = 2
buffInner.Parent = buffOuter
addVoxelBevel(buffInner, GREEN_LIGHT, GREEN_DARK, 3)

local buffLabel = Instance.new("TextLabel")
buffLabel.Name = "ExpBuffText"
buffLabel.Size = UDim2.fromScale(1, 1)
buffLabel.BackgroundTransparency = 1
buffLabel.TextXAlignment = Enum.TextXAlignment.Center
buffLabel.TextSize = 12
buffLabel.TextColor3 = TEXT_MAIN
buffLabel.ZIndex = 5
buffLabel.Parent = buffInner
styleVoxelText(buffLabel, true)

-- Главное окно костра (увеличено под 2 рецепта)
local mainFrame = Instance.new("Frame")
mainFrame.Name = "CookingWindow"
mainFrame.AnchorPoint = Vector2.new(0.5, 0.5)
mainFrame.Position = UDim2.fromScale(0.5, 0.5)
mainFrame.Size = UDim2.fromOffset(480, 412)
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
innerWin.ZIndex = 2
innerWin.Parent = mainFrame
addVoxelBevel(innerWin, WOOD_LIGHT, WOOD_DARK, 5)

local topBar = Instance.new("Frame")
topBar.Position = UDim2.fromOffset(8, 8)
topBar.Size = UDim2.new(1, -16, 0, 56)
topBar.BackgroundColor3 = SLOT_BG
topBar.BorderSizePixel = 0
topBar.ZIndex = 3
topBar.Parent = innerWin
addVoxelBevel(topBar, WOOD_DARK, WOOD_LIGHT, 3)

local fireStrip = Instance.new("Frame")
fireStrip.Position = UDim2.fromOffset(3, 3)
fireStrip.Size = UDim2.new(0, 5, 1, -6)
fireStrip.BackgroundColor3 = FIRE_ACCENT
fireStrip.BorderSizePixel = 0
fireStrip.ZIndex = 4
fireStrip.Parent = topBar

	local header = Instance.new("TextLabel")
header.Position = UDim2.fromOffset(16, 6)
header.Size = UDim2.new(1, -66, 0, 24)
header.BackgroundTransparency = 1
header.TextXAlignment = Enum.TextXAlignment.Left
header.TextColor3 = TEXT_MAIN
header.TextSize = 18
header.ZIndex = 5
header.Parent = topBar
styleVoxelText(header, true)
local subLabel = Instance.new("TextLabel")
subLabel.Position = UDim2.fromOffset(16, 31)
subLabel.Size = UDim2.new(1, -66, 0, 18)
subLabel.BackgroundTransparency = 1
subLabel.TextXAlignment = Enum.TextXAlignment.Left
subLabel.TextColor3 = TEXT_GOLD
subLabel.TextSize = 12
subLabel.ZIndex = 5
subLabel.Parent = topBar
styleVoxelText(subLabel, false)
local closeOuter = Instance.new("Frame")
closeOuter.AnchorPoint = Vector2.new(1, 0.5)
closeOuter.Position = UDim2.new(1, -10, 0.5, 0)
closeOuter.Size = UDim2.fromOffset(36, 36)
closeOuter.BackgroundColor3 = OUTLINE
closeOuter.BorderSizePixel = 0
closeOuter.ZIndex = 4
closeOuter.Parent = topBar
local closeBtn = Instance.new("TextButton")
closeBtn.Position = UDim2.fromOffset(2, 2)
closeBtn.Size = UDim2.new(1, -4, 1, -4)
closeBtn.BackgroundColor3 = Color3.fromRGB(195, 58, 48)
closeBtn.BorderSizePixel = 0
closeBtn.Text = "X"
closeBtn.TextColor3 = Color3.new(1, 1, 1)
closeBtn.TextSize = 16
closeBtn.ZIndex = 5
closeBtn.Parent = closeOuter
styleVoxelText(closeBtn, true)
addVoxelBevel(closeBtn, Color3.fromRGB(235, 100, 90), Color3.fromRGB(125, 30, 25), 3)
local function showCookedToast(text, col)
	local toastOuter = Instance.new("Frame")
	toastOuter.AnchorPoint = Vector2.new(0.5, 1)
	toastOuter.Position = UDim2.new(0.5, 0, 1, -82)
	toastOuter.Size = UDim2.fromOffset(440, 38)
	toastOuter.BackgroundColor3 = OUTLINE
	toastOuter.BorderSizePixel = 0
	toastOuter.ZIndex = 10
	toastOuter.Parent = gui
	local toast = Instance.new("TextLabel")
	toast.Position = UDim2.fromOffset(3, 3)
	toast.Size = UDim2.new(1, -6, 1, -6)
	toast.BackgroundColor3 = SLOT_BG
	toast.BorderSizePixel = 0
	toast.Text = text
	toast.TextColor3 = col or Color3.fromRGB(115, 235, 125)
	toast.TextSize = 13
	toast.ZIndex = 11
	toast.Parent = toastOuter
	styleVoxelText(toast, false)
	TweenService:Create(toastOuter, TweenInfo.new(1.4, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {
		Position = UDim2.new(0.5, 0, 1, -124),
		BackgroundTransparency = 1,
	}):Play()
	TweenService:Create(toast, TweenInfo.new(1.4, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {
		TextTransparency = 1,
		BackgroundTransparency = 1,
	}):Play()
	task.delay(1.45, function()
		toastOuter:Destroy()
	end)
end
local recipeCards = {}
for idx, def in ipairs(RECIPE_DEFS) do
	local yOffset = 74 + (idx - 1) * 164
	local cardOuter = Instance.new("Frame")
	cardOuter.Position = UDim2.fromOffset(10, yOffset)
	cardOuter.Size = UDim2.new(1, -20, 0, 154)
	cardOuter.BackgroundColor3 = OUTLINE
	cardOuter.BorderSizePixel = 0
	cardOuter.ZIndex = 3
	cardOuter.Parent = innerWin
	local card = Instance.new("Frame")
	card.Position = UDim2.fromOffset(3, 3)
	card.Size = UDim2.new(1, -6, 1, -6)
	card.BackgroundColor3 = SLOT_BG
	card.BorderSizePixel = 0
	card.ZIndex = 3
	card.Parent = cardOuter
	addVoxelBevel(card, WOOD_LIGHT, WOOD_DARK, 4)
	local iconOuter = Instance.new("Frame")
	iconOuter.Position = UDim2.fromOffset(12, 10)
	iconOuter.Size = UDim2.fromOffset(64, 64)
	iconOuter.BackgroundColor3 = OUTLINE
	iconOuter.BorderSizePixel = 0
	iconOuter.ZIndex = 4
	iconOuter.Parent = card
	local iconBox = Instance.new("Frame")
	iconBox.Position = UDim2.fromOffset(2, 2)
	iconBox.Size = UDim2.new(1, -4, 1, -4)
	iconBox.BackgroundColor3 = SLOT_INNER
	iconBox.BorderSizePixel = 0
	iconBox.ZIndex = 4
	iconBox.Parent = iconOuter
	addVoxelBevel(iconBox, WOOD_DARK, WOOD_LIGHT, 3)
	renderDishSprite(iconBox, def.Id)
	local recipeTitle = Instance.new("TextLabel")
	recipeTitle.Position = UDim2.fromOffset(88, 10)
	recipeTitle.Size = UDim2.new(1, -100, 0, 22)
	recipeTitle.BackgroundTransparency = 1
	recipeTitle.TextXAlignment = Enum.TextXAlignment.Left
	recipeTitle.TextColor3 = TEXT_MAIN
	recipeTitle.TextSize = 15
	recipeTitle.ZIndex = 5
	recipeTitle.Parent = card
	styleVoxelText(recipeTitle, true)
	local buffDesc = Instance.new("TextLabel")
	buffDesc.Position = UDim2.fromOffset(88, 33)
	buffDesc.Size = UDim2.new(1, -100, 0, 18)
	buffDesc.BackgroundTransparency = 1
	buffDesc.TextXAlignment = Enum.TextXAlignment.Left
	buffDesc.TextSize = 12
	buffDesc.ZIndex = 5
	buffDesc.Parent = card
	styleVoxelText(buffDesc, false)
	local reqLabel = Instance.new("TextLabel")
	reqLabel.Position = UDim2.fromOffset(88, 53)
	reqLabel.Size = UDim2.new(1, -100, 0, 18)
	reqLabel.BackgroundTransparency = 1
	reqLabel.TextXAlignment = Enum.TextXAlignment.Left
	reqLabel.TextColor3 = TEXT_SUB
	reqLabel.TextSize = 12
	reqLabel.ZIndex = 5
	reqLabel.Parent = card
	styleVoxelText(reqLabel, false)
	local cookOuter = Instance.new("Frame")
	cookOuter.AnchorPoint = Vector2.new(0.5, 1)
	cookOuter.Position = UDim2.new(0.5, 0, 1, -10)
	cookOuter.Size = UDim2.new(1, -24, 0, 42)
	cookOuter.BackgroundColor3 = OUTLINE
	cookOuter.BorderSizePixel = 0
	cookOuter.ZIndex = 4
	cookOuter.Parent = card
	local cookBtn = Instance.new("TextButton")
	cookBtn.Position = UDim2.fromOffset(2, 2)
	cookBtn.Size = UDim2.new(1, -4, 1, -4)
	cookBtn.BackgroundColor3 = GREEN_ACTIVE
	cookBtn.BorderSizePixel = 0
	cookBtn.TextColor3 = TEXT_MAIN
	cookBtn.TextSize = 14
	cookBtn.AutoButtonColor = false
	cookBtn.ZIndex = 5
	cookBtn.Parent = cookOuter
	styleVoxelText(cookBtn, true)
	local cTop, cLeft, cBottom, cRight = addVoxelBevel(cookBtn, GREEN_LIGHT, GREEN_DARK, 4)
	recipeCards[def.Id] = {
		Def = def,
		Title = recipeTitle,
		Buff = buffDesc,
		Req = reqLabel,
		Btn = cookBtn,
		Top = cTop,
		Left = cLeft,
		Bottom = cBottom,
		Right = cRight,
	}
	cookBtn.MouseEnter:Connect(function()
		if def.Val.Value >= def.Need then
			cookBtn.BackgroundColor3 = GREEN_HOVER
		end
	end)
	cookBtn.MouseButton1Click:Connect(function()
		if def.Val.Value < def.Need then return end
		cookRecipeEvent:FireServer(def.Id)
		local rMeta = LOCALE[getLang()].Recipes[def.Id]
		showCookedToast(rMeta.Toast, rMeta.BuffColor)
	end)
end
local function refreshCookingUI()
	local dict = LOCALE[getLang()]
	header.Text = dict.Title
	subLabel.Text = dict.Subtitle
	for id, ui in pairs(recipeCards) do
		local rMeta = dict.Recipes[id]
		local haveCount = ui.Def.Val.Value
		local canCook = haveCount >= ui.Def.Need
		ui.Title.Text = rMeta.Name
		ui.Buff.Text = rMeta.Buff
		ui.Buff.TextColor3 = rMeta.BuffColor
		ui.Req.Text = string.format(rMeta.ReqFormat, haveCount, ui.Def.Need)
		if canCook then
			ui.Btn.Text = dict.CookBtn
			ui.Btn.BackgroundColor3 = GREEN_ACTIVE
			ui.Btn.TextColor3 = TEXT_MAIN
			ui.Top.BackgroundColor3 = GREEN_LIGHT
			ui.Left.BackgroundColor3 = GREEN_LIGHT
			ui.Bottom.BackgroundColor3 = GREEN_DARK
			ui.Right.BackgroundColor3 = GREEN_DARK
			ui.Req.TextColor3 = TEXT_GOLD
		else
			ui.Btn.Text = rMeta.NotEnough
			ui.Btn.BackgroundColor3 = SLOT_INNER
			ui.Btn.TextColor3 = TEXT_SUB
			ui.Top.BackgroundColor3 = WOOD_LIGHT
			ui.Left.BackgroundColor3 = WOOD_LIGHT
			ui.Bottom.BackgroundColor3 = WOOD_DARK
			ui.Right.BackgroundColor3 = WOOD_DARK
			ui.Req.TextColor3 = Color3.fromRGB(225, 85, 78)
		end
	end
	for _, obj in ipairs(workspace:GetDescendants()) do
		if obj:IsA("ProximityPrompt") and obj.Name == "CampfireCookPrompt" then
			obj.ActionText = dict.PromptAction
			obj.ObjectText = dict.PromptObject
		end
	end
end
for _, ui in pairs(recipeCards) do
	ui.Btn.MouseLeave:Connect(refreshCookingUI)
end
russulaVal.Changed:Connect(refreshCookingUI)
deathCapVal.Changed:Connect(refreshCookingUI)
player:GetAttributeChangedSignal("Language"):Connect(refreshCookingUI)
refreshCookingUI()
local isOpen = false
local activeCampfirePos = nil
local scaleTween = nil
local posTween = nil
local OPEN_POS = UDim2.fromScale(0.5, 0.5)
local CLOSED_POS = UDim2.new(0.5, 0, 0.5, 20)
local function cancelTweens()
	if scaleTween then scaleTween:Cancel() scaleTween = nil end
	if posTween then posTween:Cancel() posTween = nil end
end
local function setWindowOpen(targetState)
	if isOpen == targetState then return end
	isOpen = targetState
	cancelTweens()
	if isOpen then
		refreshCookingUI()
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
	else
		activeCampfirePos = nil
		local closeInfo = TweenInfo.new(0.14, Enum.EasingStyle.Quad, Enum.EasingDirection.In)
		scaleTween = TweenService:Create(winScale, closeInfo, { Scale = 0.92 })
		posTween = TweenService:Create(mainFrame, closeInfo, { Position = CLOSED_POS })
		scaleTween:Play()
		posTween:Play()
		local closingRef = scaleTween
		closingRef.Completed:Connect(function(state)
			if state == Enum.PlaybackState.Completed and not isOpen then
				mainFrame.Visible = false
			end
		end)
	end
end
openMenuEvent.OnClientEvent:Connect(function(campfirePos)
	activeCampfirePos = campfirePos
	setWindowOpen(true)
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
local localBoostEndTick = 0
local function syncBoostTimer()
	local rem = player:GetAttribute("ExpBoostRemaining")
	if type(rem) == "number" and rem > 0 then
		localBoostEndTick = tick() + rem
	else
		local endTime = player:GetAttribute("ExpBoostEndTime") or 0
		local diff = endTime - os.time()
		if diff > 0 then
			localBoostEndTick = tick() + diff
		end
	end
end
player:GetAttributeChangedSignal("ExpBoostRemaining"):Connect(syncBoostTimer)
player:GetAttributeChangedSignal("ExpBoostEndTime"):Connect(syncBoostTimer)
syncBoostTimer()
RunService.Heartbeat:Connect(function()
	local remaining = math.ceil(localBoostEndTick - tick())
	if remaining > 0 then
		local mins = math.floor(remaining / 60)
		local secs = remaining % 60
		local dict = LOCALE[getLang()]
		buffLabel.Text = string.format(dict.BuffHud, mins, secs)
		buffOuter.Visible = true
	else
		buffOuter.Visible = false
	end
	if isOpen and activeCampfirePos then
		local char = player.Character
		local root = char and char:FindFirstChild("HumanoidRootPart")
		if root and (root.Position - activeCampfirePos).Magnitude > 14 then
			setWindowOpen(false)
		end
	end
end)
