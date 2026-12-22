local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local itemEvents = ReplicatedStorage:FindFirstChild("ItemInventoryEvents")
if not itemEvents then
	itemEvents = Instance.new("Folder")
	itemEvents.Name = "ItemInventoryEvents"
	itemEvents.Parent = ReplicatedStorage
end

local equipEvent = itemEvents:FindFirstChild("EquipItemEvent")
if not equipEvent then
	equipEvent = Instance.new("RemoteEvent")
	equipEvent.Name = "EquipItemEvent"
	equipEvent.Parent = itemEvents
end

local ITEM_CATALOG = {
	StarterLantern = {
		Category = "Accessory",
		Slot = "Hand",
		Consumable = false,
		WalkSpeedBonus = 0,
	},
	ForestSkewer = {
		Category = "Food",
		Consumable = true,
		BuffDuration = 600, -- 10 минут баффа +20% EXP
	},
	FriedDeathCap = {
		Category = "Food",
		Consumable = true,
		BuffDuration = 0, -- Ничего не даёт
	},
	ForestBoots = {
		Category = "Gear",
		Slot = "Feet",
		Consumable = false,
		WalkSpeedBonus = 3,
	},
	GoldenBasket = {
		Category = "Cosmetic",
		Slot = "Hand",
		Consumable = false,
		WalkSpeedBonus = 0,
	},
}

_G.GrantPlayerItem = function(player, itemId, amount)
	local meta = ITEM_CATALOG[itemId]
	if not player or not meta then return false end
	local ownedFolder = player:FindFirstChild("OwnedItems")
	if not ownedFolder then return false end

	local addCount = math.max(1, math.floor(amount or 1))
	local existing = ownedFolder:FindFirstChild(itemId)

	if meta.Consumable then
		if existing and existing:IsA("IntValue") then
			existing.Value += addCount
		else
			if existing then existing:Destroy() end
			local countVal = Instance.new("IntValue")
			countVal.Name = itemId
			countVal.Value = addCount
			countVal.Parent = ownedFolder
		end
	else
		if not existing then
			local tag = Instance.new("BoolValue")
			tag.Name = itemId
			tag.Value = true
			tag.Parent = ownedFolder
		end
	end

	return true
end

_G.HasPlayerItem = function(player, itemId)
	local ownedFolder = player and player:FindFirstChild("OwnedItems")
	local obj = ownedFolder and ownedFolder:FindFirstChild(itemId)
	if not obj then return false end
	if obj:IsA("IntValue") then
		return obj.Value > 0
	end
	return true
end

local function removeLanternTool(player)
	if player.Character then
		local existing = player.Character:FindFirstChild("HunterLanternTool")
		if existing then existing:Destroy() end
	end
	local backpack = player:FindFirstChild("Backpack")
	if backpack then
		local inBag = backpack:FindFirstChild("HunterLanternTool")
		if inBag then inBag:Destroy() end
	end
end

local function equipLanternTool(player, character)
	if character:FindFirstChild("HunterLanternTool") then return end
	removeLanternTool(player)

	local humanoid = character:FindFirstChildWhichIsA("Humanoid")
	local rootPart = character:FindFirstChild("HumanoidRootPart")
	if not humanoid or not rootPart then return end

	local tool = Instance.new("Tool")
	tool.Name = "HunterLanternTool"
	tool.CanBeDropped = false
	tool.RequiresHandle = true

	local handle = Instance.new("Part")
	handle.Name = "Handle"
	handle.Size = Vector3.new(0.2, 0.2, 0.2)
	handle.Transparency = 1
	handle.CanCollide = false
	handle.CanQuery = false
	handle.CanTouch = false
	handle.Massless = true
	handle.CFrame = rootPart.CFrame
	handle.Parent = tool

	tool.Grip = CFrame.new(0, 0, -0.1)

	local function makePart(name, size, color, material, relCFrame)
		local p = Instance.new("Part")
		p.Name = name
		p.Size = size
		p.Color = color
		p.Material = material
		p.CanCollide = false
		p.CanQuery = false
		p.CanTouch = false
		p.Massless = true
		p.CFrame = handle.CFrame * relCFrame
		p.Parent = tool

		local weld = Instance.new("WeldConstraint")
		weld.Part0 = handle
		weld.Part1 = p
		weld.Parent = p
		return p
	end

	local metalColor = Color3.fromRGB(36, 38, 44)
	local glowColor = Color3.fromRGB(240, 185, 95)

	makePart("HandleTop", Vector3.new(0.12, 0.12, 0.5), metalColor, Enum.Material.Metal, CFrame.new(0, 0, 0))
	makePart("HandleFront", Vector3.new(0.12, 0.35, 0.12), metalColor, Enum.Material.Metal, CFrame.new(0, -0.18, -0.2))
	makePart("HandleBack", Vector3.new(0.12, 0.35, 0.12), metalColor, Enum.Material.Metal, CFrame.new(0, -0.18, 0.2))

	makePart("CapTop", Vector3.new(0.45, 0.16, 0.45), metalColor, Enum.Material.SmoothPlastic, CFrame.new(0, -0.38, 0))
	makePart("CapRoof", Vector3.new(0.75, 0.18, 0.75), metalColor, Enum.Material.SmoothPlastic, CFrame.new(0, -0.52, 0))

	local bulb = makePart("Bulb", Vector3.new(0.52, 0.62, 0.52), glowColor, Enum.Material.Neon, CFrame.new(0, -0.9, 0))

	local strutOffsets = {
		Vector3.new(0.26, -0.9, 0.26),
		Vector3.new(-0.26, -0.9, 0.26),
		Vector3.new(0.26, -0.9, -0.26),
		Vector3.new(-0.26, -0.9, -0.26),
	}
	for i, pos in ipairs(strutOffsets) do
		makePart("Strut" .. i, Vector3.new(0.1, 0.64, 0.1), metalColor, Enum.Material.SmoothPlastic, CFrame.new(pos))
	end

	makePart("Base", Vector3.new(0.68, 0.16, 0.68), metalColor, Enum.Material.SmoothPlastic, CFrame.new(0, -1.26, 0))

	local light = Instance.new("PointLight")
	light.Name = "LanternGlow"
	light.Color = Color3.fromRGB(255, 195, 100)
	light.Brightness = 1.1
	light.Range = 15
	light.Shadows = true
	light.Parent = bulb

	tool.Unequipped:Connect(function()
		if player:GetAttribute("EquippedHand") == "StarterLantern" then
			player:SetAttribute("EquippedHand", "")
		end
		if player:GetAttribute("EquippedItem") == "StarterLantern" then
			player:SetAttribute("EquippedItem", player:GetAttribute("EquippedFeet") or "")
		end
		task.defer(function()
			if tool and tool.Parent then
				tool:Destroy()
			end
		end)
	end)

	tool.Parent = player:WaitForChild("Backpack")
	humanoid:EquipTool(tool)
end

local function applyEquippedEffects(player, character)
	if not character then return end
	local humanoid = character:FindFirstChildWhichIsA("Humanoid")
	if not humanoid then return end

	local equippedHand = player:GetAttribute("EquippedHand") or ""
	local equippedFeet = player:GetAttribute("EquippedFeet") or ""

	local handMeta = ITEM_CATALOG[equippedHand]
	local feetMeta = ITEM_CATALOG[equippedFeet]
	local bonus = ((handMeta and handMeta.WalkSpeedBonus) or 0) + ((feetMeta and feetMeta.WalkSpeedBonus) or 0)

	character:SetAttribute("ItemSpeedBonus", bonus)
	if bonus > 0 and humanoid.WalkSpeed < 11 + bonus then
		humanoid.WalkSpeed = 11 + bonus
	elseif bonus == 0 and humanoid.WalkSpeed > 11 and humanoid.WalkSpeed <= 15 then
		humanoid.WalkSpeed = 11
	end

	if equippedHand == "StarterLantern" then
		equipLanternTool(player, character)
	else
		removeLanternTool(player)
	end
end

local function setupPlayer(player)
	local ownedFolder = player:FindFirstChild("OwnedItems")
	if not ownedFolder then
		ownedFolder = Instance.new("Folder")
		ownedFolder.Name = "OwnedItems"
		ownedFolder.Parent = player
	end

	if player:GetAttribute("EquippedHand") == nil then
		player:SetAttribute("EquippedHand", "")
	end
	if player:GetAttribute("EquippedFeet") == nil then
		player:SetAttribute("EquippedFeet", "")
	end
	if player:GetAttribute("EquippedItem") == nil then
		player:SetAttribute("EquippedItem", "")
	end

	local legacy = player:GetAttribute("EquippedItem") or ""
	if legacy ~= "" and ITEM_CATALOG[legacy] then
		if ITEM_CATALOG[legacy].Slot == "Feet" and player:GetAttribute("EquippedFeet") == "" then
			player:SetAttribute("EquippedFeet", legacy)
		elseif ITEM_CATALOG[legacy].Slot == "Hand" and player:GetAttribute("EquippedHand") == "" then
			player:SetAttribute("EquippedHand", legacy)
		end
	end

	_G.GrantPlayerItem(player, "StarterLantern", 1)

	player.CharacterAdded:Connect(function(char)
		task.wait(0.25)
		applyEquippedEffects(player, char)
	end)

	if player.Character then
		applyEquippedEffects(player, player.Character)
	end
end

Players.PlayerAdded:Connect(setupPlayer)
for _, p in ipairs(Players:GetPlayers()) do
	setupPlayer(p)
end

equipEvent.OnServerEvent:Connect(function(player, itemId)
	if type(itemId) ~= "string" then return end
	local meta = ITEM_CATALOG[itemId]
	if not meta or not _G.HasPlayerItem(player, itemId) then return end

	if meta.Consumable then
		local ownedFolder = player:FindFirstChild("OwnedItems")
		local countVal = ownedFolder and ownedFolder:FindFirstChild(itemId)
		if countVal and countVal:IsA("IntValue") and countVal.Value > 0 then
			countVal.Value -= 1
			if countVal.Value <= 0 then
				countVal:Destroy()
			end

			if (meta.BuffDuration or 0) > 0 then
				local now = os.time()
				local currentEnd = player:GetAttribute("ExpBoostEndTime") or 0
				local newEnd = math.max(now, currentEnd) + meta.BuffDuration
				player:SetAttribute("ExpBoostEndTime", newEnd)
				player:SetAttribute("ExpBoostRemaining", newEnd - now)
			end
		end
		return
	end

	local attrName = (meta.Slot == "Feet") and "EquippedFeet" or "EquippedHand"
	local currentInSlot = player:GetAttribute(attrName) or ""

	if currentInSlot == itemId then
		player:SetAttribute(attrName, "")
	else
		player:SetAttribute(attrName, itemId)
	end

	local handNow = player:GetAttribute("EquippedHand") or ""
	local feetNow = player:GetAttribute("EquippedFeet") or ""
	player:SetAttribute("EquippedItem", handNow ~= "" and handNow or feetNow)

	applyEquippedEffects(player, player.Character)
end)
