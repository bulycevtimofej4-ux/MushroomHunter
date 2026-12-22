local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local atlasRemote = ReplicatedStorage:FindFirstChild("AtlasRemote") or Instance.new("RemoteEvent")
atlasRemote.Name = "AtlasRemote"
atlasRemote.Parent = ReplicatedStorage

local MUSHROOM_REWARDS = {
	DeathCap      = { Coins = 10,  XP = 15 },
	FlyAgaric     = { Coins = 15,  XP = 15 },
	Russula       = { Coins = 15,  XP = 20 },
	SlipperyJack  = { Coins = 25,  XP = 30 },
	MossBolete    = { Coins = 30,  XP = 35 },
	Parasol       = { Coins = 35,  XP = 40 },
	HoneyFungus   = { Coins = 40,  XP = 45 },
	SaffronCap    = { Coins = 60,  XP = 65 },
	WoollyMilkcap = { Coins = 75,  XP = 80 },
	WhiteMilkcap  = { Coins = 100, XP = 100 },
	Porcini       = { Coins = 120, XP = 120 },
	Morel         = { Coins = 250, XP = 200 },
}

local ALL_IDS = {
	"DeathCap", "FlyAgaric", "Russula", "SlipperyJack",
	"MossBolete", "Parasol", "HoneyFungus", "SaffronCap",
	"WoollyMilkcap", "WhiteMilkcap", "Porcini", "Morel",
}

local function updateAtlasProgress(player)
	local discFolder = player:FindFirstChild("DiscoveredMushrooms")
	if not discFolder then return end

	local count = 0
	for _, id in ipairs(ALL_IDS) do
		local flag = discFolder:FindFirstChild(id)
		if flag and flag.Value == true then
			count += 1
		end
	end

	player:SetAttribute("AtlasDiscoveredCount", count)
	player:SetAttribute("AtlasCompleteBonus", count >= #ALL_IDS)
end

local function setupPlayerAtlas(player)
	local discFolder = player:FindFirstChild("DiscoveredMushrooms") or Instance.new("Folder")
	discFolder.Name = "DiscoveredMushrooms"
	discFolder.Parent = player

	local claimedFolder = player:FindFirstChild("ClaimedAtlasRewards") or Instance.new("Folder")
	claimedFolder.Name = "ClaimedAtlasRewards"
	claimedFolder.Parent = player

	for _, id in ipairs(ALL_IDS) do
		local dVal = discFolder:FindFirstChild(id) or Instance.new("BoolValue")
		dVal.Name = id
		dVal.Parent = discFolder

		local cVal = claimedFolder:FindFirstChild(id) or Instance.new("BoolValue")
		cVal.Name = id
		cVal.Parent = claimedFolder

		dVal.Changed:Connect(function()
			updateAtlasProgress(player)
		end)
	end

	task.spawn(function()
		local mushroomInv = player:WaitForChild("MushroomInventory", 20)
		if not mushroomInv then return end

		for _, id in ipairs(ALL_IDS) do
			local invVal = mushroomInv:WaitForChild(id, 10)
			if invVal and invVal:IsA("IntValue") then
				if invVal.Value > 0 and not discFolder[id].Value then
					discFolder[id].Value = true
				end

				local lastAmount = invVal.Value
				invVal.Changed:Connect(function(newAmount)
					if newAmount > lastAmount then
						if not discFolder[id].Value then
							discFolder[id].Value = true
							atlasRemote:FireClient(player, "Discovered", id)
						end
					end
					lastAmount = newAmount
				end)
			end
		end

		updateAtlasProgress(player)
	end)
end

atlasRemote.OnServerEvent:Connect(function(player, action, targetId)
	local discFolder = player:FindFirstChild("DiscoveredMushrooms")
	local claimedFolder = player:FindFirstChild("ClaimedAtlasRewards")
	local leaderstats = player:FindFirstChild("leaderstats")
	local xpVal = player:FindFirstChild("XP")

	if not discFolder or not claimedFolder or not leaderstats then return end

	local function claimSingle(id)
		local reward = MUSHROOM_REWARDS[id]
		local isDisc = discFolder:FindFirstChild(id)
		local isClaimed = claimedFolder:FindFirstChild(id)

		if reward and isDisc and isDisc.Value and isClaimed and not isClaimed.Value then
			isClaimed.Value = true
			if leaderstats:FindFirstChild("Монеты") then
				leaderstats["Монеты"].Value += reward.Coins
			end
			if xpVal then
				xpVal.Value += reward.XP
			end
			return true
		end
		return false
	end

	if action == "Claim" and type(targetId) == "string" then
		claimSingle(targetId)
	elseif action == "ClaimAll" then
		for _, id in ipairs(ALL_IDS) do
			claimSingle(id)
		end
	end
end)

Players.PlayerAdded:Connect(setupPlayerAtlas)
for _, p in ipairs(Players:GetPlayers()) do
	setupPlayerAtlas(p)
end
