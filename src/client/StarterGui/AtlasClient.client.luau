local Players = game:GetService("Players")
local UserInputService = game:GetService("UserInputService")
local TweenService = game:GetService("TweenService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local player = Players.LocalPlayer
local playerGui = player:WaitForChild("PlayerGui")
local atlasRemote = ReplicatedStorage:WaitForChild("AtlasRemote")

local isMobile = UserInputService.TouchEnabled

-- Единая тёплая воксельная палитра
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
local GREEN_BTN   = Color3.fromRGB(68, 162, 62)
local GREEN_LIGHT = Color3.fromRGB(112, 212, 102)
local GREEN_DARK  = Color3.fromRGB(38, 105, 35)

-- Цвета ненайденного силуэта (чёрный гриб на сером фоне)
local UNKNOWN_BG         = Color3.fromRGB(96, 98, 104)
local UNKNOWN_BORDER_L   = Color3.fromRGB(130, 134, 142)
local UNKNOWN_BORDER_D   = Color3.fromRGB(58, 60, 66)
local SILHOUETTE_COLOR   = Color3.fromRGB(14, 11, 10)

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
		Title = "MUSHROOM ATLAS",
		SubProgress = "DISCOVERED: %d / 12  •  ALL 12: +10%% SELL",
		SubComplete = "COMPLETE (12/12)!  •  +10%% SELL ACTIVE",
		ClaimAll = "CLAIM ALL (%d)",
		DiscoveredToast = "NEW IN ATLAS: %s!",
		UnknownName = "???",
		UnknownHint = "NOT FOUND",
		ComingSoon = "•••   COMING SOON   •••",
		Mushrooms = {
			DeathCap      = { Name = "DEATH CAP",        Rarity = "COMMON",   RarityKey = "COMMON",   Price = 0,  Exp = -4, RCoins = 10,  RXp = 15 },
			FlyAgaric     = { Name = "FLY AGARIC",       Rarity = "COMMON",   RarityKey = "COMMON",   Price = 3,  Exp = 2,  RCoins = 15,  RXp = 15 },
			Russula       = { Name = "RUSSULA",          Rarity = "COMMON",   RarityKey = "COMMON",   Price = 5,  Exp = 5,  RCoins = 15,  RXp = 20 },
			SlipperyJack  = { Name = "SLIPPERY JACK",    Rarity = "COMMON",   RarityKey = "COMMON",   Price = 9,  Exp = 11, RCoins = 25,  RXp = 30 },
			MossBolete    = { Name = "MOSS BOLETE",      Rarity = "COMMON",   RarityKey = "COMMON",   Price = 10, Exp = 12, RCoins = 30,  RXp = 35 },
			Parasol       = { Name = "PARASOL",          Rarity = "COMMON",   RarityKey = "COMMON",   Price = 12, Exp = 15, RCoins = 35,  RXp = 40 },
			HoneyFungus   = { Name = "HONEY FUNGUS",     Rarity = "COMMON",   RarityKey = "COMMON",   Price = 14, Exp = 16, RCoins = 40,  RXp = 45 },
			SaffronCap    = { Name = "SAFFRON MILK CAP", Rarity = "UNCOMMON", RarityKey = "UNCOMMON", Price = 18, Exp = 20, RCoins = 60,  RXp = 65 },
			WoollyMilkcap = { Name = "WOOLLY MILKCAP",   Rarity = "UNCOMMON", RarityKey = "UNCOMMON", Price = 20, Exp = 24, RCoins = 75,  RXp = 80 },
			WhiteMilkcap  = { Name = "WHITE MILKCAP",    Rarity = "UNCOMMON", RarityKey = "UNCOMMON", Price = 25, Exp = 30, RCoins = 100, RXp = 100 },
			Porcini       = { Name = "PORCINI",          Rarity = "UNCOMMON", RarityKey = "UNCOMMON", Price = 28, Exp = 32, RCoins = 120, RXp = 120 },
			Morel         = { Name = "MOREL",            Rarity = "RARE",     RarityKey = "RARE",     Price = 35, Exp = 50, RCoins = 250, RXp = 200 },
		},
	},
	RU = {
		Title = "ГРИБНОЙ АТЛАС",
		SubProgress = "ОТКРЫТО: %d / 12  •  ВСЕ 12: +10%% ПРОДАЖА",
		SubComplete = "АТЛАС ЗАКРЫТ (12/12)!  •  +10%% ПРОДАЖА",
		ClaimAll = "ЗАБРАТЬ ВСЁ (%d)",
		DiscoveredToast = "НОВЫЙ В АТЛАСЕ: %s!",
		UnknownName = "???",
		UnknownHint = "НЕ НАЙДЕН",
		ComingSoon = "•••   COMING SOON   •••",
		Mushrooms = {
			DeathCap      = { Name = "БЛЕДНАЯ ПОГАНКА",  Rarity = "ОБЫЧНЫЙ",   RarityKey = "COMMON",   Price = 0,  Exp = -4, RCoins = 10,  RXp = 15 },
			FlyAgaric     = { Name = "МУХОМОР",          Rarity = "ОБЫЧНЫЙ",   RarityKey = "COMMON",   Price = 3,  Exp = 2,  RCoins = 15,  RXp = 15 },
			Russula       = { Name = "СЫРОЕЖКА",         Rarity = "ОБЫЧНЫЙ",   RarityKey = "COMMON",   Price = 5,  Exp = 5,  RCoins = 15,  RXp = 20 },
			SlipperyJack  = { Name = "МАСЛЁНОК",         Rarity = "ОБЫЧНЫЙ",   RarityKey = "COMMON",   Price = 9,  Exp = 11, RCoins = 25,  RXp = 30 },
			MossBolete    = { Name = "МОХОВИК",          Rarity = "ОБЫЧНЫЙ",   RarityKey = "COMMON",   Price = 10, Exp = 12, RCoins = 30,  RXp = 35 },
			Parasol       = { Name = "ЗОНТИК",           Rarity = "ОБЫЧНЫЙ",   RarityKey = "COMMON",   Price = 12, Exp = 15, RCoins = 35,  RXp = 40 },
			HoneyFungus   = { Name = "ОПЁНОК",           Rarity = "ОБЫЧНЫЙ",   RarityKey = "COMMON",   Price = 14, Exp = 16, RCoins = 40,  RXp = 45 },
			SaffronCap    = { Name = "РЫЖИК",            Rarity = "НЕОБЫЧНЫЙ", RarityKey = "UNCOMMON", Price = 18, Exp = 20, RCoins = 60,  RXp = 65 },
			WoollyMilkcap = { Name = "ВОЛНУШКА",         Rarity = "НЕОБЫЧНЫЙ", RarityKey = "UNCOMMON", Price = 20, Exp = 24, RCoins = 75,  RXp = 80 },
			WhiteMilkcap  = { Name = "ГРУЗДЬ",           Rarity = "НЕОБЫЧНЫЙ", RarityKey = "UNCOMMON", Price = 25, Exp = 30, RCoins = 100, RXp = 100 },
			Porcini       = { Name = "БЕЛЫЙ ГРИБ",       Rarity = "НЕОБЫЧНЫЙ", RarityKey = "UNCOMMON", Price = 28, Exp = 32, RCoins = 120, RXp = 120 },
			Morel         = { Name = "СМОРЧОК",          Rarity = "РЕДКИЙ",    RarityKey = "RARE",     Price = 35, Exp = 50, RCoins = 250, RXp = 200 },
		},
	},
}

local function getLang()
	return (player:GetAttribute("Language") == "RU") and "RU" or "EN"
end

local SPRITE_PALETTE = {
	O = Color3.fromRGB(20, 14, 10),
	W = Color3.fromRGB(250, 246, 236),
	S = Color3.fromRGB(208, 198, 178),
	G = Color3.fromRGB(92, 168, 62),
	D = Color3.fromRGB(186, 204, 156),
	d = Color3.fromRGB(142, 162, 114),
	R = Color3.fromRGB(215, 48, 45),
	r = Color3.fromRGB(155, 28, 28),
	P = Color3.fromRGB(218, 68, 112),
	p = Color3.fromRGB(168, 42, 82),
	F = Color3.fromRGB(242, 156, 174),
	f = Color3.fromRGB(206, 112, 134),
	J = Color3.fromRGB(192, 124, 38),
	j = Color3.fromRGB(142, 84, 20),
	Y = Color3.fromRGB(242, 212, 92),
	H = Color3.fromRGB(214, 154, 64),
	h = Color3.fromRGB(164, 108, 38),
	M = Color3.fromRGB(128, 112, 48),
	m = Color3.fromRGB(92, 80, 32),
	E = Color3.fromRGB(186, 198, 68),
	Z = Color3.fromRGB(226, 208, 178),
	z = Color3.fromRGB(142, 102, 66),
	K = Color3.fromRGB(235, 112, 32),
	k = Color3.fromRGB(188, 76, 18),
	B = Color3.fromRGB(132, 72, 34),
	b = Color3.fromRGB(86, 44, 18),
	L = Color3.fromRGB(186, 122, 68),
	N = Color3.fromRGB(138, 98, 56),
	n = Color3.fromRGB(78, 52, 26),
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
		"....GOWWWWSOG...","...GGGOOOOOGGG..","................","................",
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
local function renderPixelSprite(parent, spriteKey, isDiscovered)
	for _, old in ipairs(parent:GetChildren()) do
		if old.Name == "SpriteHolder" then
			old:Destroy()
		end
	end
	local rows = MUSHROOM_SPRITES[spriteKey]
	if not rows then return end
	local pxSize = isMobile and 2 or 3
	local holder = Instance.new("Frame")
	holder.Name = "SpriteHolder"
	holder.AnchorPoint = Vector2.new(0.5, 0.5)
	holder.Position = UDim2.new(0.5, 0, 0.5, 1)
	holder.Size = UDim2.fromOffset(16 * pxSize, 16 * pxSize)
	holder.BackgroundTransparency = 1
	holder.ZIndex = 5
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
				px.BackgroundColor3 = isDiscovered and col or SILHOUETTE_COLOR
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
	local stroke = label:FindFirstChildOfClass("UIStroke") or Instance.new("UIStroke")
	stroke.Color = OUTLINE
	stroke.Thickness = isHeader and (isMobile and 1.6 or 2.1) or 1.3
	stroke.ApplyStrokeMode = Enum.ApplyStrokeMode.Contextual
	stroke.Parent = label
	local shadow = label:FindFirstChild("VoxelShadow") or Instance.new("TextLabel")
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
end
local function addVoxelBevel(parent, lightCol, darkCol, bottomSize)
	local top = parent:FindFirstChild("BevelTop") or Instance.new("Frame")
	top.Name = "BevelTop"
	top.Size = UDim2.new(1, 0, 0, 3)
	top.BackgroundColor3 = lightCol or WOOD_LIGHT
	top.BorderSizePixel = 0
	top.ZIndex = parent.ZIndex + 1
	top.Parent = parent
	local left = parent:FindFirstChild("BevelLeft") or Instance.new("Frame")
	left.Name = "BevelLeft"
	left.Size = UDim2.new(0, 3, 1, 0)
	left.BackgroundColor3 = lightCol or WOOD_LIGHT
	left.BorderSizePixel = 0
	left.ZIndex = parent.ZIndex + 1
	left.Parent = parent
	local bottom = parent:FindFirstChild("BevelBot") or Instance.new("Frame")
	bottom.Name = "BevelBot"
	bottom.AnchorPoint = Vector2.new(0, 1)
	bottom.Position = UDim2.fromScale(0, 1)
	bottom.Size = UDim2.new(1, 0, 0, bottomSize or 4)
	bottom.BackgroundColor3 = darkCol or WOOD_DARK
	bottom.BorderSizePixel = 0
	bottom.ZIndex = parent.ZIndex + 1
	bottom.Parent = parent
	local right = parent:FindFirstChild("BevelRight") or Instance.new("Frame")
	right.Name = "BevelRight"
	right.AnchorPoint = Vector2.new(1, 0)
	right.Position = UDim2.fromScale(1, 0)
	right.Size = UDim2.new(0, 3, 1, 0)
	right.BackgroundColor3 = darkCol or WOOD_DARK
	right.BorderSizePixel = 0
	right.ZIndex = parent.ZIndex + 1
	right.Parent = parent
end
local gui = Instance.new("ScreenGui")
gui.Name = "MushroomAtlasGui"
gui.ResetOnSpawn = false
gui.DisplayOrder = 50 -- Гарантирует, что Атлас всегда поверх нижнего HUD (ITEMS / LVL)
gui.Parent = playerGui
-- Кнопка-иконка книжки под шестерёнкой настроек
local btnSize = isMobile and 44 or 48
local btnY = 132
local atlasBtnOuter = Instance.new("Frame")
atlasBtnOuter.Name = "AtlasButtonFrame"
atlasBtnOuter.AnchorPoint = Vector2.new(1, 0)
atlasBtnOuter.Position = UDim2.new(1, -16, 0, btnY)
atlasBtnOuter.Size = UDim2.fromOffset(btnSize, btnSize)
atlasBtnOuter.BackgroundColor3 = OUTLINE
atlasBtnOuter.BorderSizePixel = 0
atlasBtnOuter.Parent = gui
local atlasBtn = Instance.new("TextButton")
atlasBtn.Name = "AtlasButton"
atlasBtn.Position = UDim2.fromOffset(3, 3)
atlasBtn.Size = UDim2.new(1, -6, 1, -6)
atlasBtn.BackgroundColor3 = WOOD_MAIN
atlasBtn.BorderSizePixel = 0
atlasBtn.AutoButtonColor = false
atlasBtn.Text = ""
atlasBtn.ZIndex = 2
atlasBtn.Parent = atlasBtnOuter
addVoxelBevel(atlasBtn, WOOD_LIGHT, WOOD_DARK, 3)
local BOOK_PALETTE = {
	O = Color3.fromRGB(20, 14, 10),
	B = Color3.fromRGB(152, 92, 46),
	b = Color3.fromRGB(108, 62, 28),
	P = Color3.fromRGB(245, 236, 214),
	G = Color3.fromRGB(255, 212, 82),
}
local BOOK_SPRITE = {
	"................","..OOOOOOOOOOOO..",".OBBBBBBBBBBBBO.",".OBBBBBBBBBBBPO.",
	".OBBBGGGGGBBBPO.",".OBBBGGGGGBBBPO.",".OBBBBBBBBBBBPO.",".OBBBBBBBBBBBPO.",
	".OBBBBBBBBBBBPO.",".OBBBBBBBBBBBPO.",".ObbbbbbbbbbbPO.",".ObbbbbbbbbbbPO.",
	"..OOOOOOOOOOOO..","................","................","................",
}
local bookHolder = Instance.new("Frame")
bookHolder.AnchorPoint = Vector2.new(0.5, 0.5)
bookHolder.Position = UDim2.new(0.5, 0, 0.5, isMobile and 0 or -1)
bookHolder.Size = UDim2.fromOffset(32, 32)
bookHolder.BackgroundTransparency = 1
bookHolder.ZIndex = 4
bookHolder.Parent = atlasBtn
for y = 1, 16 do
	local row = BOOK_SPRITE[y]
	for x = 1, 16 do
		local ch = string.sub(row, x, x)
		local col = BOOK_PALETTE[ch]
		if col then
			local px = Instance.new("Frame")
			px.Position = UDim2.fromOffset((x - 1) * 2, (y - 1) * 2)
			px.Size = UDim2.fromOffset(2, 2)
			px.BackgroundColor3 = col
			px.BorderSizePixel = 0
			px.ZIndex = 4
			px.Parent = bookHolder
		end
	end
end
if not isMobile then
	local keyHint = Instance.new("TextLabel")
	keyHint.AnchorPoint = Vector2.new(0.5, 1)
	keyHint.Position = UDim2.new(0.5, 0, 1, -1)
	keyHint.Size = UDim2.fromOffset(30, 14)
	keyHint.BackgroundTransparency = 1
	keyHint.Text = "[G]"
	keyHint.TextColor3 = TEXT_GOLD
	keyHint.TextSize = 10
	keyHint.ZIndex = 6
	keyHint.Parent = atlasBtn
	styleVoxelText(keyHint, true)
end
local badgeOuter = Instance.new("Frame")
badgeOuter.Position = UDim2.new(0, -8, 0, -8)
badgeOuter.Size = UDim2.fromOffset(20, 20)
badgeOuter.BackgroundColor3 = OUTLINE
badgeOuter.BorderSizePixel = 0
badgeOuter.Visible = false
badgeOuter.ZIndex = 8
badgeOuter.Parent = atlasBtnOuter
local badgeLbl = Instance.new("TextLabel")
badgeLbl.Position = UDim2.fromOffset(2, 2)
badgeLbl.Size = UDim2.new(1, -4, 1, -4)
badgeLbl.BackgroundColor3 = GREEN_BTN
badgeLbl.BorderSizePixel = 0
badgeLbl.Text = "1"
badgeLbl.TextColor3 = TEXT_MAIN
badgeLbl.TextSize = 10
badgeLbl.ZIndex = 9
badgeLbl.Parent = badgeOuter
styleVoxelText(badgeLbl, true)
-- Окно Атласа (на мобиле 466x256, чуть выше центра, чтобы не задевать нижний HUD)
local winW = isMobile and 466 or 660
local winH = isMobile and 256 or 480
local OPEN_POS = isMobile and UDim2.fromScale(0.5, 0.44) or UDim2.fromScale(0.5, 0.5)
local CLOSED_POS = isMobile and UDim2.new(0.5, 0, 0.44, 18) or UDim2.new(0.5, 0, 0.5, 20)
local mainFrame = Instance.new("Frame")
mainFrame.Name = "AtlasWindow"
mainFrame.AnchorPoint = Vector2.new(0.5, 0.5)
mainFrame.Position = OPEN_POS
mainFrame.Size = UDim2.fromOffset(winW, winH)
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
local topBarH = isMobile and 42 or 56
local topBar = Instance.new("Frame")
topBar.Position = UDim2.fromOffset(8, 8)
topBar.Size = UDim2.new(1, -16, 0, topBarH)
topBar.BackgroundColor3 = SLOT_BG
topBar.BorderSizePixel = 0
topBar.ZIndex = 3
topBar.Parent = innerWin
addVoxelBevel(topBar, WOOD_DARK, WOOD_LIGHT, 3)
local header = Instance.new("TextLabel")
header.Position = UDim2.fromOffset(12, isMobile and 3 or 6)
header.Size = UDim2.new(1, -180, 0, isMobile and 18 or 24)
header.BackgroundTransparency = 1
header.TextXAlignment = Enum.TextXAlignment.Left
header.TextColor3 = TEXT_MAIN
header.TextSize = isMobile and 14 or 18
header.ZIndex = 5
header.Parent = topBar
styleVoxelText(header, true)
local subLabel = Instance.new("TextLabel")
subLabel.Position = UDim2.fromOffset(12, isMobile and 22 or 31)
subLabel.Size = UDim2.new(1, -180, 0, 15)
subLabel.BackgroundTransparency = 1
subLabel.TextXAlignment = Enum.TextXAlignment.Left
subLabel.TextColor3 = TEXT_GOLD
subLabel.TextSize = isMobile and 9 or 12
subLabel.ZIndex = 5
subLabel.Parent = topBar
styleVoxelText(subLabel, false)
local claimAllOuter = Instance.new("Frame")
claimAllOuter.AnchorPoint = Vector2.new(1, 0.5)
claimAllOuter.Position = UDim2.new(1, isMobile and -44 or -54, 0.5, 0)
claimAllOuter.Size = UDim2.fromOffset(isMobile and 114 or 146, isMobile and 28 or 36)
claimAllOuter.BackgroundColor3 = OUTLINE
claimAllOuter.BorderSizePixel = 0
claimAllOuter.Visible = false
claimAllOuter.ZIndex = 4
claimAllOuter.Parent = topBar
local claimAllBtn = Instance.new("TextButton")
claimAllBtn.Position = UDim2.fromOffset(2, 2)
claimAllBtn.Size = UDim2.new(1, -4, 1, -4)
claimAllBtn.BackgroundColor3 = GREEN_BTN
claimAllBtn.BorderSizePixel = 0
claimAllBtn.AutoButtonColor = false
claimAllBtn.TextColor3 = TEXT_MAIN
claimAllBtn.TextSize = isMobile and 10 or 12
claimAllBtn.ZIndex = 5
claimAllBtn.Parent = claimAllOuter
styleVoxelText(claimAllBtn, true)
addVoxelBevel(claimAllBtn, GREEN_LIGHT, GREEN_DARK, 3)
local closeOuter = Instance.new("Frame")
closeOuter.AnchorPoint = Vector2.new(1, 0.5)
closeOuter.Position = UDim2.new(1, -8, 0.5, 0)
closeOuter.Size = UDim2.fromOffset(isMobile and 28 or 36, isMobile and 28 or 36)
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
closeBtn.TextSize = isMobile and 13 or 16
closeBtn.ZIndex = 5
closeBtn.Parent = closeOuter
styleVoxelText(closeBtn, true)
addVoxelBevel(closeBtn, Color3.fromRGB(235, 100, 90), Color3.fromRGB(125, 30, 25), 3)
-- Прокручиваемая область (листается пальцем на мобиле и колесом на ПК)
local scrollFrame = Instance.new("ScrollingFrame")
scrollFrame.Name = "AtlasScroll"
scrollFrame.Position = UDim2.fromOffset(10, topBarH + 12)
scrollFrame.Size = UDim2.new(1, -20, 1, -(topBarH + 20))
scrollFrame.BackgroundTransparency = 1
scrollFrame.BorderSizePixel = 0
scrollFrame.ScrollBarThickness = 6
scrollFrame.ScrollBarImageColor3 = WOOD_LIGHT
scrollFrame.ScrollingDirection = Enum.ScrollingDirection.Y
scrollFrame.ScrollingEnabled = true
scrollFrame.ElasticBehavior = Enum.ElasticBehavior.WhenScrollable
scrollFrame.CanvasSize = UDim2.fromOffset(0, 0)
scrollFrame.AutomaticCanvasSize = Enum.AutomaticSize.Y
scrollFrame.ZIndex = 3
scrollFrame.Parent = innerWin
local scrollLayout = Instance.new("UIListLayout")
scrollLayout.Padding = UDim.new(0, 8)
scrollLayout.SortOrder = Enum.SortOrder.LayoutOrder
scrollLayout.Parent = scrollFrame
local scrollPad = Instance.new("UIPadding")
scrollPad.PaddingBottom = UDim.new(0, 6)
scrollPad.PaddingRight = UDim.new(0, 8)
scrollPad.Parent = scrollFrame
-- Контейнер сетки 4x3 для 12 грибов
local gridHolder = Instance.new("Frame")
gridHolder.Name = "MushroomsGrid"
gridHolder.LayoutOrder = 1
gridHolder.Size = UDim2.new(1, 0, 0, 0)
gridHolder.AutomaticSize = Enum.AutomaticSize.Y
gridHolder.BackgroundTransparency = 1
gridHolder.ZIndex = 3
gridHolder.Parent = scrollFrame
local gridLayout = Instance.new("UIGridLayout")
gridLayout.CellSize = isMobile and UDim2.fromOffset(102, 86) or UDim2.fromOffset(150, 122)
gridLayout.CellPadding = isMobile and UDim2.fromOffset(6, 6) or UDim2.fromOffset(8, 8)
gridLayout.SortOrder = Enum.SortOrder.LayoutOrder
gridLayout.Parent = gridHolder
local order = {
	"DeathCap", "FlyAgaric", "Russula", "SlipperyJack",
	"MossBolete", "Parasol", "HoneyFungus", "SaffronCap",
	"WoollyMilkcap", "WhiteMilkcap", "Porcini", "Morel",
}
local cellsUI = {}
for idx, id in ipairs(order) do
	local cellOuter = Instance.new("Frame")
	cellOuter.LayoutOrder = idx
	cellOuter.BackgroundColor3 = OUTLINE
	cellOuter.BorderSizePixel = 0
	cellOuter.ZIndex = 3
	cellOuter.Parent = gridHolder
	local cell = Instance.new("Frame")
	cell.Position = UDim2.fromOffset(3, 3)
	cell.Size = UDim2.new(1, -6, 1, -6)
	cell.BackgroundColor3 = SLOT_BG
	cell.BorderSizePixel = 0
	cell.ZIndex = 3
	cell.Parent = cellOuter
	addVoxelBevel(cell, WOOD_LIGHT, WOOD_DARK, 3)
	local iconSize = isMobile and 38 or 58
	local iconOuter = Instance.new("Frame")
	iconOuter.AnchorPoint = Vector2.new(0.5, 0)
	iconOuter.Position = UDim2.new(0.5, 0, 0, isMobile and 4 or 8)
	iconOuter.Size = UDim2.fromOffset(iconSize, iconSize)
	iconOuter.BackgroundColor3 = OUTLINE
	iconOuter.BorderSizePixel = 0
	iconOuter.ZIndex = 4
	iconOuter.Parent = cell
	local iconBox = Instance.new("Frame")
	iconBox.Position = UDim2.fromOffset(2, 2)
	iconBox.Size = UDim2.new(1, -4, 1, -4)
	iconBox.BackgroundColor3 = UNKNOWN_BG
	iconBox.BorderSizePixel = 0
	iconBox.ZIndex = 4
	iconBox.Parent = iconOuter
	addVoxelBevel(iconBox, UNKNOWN_BORDER_L, UNKNOWN_BORDER_D, 2)
	local nameLbl = Instance.new("TextLabel")
	nameLbl.Position = UDim2.fromOffset(3, isMobile and 44 or 69)
	nameLbl.Size = UDim2.new(1, -6, 0, 15)
	nameLbl.BackgroundTransparency = 1
	nameLbl.Text = "???"
	nameLbl.TextColor3 = TEXT_MAIN
	nameLbl.TextSize = isMobile and 10 or 12
	nameLbl.ZIndex = 5
	nameLbl.Parent = cell
	styleVoxelText(nameLbl, true)
	local infoLbl = Instance.new("TextLabel")
	infoLbl.Position = UDim2.fromOffset(3, isMobile and 60 or 88)
	infoLbl.Size = UDim2.new(1, -6, 0, 14)
	infoLbl.BackgroundTransparency = 1
	infoLbl.TextColor3 = TEXT_SUB
	infoLbl.TextSize = isMobile and 8 or 10
	infoLbl.ZIndex = 5
	infoLbl.Parent = cell
	styleVoxelText(infoLbl, false)
	local claimOuter = Instance.new("Frame")
	claimOuter.Position = UDim2.fromOffset(5, isMobile and 58 or 87)
	claimOuter.Size = UDim2.new(1, -10, 0, isMobile and 18 or 22)
	claimOuter.BackgroundColor3 = OUTLINE
	claimOuter.BorderSizePixel = 0
	claimOuter.Visible = false
	claimOuter.ZIndex = 6
	claimOuter.Parent = cell
	local claimBtn = Instance.new("TextButton")
	claimBtn.Position = UDim2.fromOffset(2, 2)
	claimBtn.Size = UDim2.new(1, -4, 1, -4)
	claimBtn.BackgroundColor3 = GREEN_BTN
	claimBtn.BorderSizePixel = 0
	claimBtn.AutoButtonColor = false
	claimBtn.TextColor3 = TEXT_MAIN
	claimBtn.TextSize = isMobile and 9 or 11
	claimBtn.ZIndex = 7
	claimBtn.Parent = claimOuter
	styleVoxelText(claimBtn, true)
	addVoxelBevel(claimBtn, GREEN_LIGHT, GREEN_DARK, 2)
	claimBtn.MouseButton1Click:Connect(function()
		atlasRemote:FireServer("Claim", id)
	end)
	cellsUI[id] = {
		IconBox = iconBox,
		NameLabel = nameLbl,
		InfoLabel = infoLbl,
		ClaimOuter = claimOuter,
		ClaimBtn = claimBtn,
		LastDiscState = nil,
	}
end
-- Плашка COMING SOON в самом низу при прокрутке Атласа
local soonOuter = Instance.new("Frame")
soonOuter.Name = "ComingSoonFooter"
soonOuter.LayoutOrder = 2
soonOuter.Size = UDim2.new(1, 0, 0, isMobile and 40 or 52)
soonOuter.BackgroundColor3 = OUTLINE
soonOuter.BorderSizePixel = 0
soonOuter.ZIndex = 3
soonOuter.Parent = scrollFrame
local soonInner = Instance.new("Frame")
soonInner.Position = UDim2.fromOffset(3, 3)
soonInner.Size = UDim2.new(1, -6, 1, -6)
soonInner.BackgroundColor3 = SLOT_INNER
soonInner.BorderSizePixel = 0
soonInner.ZIndex = 3
soonInner.Parent = soonOuter
addVoxelBevel(soonInner, WOOD_DARK, WOOD_LIGHT, 3)
local soonLabel = Instance.new("TextLabel")
soonLabel.Size = UDim2.fromScale(1, 1)
soonLabel.BackgroundTransparency = 1
soonLabel.TextXAlignment = Enum.TextXAlignment.Center
soonLabel.TextColor3 = TEXT_SUB
soonLabel.TextSize = isMobile and 12 or 14
soonLabel.ZIndex = 5
soonLabel.Parent = soonInner
styleVoxelText(soonLabel, true)
local function refreshAtlas()
	local dict = LOCALE[getLang()]
	local discFolder = player:FindFirstChild("DiscoveredMushrooms")
	local claimedFolder = player:FindFirstChild("ClaimedAtlasRewards")
	local discCount = 0
	local unclaimedCount = 0
	for _, id in ipairs(order) do
		local ui = cellsUI[id]
		local meta = dict.Mushrooms[id]
		local rStyle = RARITY_STYLES[meta.RarityKey]
		local isDisc = discFolder and discFolder:FindFirstChild(id) and discFolder[id].Value == true
		local isClaimed = claimedFolder and claimedFolder:FindFirstChild(id) and claimedFolder[id].Value == true
		if isDisc then
			discCount += 1
			if not isClaimed then
				unclaimedCount += 1
			end
		end
		if ui.LastDiscState ~= isDisc then
			ui.LastDiscState = isDisc
			if isDisc then
				ui.IconBox.BackgroundColor3 = SLOT_INNER
				addVoxelBevel(ui.IconBox, rStyle.BorderLight, rStyle.BorderDark, 2)
				renderPixelSprite(ui.IconBox, id, true)
			else
				ui.IconBox.BackgroundColor3 = UNKNOWN_BG
				addVoxelBevel(ui.IconBox, UNKNOWN_BORDER_L, UNKNOWN_BORDER_D, 2)
				renderPixelSprite(ui.IconBox, id, false)
			end
		end
		if isDisc then
			ui.NameLabel.Text = meta.Name
			ui.NameLabel.TextColor3 = TEXT_MAIN
			if not isClaimed then
				ui.ClaimOuter.Visible = true
				ui.InfoLabel.Visible = false
				ui.ClaimBtn.Text = string.format("+%d$ +%d XP", meta.RCoins, meta.RXp)
			else
				ui.ClaimOuter.Visible = false
				ui.InfoLabel.Visible = true
				ui.InfoLabel.TextColor3 = rStyle.Text
				ui.InfoLabel.Text = string.format("%s • %d$", meta.Rarity, meta.Price)
			end
		else
			ui.NameLabel.Text = dict.UnknownName
			ui.NameLabel.TextColor3 = TEXT_SUB
			ui.ClaimOuter.Visible = false
			ui.InfoLabel.Visible = true
			ui.InfoLabel.TextColor3 = TEXT_SUB
			ui.InfoLabel.Text = dict.UnknownHint
		end
	end
	header.Text = dict.Title
	soonLabel.Text = dict.ComingSoon
	if discCount >= #order then
		subLabel.Text = dict.SubComplete
		subLabel.TextColor3 = GREEN_LIGHT
	else
		subLabel.Text = string.format(dict.SubProgress, discCount)
		subLabel.TextColor3 = TEXT_GOLD
	end
	badgeOuter.Visible = unclaimedCount > 0
	badgeLbl.Text = tostring(unclaimedCount)
	claimAllOuter.Visible = unclaimedCount > 0
	claimAllBtn.Text = string.format(dict.ClaimAll, unclaimedCount)
end
local isOpen = false
local scaleTween: Tween? = nil
local posTween: Tween? = nil
local function cancelTweens()
	if scaleTween then scaleTween:Cancel() scaleTween = nil end
	if posTween then posTween:Cancel() posTween = nil end
end
local function setAtlasOpen(targetState: boolean)
	if isOpen == targetState then return end
	isOpen = targetState
	cancelTweens()
	if isOpen then
		local bagGui = playerGui:FindFirstChild("BackpackGui")
		local bagWin = bagGui and bagGui:FindFirstChild("Window")
		if bagWin then bagWin.Visible = false end
		local itemGui = playerGui:FindFirstChild("ItemInventoryGui")
		local itemWin = itemGui and itemGui:FindFirstChild("ItemsWindow")
		if itemWin then itemWin.Visible = false end
		refreshAtlas()
		scrollFrame.CanvasPosition = Vector2.new(0, 0)
		if not mainFrame.Visible then
			winScale.Scale = 0.92
			mainFrame.Position = CLOSED_POS
			mainFrame.Visible = true
		end
		local info = TweenInfo.new(0.18, Enum.EasingStyle.Quad, Enum.EasingDirection.Out)
		scaleTween = TweenService:Create(winScale, info, { Scale = 1 })
		posTween = TweenService:Create(mainFrame, info, { Position = OPEN_POS })
		scaleTween:Play()
		posTween:Play()
	else
		local info = TweenInfo.new(0.14, Enum.EasingStyle.Quad, Enum.EasingDirection.In)
		scaleTween = TweenService:Create(winScale, info, { Scale = 0.92 })
		posTween = TweenService:Create(mainFrame, info, { Position = CLOSED_POS })
		scaleTween:Play()
		posTween:Play()
		local ref = scaleTween
		ref.Completed:Connect(function(state)
			if state == Enum.PlaybackState.Completed and not isOpen then
				mainFrame.Visible = false
			end
		end)
	end
end
local function toggleAtlas()
	setAtlasOpen(not isOpen)
end
atlasBtn.MouseEnter:Connect(function()
	atlasBtn.BackgroundColor3 = WOOD_HOVER
end)
atlasBtn.MouseLeave:Connect(function()
	atlasBtn.BackgroundColor3 = WOOD_MAIN
end)
atlasBtn.MouseButton1Click:Connect(toggleAtlas)
closeBtn.MouseButton1Click:Connect(function()
	setAtlasOpen(false)
end)
claimAllBtn.MouseButton1Click:Connect(function()
	atlasRemote:FireServer("ClaimAll")
end)
UserInputService.InputBegan:Connect(function(input, processed)
	if processed then return end
	if input.KeyCode == Enum.KeyCode.G then
		toggleAtlas()
	elseif input.KeyCode == Enum.KeyCode.Escape and isOpen then
		setAtlasOpen(false)
	end
end)
atlasRemote.OnClientEvent:Connect(function(action, mushroomId)
	if action == "Discovered" then
		refreshAtlas()
		local dict = LOCALE[getLang()]
		local meta = dict.Mushrooms[mushroomId]
		if not meta then return end
		local toastOuter = Instance.new("Frame")
		toastOuter.AnchorPoint = Vector2.new(0.5, 0)
		toastOuter.Position = UDim2.new(0.5, 0, 0, 14)
		toastOuter.Size = UDim2.fromOffset(isMobile and 280 or 360, 36)
		toastOuter.BackgroundColor3 = OUTLINE
		toastOuter.BorderSizePixel = 0
		toastOuter.ZIndex = 20
		toastOuter.Parent = gui
		local toast = Instance.new("TextLabel")
		toast.Position = UDim2.fromOffset(3, 3)
		toast.Size = UDim2.new(1, -6, 1, -6)
		toast.BackgroundColor3 = SLOT_BG
		toast.BorderSizePixel = 0
		toast.Text = string.format(dict.DiscoveredToast, meta.Name)
		toast.TextColor3 = TEXT_GOLD
		toast.TextSize = isMobile and 12 or 14
		toast.ZIndex = 21
		toast.Parent = toastOuter
		styleVoxelText(toast, true)
		task.delay(2.4, function()
			TweenService:Create(toastOuter, TweenInfo.new(0.5), { BackgroundTransparency = 1 }):Play()
			TweenService:Create(toast, TweenInfo.new(0.5), { TextTransparency = 1, BackgroundTransparency = 1 }):Play()
			task.delay(0.55, function()
				toastOuter:Destroy()
			end)
		end)
	end
end)
player:GetAttributeChangedSignal("Language"):Connect(refreshAtlas)
task.spawn(function()
	local discFolder = player:WaitForChild("DiscoveredMushrooms", 15)
	local claimedFolder = player:WaitForChild("ClaimedAtlasRewards", 15)
	if discFolder then
		for _, v in ipairs(discFolder:GetChildren()) do
			v.Changed:Connect(refreshAtlas)
		end
	end
	if claimedFolder then
		for _, v in ipairs(claimedFolder:GetChildren()) do
			v.Changed:Connect(refreshAtlas)
		end
	end
	refreshAtlas()
end)
