local Players = game:GetService("Players")
local UserInputService = game:GetService("UserInputService")
local TweenService = game:GetService("TweenService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local StarterGui = game:GetService("StarterGui")

task.spawn(function()
	for _ = 1, 10 do
		local ok = pcall(function()
			StarterGui:SetCoreGuiEnabled(Enum.CoreGuiType.Backpack, false)
		end)
		if ok then break end
		task.wait(0.2)
	end
end)

local player = Players.LocalPlayer
local playerGui = player:WaitForChild("PlayerGui")

local ownedFolder = player:WaitForChild("OwnedItems")
local itemEvents = ReplicatedStorage:WaitForChild("ItemInventoryEvents")
local equipEvent = itemEvents:WaitForChild("EquipItemEvent")

local ITEM_SLOTS = {
	StarterLantern = "Hand",
	GoldenBasket = "Hand",
	ForestBoots = "Feet",
}

local OUTLINE      = Color3.fromRGB(22, 16, 12)
local WOOD_MAIN    = Color3.fromRGB(78, 56, 38)
local WOOD_HOVER   = Color3.fromRGB(96, 70, 48)
local WOOD_LIGHT   = Color3.fromRGB(115, 85, 58)
local WOOD_DARK    = Color3.fromRGB(48, 34, 23)
local SLOT_BG      = Color3.fromRGB(44, 32, 22)
local SLOT_INNER   = Color3.fromRGB(30, 21, 15)
local TEXT_MAIN    = Color3.fromRGB(255, 248, 232)
local TEXT_SUB     = Color3.fromRGB(205, 185, 155)
local TEXT_GOLD    = Color3.fromRGB(255, 212, 82)
local GREEN_ACTIVE = Color3.fromRGB(68, 162, 62)
local GREEN_LIGHT  = Color3.fromRGB(115, 215, 95)
local GREEN_DARK   = Color3.fromRGB(38, 98, 36)

local ITEM_PALETTE = {
	O = OUTLINE,
	M = Color3.fromRGB(110, 118, 128),
	m = Color3.fromRGB(165, 175, 188),
	Y = Color3.fromRGB(255, 215, 75),
	y = Color3.fromRGB(215, 150, 35),
	W = Color3.fromRGB(255, 250, 215),
	S = Color3.fromRGB(190, 145, 95),
	R = Color3.fromRGB(218, 68, 112),
	r = Color3.fromRGB(168, 42, 82),
	G = Color3.fromRGB(76, 158, 68),
	g = Color3.fromRGB(48, 108, 44),
	L = Color3.fromRGB(132, 84, 46),
	D = Color3.fromRGB(148, 166, 118),
	d = Color3.fromRGB(96, 112, 74),
}

local ITEM_SPRITES = {
	StarterLantern = {
		"......OOOO......",
		".....OmmmmO.....",
		"....OOOOOOOO....",
		"...OMMMMMMMMO...",
		"....OYYYYYYO....",
		"....OYWWWWYO....",
		"....OYWWWWYO....",
		"....OYYYYYYO....",
		"....OyyyyyyO....",
		"...OMMMMMMMMO...",
		"....OOOOOOOO....",
		"................",
		"................",
		"................",
		"................",
		"................",
	},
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
		"....OOOOOOOO....",
		"................",
		"................",
		"................",
		"................",
		"................",
		"................",
	},
	ForestBoots = {
		"................",
		"...OOOO..OOOO...",
		"...OGGO..OGGO...",
		"...OGgO..OGgO...",
		"...OGGO..OGGO...",
		"..OOGGO.OOGGO...",
		".OGGGGO.OGGGGO..",
		".OggggO.OggggO..",
		".OLLLLO.OLLLLO..",
		"..OOOO...OOOO...",
		"................",
		"................",
		"................",
		"................",
		"................",
		"................",
	},
	GoldenBasket = {
		"......OOOO......",
		"....OOLLLLOO....",
		"...OL......LO...",
		"...OL......LO...",
		"..OOOOOOOOOOOO..",
		".OYYYYYYYYYYYYO.",
		".OYWWWWYYYYyyYO.",
		"..OYYYYYYYYyyO..",
		"..OyyyyyyyyyyO..",
		"...OOOOOOOOOO...",
		"................",
		"................",
		"................",
		"................",
		"................",
		"................",
	},
}

local function renderItemSprite(parent, itemKey)
	local rows = ITEM_SPRITES[itemKey]
	if not rows then return end

	local holder = Instance.new("Frame")
	holder.AnchorPoint = Vector2.new(0.5, 0.5)
	holder.Position = UDim2.new(0.5, 0, 0.5, 4)
	holder.Size = UDim2.fromOffset(48, 48)
	holder.BackgroundTransparency = 1
	holder.ZIndex = 4
	holder.Parent = parent

	for y = 1, 16 do
		local row = rows[y]
		for x = 1, 16 do
			local ch = string.sub(row, x, x)
			local col = ITEM_PALETTE[ch]
			if col then
				local px = Instance.new("Frame")
				px.Position = UDim2.fromOffset((x - 1) * 3, (y - 1) * 3)
				px.Size = UDim2.fromOffset(3, 3)
				px.BackgroundColor3 = col
				px.BorderSizePixel = 0
				px.ZIndex = 4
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
	shadow.TextWrapped = label.TextWrapped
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
end

local LOCALE = {
	EN = {
		BtnText = "ITEMS [L]",
		Title = "ITEM INVENTORY",
		Subtitle = "GEAR, FOOD & COSMETICS",
		Empty = "NO ITEMS YET. COOK AT THE CAMPFIRE OR VISIT THE LOBBY STALL!",
		Equip = "EQUIP",
		Equipped = "EQUIPPED",
		Eat = "EAT",
		Items = {
			StarterLantern = {
				Name = "HUNTER'S LANTERN",
				Desc = "HAND  •  Lights up dark forest paths",
				Color = Color3.fromRGB(255, 206, 62),
			},
			ForestSkewer = {
				Name = "RUSSULA SKEWER",
				Desc = "FOOD  •  +20% EXP Gain for 10 min",
				Color = Color3.fromRGB(95, 225, 105),
				Consumable = true,
				EatToast = "ATE RUSSULA SKEWER (+20% EXP FOR 10M)!",
				ToastColor = Color3.fromRGB(115, 235, 125),
			},
			FriedDeathCap = {
				Name = "FRIED DEATH CAP",
				Desc = "FOOD  •  Does absolutely nothing",
				Color = Color3.fromRGB(185, 195, 165),
				Consumable = true,
				EatToast = "ATE FRIED DEATH CAP... NOTHING HAPPENED!",
				ToastColor = Color3.fromRGB(195, 205, 175),
			},
			ForestBoots = {
				Name = "FORESTER BOOTS",
				Desc = "FEET  •  +3 Movement Speed",
				Color = Color3.fromRGB(95, 225, 105),
			},
			GoldenBasket = {
				Name = "GOLDEN BASKET",
				Desc = "HAND  •  Shiny Harvest Style",
				Color = Color3.fromRGB(255, 212, 82),
			},
		},
	},
	RU = {
		BtnText = "ПРЕДМЕТЫ [L]",
		Title = "ИНВЕНТАРЬ ПРЕДМЕТОВ",
		Subtitle = "СНАРЯЖЕНИЕ, ЕДА И КОСМЕТИКА",
		Empty = "ПОКА ПУСТО. ПРИГОТОВЬ ЕДУ НА КОСТРЕ ИЛИ ЗАГЛЯНИ В ЛОББИ!",
		Equip = "НАДЕТЬ",
		Equipped = "НАДЕТО",
		Eat = "СЪЕСТЬ",
		Items = {
			StarterLantern = {
				Name = "ФОНАРЬ ГРИБНИКА",
				Desc = "В РУКУ  •  Освещает лесные тропинки",
				Color = Color3.fromRGB(255, 206, 62),
			},
			ForestSkewer = {
				Name = "ШАШЛЫК ИЗ СЫРОЕЖЕК",
				Desc = "ЕДА  •  +20% к опыту на 10 минут",
				Color = Color3.fromRGB(95, 225, 105),
				Consumable = true,
				EatToast = "СЪЕДЕН ШАШЛЫК ИЗ СЫРОЕЖЕК (+20% EXP НА 10 МИН)!",
				ToastColor = Color3.fromRGB(115, 235, 125),
			},
			FriedDeathCap = {
				Name = "ЖАРЕНАЯ ПОГАНКА",
				Desc = "ЕДА  •  Абсолютно ничего не даёт",
				Color = Color3.fromRGB(185, 195, 165),
				Consumable = true,
				EatToast = "СЪЕДЕНА ЖАРЕНАЯ ПОГАНКА... НИЧЕГО НЕ ПРОИЗОШЛО!",
				ToastColor = Color3.fromRGB(195, 205, 175),
			},
			ForestBoots = {
				Name = "САПОГИ ЛЕСНИКА",
				Desc = "ОБУВЬ  •  +3 к скорости бега",
				Color = Color3.fromRGB(95, 225, 105),
			},
			GoldenBasket = {
				Name = "ЗОЛОТАЯ КОРЗИНКА",
				Desc = "В РУКУ  •  Редкий облик корзины",
				Color = Color3.fromRGB(255, 212, 82),
			},
		},
	},
}

local function getLang()
	return (player:GetAttribute("Language") == "RU") and "RU" or "EN"
end

local function isItemEquipped(id)
	local slot = ITEM_SLOTS[id]
	if slot == "Hand" then
		return (player:GetAttribute("EquippedHand") == id) or (player:GetAttribute("EquippedItem") == id)
	elseif slot == "Feet" then
		return (player:GetAttribute("EquippedFeet") == id) or (player:GetAttribute("EquippedItem") == id)
	end
	return false
end

local gui = Instance.new("ScreenGui")
gui.Name = "ItemInventoryGui"
gui.ResetOnSpawn = false
gui.DisplayOrder = 22
gui.Parent = playerGui

	local itemsOuter = Instance.new("Frame")
itemsOuter.Name = "ItemsButtonFrame"
itemsOuter.AnchorPoint = Vector2.new(0.5, 1)
itemsOuter.Position = UDim2.new(0.5, 96, 1, -18)
itemsOuter.Size = UDim2.fromOffset(176, 48)
itemsOuter.BackgroundColor3 = OUTLINE
itemsOuter.BorderSizePixel = 0
itemsOuter.Parent = gui
local itemsBtn = Instance.new("TextButton")
itemsBtn.Name = "ItemsButton"
itemsBtn.Position = UDim2.fromOffset(3, 3)
itemsBtn.Size = UDim2.new(1, -6, 1, -6)
itemsBtn.BackgroundColor3 = WOOD_MAIN
itemsBtn.BorderSizePixel = 0
itemsBtn.TextColor3 = TEXT_MAIN
itemsBtn.TextSize = 15
itemsBtn.AutoButtonColor = false
itemsBtn.ZIndex = 2
itemsBtn.Parent = itemsOuter
styleVoxelText(itemsBtn, true)
addVoxelBevel(itemsBtn, WOOD_LIGHT, WOOD_DARK, 4)
local mainFrame = Instance.new("Frame")
mainFrame.Name = "ItemsWindow"
mainFrame.AnchorPoint = Vector2.new(0.5, 0.5)
mainFrame.Position = UDim2.fromScale(0.5, 0.5)
mainFrame.Size = UDim2.fromOffset(472, 374)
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
local header = Instance.new("TextLabel")
header.Position = UDim2.fromOffset(14, 6)
header.Size = UDim2.new(1, -64, 0, 24)
header.BackgroundTransparency = 1
header.TextXAlignment = Enum.TextXAlignment.Left
header.TextColor3 = TEXT_MAIN
header.TextSize = 18
header.ZIndex = 5
header.Parent = topBar
styleVoxelText(header, true)
local subLabel = Instance.new("TextLabel")
subLabel.Position = UDim2.fromOffset(14, 31)
subLabel.Size = UDim2.new(1, -64, 0, 18)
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
local emptyLabel = Instance.new("TextLabel")
emptyLabel.AnchorPoint = Vector2.new(0.5, 0.5)
emptyLabel.Position = UDim2.fromScale(0.5, 0.56)
emptyLabel.Size = UDim2.new(1, -60, 0, 60)
emptyLabel.BackgroundTransparency = 1
emptyLabel.TextColor3 = TEXT_SUB
emptyLabel.TextSize = 14
emptyLabel.TextWrapped = true
emptyLabel.Visible = false
emptyLabel.ZIndex = 5
emptyLabel.Parent = innerWin
styleVoxelText(emptyLabel, false)
local listFrame = Instance.new("ScrollingFrame")
listFrame.Position = UDim2.fromOffset(10, 74)
listFrame.Size = UDim2.new(1, -20, 1, -86)
listFrame.BackgroundTransparency = 1
listFrame.BorderSizePixel = 0
listFrame.ScrollBarThickness = 5
listFrame.ScrollBarImageColor3 = WOOD_LIGHT
listFrame.CanvasSize = UDim2.fromOffset(0, 0)
listFrame.AutomaticCanvasSize = Enum.AutomaticSize.Y
listFrame.ZIndex = 3
listFrame.Parent = innerWin
local layout = Instance.new("UIListLayout")
layout.Padding = UDim.new(0, 8)
layout.Parent = listFrame
local function showEatToast(text, col)
	local toastOuter = Instance.new("Frame")
	toastOuter.AnchorPoint = Vector2.new(0.5, 1)
	toastOuter.Position = UDim2.new(0.5, 0, 1, -76)
	toastOuter.Size = UDim2.fromOffset(430, 38)
	toastOuter.BackgroundColor3 = OUTLINE
	toastOuter.BorderSizePixel = 0
	toastOuter.ZIndex = 10
	toastOuter.Parent = gui
	local toast = Instance.new("TextLabel")
	toast.Position = UDim2.fromOffset(3, 3)
	toast.Size = UDim2.new(1, -6, 1, -6)
	toast.BackgroundColor3 = SLOT_BG
	toast.BorderSizePixel = 0
	toast.Text = text or ""
	toast.TextColor3 = col or Color3.fromRGB(115, 235, 125)
	toast.TextSize = 13
	toast.ZIndex = 11
	toast.Parent = toastOuter
	styleVoxelText(toast, false)
	TweenService:Create(toastOuter, TweenInfo.new(1.4, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {
		Position = UDim2.new(0.5, 0, 1, -118),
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
local function rebuildItemsList()
	for _, child in ipairs(listFrame:GetChildren()) do
		if child:IsA("Frame") then
			child:Destroy()
		end
	end
	local dict = LOCALE[getLang()]
	itemsBtn.Text = dict.BtnText
	header.Text = dict.Title
	subLabel.Text = dict.Subtitle
	emptyLabel.Text = dict.Empty
	local ownedChildren = ownedFolder:GetChildren()
	emptyLabel.Visible = (#ownedChildren == 0)
	for _, valObj in ipairs(ownedChildren) do
		local id = valObj.Name
		local meta = dict.Items[id]
		if meta then
			local isConsumable = (meta.Consumable == true)
			local isEquipped = (not isConsumable and isItemEquipped(id))
			local count = valObj:IsA("IntValue") and valObj.Value or 1
			local cardOuter = Instance.new("Frame")
			cardOuter.Name = id
			cardOuter.Size = UDim2.new(1, -4, 0, 82)
			cardOuter.BackgroundColor3 = OUTLINE
			cardOuter.BorderSizePixel = 0
			cardOuter.ZIndex = 3
			cardOuter.Parent = listFrame
			local card = Instance.new("Frame")
			card.Position = UDim2.fromOffset(3, 3)
			card.Size = UDim2.new(1, -6, 1, -6)
			card.BackgroundColor3 = SLOT_BG
			card.BorderSizePixel = 0
			card.ZIndex = 3
			card.Parent = cardOuter
			addVoxelBevel(card, isEquipped and GREEN_LIGHT or WOOD_LIGHT, isEquipped and GREEN_DARK or WOOD_DARK, 4)
			local iconOuter = Instance.new("Frame")
			iconOuter.Position = UDim2.fromOffset(10, 9)
			iconOuter.Size = UDim2.fromOffset(58, 58)
			iconOuter.BackgroundColor3 = OUTLINE
			iconOuter.BorderSizePixel = 0
			iconOuter.ZIndex = 4
			iconOuter.Parent = card
			local icon = Instance.new("Frame")
			icon.Position = UDim2.fromOffset(2, 2)
			icon.Size = UDim2.new(1, -4, 1, -4)
			icon.BackgroundColor3 = SLOT_INNER
			icon.BorderSizePixel = 0
			icon.ZIndex = 4
			icon.Parent = iconOuter
			addVoxelBevel(icon, WOOD_DARK, WOOD_LIGHT, 3)
			renderItemSprite(icon, id)
			local nameLbl = Instance.new("TextLabel")
			nameLbl.Position = UDim2.fromOffset(78, 12)
			nameLbl.Size = UDim2.new(0.48, 0, 0, 22)
			nameLbl.BackgroundTransparency = 1
			nameLbl.TextXAlignment = Enum.TextXAlignment.Left
			nameLbl.TextColor3 = TEXT_MAIN
			nameLbl.TextSize = 15
			nameLbl.Text = isConsumable and (meta.Name .. " x" .. count) or meta.Name
			nameLbl.ZIndex = 5
			nameLbl.Parent = card
			styleVoxelText(nameLbl, true)
			local descLbl = Instance.new("TextLabel")
			descLbl.Position = UDim2.fromOffset(78, 36)
			descLbl.Size = UDim2.new(0.48, 0, 0, 28)
			descLbl.BackgroundTransparency = 1
			descLbl.TextXAlignment = Enum.TextXAlignment.Left
			descLbl.TextColor3 = meta.Color
			descLbl.TextSize = 12
			descLbl.TextWrapped = true
			descLbl.Text = meta.Desc
			descLbl.ZIndex = 5
			descLbl.Parent = card
			styleVoxelText(descLbl, false)
			local btnOuter = Instance.new("Frame")
			btnOuter.AnchorPoint = Vector2.new(1, 0.5)
			btnOuter.Position = UDim2.new(1, -12, 0.5, 0)
			btnOuter.Size = UDim2.fromOffset(102, 40)
			btnOuter.BackgroundColor3 = OUTLINE
			btnOuter.BorderSizePixel = 0
			btnOuter.ZIndex = 4
			btnOuter.Parent = card
			local actionBtn = Instance.new("TextButton")
			actionBtn.Position = UDim2.fromOffset(2, 2)
			actionBtn.Size = UDim2.new(1, -4, 1, -4)
			actionBtn.BackgroundColor3 = (isEquipped or isConsumable) and GREEN_ACTIVE or SLOT_INNER
			actionBtn.BorderSizePixel = 0
			actionBtn.AutoButtonColor = false
			actionBtn.Text = isConsumable and dict.Eat or (isEquipped and dict.Equipped or dict.Equip)
			actionBtn.TextColor3 = TEXT_MAIN
			actionBtn.TextSize = 12
			actionBtn.ZIndex = 5
			actionBtn.Parent = btnOuter
			styleVoxelText(actionBtn, true)
			if isEquipped or isConsumable then
				addVoxelBevel(actionBtn, GREEN_LIGHT, GREEN_DARK, 3)
			else
				addVoxelBevel(actionBtn, WOOD_LIGHT, WOOD_DARK, 3)
			end
			actionBtn.MouseButton1Click:Connect(function()
				equipEvent:FireServer(id)
				if isConsumable and meta.EatToast then
					showEatToast(meta.EatToast, meta.ToastColor)
				end
			end)
		end
	end
end
ownedFolder.ChildAdded:Connect(function(child)
	if child:IsA("IntValue") then
		child.Changed:Connect(rebuildItemsList)
	end
	rebuildItemsList()
end)
ownedFolder.ChildRemoved:Connect(rebuildItemsList)
for _, child in ipairs(ownedFolder:GetChildren()) do
	if child:IsA("IntValue") then
		child.Changed:Connect(rebuildItemsList)
	end
end
player:GetAttributeChangedSignal("EquippedItem"):Connect(rebuildItemsList)
player:GetAttributeChangedSignal("EquippedHand"):Connect(rebuildItemsList)
player:GetAttributeChangedSignal("EquippedFeet"):Connect(rebuildItemsList)
player:GetAttributeChangedSignal("Language"):Connect(rebuildItemsList)
rebuildItemsList()
local isOpen = false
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
		local bagGui = playerGui:FindFirstChild("BackpackGui")
		local bagWin = bagGui and bagGui:FindFirstChild("Window")
		if bagWin and bagWin.Visible then
			bagWin.Visible = false
		end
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
local function toggleWindow()
	setWindowOpen(not isOpen)
end
itemsBtn.MouseEnter:Connect(function()
	itemsBtn.BackgroundColor3 = WOOD_HOVER
end)
itemsBtn.MouseLeave:Connect(function()
	itemsBtn.BackgroundColor3 = WOOD_MAIN
end)
itemsBtn.MouseButton1Click:Connect(toggleWindow)
closeBtn.MouseButton1Click:Connect(function()
	setWindowOpen(false)
end)
UserInputService.InputBegan:Connect(function(input, processed)
	if processed then return end
	if input.KeyCode == Enum.KeyCode.L then
		toggleWindow()
	elseif input.KeyCode == Enum.KeyCode.Escape and isOpen then
		setWindowOpen(false)
	end
end)
