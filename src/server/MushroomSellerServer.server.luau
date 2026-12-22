local Workspace = game:GetService("Workspace")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local sellNotifyEvent = ReplicatedStorage:FindFirstChild("SellNotifyEvent")
if not sellNotifyEvent then
	sellNotifyEvent = Instance.new("RemoteEvent")
	sellNotifyEvent.Name = "SellNotifyEvent"
	sellNotifyEvent.Parent = ReplicatedStorage
end

local npc = Workspace:WaitForChild("MushroomBuyer", 15)
if not npc then
	warn("[MushroomSeller] Модель 'MushroomBuyer' не найдена в Workspace!")
	return
end

local rootPart = npc:FindFirstChild("HumanoidRootPart") or npc:FindFirstChildWhichIsA("BasePart")
if not rootPart then return end

-- Точные цены для всех 12 видов грибов (поганка = 0 монет)
local PRICES = {
	DeathCap      = 0,
	FlyAgaric     = 3,
	Russula       = 5,
	SlipperyJack  = 9,
	MossBolete    = 10,
	Parasol       = 12,
	HoneyFungus   = 14,
	SaffronCap    = 18,
	WoollyMilkcap = 20,
	WhiteMilkcap  = 25,
	Porcini       = 28,
	Morel         = 35,
}

local head = npc:FindFirstChild("Head") or rootPart
local billboard = Instance.new("BillboardGui")
billboard.Name = "BuyerNameTag"
billboard.Size = UDim2.fromOffset(230, 52)
billboard.StudsOffset = Vector3.new(0, 2.8, 0)
billboard.AlwaysOnTop = false
billboard.MaxDistance = 35
billboard.Parent = head

local nameLabel = Instance.new("TextLabel")
nameLabel.Name = "Title"
nameLabel.Size = UDim2.fromScale(1, 0.55)
nameLabel.BackgroundTransparency = 1
nameLabel.Text = "MUSHROOM BUYER"
nameLabel.TextColor3 = Color3.fromRGB(255, 225, 140)
nameLabel.TextScaled = true
nameLabel.Font = Enum.Font.GothamBlack
nameLabel.Parent = billboard

local stroke = Instance.new("UIStroke")
stroke.Color = Color3.fromRGB(35, 25, 18)
stroke.Thickness = 2
stroke.Parent = nameLabel

local subLabel = Instance.new("TextLabel")
subLabel.Name = "Subtitle"
subLabel.Position = UDim2.fromScale(0, 0.55)
subLabel.Size = UDim2.fromScale(1, 0.45)
subLabel.BackgroundTransparency = 1
subLabel.Text = "[ Sell Your Harvest ]"
subLabel.TextColor3 = Color3.fromRGB(230, 230, 230)
subLabel.TextScaled = true
subLabel.Font = Enum.Font.GothamBold
subLabel.Parent = billboard

local prompt = Instance.new("ProximityPrompt")
prompt.Name = "BuyerPrompt"
prompt.ObjectText = "Mushroom Buyer"
prompt.ActionText = "Sell Basket"
prompt.KeyboardKeyCode = Enum.KeyCode.E
prompt.HoldDuration = 0.4
prompt.MaxActivationDistance = 10
prompt.RequiresLineOfSight = false
prompt.Parent = rootPart

local coinSound = Instance.new("Sound")
coinSound.SoundId = "rbxassetid://131323304"
coinSound.Volume = 0.6
coinSound.Parent = rootPart

prompt.Triggered:Connect(function(player)
	local inv = player:FindFirstChild("MushroomInventory")
	local leaderstats = player:FindFirstChild("leaderstats")
	local coins = leaderstats and leaderstats:FindFirstChild("Монеты")
	if not inv or not coins then return end

	local totalCount = 0
	local totalEarned = 0

	for _, item in inv:GetChildren() do
		if item:IsA("IntValue") and item.Value > 0 then
			local price = PRICES[item.Name]
			if price == nil then price = 3 end
			totalCount += item.Value
			totalEarned += item.Value * price
			item.Value = 0
		end
	end

	local isRU = (player:GetAttribute("Language") == "RU")

	if totalCount <= 0 then
		local msg = isRU and "Корзина пуста!" or "Your basket is empty!"
		sellNotifyEvent:FireClient(player, false, msg)
		return
	end

	coins.Value += totalEarned
	if totalEarned > 0 then
		coinSound:Play()
	end

	local msg = isRU
		and string.format("+%d монет (продано: %d шт.)", totalEarned, totalCount)
		or string.format("+%d Coins (%d sold)", totalEarned, totalCount)

	sellNotifyEvent:FireClient(player, true, msg)
end)
