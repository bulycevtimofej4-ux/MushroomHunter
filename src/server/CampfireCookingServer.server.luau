local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local cookingEvents = ReplicatedStorage:FindFirstChild("CampfireCookingEvents")
if not cookingEvents then
	cookingEvents = Instance.new("Folder")
	cookingEvents.Name = "CampfireCookingEvents"
	cookingEvents.Parent = ReplicatedStorage
end

local openMenuEvent = cookingEvents:FindFirstChild("OpenCookingMenu")
if not openMenuEvent then
	openMenuEvent = Instance.new("RemoteEvent")
	openMenuEvent.Name = "OpenCookingMenu"
	openMenuEvent.Parent = cookingEvents
end

local cookRecipeEvent = cookingEvents:FindFirstChild("CookRecipeEvent")
if not cookRecipeEvent then
	cookRecipeEvent = Instance.new("RemoteEvent")
	cookRecipeEvent.Name = "CookRecipeEvent"
	cookRecipeEvent.Parent = cookingEvents
end

local RECIPES = {
	ForestSkewer = {
		Ingredients = {
			Russula = 3,
		},
		RewardItemId = "ForestSkewer",
		RewardAmount = 1,
	},
	FriedDeathCap = {
		Ingredients = {
			DeathCap = 1,
		},
		RewardItemId = "FriedDeathCap",
		RewardAmount = 1,
	},
}

local function hookPlayerExpBoost(player)
	task.spawn(function()
		local xpVal = player:WaitForChild("XP", 15)
		local leaderstats = player:WaitForChild("leaderstats", 15)
		local levelVal = leaderstats and leaderstats:WaitForChild("Уровень", 15)
		if not (xpVal and levelVal) then return end

		local lastXp = xpVal.Value
		local lastLevel = levelVal.Value
		local isApplyingBonus = false

		xpVal.Changed:Connect(function(newXp)
			if isApplyingBonus then
				lastXp = newXp
				lastLevel = levelVal.Value
				return
			end

			local currentLevel = levelVal.Value
			local gained = 0

			if currentLevel == lastLevel and newXp > lastXp then
				gained = newXp - lastXp
			elseif currentLevel > lastLevel then
				local prevThreshold = lastLevel * 50
				gained = math.max(0, (prevThreshold - lastXp) + newXp)
			end

			local boostEnd = player:GetAttribute("ExpBoostEndTime") or 0
			if gained > 0 and os.time() < boostEnd then
				local bonusXp = math.max(1, math.floor(gained * 0.20 + 0.5))
				isApplyingBonus = true
				local totalXp = xpVal.Value + bonusXp
				while totalXp >= levelVal.Value * 50 do
					totalXp -= levelVal.Value * 50
					levelVal.Value += 1
				end
				xpVal.Value = totalXp
				isApplyingBonus = false
			end

			lastXp = xpVal.Value
			lastLevel = levelVal.Value
		end)
	end)
end

Players.PlayerAdded:Connect(hookPlayerExpBoost)
for _, p in ipairs(Players:GetPlayers()) do
	hookPlayerExpBoost(p)
end

local attachedCampfires = setmetatable({}, { __mode = "k" })

local function attachPromptToCampfire(targetPart)
	if attachedCampfires[targetPart] then return end
	attachedCampfires[targetPart] = true

	for _, old in ipairs(targetPart:GetChildren()) do
		if old:IsA("ProximityPrompt") then
			old:Destroy()
		end
	end

	local prompt = Instance.new("ProximityPrompt")
	prompt.Name = "CampfireCookPrompt"
	prompt.ActionText = "Cook"
	prompt.ObjectText = "Campfire"
	prompt.KeyboardKeyCode = Enum.KeyCode.E
	prompt.HoldDuration = 0.4
	prompt.MaxActivationDistance = 12
	prompt.RequiresLineOfSight = false
	prompt.Parent = targetPart

	prompt.Triggered:Connect(function(player)
		openMenuEvent:FireClient(player, targetPart.Position)
	end)
end

local function scanForCampfires()
	local prop = workspace:FindFirstChild("CampFireProp", true)
	if prop then
		local wood = prop:FindFirstChild("Camp_Fire.Wood", true)
		if wood and wood:IsA("BasePart") then
			attachPromptToCampfire(wood)
			return
		end
		local anyPart = prop:FindFirstChildWhichIsA("BasePart", true)
		if anyPart then
			attachPromptToCampfire(anyPart)
			return
		end
	end

	for _, obj in ipairs(workspace:GetDescendants()) do
		if obj:IsA("Fire") and obj.Parent and obj.Parent:IsA("BasePart") then
			attachPromptToCampfire(obj.Parent)
		end
	end
end

scanForCampfires()
workspace.DescendantAdded:Connect(function(desc)
	if desc.Name == "CampFireProp" or desc.Name == "Camp_Fire.Wood" or desc:IsA("Fire") then
		task.defer(scanForCampfires)
	end
end)

cookRecipeEvent.OnServerEvent:Connect(function(player, recipeId)
	if type(recipeId) ~= "string" then return end
	local recipe = RECIPES[recipeId]
	if not recipe then return end

	local invFolder = player:FindFirstChild("MushroomInventory")
	local leaderstats = player:FindFirstChild("leaderstats")
	local bagStat = leaderstats and leaderstats:FindFirstChild("Грибы")
	if not (invFolder and bagStat) then return end

	local totalRequired = 0
	for mushroomId, reqCount in pairs(recipe.Ingredients) do
		local valObj = invFolder:FindFirstChild(mushroomId)
		if not valObj or valObj.Value < reqCount then
			return
		end
		totalRequired += reqCount
	end

	local grantFn = _G.GrantPlayerItem
	if type(grantFn) ~= "function" then return end

	for mushroomId, reqCount in pairs(recipe.Ingredients) do
		local valObj = invFolder:FindFirstChild(mushroomId)
		valObj.Value -= reqCount
	end
	bagStat.Value = math.max(0, bagStat.Value - totalRequired)

	grantFn(player, recipe.RewardItemId, recipe.RewardAmount)
end)
