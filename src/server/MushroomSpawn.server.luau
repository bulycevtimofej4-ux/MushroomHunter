-- Система спавна 12 детализированных воксельных грибов (без звуков)
-- Поместить строго в ServerScriptService -> Script!

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local world = workspace:WaitForChild("VoxelWorld")
local spotsFolder = world:WaitForChild("MushroomSpots")

local langEvent = ReplicatedStorage:FindFirstChild("SetLanguageEvent")
if not langEvent then
	local ev = Instance.new("RemoteEvent")
	ev.Name = "SetLanguageEvent"
	ev.Parent = ReplicatedStorage
	langEvent = ev
end

langEvent.OnServerEvent:Connect(function(player, lang)
	if lang == "RU" or lang == "EN" then
		player:SetAttribute("Language", lang)
	end
end)

local function setupPlayer(player)
	if not player:GetAttribute("Language") then
		player:SetAttribute("Language", "EN")
	end

	if player:FindFirstChild("leaderstats") then return end

	local leaderstats = Instance.new("Folder")
	leaderstats.Name = "leaderstats"
	leaderstats.Parent = player

	local mushrooms = Instance.new("IntValue")
	mushrooms.Name = "Грибы"
	mushrooms.Value = 0
	mushrooms.Parent = leaderstats

	local coins = Instance.new("IntValue")
	coins.Name = "Монеты"
	coins.Value = 0
	coins.Parent = leaderstats

	local level = Instance.new("IntValue")
	level.Name = "Уровень"
	level.Value = 1
	level.Parent = leaderstats

	local xp = Instance.new("IntValue")
	xp.Name = "XP"
	xp.Value = 0
	xp.Parent = player

	xp.Changed:Connect(function(newXp)
		if newXp < 0 then
			xp.Value = 0
			return
		end
		local needed = level.Value * 50
		if newXp >= needed then
			xp.Value = newXp - needed
			level.Value += 1
		end
	end)
end

Players.PlayerAdded:Connect(setupPlayer)
for _, p in Players:GetPlayers() do
	setupPlayer(p)
end

local function voxel(origin, yaw, offset, size, color, parent, mat)
	local p = Instance.new("Part")
	p.Size = size
	p.CFrame = CFrame.new(origin) * CFrame.Angles(0, yaw, 0) * CFrame.new(offset)
	p.Anchored = true
	p.CanCollide = false
	p.CanQuery = false
	p.Material = mat or Enum.Material.SmoothPlastic
	p.TopSurface = Enum.SurfaceType.Smooth
	p.BottomSurface = Enum.SurfaceType.Smooth
	p.Color = color
	p.Parent = parent
	return p
end

local function addRootFoliage(origin, yaw, v, parent, hasLeaf)
	local g1 = Color3.fromRGB(78, 152, 52)
	local g2 = Color3.fromRGB(98, 176, 66)
	local g3 = Color3.fromRGB(62, 126, 42)

	voxel(origin, yaw, Vector3.new(v * 2.2, v * 0.6, v * 1.4), Vector3.new(v * 0.45, v * 1.2, v * 0.45), g1, parent)
	voxel(origin, yaw, Vector3.new(v * 2.6, v * 0.4, v * 1.1), Vector3.new(v * 0.4, v * 0.8, v * 0.4), g2, parent)
	voxel(origin, yaw, Vector3.new(-v * 2.1, v * 0.7, -v * 1.5), Vector3.new(v * 0.45, v * 1.4, v * 0.45), g2, parent)
	voxel(origin, yaw, Vector3.new(-v * 1.8, v * 0.45, -v * 2.0), Vector3.new(v * 0.4, v * 0.9, v * 0.4), g3, parent)
	voxel(origin, yaw, Vector3.new(v * 1.3, v * 0.5, -v * 2.3), Vector3.new(v * 0.4, v * 1.0, v * 0.4), g1, parent)

	if hasLeaf then
		local leaf = Color3.fromRGB(176, 114, 44)
		local leafDark = Color3.fromRGB(142, 86, 30)
		voxel(origin, yaw, Vector3.new(-v * 2.4, v * 0.12, v * 1.8), Vector3.new(v * 1.8, v * 0.22, v * 1.2), leaf, parent)
		voxel(origin, yaw, Vector3.new(-v * 3.1, v * 0.12, v * 2.2), Vector3.new(v * 0.9, v * 0.22, v * 0.7), leafDark, parent)
	end
end

for _, child in world:GetChildren() do
	if child.Name == "ActiveMushroom" or child.Name == "VoxelMushroom" then
		child:Destroy()
	end
end

-- 12 грибов по возрастанию редкости (сумма весов = 1000)
local MUSHROOMS = {
	-- COMMON (780 / 1000 = 78.0%)
	{ Id = "DeathCap",      NameEN = "Death Cap",        NameRU = "Бледная поганка", Rarity = "COMMON",   Price = 0,  BaseXP = -4, Weight = 60  },
	{ Id = "FlyAgaric",     NameEN = "Fly Agaric",       NameRU = "Мухомор",         Rarity = "COMMON",   Price = 3,  BaseXP = 2,  Weight = 200 },
	{ Id = "Russula",       NameEN = "Russula",          NameRU = "Сыроежка",        Rarity = "COMMON",   Price = 5,  BaseXP = 5,  Weight = 180 },
	{ Id = "SlipperyJack",  NameEN = "Slippery Jack",    NameRU = "Маслёнок",        Rarity = "COMMON",   Price = 9,  BaseXP = 11, Weight = 100 },
	{ Id = "MossBolete",    NameEN = "Moss Bolete",      NameRU = "Моховик",         Rarity = "COMMON",   Price = 10, BaseXP = 12, Weight = 90  },
	{ Id = "Parasol",       NameEN = "Parasol",          NameRU = "Зонтик",          Rarity = "COMMON",   Price = 12, BaseXP = 15, Weight = 80  },
	{ Id = "HoneyFungus",   NameEN = "Honey Fungus",     NameRU = "Опёнок",          Rarity = "COMMON",   Price = 14, BaseXP = 16, Weight = 70  },

	-- UNCOMMON (202 / 1000 = 20.2%)
	{ Id = "SaffronCap",    NameEN = "Saffron Milk Cap", NameRU = "Рыжик",           Rarity = "UNCOMMON", Price = 18, BaseXP = 20, Weight = 80  },
	{ Id = "WoollyMilkcap", NameEN = "Woolly Milkcap",   NameRU = "Волнушка",        Rarity = "UNCOMMON", Price = 20, BaseXP = 24, Weight = 60  },
	{ Id = "WhiteMilkcap",  NameEN = "White Milkcap",    NameRU = "Груздь",          Rarity = "UNCOMMON", Price = 25, BaseXP = 30, Weight = 35  },
	{ Id = "Porcini",       NameEN = "Porcini",          NameRU = "Белый гриб",      Rarity = "UNCOMMON", Price = 28, BaseXP = 32, Weight = 27  },

	-- RARE (18 / 1000 = 1.8%)
	{ Id = "Morel",         NameEN = "Morel",            NameRU = "Сморчок",         Rarity = "RARE",     Price = 35, BaseXP = 50, Weight = 18  },
}

local TOTAL_WEIGHT = 0
for _, m in MUSHROOMS do
	TOTAL_WEIGHT += m.Weight
end

local function pickRandomMushroom()
	local r = math.random(1, TOTAL_WEIGHT)
	local acc = 0
	for _, m in MUSHROOMS do
		acc += m.Weight
		if r <= acc then
			return m
		end
	end
	return MUSHROOMS[2]
end

local function buildMushroomModel(id, basePos, mush)
	local yaw = math.rad(math.random(0, 359))

	if id == "DeathCap" then
		local v = 0.28
		local volva = Color3.fromRGB(224, 228, 214)
		local stem = Color3.fromRGB(242, 245, 236)
		local gill = Color3.fromRGB(232, 236, 224)
		local cap = Color3.fromRGB(178, 194, 152)
		local capTop = Color3.fromRGB(152, 168, 126)

		local stemPart = voxel(basePos, yaw, Vector3.new(0, v * 0.9, 0), Vector3.new(v * 2.8, v * 1.8, v * 2.8), volva, mush)
		voxel(basePos, yaw, Vector3.new(0, v * 2.1, 0), Vector3.new(v * 2.2, v * 0.8, v * 2.2), volva, mush)
		voxel(basePos, yaw, Vector3.new(0, v * 3.5, 0), Vector3.new(v * 1.4, v * 2.2, v * 1.4), stem, mush)
		voxel(basePos, yaw, Vector3.new(0, v * 4.5, 0), Vector3.new(v * 2.8, v * 0.4, v * 2.8), stem, mush)
		voxel(basePos, yaw, Vector3.new(0, v * 4.1, 0), Vector3.new(v * 3.2, v * 0.5, v * 3.2), volva, mush)
		voxel(basePos, yaw, Vector3.new(0, v * 5.6, 0), Vector3.new(v * 1.3, v * 2.0, v * 1.3), stem, mush)
		voxel(basePos, yaw, Vector3.new(0, v * 6.6, 0), Vector3.new(v * 6.8, v * 0.5, v * 6.8), gill, mush)
		voxel(basePos, yaw, Vector3.new(0, v * 7.2, 0), Vector3.new(v * 7.6, v * 0.8, v * 7.6), cap, mush)
		voxel(basePos, yaw, Vector3.new(0, v * 8.0, 0), Vector3.new(v * 6.2, v * 0.8, v * 6.2), cap, mush)
		voxel(basePos, yaw, Vector3.new(0, v * 8.7, 0), Vector3.new(v * 4.2, v * 0.7, v * 4.2), capTop, mush)
		voxel(basePos, yaw, Vector3.new(0, v * 9.3, 0), Vector3.new(v * 2.2, v * 0.5, v * 2.2), capTop, mush)
		addRootFoliage(basePos, yaw, v * 1.5, mush, false)
		return stemPart

	elseif id == "FlyAgaric" then
		local v = 0.28
		local stem = Color3.fromRGB(248, 242, 228)
		local stemShade = Color3.fromRGB(226, 216, 198)
		local capRed = Color3.fromRGB(216, 38, 38)
		local capDark = Color3.fromRGB(178, 26, 28)
		local dot = Color3.fromRGB(255, 253, 248)

		local stemPart = voxel(basePos, yaw, Vector3.new(0, v * 0.8, 0), Vector3.new(v * 2.8, v * 1.6, v * 2.8), stemShade, mush)
		voxel(basePos, yaw, Vector3.new(0, v * 2.3, 0), Vector3.new(v * 2.1, v * 1.6, v * 2.1), stem, mush)
		voxel(basePos, yaw, Vector3.new(0, v * 3.5, 0), Vector3.new(v * 3.1, v * 0.5, v * 3.1), stemShade, mush)
		voxel(basePos, yaw, Vector3.new(0, v * 4.6, 0), Vector3.new(v * 1.9, v * 1.8, v * 1.9), stem, mush)
		voxel(basePos, yaw, Vector3.new(0, v * 5.6, 0), Vector3.new(v * 7.6, v * 0.5, v * 7.6), stemShade, mush)
		voxel(basePos, yaw, Vector3.new(0, v * 6.3, 0), Vector3.new(v * 8.6, v * 0.9, v * 8.6), capDark, mush)
		voxel(basePos, yaw, Vector3.new(0, v * 7.2, 0), Vector3.new(v * 7.4, v * 0.9, v * 7.4), capRed, mush)
		voxel(basePos, yaw, Vector3.new(0, v * 8.1, 0), Vector3.new(v * 5.6, v * 0.9, v * 5.6), capRed, mush)
		voxel(basePos, yaw, Vector3.new(0, v * 8.9, 0), Vector3.new(v * 3.4, v * 0.7, v * 3.4), capRed, mush)
		local spots = {
			{ Vector3.new(v * 3.1, v * 6.8, v * 1.6), Vector3.new(v * 1.2, v * 0.6, v * 1.2) },
			{ Vector3.new(-v * 2.9, v * 6.8, -v * 1.8), Vector3.new(v * 1.3, v * 0.6, v * 1.3) },
			{ Vector3.new(v * 1.5, v * 6.8, -v * 3.0), Vector3.new(v * 1.0, v * 0.6, v * 1.0) },
			{ Vector3.new(-v * 1.6, v * 6.8, v * 3.1), Vector3.new(v * 1.1, v * 0.6, v * 1.1) },
			{ Vector3.new(v * 2.2, v * 7.7, -v * 1.4), Vector3.new(v * 1.2, v * 0.6, v * 1.2) },
			{ Vector3.new(-v * 2.1, v * 7.7, v * 1.5), Vector3.new(v * 1.2, v * 0.6, v * 1.2) },
			{ Vector3.new(0, v * 8.6, v * 1.7), Vector3.new(v * 1.1, v * 0.5, v * 1.1) },
			{ Vector3.new(-v * 0.8, v * 9.3, -v * 0.5), Vector3.new(v * 1.0, v * 0.4, v * 1.0) },
		}
		for _, s in spots do
			voxel(basePos, yaw, s[1], s[2], dot, mush)
		end
		addRootFoliage(basePos, yaw, v * 1.5, mush, true)
		return stemPart

	elseif id == "Russula" then
		local v = 0.27
		local stem = Color3.fromRGB(250, 248, 244)
		local gill = Color3.fromRGB(238, 234, 224)
		local capRim = Color3.fromRGB(224, 92, 128)
		local capMid = Color3.fromRGB(196, 54, 92)
		local capCenter = Color3.fromRGB(158, 36, 70)

		local stemPart = voxel(basePos, yaw, Vector3.new(0, v * 1.2, 0), Vector3.new(v * 2.1, v * 2.4, v * 2.1), stem, mush)
		voxel(basePos, yaw, Vector3.new(0, v * 3.4, 0), Vector3.new(v * 1.9, v * 2.2, v * 1.9), stem, mush)
		voxel(basePos, yaw, Vector3.new(0, v * 4.6, 0), Vector3.new(v * 7.6, v * 0.5, v * 7.6), gill, mush)
			voxel(basePos, yaw, Vector3.new(0, v * 5.2, 0), Vector3.new(v * 8.6, v * 0.7, v * 8.6), capRim, mush)
		voxel(basePos, yaw, Vector3.new(0, v * 5.8, 0), Vector3.new(v * 6.8, v * 0.6, v * 6.8), capMid, mush)
		voxel(basePos, yaw, Vector3.new(0, v * 6.0, 0), Vector3.new(v * 3.2, v * 0.4, v * 3.2), capCenter, mush)
		addRootFoliage(basePos, yaw, v * 1.5, mush, false)
		return stemPart
	elseif id == "SlipperyJack" then
		local v = 0.28
		local stem = Color3.fromRGB(242, 216, 114)
		local ring = Color3.fromRGB(132, 98, 66)
		local sponge = Color3.fromRGB(226, 206, 74)
		local cap = Color3.fromRGB(178, 108, 32)
		local capShine = Color3.fromRGB(214, 146, 58)
		local capTop = Color3.fromRGB(146, 84, 22)
		local stemPart = voxel(basePos, yaw, Vector3.new(0, v * 1.2, 0), Vector3.new(v * 2.4, v * 2.4, v * 2.4), stem, mush)
		voxel(basePos, yaw, Vector3.new(0, v * 2.7, 0), Vector3.new(v * 3.2, v * 0.5, v * 3.2), ring, mush)
		voxel(basePos, yaw, Vector3.new(0, v * 3.8, 0), Vector3.new(v * 2.2, v * 1.8, v * 2.2), stem, mush)
		voxel(basePos, yaw, Vector3.new(0, v * 4.8, 0), Vector3.new(v * 7.4, v * 0.6, v * 7.4), sponge, mush)
		voxel(basePos, yaw, Vector3.new(0, v * 5.5, 0), Vector3.new(v * 8.2, v * 0.9, v * 8.2), cap, mush)
		voxel(basePos, yaw, Vector3.new(0, v * 6.4, 0), Vector3.new(v * 6.6, v * 0.9, v * 6.6), cap, mush)
		voxel(basePos, yaw, Vector3.new(0, v * 7.2, 0), Vector3.new(v * 4.6, v * 0.8, v * 4.6), capTop, mush)
		voxel(basePos, yaw, Vector3.new(0, v * 7.9, 0), Vector3.new(v * 2.6, v * 0.5, v * 2.6), capTop, mush)
		voxel(basePos, yaw, Vector3.new(v * 1.6, v * 6.9, v * 1.6), Vector3.new(v * 1.6, v * 0.4, v * 1.6), capShine, mush)
		addRootFoliage(basePos, yaw, v * 1.5, mush, true)
		return stemPart
	elseif id == "MossBolete" then
		local v = 0.29
		local stem = Color3.fromRGB(224, 192, 114)
		local stemRed = Color3.fromRGB(186, 128, 86)
		local sponge = Color3.fromRGB(178, 198, 58)
		local cap = Color3.fromRGB(118, 104, 46)
		local crack = Color3.fromRGB(196, 178, 118)
		local stemPart = voxel(basePos, yaw, Vector3.new(0, v * 1.3, 0), Vector3.new(v * 2.5, v * 2.6, v * 2.5), stem, mush)
		voxel(basePos, yaw, Vector3.new(0, v * 3.4, 0), Vector3.new(v * 2.2, v * 1.8, v * 2.2), stemRed, mush)
		voxel(basePos, yaw, Vector3.new(0, v * 4.5, 0), Vector3.new(v * 7.6, v * 0.6, v * 7.6), sponge, mush)
		voxel(basePos, yaw, Vector3.new(0, v * 5.2, 0), Vector3.new(v * 8.4, v * 0.9, v * 8.4), cap, mush)
		voxel(basePos, yaw, Vector3.new(0, v * 6.1, 0), Vector3.new(v * 6.6, v * 0.9, v * 6.6), cap, mush)
		voxel(basePos, yaw, Vector3.new(0, v * 6.9, 0), Vector3.new(v * 4.2, v * 0.7, v * 4.2), cap, mush)
		voxel(basePos, yaw, Vector3.new(v * 1.8, v * 6.5, 0), Vector3.new(v * 2.2, v * 0.3, v * 0.4), crack, mush)
		voxel(basePos, yaw, Vector3.new(-v * 1.2, v * 6.5, v * 1.6), Vector3.new(v * 0.4, v * 0.3, v * 2.0), crack, mush)
		addRootFoliage(basePos, yaw, v * 1.5, mush, false)
		return stemPart
	elseif id == "Parasol" then
		local v = 0.28
		local stem = Color3.fromRGB(216, 198, 172)
		local scaleCol = Color3.fromRGB(132, 92, 58)
		local capBase = Color3.fromRGB(234, 222, 202)
		local gill = Color3.fromRGB(242, 236, 224)
		local stemPart = voxel(basePos, yaw, Vector3.new(0, v * 1.0, 0), Vector3.new(v * 2.6, v * 2.0, v * 2.6), scaleCol, mush)
		voxel(basePos, yaw, Vector3.new(0, v * 3.4, 0), Vector3.new(v * 1.5, v * 3.0, v * 1.5), stem, mush)
		voxel(basePos, yaw, Vector3.new(0, v * 5.2, 0), Vector3.new(v * 3.0, v * 0.5, v * 3.0), capBase, mush)
		voxel(basePos, yaw, Vector3.new(0, v * 5.6, 0), Vector3.new(v * 2.6, v * 0.4, v * 2.6), scaleCol, mush)
		voxel(basePos, yaw, Vector3.new(0, v * 6.8, 0), Vector3.new(v * 1.4, v * 2.2, v * 1.4), stem, mush)
		voxel(basePos, yaw, Vector3.new(0, v * 8.0, 0), Vector3.new(v * 9.6, v * 0.5, v * 9.6), gill, mush)
		voxel(basePos, yaw, Vector3.new(0, v * 8.6, 0), Vector3.new(v * 10.6, v * 0.7, v * 10.6), capBase, mush)
		voxel(basePos, yaw, Vector3.new(0, v * 9.3, 0), Vector3.new(v * 7.4, v * 0.6, v * 7.4), capBase, mush)
		voxel(basePos, yaw, Vector3.new(0, v * 10.0, 0), Vector3.new(v * 3.2, v * 0.8, v * 3.2), scaleCol, mush)
		for _, pos in {
			Vector3.new(v * 3.4, v * 9.0, 0), Vector3.new(-v * 3.4, v * 9.0, 0),
			Vector3.new(0, v * 9.0, v * 3.4), Vector3.new(0, v * 9.0, -v * 3.4),
			Vector3.new(v * 2.4, v * 9.6, v * 2.4), Vector3.new(-v * 2.4, v * 9.6, -v * 2.4),
			} do
			voxel(basePos, yaw, pos, Vector3.new(v * 1.4, v * 0.35, v * 1.4), scaleCol, mush)
		end
		addRootFoliage(basePos, yaw, v * 1.6, mush, true)
		return stemPart
	elseif id == "HoneyFungus" then
		local v = 0.24
		local stem = Color3.fromRGB(224, 196, 148)
		local stemDark = Color3.fromRGB(178, 142, 96)
		local cap = Color3.fromRGB(212, 152, 62)
		local capCenter = Color3.fromRGB(168, 108, 36)
		local mainStem = voxel(basePos, yaw, Vector3.new(0, v * 2.2, 0), Vector3.new(v * 1.7, v * 4.4, v * 1.7), stem, mush)
		voxel(basePos, yaw, Vector3.new(0, v * 3.6, 0), Vector3.new(v * 2.4, v * 0.4, v * 2.4), stemDark, mush)
		voxel(basePos, yaw, Vector3.new(0, v * 4.7, 0), Vector3.new(v * 5.4, v * 0.8, v * 5.4), cap, mush)
		voxel(basePos, yaw, Vector3.new(0, v * 5.5, 0), Vector3.new(v * 3.8, v * 0.7, v * 3.8), capCenter, mush)
		voxel(basePos, yaw, Vector3.new(v * 2.8, v * 1.6, v * 1.2), Vector3.new(v * 1.5, v * 3.2, v * 1.5), stem, mush)
		voxel(basePos, yaw, Vector3.new(v * 3.0, v * 3.5, v * 1.2), Vector3.new(v * 4.4, v * 0.7, v * 4.4), cap, mush)
		voxel(basePos, yaw, Vector3.new(v * 3.0, v * 4.1, v * 1.2), Vector3.new(v * 2.8, v * 0.6, v * 2.8), capCenter, mush)
		voxel(basePos, yaw, Vector3.new(-v * 2.6, v * 1.4, -v * 1.4), Vector3.new(v * 1.4, v * 2.8, v * 1.4), stemDark, mush)
		voxel(basePos, yaw, Vector3.new(-v * 2.8, v * 3.0, -v * 1.4), Vector3.new(v * 4.0, v * 0.7, v * 4.0), cap, mush)
		voxel(basePos, yaw, Vector3.new(-v * 1.2, v * 0.9, v * 2.5), Vector3.new(v * 1.2, v * 1.8, v * 1.2), stem, mush)
		voxel(basePos, yaw, Vector3.new(-v * 1.2, v * 2.0, v * 2.5), Vector3.new(v * 3.0, v * 0.6, v * 3.0), capCenter, mush)
		addRootFoliage(basePos, yaw, v * 1.8, mush, true)
		return mainStem
	elseif id == "SaffronCap" then
		local v = 0.28
		local stem = Color3.fromRGB(238, 146, 62)
		local gill = Color3.fromRGB(244, 158, 54)
		local cap = Color3.fromRGB(226, 102, 24)
		local ring = Color3.fromRGB(184, 72, 14)
		local stemPart = voxel(basePos, yaw, Vector3.new(0, v * 1.3, 0), Vector3.new(v * 2.4, v * 2.6, v * 2.4), stem, mush)
		voxel(basePos, yaw, Vector3.new(0, v * 3.4, 0), Vector3.new(v * 2.2, v * 1.8, v * 2.2), stem, mush)
		voxel(basePos, yaw, Vector3.new(0, v * 4.5, 0), Vector3.new(v * 7.8, v * 0.5, v * 7.8), gill, mush)
		voxel(basePos, yaw, Vector3.new(0, v * 5.1, 0), Vector3.new(v * 8.8, v * 0.8, v * 8.8), cap, mush)
		voxel(basePos, yaw, Vector3.new(0, v * 5.8, 0), Vector3.new(v * 6.8, v * 0.6, v * 6.8), ring, mush)
		voxel(basePos, yaw, Vector3.new(0, v * 6.2, 0), Vector3.new(v * 4.4, v * 0.5, v * 4.4), cap, mush)
		addRootFoliage(basePos, yaw, v * 1.5, mush, false)
		return stemPart
	elseif id == "WoollyMilkcap" then
		local v = 0.28
		local stem = Color3.fromRGB(244, 214, 214)
		local gill = Color3.fromRGB(248, 228, 226)
		local cap = Color3.fromRGB(238, 152, 172)
		local band = Color3.fromRGB(204, 106, 132)
		local stemPart = voxel(basePos, yaw, Vector3.new(0, v * 1.2, 0), Vector3.new(v * 2.4, v * 2.4, v * 2.4), stem, mush)
		voxel(basePos, yaw, Vector3.new(0, v * 3.2, 0), Vector3.new(v * 2.2, v * 1.8, v * 2.2), stem, mush)
		voxel(basePos, yaw, Vector3.new(0, v * 4.3, 0), Vector3.new(v * 7.8, v * 0.5, v * 7.8), gill, mush)
		voxel(basePos, yaw, Vector3.new(0, v * 4.9, 0), Vector3.new(v * 9.0, v * 0.8, v * 9.0), cap, mush)
		voxel(basePos, yaw, Vector3.new(0, v * 5.6, 0), Vector3.new(v * 7.0, v * 0.6, v * 7.0), band, mush)
		voxel(basePos, yaw, Vector3.new(0, v * 6.0, 0), Vector3.new(v * 4.2, v * 0.5, v * 4.2), cap, mush)
		addRootFoliage(basePos, yaw, v * 1.5, mush, true)
		return stemPart
	elseif id == "WhiteMilkcap" then
		local v = 0.30
		local stem = Color3.fromRGB(242, 238, 228)
		local cap = Color3.fromRGB(252, 250, 245)
		local funnel = Color3.fromRGB(224, 214, 192)
		local leaf = Color3.fromRGB(168, 108, 42)
		local stemPart = voxel(basePos, yaw, Vector3.new(0, v * 1.2, 0), Vector3.new(v * 3.0, v * 2.4, v * 3.0), stem, mush)
		voxel(basePos, yaw, Vector3.new(0, v * 3.1, 0), Vector3.new(v * 2.8, v * 1.6, v * 2.8), stem, mush)
		voxel(basePos, yaw, Vector3.new(0, v * 4.2, 0), Vector3.new(v * 8.4, v * 0.6, v * 8.4), stem, mush)
		voxel(basePos, yaw, Vector3.new(0, v * 4.9, 0), Vector3.new(v * 9.6, v * 0.9, v * 9.6), cap, mush)
		voxel(basePos, yaw, Vector3.new(0, v * 5.4, 0), Vector3.new(v * 6.2, v * 0.4, v * 6.2), funnel, mush)
		voxel(basePos, yaw, Vector3.new(v * 2.2, v * 5.5, -v * 1.8), Vector3.new(v * 2.2, v * 0.25, v * 1.6), leaf, mush)
		addRootFoliage(basePos, yaw, v * 1.6, mush, true)
		return stemPart
	elseif id == "Porcini" then
		local v = 0.32
		local stemLight = Color3.fromRGB(248, 244, 232)
		local stemMid = Color3.fromRGB(234, 224, 202)
		local sponge = Color3.fromRGB(226, 218, 152)
		local capBrown = Color3.fromRGB(122, 66, 32)
		local capDark = Color3.fromRGB(88, 46, 20)
		local capShine = Color3.fromRGB(154, 88, 46)
		local stemPart = voxel(basePos, yaw, Vector3.new(0, v * 0.9, 0), Vector3.new(v * 3.6, v * 1.8, v * 3.6), stemMid, mush)
		voxel(basePos, yaw, Vector3.new(0, v * 2.4, 0), Vector3.new(v * 4.4, v * 1.6, v * 4.4), stemLight, mush)
		voxel(basePos, yaw, Vector3.new(0, v * 3.8, 0), Vector3.new(v * 3.6, v * 1.4, v * 3.6), stemMid, mush)
		voxel(basePos, yaw, Vector3.new(0, v * 4.8, 0), Vector3.new(v * 8.4, v * 0.7, v * 8.4), sponge, mush)
		voxel(basePos, yaw, Vector3.new(0, v * 5.6, 0), Vector3.new(v * 9.4, v * 1.0, v * 9.4), capDark, mush)
		voxel(basePos, yaw, Vector3.new(0, v * 6.6, 0), Vector3.new(v * 8.0, v * 1.0, v * 8.0), capBrown, mush)
		voxel(basePos, yaw, Vector3.new(0, v * 7.5, 0), Vector3.new(v * 6.0, v * 0.9, v * 6.0), capBrown, mush)
		voxel(basePos, yaw, Vector3.new(0, v * 8.3, 0), Vector3.new(v * 3.6, v * 0.7, v * 3.6), capDark, mush)
		voxel(basePos, yaw, Vector3.new(v * 1.8, v * 7.1, v * 1.8), Vector3.new(v * 2.0, v * 0.4, v * 2.0), capShine, mush)
		addRootFoliage(basePos, yaw, v * 1.7, mush, true)
		return stemPart
	else
		-- СМОРЧОК (RARE)
		local v = 0.30
		local stem = Color3.fromRGB(240, 228, 202)
		local stemShade = Color3.fromRGB(216, 200, 170)
		local capBase = Color3.fromRGB(142, 102, 58)
		local ridge = Color3.fromRGB(78, 52, 26)
		local pit = Color3.fromRGB(172, 130, 80)
		local stemPart = voxel(basePos, yaw, Vector3.new(0, v * 1.1, 0), Vector3.new(v * 2.8, v * 2.2, v * 2.8), stemShade, mush)
		voxel(basePos, yaw, Vector3.new(0, v * 2.9, 0), Vector3.new(v * 2.4, v * 1.6, v * 2.4), stem, mush)
		voxel(basePos, yaw, Vector3.new(0, v * 4.4, 0), Vector3.new(v * 5.6, v * 1.6, v * 5.6), capBase, mush)
		voxel(basePos, yaw, Vector3.new(0, v * 6.0, 0), Vector3.new(v * 5.0, v * 1.6, v * 5.0), ridge, mush)
		voxel(basePos, yaw, Vector3.new(0, v * 7.5, 0), Vector3.new(v * 4.0, v * 1.4, v * 4.0), capBase, mush)
		voxel(basePos, yaw, Vector3.new(0, v * 8.8, 0), Vector3.new(v * 2.6, v * 1.2, v * 2.6), ridge, mush)
		for _, cell in {
			Vector3.new(v * 2.9, v * 4.6, v * 1.2), Vector3.new(-v * 2.9, v * 4.8, -v * 1.0),
			Vector3.new(v * 1.0, v * 5.8, v * 2.6), Vector3.new(-v * 1.2, v * 6.2, -v * 2.6),
			Vector3.new(v * 2.1, v * 7.4, -v * 0.8), Vector3.new(-v * 2.1, v * 7.6, v * 0.8),
			} do
			voxel(basePos, yaw, cell, Vector3.new(v * 1.1, v * 1.1, v * 1.1), pit, mush)
		end
		addRootFoliage(basePos, yaw, v * 1.6, mush, true)
		return stemPart
	end
end
local busySpots = {}
local MAX_ACTIVE_MUSHROOMS = 52
local RESPAWN_TIME = 10
local function spawnOneMushroom()
	local availableSpots = {}
	for _, spot in spotsFolder:GetChildren() do
		if spot:IsA("BasePart") and not busySpots[spot] then
			table.insert(availableSpots, spot)
		end
	end
	if #availableSpots == 0 then return end
	local chosenSpot = availableSpots[math.random(1, #availableSpots)]
	busySpots[chosenSpot] = true
	local basePos = chosenSpot.Position
	local mush = Instance.new("Model")
	mush.Name = "ActiveMushroom"
	mush.Parent = world
	local chosen = pickRandomMushroom()
	local stemPart = buildMushroomModel(chosen.Id, basePos, mush)
	mush:SetAttribute("MushroomId", chosen.Id)
	mush:SetAttribute("NameEN", chosen.NameEN)
	mush:SetAttribute("NameRU", chosen.NameRU)
	mush:SetAttribute("Rarity", chosen.Rarity)
	mush:SetAttribute("Price", chosen.Price)
	mush:SetAttribute("BaseXP", chosen.BaseXP)
	local xpSign = chosen.BaseXP >= 0 and "+" or ""
	local prompt = Instance.new("ProximityPrompt")
	prompt.ActionText = "Harvest"
	prompt.ObjectText = string.format("%s (%s%d XP)", chosen.NameEN, xpSign, chosen.BaseXP)
	prompt.HoldDuration = 0.6
	prompt.RequiresLineOfSight = false
	prompt.MaxActivationDistance = 9
	prompt.Parent = stemPart
	local collected = false
	prompt.Triggered:Connect(function(player)
		if collected then return end
		local addFn = _G.AddMushroomToInventory
		if type(addFn) == "function" then
			local added = addFn(player, chosen.Id, 1)
			if not added then
				return
			end
		end
		collected = true
		local xpStat = player:FindFirstChild("XP")
		if xpStat then
			xpStat.Value = math.max(0, xpStat.Value + chosen.BaseXP)
		end
		prompt.Enabled = false
		for _, part in mush:GetChildren() do
			if part:IsA("BasePart") then part.Transparency = 1 end
		end
		task.delay(0.4, function()
			mush:Destroy()
		end)
		task.delay(RESPAWN_TIME, function()
			busySpots[chosenSpot] = nil
			spawnOneMushroom()
		end)
	end)
end
for i = 1, MAX_ACTIVE_MUSHROOMS do
	spawnOneMushroom()
end
print("Запущено 52 детализированных воксельных гриба!")
