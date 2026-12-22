local Players = game:GetService("Players")
local DataStoreService = game:GetService("DataStoreService")
local RunService = game:GetService("RunService")

local playerDataStore = DataStoreService:GetDataStore("MushroomHunter_Save_v2")

local MUSHROOM_IDS = {
	"DeathCap",
	"FlyAgaric",
	"Russula",
	"SlipperyJack",
	"MossBolete",
	"Parasol",
	"HoneyFungus",
	"SaffronCap",
	"WoollyMilkcap",
	"WhiteMilkcap",
	"Porcini",
	"Morel",
}

local loadedPlayers = {}

local function savePlayerData(player)
	if not loadedPlayers[player.UserId] then
		return
	end

	local leaderstats = player:FindFirstChild("leaderstats")
	local mushroomInv = player:FindFirstChild("MushroomInventory")
	local ownedItems = player:FindFirstChild("OwnedItems")
	local xpVal = player:FindFirstChild("XP")
	local capVal = player:FindFirstChild("BackpackCapacity")

	if not leaderstats or not mushroomInv then
		return
	end

	local mushroomsData = {}
	for _, id in ipairs(MUSHROOM_IDS) do
		local valObj = mushroomInv:FindFirstChild(id)
		mushroomsData[id] = valObj and valObj.Value or 0
	end

	local itemsData = {}
	if ownedItems then
		for _, itemObj in ipairs(ownedItems:GetChildren()) do
			if itemObj:IsA("IntValue") or itemObj:IsA("NumberValue") then
				itemsData[itemObj.Name] = itemObj.Value
			elseif itemObj:IsA("BoolValue") then
				itemsData[itemObj.Name] = itemObj.Value and 1 or 0
			end
		end
	end

	local boostEnd = player:GetAttribute("ExpBoostEndTime") or 0
	local remainingBoost = math.max(0, boostEnd - os.time())

	local dataToSave = {
		Coins = leaderstats:FindFirstChild("Монеты") and leaderstats["Монеты"].Value or 0,
		Level = leaderstats:FindFirstChild("Уровень") and leaderstats["Уровень"].Value or 1,
		XP = xpVal and xpVal.Value or 0,
		BackpackCapacity = capVal and capVal.Value or 15,
		Mushrooms = mushroomsData,
		OwnedItems = itemsData,
		EquippedHand = player:GetAttribute("EquippedHand") or "",
		EquippedFeet = player:GetAttribute("EquippedFeet") or "",
		RemainingBoostSeconds = remainingBoost,
	}

	local key = "Player_" .. tostring(player.UserId)
	for attempt = 1, 3 do
		local ok, err = pcall(function()
			playerDataStore:SetAsync(key, dataToSave)
		end)
		if ok then
			break
		else
			warn("[PlayerDataStore] Save attempt " .. attempt .. " failed:", err)
			task.wait(1)
		end
	end
end

local function loadPlayerData(player)
	local leaderstats = player:WaitForChild("leaderstats", 15)
	local mushroomInv = player:WaitForChild("MushroomInventory", 15)
	local ownedItems = player:WaitForChild("OwnedItems", 15)
	local xpVal = player:WaitForChild("XP", 15)
	local capVal = player:WaitForChild("BackpackCapacity", 15)

	if not leaderstats or not mushroomInv then
		return
	end

	local key = "Player_" .. tostring(player.UserId)
	local ok, savedData = pcall(function()
		return playerDataStore:GetAsync(key)
	end)

	if ok and type(savedData) == "table" then
		if leaderstats:FindFirstChild("Монеты") then
			leaderstats["Монеты"].Value = savedData.Coins or 0
		end
		if leaderstats:FindFirstChild("Уровень") then
			leaderstats["Уровень"].Value = math.max(1, savedData.Level or 1)
		end
		if xpVal then
			xpVal.Value = savedData.XP or 0
		end
		if capVal then
			capVal.Value = math.max(15, savedData.BackpackCapacity or 15)
		end

		local totalMushrooms = 0
		if type(savedData.Mushrooms) == "table" then
			for _, id in ipairs(MUSHROOM_IDS) do
				local valObj = mushroomInv:FindFirstChild(id)
				if valObj then
					local count = savedData.Mushrooms[id] or 0
					valObj.Value = count
					totalMushrooms += count
				end
			end
		end

		if leaderstats:FindFirstChild("Грибы") then
			leaderstats["Грибы"].Value = totalMushrooms
		end

		if ownedItems and type(savedData.OwnedItems) == "table" then
			for itemName, count in pairs(savedData.OwnedItems) do
				if count > 0 then
					local existing = ownedItems:FindFirstChild(itemName)
					if existing then
						if existing:IsA("BoolValue") then
							existing.Value = true
						else
							existing.Value = count
						end
					else
						local newVal = Instance.new("IntValue")
						newVal.Name = itemName
						newVal.Value = count
						newVal.Parent = ownedItems
					end
				end
			end
		end

		if savedData.EquippedHand and savedData.EquippedHand ~= "" then
			player:SetAttribute("EquippedHand", savedData.EquippedHand)
		end
		if savedData.EquippedFeet and savedData.EquippedFeet ~= "" then
			player:SetAttribute("EquippedFeet", savedData.EquippedFeet)
		end

		if savedData.RemainingBoostSeconds and savedData.RemainingBoostSeconds > 0 then
			player:SetAttribute("ExpBoostEndTime", os.time() + savedData.RemainingBoostSeconds)
		end
	end

	loadedPlayers[player.UserId] = true
end

Players.PlayerAdded:Connect(function(player)
	task.spawn(loadPlayerData, player)
end)

for _, player in ipairs(Players:GetPlayers()) do
	task.spawn(loadPlayerData, player)
end

Players.PlayerRemoving:Connect(function(player)
	savePlayerData(player)
	loadedPlayers[player.UserId] = nil
end)

game:BindToClose(function()
	if RunService:IsStudio() then
		task.wait(1)
		return
	end
	for _, player in ipairs(Players:GetPlayers()) do
		task.spawn(savePlayerData, player)
	end
	task.wait(2.5)
end)

task.spawn(function()
	while true do
		task.wait(90)
		for _, player in ipairs(Players:GetPlayers()) do
			task.spawn(savePlayerData, player)
		end
	end
end)
