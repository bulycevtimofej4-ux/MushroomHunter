local Players = game:GetService("Players")
local UserInputService = game:GetService("UserInputService")
local TweenService = game:GetService("TweenService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local ProximityPromptService = game:GetService("ProximityPromptService")

local player = Players.LocalPlayer
local playerGui = player:WaitForChild("PlayerGui")

local isMobile = UserInputService.TouchEnabled

local invFolder = player:WaitForChild("MushroomInventory")
local maxCap = player:WaitForChild("BackpackCapacity")
local leaderstats = player:WaitForChild("leaderstats")
local totalMushrooms = leaderstats:WaitForChild("Грибы")

local RARITY_STYLES = {
	COMMON = {
		Text = Color3.fromRGB(175, 180, 190),
		BorderLight = Color3.fromRGB(155, 160, 170),
		BorderDark = Color3.fromRGB(85, 90, 98),
	},
	UNCOMMON = {
		Text = Color3.fromRGB(95, 225, 105),
		BorderLight = Color3.fromRGB(85, 210, 95),
		BorderDark = Color3.fromRGB(38, 115, 45),
	},
	RARE = {
		Text = Color3.fromRGB(85, 185, 255),
		BorderLight = Color3.fromRGB(80, 180, 255),
		BorderDark = Color3.fromRGB(35, 95, 155),
	},
}

local LOCALE = {
	EN = {
		BagBtn = isMobile and "BAG %d/%d" or "BAG %d/%d [B]",
		Title = "MUSHROOM BASKET",
		Capacity = "SPACE: %d / %d",
		ValueFormat = "%s  •  %d COINS  •  +%d EXP",
		PoisonFormat = "%s  •  POISON (-4 EXP)",
		EmptyText = "BASKET IS EMPTY",
		Mushrooms = {
			DeathCap      = { Name = "DEATH CAP",        Rarity = "COMMON",   RarityKey = "COMMON",   Price = 0,  Exp = -4 },
			FlyAgaric     = { Name = "FLY AGARIC",       Rarity = "COMMON",   RarityKey = "COMMON",   Price = 3,  Exp = 2 },
			Russula       = { Name = "RUSSULA",          Rarity = "COMMON",   RarityKey = "COMMON",   Price = 5,  Exp = 5 },
			SlipperyJack  = { Name = "SLIPPERY JACK",    Rarity = "COMMON",   RarityKey = "COMMON",   Price = 9,  Exp = 11 },
			MossBolete    = { Name = "MOSS BOLETE",      Rarity = "COMMON",   RarityKey = "COMMON",   Price = 10, Exp = 12 },
			Parasol       = { Name = "PARASOL",          Rarity = "COMMON",   RarityKey = "COMMON",   Price = 12, Exp = 15 },
			HoneyFungus   = { Name = "HONEY FUNGUS",     Rarity = "COMMON",   RarityKey = "COMMON",   Price = 14, Exp = 16 },
			SaffronCap    = { Name = "SAFFRON MILK CAP", Rarity = "UNCOMMON", RarityKey = "UNCOMMON", Price = 18, Exp = 20 },
			WoollyMilkcap = { Name = "WOOLLY MILKCAP",   Rarity = "UNCOMMON", RarityKey = "UNCOMMON", Price = 20, Exp = 24 },
			WhiteMilkcap  = { Name = "WHITE MILKCAP",    Rarity = "UNCOMMON", RarityKey = "UNCOMMON", Price = 25, Exp = 30 },
			Porcini       = { Name = "PORCINI",          Rarity = "UNCOMMON", RarityKey = "UNCOMMON", Price = 28, Exp = 32 },
			Morel         = { Name = "MOREL",            Rarity = "RARE",     RarityKey = "RARE",     Price = 35, Exp = 50 },
		},
	},
	RU = {
		BagBtn = isMobile and "РЮКЗАК %d/%d" or "РЮКЗАК %d/%d [B]",
		Title = "КОРЗИНА ГРИБНИКА",
		Capacity = "МЕСТО: %d / %d",
		ValueFormat = "%s  •  %d МОН.  •  +%d EXP",
		PoisonFormat = "%s  •  ЯД (-4 EXP)",
		EmptyText = "КОРЗИНА ПУСТА",
		Mushrooms = {
			DeathCap      = { Name = "БЛЕДНАЯ ПОГАНКА",  Rarity = "ОБЫЧНЫЙ",   RarityKey = "COMMON",   Price = 0,  Exp = -4 },
			FlyAgaric     = { Name = "МУХОМОР",          Rarity = "ОБЫЧНЫЙ",   RarityKey = "COMMON",   Price = 3,  Exp = 2 },
			Russula       = { Name = "СЫРОЕЖКА",         Rarity = "ОБЫЧНЫЙ",   RarityKey = "COMMON",   Price = 5,  Exp = 5 },
			SlipperyJack  = { Name = "МАСЛЁНОК",         Rarity = "ОБЫЧНЫЙ",   RarityKey = "COMMON",   Price = 9,  Exp = 11 },
			MossBolete    = { Name = "МОХОВИК",          Rarity = "ОБЫЧНЫЙ",   RarityKey = "COMMON",   Price = 10, Exp = 12 },
			Parasol       = { Name = "ЗОНТИК",           Rarity = "ОБЫЧНЫЙ",   RarityKey = "COMMON",   Price = 12, Exp = 15 },
			HoneyFungus   = { Name = "ОПЁНОК",           Rarity = "ОБЫЧНЫЙ",   RarityKey = "COMMON",   Price = 14, Exp = 16 },
			SaffronCap    = { Name = "РЫЖИК",            Rarity = "НЕОБЫЧНЫЙ", RarityKey = "UNCOMMON", Price = 18, Exp = 20 },
			WoollyMilkcap = { Name = "ВОЛНУШКА",         Rarity = "НЕОБЫЧНЫЙ", RarityKey = "UNCOMMON", Price = 20, Exp = 24 },
			WhiteMilkcap  = { Name = "ГРУЗДЬ",           Rarity = "НЕОБЫЧНЫЙ", RarityKey = "UNCOMMON", Price = 25, Exp = 30 },
			Porcini       = { Name = "БЕЛЫЙ ГРИБ",       Rarity = "НЕОБЫЧНЫЙ", RarityKey = "UNCOMMON", Price = 28, Exp = 32 },
			Morel         = { Name = "СМОРЧОК",          Rarity = "РЕДКИЙ",    RarityKey = "RARE",     Price = 35, Exp = 50 },
		},
	},
}

local function getLang()
	return (player:GetAttribute("Language") == "RU") and "RU" or "EN"
end

local OUTLINE     = Color3.fromRGB(22, 16, 12)
local WOOD_MAIN   = Color3.fromRGB(78, 56, 38)
local WOOD_HOVER  = Color3.fromRGB(96, 70, 48)
local WOOD_LIGHT  = Color3.fromRGB(115, 85, 58)
local WOOD_DARK   = Color3.fromRGB(48, 34, 23)
local SLOT_BG     = Color3.fromRGB(44, 32, 22)
local SLOT_INNER  = Color3.fromRGB(30, 21, 15)
local TEXT_MAIN   = Color3.fromRGB(255, 248, 232)
local TEXT_SUB    = Color3.fromRGB(185, 165, 138)
local TEXT_GOLD   = Color3.fromRGB(255, 212, 82)
local FULL_ALERT  = Color3.fromRGB(210, 60, 50)

local SPRITE_PALETTE = {
	O = Color3.fromRGB(20, 14, 10), W = Color3.fromRGB(250, 246, 236), S = Color3.fromRGB(208, 198, 178),
	G = Color3.fromRGB(92, 168, 62), D = Color3.fromRGB(186, 204, 156), d = Color3.fromRGB(142, 162, 114),
	R = Color3.fromRGB(215, 48, 45), r = Color3.fromRGB(155, 28, 28), P = Color3.fromRGB(218, 68, 112),
	p = Color3.fromRGB(168, 42, 82), F = Color3.fromRGB(242, 156, 174), f = Color3.fromRGB(206, 112, 134),
	J = Color3.fromRGB(192, 124, 38), j = Color3.fromRGB(142, 84, 20), Y = Color3.fromRGB(242, 212, 92),
	H = Color3.fromRGB(214, 154, 64), h = Color3.fromRGB(164, 108, 38), M = Color3.fromRGB(128, 112, 48),
	m = Color3.fromRGB(92, 80, 32), E = Color3.fromRGB(186, 198, 68), Z = Color3.fromRGB(226, 208, 178),
	z = Color3.fromRGB(142, 102, 66), K = Color3.fromRGB(235, 112, 32), k = Color3.fromRGB(188, 76, 18),
	B = Color3.fromRGB(132, 72, 34), b = Color3.fromRGB(86, 44, 18), L = Color3.fromRGB(186, 122, 68),
	N = Color3.fromRGB(138, 98, 56), n = Color3.fromRGB(78, 52, 26),
}

local MUSHROOM_SPRITES = {
	DeathCap = {
		"................",".....OOOOOO.....","...OODDDDDDOO...","..ODDDDDDDDDDO..",
		"..OddddddddddO..","...OOOOOOOOOO...","......OWWSO.....",".....OOWWSOO....",
		"......OWWSO.....","......OWWSO.....",".....OWWWWSO....","....GOWWWWSOG...",
		"...GGGOOOOOGGG..","................","................","................",
	},
	FlyAgaric = {
		"................",".....OOOOOO.....","...OORRWWRROO...","..ORRRRRRRRRRO..",
		".ORRWWWRRRWWRRO.",".ORRRRRRRRRRRRO.","ORWWRRRRRRRWWRRO","OrrrrrrrrrrrrrrO",
		".OOOOOOOOOOOOOO.",".....OWWWWO.....","....OWWWWWWO....",".....OWWWSO.....",
		".....OWWWSO.....","....GOWWWSOG....","...GGGOOOOGGG...","................",
	},
	Russula = {
		"................","....OOOOOOOO....","..OOPPPPPPPPOO..",".OPPPPPPPPPPPPO.",
		".OppppppppppppO.","..OOOOOOOOOOOO..",".....OWWWWO.....",".....OWWWSO.....",
		".....OWWWSO.....",".....OWWWSO.....",".....OWWWSO.....","....GOWWWSOG....",
		"...GGGOOOOGGG...","................","................","................",
	},
	SlipperyJack = {
		"................",".....OOOOOO.....","...OOJJJJJJOO...","..OJJJJJJJJJJO..",
		".OJJJJJJJJJJJJO.",".OjjjjjjjjjjjjO.","..OOOOOOOOOOOO..",".....OYYYYO.....",
		"....OOYYYYOO....",".....OYWWYO.....",".....OYWWYO.....","....GOYWWYOG....",
		"...GGGOOOOGGG...","................","................","................",
	},
	MossBolete = {
		"................",".....OOOOOO.....","...OOMMMMMMOO...","..OMMMMMMMMMMO..",
		".OMMMMMMMMMMMMO.",".OEEEEEEEEEEEEO.","..OOOOOOOOOOOO..",".....OYYYYO.....",
		".....OYWWYO.....",".....OYWWYO.....",".....OYWWYO.....","....GOYWWYOG....",
		"...GGGOOOOGGG...","................","................","................",
	},
	Parasol = {
		"................","....OOOOOOOO....","..OOZZzzzzZZOO..",".OZZzzZZZZzzZZO.",
		"OzzzzzzzzzzzzzzO",".OOOOOOOOOOOOOO.","......OWWSO.....",".....OOzzOO.....",
		"......OWWSO.....","......OWWSO.....","......OWWSO.....",".....OWWWWSO....",
		"....GOWWWWSOG...","...GGGOOOOGGG..","................","................",
	},
	HoneyFungus = {
		"................","......OOOO......","....OOHHHHOO....","..OOOHhhhhHOO...",
		".OHHHOOOOOOHHO..",".OhhHOOWSOOhhO..","..OO..OWSO..OO..","..OWSOOWSOOWSO..",
		"..OWSOOWSOOWSO..","...OOOOOOOOOO...","..GGGGGGGGGGGG..","................",
		"................","................","................","................",
	},
	SaffronCap = {
		"................","....OOOOOOOO....","..OOKKkkkkKKOO..",".OKKkkkkkkkkKKO.",
		".OkkkkkkkkkkkkO.","..OOOOOOOOOOOO..",".....OKKKkO.....",".....OKKKkO.....",
		".....OKKKkO.....",".....OKKKkO.....","....GOKKKkOG....","...GGGOOOOGGG...",
		"................","................","................","................",
	},
	WoollyMilkcap = {
		"................","....OOOOOOOO....","..OOFFffffFFOO..",".OFFffffffffFFO.",
		".OffffffffffffO.","..OOOOOOOOOOOO..",".....OWWWSO.....",".....OWWWSO.....",
		".....OWWWSO.....",".....OWWWSO.....","....GOWWWSOG....","...GGGOOOOGGG...",
		"................","................","................","................",
	},
	WhiteMilkcap = {
		"................","...OOOOOOOOOO...",".OOWWWWWWWWWWOO.","OWWWSSSSSSSSWWWO",
		".OSSSSSSSSSSSSO.","..OOOOOOOOOOOO..","....OWWWWWWO....","....OWWWWWSO....",
		"....OWWWWWSO....","....OWWWWWSO....","...GOWWWWWSOG...","..GGGOOOOOOGGG..",
		"................","................","................","................",
	},
	Porcini = {
		"................","....OOOOOOOO....","..OOBBLLLLBBOO..",".OBBBBBBBBBBBBO.",
		"OBBBBBBBBBBBBBBO","ObbbbbbbbbbbbbbO",".OOOOOOOOOOOOOO.","....OWWWWWWO....",
		"...OWWWWWWWSO...","...OWWWWWWWSO...","...OWWWWWWWSO...","....OWWWWWWO....",
		"....GOOOOOOG....","...GGGGGGGGGG...","................","................",
	},
	Morel = {
		"................","......OOOO......",".....ONnnNO.....","....ONnNNnNO....",
			"...ONnNnNnNNO...","...ONNnNnNnNO...","....ONnNNnNO....",".....OOOOOO.....",
		".....OWWWSO.....",".....OWWWSO.....",".....OWWWSO.....","....GOWWWSOG....",
		"...GGGOOOOGGG...","................","................","................",
	},
}
local function renderPixelSprite(parent, spriteKey)
	local rows = MUSHROOM_SPRITES[spriteKey]
	if not rows then return end
	local pxSize = isMobile and 2 or 3
	local holder = Instance.new("Frame")
	holder.AnchorPoint = Vector2.new(0.5, 0.5)
	holder.Position = UDim2.new(0.5, 0, 0.5, 2)
	holder.Size = UDim2.fromOffset(16 * pxSize, 16 * pxSize)
	holder.BackgroundTransparency = 1
	holder.ZIndex = 4
	holder.Parent = parent
	for y = 1, 16 do
		local row = rows[y]
		for x = 1, 16 do
			local ch = string.sub(row, x, x)
			local col = SPRITE_PALETTE[ch]
			if col then
				local px = Instance.new("Frame")
				px.Position = UDim2.fromOffset((x - 1) * pxSize, (y - 1) * pxSize)
				px.Size = UDim2.fromOffset(pxSize, pxSize)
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
	stroke.Thickness = isHeader and (isMobile and 1.6 or 2.1) or 1.3
	stroke.ApplyStrokeMode = Enum.ApplyStrokeMode.Contextual
	stroke.Parent = label
	local shadow = Instance.new("TextLabel")
	shadow.Name = "VoxelShadow"
	shadow.BackgroundTransparency = 1
	shadow.Position = UDim2.fromOffset(0, 2)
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
local gui = Instance.new("ScreenGui")
gui.Name = "BackpackGui"
gui.ResetOnSpawn = false
gui.DisplayOrder = 45
gui.Parent = playerGui
-- Кнопка BAG (на мобиле компактнее, чтобы не мешать стикам)
local bagOuter = Instance.new("Frame")
bagOuter.Name = "BagButtonFrame"
bagOuter.AnchorPoint = Vector2.new(0.5, 1)
bagOuter.Position = isMobile and UDim2.new(0.5, -72, 1, -12) or UDim2.new(0.5, -96, 1, -18)
bagOuter.Size = isMobile and UDim2.fromOffset(136, 40) or UDim2.fromOffset(192, 48)
bagOuter.BackgroundColor3 = OUTLINE
bagOuter.BorderSizePixel = 0
bagOuter.Parent = gui
local bagBtn = Instance.new("TextButton")
bagBtn.Name = "BagButton"
bagBtn.Position = UDim2.fromOffset(3, 3)
bagBtn.Size = UDim2.new(1, -6, 1, -6)
bagBtn.BackgroundColor3 = WOOD_MAIN
bagBtn.BorderSizePixel = 0
bagBtn.AutoButtonColor = false
bagBtn.TextColor3 = TEXT_MAIN
bagBtn.TextSize = isMobile and 13 or 15
bagBtn.ZIndex = 2
bagBtn.Parent = bagOuter
styleVoxelText(bagBtn, true)
local bagTop, bagLeft = addVoxelBevel(bagBtn, WOOD_LIGHT, WOOD_DARK, 4)
-- Главное окно рюкзака (адаптивное под мобилу)
local OPEN_POS = isMobile and UDim2.fromScale(0.5, 0.44) or UDim2.fromScale(0.5, 0.5)
local CLOSED_POS = isMobile and UDim2.new(0.5, 0, 0.44, 18) or UDim2.new(0.5, 0, 0.5, 20)
local mainFrame = Instance.new("Frame")
mainFrame.Name = "Window"
mainFrame.AnchorPoint = Vector2.new(0.5, 0.5)
mainFrame.Position = OPEN_POS
mainFrame.Size = isMobile and UDim2.fromOffset(396, 256) or UDim2.fromOffset(486, 412)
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
local topBarH = isMobile and 44 or 56
local topBar = Instance.new("Frame")
topBar.Position = UDim2.fromOffset(8, 8)
topBar.Size = UDim2.new(1, -16, 0, topBarH)
topBar.BackgroundColor3 = SLOT_BG
topBar.BorderSizePixel = 0
topBar.ZIndex = 3
topBar.Parent = innerWin
addVoxelBevel(topBar, WOOD_DARK, WOOD_LIGHT, 3)
local header = Instance.new("TextLabel")
header.Position = UDim2.fromOffset(12, isMobile and 4 or 6)
header.Size = UDim2.new(1, -56, 0, isMobile and 18 or 24)
header.BackgroundTransparency = 1
header.TextXAlignment = Enum.TextXAlignment.Left
header.TextColor3 = TEXT_MAIN
header.TextSize = isMobile and 15 or 18
header.ZIndex = 5
header.Parent = topBar
styleVoxelText(header, true)
local capLabel = Instance.new("TextLabel")
capLabel.Position = UDim2.fromOffset(12, isMobile and 23 or 31)
capLabel.Size = UDim2.new(1, -56, 0, 16)
capLabel.BackgroundTransparency = 1
capLabel.TextXAlignment = Enum.TextXAlignment.Left
capLabel.TextColor3 = TEXT_GOLD
capLabel.TextSize = isMobile and 11 or 13
capLabel.ZIndex = 5
capLabel.Parent = topBar
styleVoxelText(capLabel, false)
local closeOuter = Instance.new("Frame")
closeOuter.AnchorPoint = Vector2.new(1, 0.5)
closeOuter.Position = UDim2.new(1, -8, 0.5, 0)
closeOuter.Size = isMobile and UDim2.fromOffset(30, 30) or UDim2.fromOffset(36, 36)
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
closeBtn.TextSize = isMobile and 14 or 16
closeBtn.ZIndex = 5
closeBtn.Parent = closeOuter
styleVoxelText(closeBtn, true)
addVoxelBevel(closeBtn, Color3.fromRGB(235, 100, 90), Color3.fromRGB(125, 30, 25), 3)
local listFrame = Instance.new("ScrollingFrame")
listFrame.Position = UDim2.fromOffset(10, topBarH + 14)
listFrame.Size = UDim2.new(1, -20, 1, -(topBarH + 22))
listFrame.BackgroundTransparency = 1
listFrame.BorderSizePixel = 0
listFrame.ScrollBarThickness = 6
listFrame.ScrollBarImageColor3 = WOOD_LIGHT
listFrame.ScrollingDirection = Enum.ScrollingDirection.Y
listFrame.ScrollingEnabled = true
listFrame.CanvasSize = UDim2.fromOffset(0, 0)
listFrame.AutomaticCanvasSize = Enum.AutomaticSize.Y
listFrame.ZIndex = 3
listFrame.Parent = innerWin
local layout = Instance.new("UIListLayout")
layout.Padding = UDim.new(0, isMobile and 6 or 8)
layout.SortOrder = Enum.SortOrder.LayoutOrder
layout.Parent = listFrame
local emptyLabel = Instance.new("TextLabel")
emptyLabel.Name = "EmptyLabel"
emptyLabel.Position = UDim2.fromOffset(10, topBarH + 14)
emptyLabel.Size = UDim2.new(1, -20, 1, -(topBarH + 22))
emptyLabel.BackgroundTransparency = 1
emptyLabel.TextColor3 = TEXT_SUB
emptyLabel.TextSize = isMobile and 14 or 16
emptyLabel.Visible = false
emptyLabel.ZIndex = 5
emptyLabel.Parent = innerWin
styleVoxelText(emptyLabel, true)
local cardUI = {}
local order = {
	"DeathCap", "FlyAgaric", "Russula", "SlipperyJack",
	"MossBolete", "Parasol", "HoneyFungus", "SaffronCap",
	"WoollyMilkcap", "WhiteMilkcap", "Porcini", "Morel",
}
local function updateEmptyState()
	local anyVisible = false
	for _, ui in cardUI do
		if ui.CardOuter.Visible then
			anyVisible = true
			break
		end
	end
	emptyLabel.Visible = not anyVisible
end
for idx, id in order do
	local baseMeta = LOCALE.EN.Mushrooms[id]
	local rStyle = RARITY_STYLES[baseMeta.RarityKey]
	local cardOuter = Instance.new("Frame")
	cardOuter.LayoutOrder = idx
	cardOuter.Size = UDim2.new(1, -10, 0, isMobile and 64 or 82)
	cardOuter.BackgroundColor3 = OUTLINE
	cardOuter.BorderSizePixel = 0
	cardOuter.Visible = false
	cardOuter.ZIndex = 3
	cardOuter.Parent = listFrame
	local card = Instance.new("Frame")
	card.Position = UDim2.fromOffset(3, 3)
	card.Size = UDim2.new(1, -6, 1, -6)
	card.BackgroundColor3 = SLOT_BG
	card.BorderSizePixel = 0
	card.ZIndex = 3
	card.Parent = cardOuter
	addVoxelBevel(card, WOOD_LIGHT, WOOD_DARK, 4)
	local iconSize = isMobile and 44 or 58
	local iconOuter = Instance.new("Frame")
	iconOuter.Position = UDim2.fromOffset(8, isMobile and 7 or 9)
	iconOuter.Size = UDim2.fromOffset(iconSize, iconSize)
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
	addVoxelBevel(icon, rStyle.BorderLight, rStyle.BorderDark, 3)
	renderPixelSprite(icon, id)
	local textLeft = isMobile and 60 or 78
	local nameLbl = Instance.new("TextLabel")
	nameLbl.Position = UDim2.fromOffset(textLeft, isMobile and 8 or 13)
	nameLbl.Size = UDim2.new(0.55, 0, 0, 20)
	nameLbl.BackgroundTransparency = 1
	nameLbl.TextXAlignment = Enum.TextXAlignment.Left
	nameLbl.TextColor3 = TEXT_MAIN
	nameLbl.TextSize = isMobile and 13 or 15
	nameLbl.ZIndex = 5
	nameLbl.Parent = card
	styleVoxelText(nameLbl, true)
	local descLbl = Instance.new("TextLabel")
	descLbl.Position = UDim2.fromOffset(textLeft, isMobile and 30 or 39)
	descLbl.Size = UDim2.new(0.66, 0, 0, 18)
	descLbl.BackgroundTransparency = 1
	descLbl.TextXAlignment = Enum.TextXAlignment.Left
	descLbl.TextColor3 = rStyle.Text
	descLbl.TextSize = isMobile and 10 or 12
	descLbl.ZIndex = 5
	descLbl.Parent = card
	styleVoxelText(descLbl, false)
	local countLbl = Instance.new("TextLabel")
	countLbl.AnchorPoint = Vector2.new(1, 0.5)
	countLbl.Position = UDim2.new(1, -12, 0.5, 0)
	countLbl.Size = UDim2.fromOffset(64, 34)
	countLbl.BackgroundTransparency = 1
	countLbl.Text = "x0"
	countLbl.TextXAlignment = Enum.TextXAlignment.Right
	countLbl.TextColor3 = TEXT_MAIN
	countLbl.TextSize = isMobile and 18 or 22
	countLbl.ZIndex = 5
	countLbl.Parent = card
	styleVoxelText(countLbl, true)
	cardUI[id] = {
		CardOuter = cardOuter,
		NameLabel = nameLbl,
		DescLabel = descLbl,
		CountLabel = countLbl,
	}
	task.spawn(function()
		local itemVal = invFolder:WaitForChild(id, 15)
		if itemVal and itemVal:IsA("IntValue") then
			local function applyAmount(amount)
				countLbl.Text = "x" .. amount
				cardOuter.Visible = (amount > 0)
				updateEmptyState()
			end
			applyAmount(itemVal.Value)
			itemVal.Changed:Connect(applyAmount)
		end
	end)
end
local function refreshAllText()
	local dict = LOCALE[getLang()]
	local cur = totalMushrooms.Value
	local cap = maxCap.Value
	bagBtn.Text = string.format(dict.BagBtn, cur, cap)
	header.Text = dict.Title
	capLabel.Text = string.format(dict.Capacity, cur, cap)
	emptyLabel.Text = dict.EmptyText
	if cur >= cap then
		bagBtn.BackgroundColor3 = Color3.fromRGB(165, 45, 38)
		bagTop.BackgroundColor3 = FULL_ALERT
		bagLeft.BackgroundColor3 = FULL_ALERT
	else
		bagBtn.BackgroundColor3 = WOOD_MAIN
		bagTop.BackgroundColor3 = WOOD_LIGHT
		bagLeft.BackgroundColor3 = WOOD_LIGHT
	end
	for id, ui in cardUI do
		local m = dict.Mushrooms[id]
		ui.NameLabel.Text = m.Name
		if id == "DeathCap" then
			ui.DescLabel.Text = string.format(dict.PoisonFormat, m.Rarity)
		else
			ui.DescLabel.Text = string.format(dict.ValueFormat, m.Rarity, m.Price, m.Exp)
		end
	end
	updateEmptyState()
end
totalMushrooms.Changed:Connect(refreshAllText)
maxCap.Changed:Connect(refreshAllText)
player:GetAttributeChangedSignal("Language"):Connect(refreshAllText)
refreshAllText()
local isOpen = false
local scaleTween: Tween? = nil
local posTween: Tween? = nil
local function cancelWindowTweens()
	if scaleTween then scaleTween:Cancel() scaleTween = nil end
	if posTween then posTween:Cancel() posTween = nil end
end
local function setWindowOpen(targetState: boolean)
	if isOpen == targetState then return end
	isOpen = targetState
	cancelWindowTweens()
	if isOpen then
		for _, sg in ipairs(playerGui:GetChildren()) do
			if sg:IsA("ScreenGui") and sg ~= gui then
				for _, obj in ipairs(sg:GetChildren()) do
					if obj:IsA("Frame") and obj.Visible and obj.AbsoluteSize.Y > 140 then
						obj.Visible = false
					end
				end
			end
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
		closingRef.Completed:Connect(function(playbackState)
			if playbackState == Enum.PlaybackState.Completed and not isOpen then
				mainFrame.Visible = false
			end
		end)
	end
end
local function toggleWindow()
	setWindowOpen(not isOpen)
end
bagBtn.MouseEnter:Connect(function()
	if totalMushrooms.Value < maxCap.Value then
		bagBtn.BackgroundColor3 = WOOD_HOVER
	end
end)
bagBtn.MouseLeave:Connect(function()
	refreshAllText()
end)
bagBtn.MouseButton1Click:Connect(toggleWindow)
closeBtn.MouseButton1Click:Connect(function()
	setWindowOpen(false)
end)
UserInputService.InputBegan:Connect(function(input, processed)
	if processed then return end
	if input.KeyCode == Enum.KeyCode.B then
		toggleWindow()
	elseif input.KeyCode == Enum.KeyCode.Escape and isOpen then
		setWindowOpen(false)
	end
end)
local invEvents = ReplicatedStorage:WaitForChild("InventoryEvents")
local notifyEvent = invEvents:WaitForChild("InventoryNotify")
local TOAST_TRANSLATIONS = {
	["Death Cap"]        = "Бледная поганка",
	["Fly Agaric"]       = "Мухомор",
	["Russula"]          = "Сыроежка",
	["Slippery Jack"]    = "Маслёнок",
	["Moss Bolete"]      = "Моховик",
	["Parasol"]          = "Зонтик",
	["Honey Fungus"]     = "Опёнок",
	["Saffron Milk Cap"] = "Рыжик",
	["Woolly Milkcap"]   = "Волнушка",
	["White Milkcap"]    = "Груздь",
	["Porcini"]          = "Белый гриб",
	["Morel"]            = "Сморчок",
}
notifyEvent.OnClientEvent:Connect(function(text, color)
	local displayText = text
	if getLang() == "RU" then
		if string.find(displayText, "Backpack is full!") then
			displayText = string.gsub(displayText, "Backpack is full!", "Рюкзак переполнен!")
		end
		for enName, ruName in TOAST_TRANSLATIONS do
			displayText = string.gsub(displayText, enName, ruName)
		end
	end
	local toastOuter = Instance.new("Frame")
	toastOuter.AnchorPoint = Vector2.new(0.5, 1)
	toastOuter.Position = UDim2.new(0.5, 0, 1, isMobile and -64 or -76)
	toastOuter.Size = UDim2.fromOffset(isMobile and 270 or 330, 36)
	toastOuter.BackgroundColor3 = OUTLINE
	toastOuter.BorderSizePixel = 0
	toastOuter.ZIndex = 10
	toastOuter.Parent = gui
	local toast = Instance.new("TextLabel")
	toast.Position = UDim2.fromOffset(3, 3)
	toast.Size = UDim2.new(1, -6, 1, -6)
	toast.BackgroundColor3 = SLOT_BG
	toast.BorderSizePixel = 0
	toast.Text = string.upper(displayText)
	toast.TextColor3 = color or TEXT_MAIN
	toast.TextSize = isMobile and 12 or 14
	toast.ZIndex = 11
	toast.Parent = toastOuter
	styleVoxelText(toast, false)
	TweenService:Create(toastOuter, TweenInfo.new(1.1, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {
		Position = UDim2.new(0.5, 0, 1, isMobile and -98 or -114),
		BackgroundTransparency = 1,
	}):Play()
	TweenService:Create(toast, TweenInfo.new(1.1, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {
		TextTransparency = 1,
		BackgroundTransparency = 1,
	}):Play()
	task.delay(1.15, function()
		toastOuter:Destroy()
	end)
end)
ProximityPromptService.PromptShown:Connect(function(prompt)
	local stem = prompt.Parent
	local model = stem and stem.Parent
	if not model or model.Name ~= "ActiveMushroom" then return end
	local isRU = (player:GetAttribute("Language") == "RU")
	local nameEN = model:GetAttribute("NameEN") or "Mushroom"
	local nameRU = model:GetAttribute("NameRU") or "Гриб"
	local baseXp = tonumber(model:GetAttribute("BaseXP")) or 0
	local xpSign = baseXp >= 0 and "+" or ""
	if isRU then
		prompt.ActionText = "Собрать"
		prompt.ObjectText = string.format("%s (%s%d XP)", tostring(nameRU), xpSign, baseXp)
	else
		prompt.ActionText = "Harvest"
		prompt.ObjectText = string.format("%s (%s%d XP)", tostring(nameEN), xpSign, baseXp)
	end
end)
