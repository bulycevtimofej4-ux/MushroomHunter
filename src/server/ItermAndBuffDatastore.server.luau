local Players = game:GetService("Players")
local DataStoreService = game:GetService("DataStoreService")

local Store = DataStoreService:GetDataStore("MushroomHunter_ItemsBuffs_v1")
local LoadedPlayers = {}

-- Загрузка данных при входе игрока
local function loadPlayerData(player)
	local ownedFolder = player:WaitForChild("OwnedItems", 15)
	if not ownedFolder then return end

	-- Ждем пару кадров, чтобы ItemInventoryServer завершил стартовую инициализацию
	task.wait(0.3)

	local success, data = pcall(function()
		return Store:GetAsync("Player_" .. player.UserId)
	end)

	if success and type(data) == "table" then
		-- 1. Восстанавливаем все предметы (шашлыки, сапоги, золотую корзинку и т.д.)
		if type(data.Items) == "table" then
			for itemId, value in pairs(data.Items) do
				if type(value) == "number" and value > 0 then
					local existing = ownedFolder:FindFirstChild(itemId)
					if existing and existing:IsA("IntValue") then
						existing.Value = value
					else
						if existing then existing:Destroy() end
						local valObj = Instance.new("IntValue")
						valObj.Name = itemId
						valObj.Value = value
						valObj.Parent = ownedFolder
					end
				elseif value == true then
					if not ownedFolder:FindFirstChild(itemId) then
						local tag = Instance.new("BoolValue")
						tag.Name = itemId
						tag.Value = true
						tag.Parent = ownedFolder
					end
				end
			end
		end

		-- 2. Восстанавливаем надетый предмет (сапоги, фонарь, корзинку)
		if type(data.EquippedItem) == "string" and data.EquippedItem ~= "" then
			player:SetAttribute("EquippedItem", data.EquippedItem)

			-- Применяем бонус скорости от сапог, если персонаж уже загрузился
			local char = player.Character
			local hum = char and char:FindFirstChildWhichIsA("Humanoid")
			if data.EquippedItem == "ForestBoots" then
				if char then char:SetAttribute("ItemSpeedBonus", 3) end
				if hum and hum.WalkSpeed < 14 then
					hum.WalkSpeed = 14
				end
			end
		end

		-- 3. Восстанавливаем бафф опыта (сохраняется чистый остаток секунд, даже если игрок был оффлайн)
		if type(data.BuffRemaining) == "number" and data.BuffRemaining > 0 then
			local newEnd = os.time() + math.floor(data.BuffRemaining)
			player:SetAttribute("ExpBoostEndTime", newEnd)
			player:SetAttribute("ExpBoostRemaining", math.floor(data.BuffRemaining))
		end
	end

	LoadedPlayers[player.UserId] = true
end

-- Сохранение данных игрока
local function savePlayerData(player)
	-- Защита от перезаписи пустыми данными, если игрок вышел до завершения загрузки
	if not LoadedPlayers[player.UserId] then return end

	local ownedFolder = player:FindFirstChild("OwnedItems")
	if not ownedFolder then return end

	local itemsToSave = {}
	for _, child in ipairs(ownedFolder:GetChildren()) do
		if child:IsA("IntValue") and child.Value > 0 then
			itemsToSave[child.Name] = child.Value
		elseif child:IsA("BoolValue") and child.Value == true then
			itemsToSave[child.Name] = true
		end
	end

	local endTime = player:GetAttribute("ExpBoostEndTime") or 0
	local remainingBuff = math.max(0, endTime - os.time())

	local payload = {
		Items = itemsToSave,
		EquippedItem = player:GetAttribute("EquippedItem") or "",
		BuffRemaining = remainingBuff,
	}

	pcall(function()
		Store:SetAsync("Player_" .. player.UserId, payload)
	end)
end

Players.PlayerAdded:Connect(loadPlayerData)
for _, p in ipairs(Players:GetPlayers()) do
	task.spawn(loadPlayerData, p)
end

Players.PlayerRemoving:Connect(function(player)
	savePlayerData(player)
	LoadedPlayers[player.UserId] = nil
end)

-- Обязательное сохранение всех игроков при закрытии/перезапуске сервера
game:BindToClose(function()
	for _, player in ipairs(Players:GetPlayers()) do
		savePlayerData(player)
	end
end)
