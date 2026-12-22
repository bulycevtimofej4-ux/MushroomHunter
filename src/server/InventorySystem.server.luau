local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local inventoryFolder = ReplicatedStorage:FindFirstChild("InventoryEvents")
if not inventoryFolder then
	inventoryFolder = Instance.new("Folder")
	inventoryFolder.Name = "InventoryEvents"
	inventoryFolder.Parent = ReplicatedStorage
end

local notifyEvent = inventoryFolder:FindFirstChild("InventoryNotify")
if not notifyEvent then
	notifyEvent = Instance.new("RemoteEvent")
	notifyEvent.Name = "InventoryNotify"
	notifyEvent.Parent = inventoryFolder
end

-- Все 12 видов грибов с точными ценами
local MUSHROOM_TYPES = {
	DeathCap      = { DisplayName = "Death Cap",        Price = 0,  Rarity = "Common" },
	FlyAgaric     = { DisplayName = "Fly Agaric",       Price = 3,  Rarity = "Common" },
	Russula       = { DisplayName = "Russula",          Price = 5,  Rarity = "Common" },
	SlipperyJack  = { DisplayName = "Slippery Jack",    Price = 9,  Rarity = "Common" },
	MossBolete    = { DisplayName = "Moss Bolete",      Price = 10, Rarity = "Common" },
	Parasol       = { DisplayName = "Parasol",          Price = 12, Rarity = "Common" },
	HoneyFungus   = { DisplayName = "Honey Fungus",     Price = 14, Rarity = "Common" },
	SaffronCap    = { DisplayName = "Saffron Milk Cap", Price = 18, Rarity = "Uncommon" },
	WoollyMilkcap = { DisplayName = "Woolly Milkcap",   Price = 20, Rarity = "Uncommon" },
	WhiteMilkcap  = { DisplayName = "White Milkcap",    Price = 25, Rarity = "Uncommon" },
	Porcini       = { DisplayName = "Porcini",          Price = 28, Rarity = "Uncommon" },
	Morel         = { DisplayName = "Morel",            Price = 35, Rarity = "Rare" },
}

local DEFAULT_CAPACITY = 15

local function setupInventory(player)
	local inv = Instance.new("Folder")
	inv.Name = "MushroomInventory"
	inv.Parent = player

	local maxCap = Instance.new("IntValue")
	maxCap.Name = "BackpackCapacity"
	maxCap.Value = DEFAULT_CAPACITY
	maxCap.Parent = player

	local function updateTotal()
		local leaderstats = player:FindFirstChild("leaderstats")
		local totalStat = leaderstats and leaderstats:FindFirstChild("Грибы")
		if not totalStat then return end

		local sum = 0
		for _, child in inv:GetChildren() do
			if child:IsA("IntValue") then
				sum += child.Value
			end
		end
		totalStat.Value = sum
	end

	for id, _ in MUSHROOM_TYPES do
		local itemVal = Instance.new("IntValue")
		itemVal.Name = id
		itemVal.Value = 0
		itemVal.Parent = inv
		itemVal.Changed:Connect(updateTotal)
	end

	inv.ChildAdded:Connect(function(child)
		if child:IsA("IntValue") then
			child.Changed:Connect(updateTotal)
			updateTotal()
		end
	end)
end

Players.PlayerAdded:Connect(setupInventory)
for _, p in Players:GetPlayers() do
	if not p:FindFirstChild("MushroomInventory") then
		setupInventory(p)
	end
end

_G.AddMushroomToInventory = function(player, mushroomId, amount)
	amount = amount or 1
	local inv = player:FindFirstChild("MushroomInventory")
	local maxCap = player:FindFirstChild("BackpackCapacity")
	local leaderstats = player:FindFirstChild("leaderstats")
	local totalStat = leaderstats and leaderstats:FindFirstChild("Грибы")

	if not inv or not maxCap or not totalStat then return false end

	if totalStat.Value + amount > maxCap.Value then
		notifyEvent:FireClient(player, "Backpack is full! (" .. totalStat.Value .. "/" .. maxCap.Value .. ")", Color3.fromRGB(235, 95, 85))
		return false
	end

	local item = inv:FindFirstChild(mushroomId)
	if not item then
		item = Instance.new("IntValue")
		item.Name = mushroomId
		item.Value = 0
		item.Parent = inv
	end

	item.Value += amount
	local info = MUSHROOM_TYPES[mushroomId]
	local title = info and info.DisplayName or mushroomId
	local toastColor = (mushroomId == "DeathCap") and Color3.fromRGB(185, 210, 120) or Color3.fromRGB(165, 235, 130)
	notifyEvent:FireClient(player, "+" .. amount .. " " .. title, toastColor)
	return true
end
