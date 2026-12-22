local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local ADMIN_NAMES = {
	["clockinferno"] = true, -- проверка без учета регистра
}

local ADMIN_IDS = {
	[game.CreatorId] = true,
	-- Можешь вписать сюда свой цифровой UserId для 100% надежности
}

local function isAdmin(player)
	if not player then return false end
	local nameLower = string.lower(player.Name)
	local displayLower = string.lower(player.DisplayName)
	return ADMIN_NAMES[nameLower] == true
		or ADMIN_NAMES[displayLower] == true
		or ADMIN_IDS[player.UserId] == true
end

local adminFolder = ReplicatedStorage:FindFirstChild("AdminNet") or Instance.new("Folder")
adminFolder.Name = "AdminNet"
adminFolder.Parent = ReplicatedStorage

local adminEvent = adminFolder:FindFirstChild("AdminCommand") or Instance.new("RemoteEvent")
adminEvent.Name = "AdminCommand"
adminEvent.Parent = adminFolder

local function setupAdminTag(player)
	player:SetAttribute("IsAdmin", isAdmin(player))
end

Players.PlayerAdded:Connect(setupAdminTag)
for _, p in ipairs(Players:GetPlayers()) do
	setupAdminTag(p)
end

local function giveMushroom(player, possibleIds, amount)
	amount = amount or 1
	local invFolder = player:FindFirstChild("MushroomInventory")
	local leaderstats = player:FindFirstChild("leaderstats")
	local bagStat = leaderstats and leaderstats:FindFirstChild("Грибы")
	if not invFolder then return end

	local targetVal = nil
	for _, id in ipairs(possibleIds) do
		local found = invFolder:FindFirstChild(id)
		if found and (found:IsA("IntValue") or found:IsA("NumberValue")) then
			targetVal = found
			break
		end
	end

	if not targetVal then
		targetVal = Instance.new("IntValue")
		targetVal.Name = possibleIds[1]
		targetVal.Value = 0
		targetVal.Parent = invFolder
	end

	targetVal.Value += amount
	if bagStat then
		bagStat.Value += amount
	end
end

adminEvent.OnServerEvent:Connect(function(player, action, arg1, arg2)
	if not isAdmin(player) then return end

	if action == "GiveItem" then
		if _G.GrantPlayerItem then
			_G.GrantPlayerItem(player, arg1, arg2 or 1)
		end

	elseif action == "GiveMushroom" then
		if arg1 == "FlyAgaric" then
			giveMushroom(player, {"FlyAgaric", "RedMushroom", "Amanita", "Мухомор"}, arg2 or 1)
		elseif arg1 == "ForestMushroom" then
			giveMushroom(player, {"ForestMushroom", "BrownMushroom", "Лесной гриб"}, arg2 or 1)
		elseif arg1 == "Porcini" then
			giveMushroom(player, {"Porcini", "WhiteMushroom", "Cep", "Белый гриб"}, arg2 or 1)
		end

	elseif action == "AddExp" then
		local xpVal = player:FindFirstChild("XP")
		local leaderstats = player:FindFirstChild("leaderstats")
		local levelVal = leaderstats and leaderstats:FindFirstChild("Уровень")

		if xpVal and levelVal then
			local addAmount = arg1 or 100
			local boostEnd = player:GetAttribute("ExpBoostEndTime") or 0
			if os.time() < boostEnd then
				addAmount = math.floor(addAmount * 1.2 + 0.5)
			end

			local totalXp = xpVal.Value + addAmount
			while totalXp >= levelVal.Value * 50 do
				totalXp -= levelVal.Value * 50
				levelVal.Value += 1
			end
			xpVal.Value = totalXp
		end

	elseif action == "SetSpeed" then
		local char = player.Character
		local hum = char and char:FindFirstChildWhichIsA("Humanoid")
		if hum then
			hum.WalkSpeed = arg1 or 35
		end

	elseif action == "SetBuff" then
		local now = os.time()
		local duration = arg1 or 300
		if duration <= 0 then
			player:SetAttribute("ExpBoostEndTime", 0)
			player:SetAttribute("ExpBoostRemaining", 0)
		else
			player:SetAttribute("ExpBoostEndTime", now + duration)
			player:SetAttribute("ExpBoostRemaining", duration)
		end
	end
end)
