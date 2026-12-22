local Players = game:GetService("Players")
local TweenService = game:GetService("TweenService")
local RunService = game:GetService("RunService")

local player = Players.LocalPlayer
local playerGui = player:WaitForChild("PlayerGui")

local leaderstats = player:WaitForChild("leaderstats")
local coinsVal = leaderstats:WaitForChild("Монеты")
local levelVal = leaderstats:WaitForChild("Уровень")
local xpVal = player:WaitForChild("XP")

-- Единая тёплая воксельная палитра
local OUTLINE     = Color3.fromRGB(22, 16, 12)
local WOOD_MAIN   = Color3.fromRGB(78, 56, 38)
local WOOD_LIGHT  = Color3.fromRGB(115, 85, 58)
local WOOD_DARK   = Color3.fromRGB(48, 34, 23)
local SLOT_BG     = Color3.fromRGB(34, 24, 17)
local TEXT_MAIN   = Color3.fromRGB(255, 248, 232)
local GOLD_MAIN   = Color3.fromRGB(255, 206, 62)
local XP_FILL     = Color3.fromRGB(98, 212, 68)
local XP_SHINE    = Color3.fromRGB(165, 245, 130)

-- Пиксель-арт монета 12x12 с объёмной тенью и чеканкой
local COIN_PALETTE = {
	O = Color3.fromRGB(24, 16, 10),   -- Контур
	S = Color3.fromRGB(255, 250, 205),-- Яркий блик
	L = Color3.fromRGB(255, 224, 92), -- Светлое золото
	G = Color3.fromRGB(242, 184, 38), -- Основное золото
	D = Color3.fromRGB(196, 134, 20), -- Внутренняя чеканка / тень
	B = Color3.fromRGB(142, 90, 12),  -- Нижний объёмный ободок
}

local COIN_SPRITE = {
	"....OOOO....",
	"..OOLLLLOO..",
	".OLSSLLLLGO.",
	"OLSLLDDLLGGO",
	"OLLLDDDDGGGO",
	"OLLDDGGDDGGO",
	"OLLDDGGDDGGO",
	"OGGGDDDDGGDO",
	"OGGGGDDGGDDO",
	".OGGGGGGDDO.",
	"..OOBBBBOO..",
	"....OOOO....",
}

local function renderPixelCoin(parent)
	local holder = Instance.new("Frame")
	holder.Name = "CoinIcon"
	holder.Position = UDim2.fromOffset(10, 8)
	holder.Size = UDim2.fromOffset(24, 24) -- 12 * 2px = чёткая монетка 24x24
	holder.BackgroundTransparency = 1
	holder.ZIndex = 4
	holder.Parent = parent

	for y = 1, 12 do
		local row = COIN_SPRITE[y]
		for x = 1, 12 do
			local ch = string.sub(row, x, x)
			local col = COIN_PALETTE[ch]
			if col then
				local px = Instance.new("Frame")
				px.Position = UDim2.fromOffset((x - 1) * 2, (y - 1) * 2)
				px.Size = UDim2.fromOffset(2, 2)
				px.BackgroundColor3 = col
				px.BorderSizePixel = 0
				px.ZIndex = 4
				px.Parent = holder
			end
		end
	end
end

local function styleVoxelText(label, isHeader)
	label.Font = isHeader and Enum.Font.GothamBlack or Enum.Font.GothamBold
	label.ZIndex = math.max(label.ZIndex, 4)

	local stroke = Instance.new("UIStroke")
	stroke.Color = OUTLINE
	stroke.Thickness = isHeader and 2 or 1.6
	stroke.ApplyStrokeMode = Enum.ApplyStrokeMode.Contextual
	stroke.Parent = label

	local shadow = Instance.new("TextLabel")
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

local function addVoxelBevel(parent, lightCol, darkCol)
	local top = Instance.new("Frame")
	top.Size = UDim2.new(1, 0, 0, 3)
	top.BackgroundColor3 = lightCol or WOOD_LIGHT
	top.BorderSizePixel = 0
	top.ZIndex = 2
	top.Parent = parent

	local left = Instance.new("Frame")
	left.Size = UDim2.new(0, 3, 1, 0)
	left.BackgroundColor3 = lightCol or WOOD_LIGHT
	left.BorderSizePixel = 0
	left.ZIndex = 2
	left.Parent = parent

	local bottom = Instance.new("Frame")
	bottom.AnchorPoint = Vector2.new(0, 1)
	bottom.Position = UDim2.fromScale(0, 1)
	bottom.Size = UDim2.new(1, 0, 0, 4)
	bottom.BackgroundColor3 = darkCol or WOOD_DARK
	bottom.BorderSizePixel = 0
	bottom.ZIndex = 2
	bottom.Parent = parent

	local right = Instance.new("Frame")
	right.AnchorPoint = Vector2.new(1, 0)
	right.Position = UDim2.fromScale(1, 0)
	right.Size = UDim2.new(0, 3, 1, 0)
	right.BackgroundColor3 = darkCol or WOOD_DARK
	right.BorderSizePixel = 0
	right.ZIndex = 2
	right.Parent = parent
end

local screenGui = Instance.new("ScreenGui")
screenGui.Name = "StatsHudGui"
screenGui.ResetOnSpawn = false
screenGui.IgnoreGuiInset = true
screenGui.DisplayOrder = 20
screenGui.Parent = playerGui

-- Внешняя рамка (правый нижний угол)
local hudFrame = Instance.new("Frame")
hudFrame.Name = "StatsFrame"
hudFrame.AnchorPoint = Vector2.new(1, 1)
hudFrame.Position = UDim2.new(1, -22, 1, -18)
hudFrame.Size = UDim2.fromOffset(244, 76)
hudFrame.BackgroundColor3 = OUTLINE
hudFrame.BorderSizePixel = 0
hudFrame.Parent = screenGui

-- Основная деревянная панель с 3D-фаской
local innerPanel = Instance.new("Frame")
innerPanel.Position = UDim2.fromOffset(3, 3)
innerPanel.Size = UDim2.new(1, -6, 1, -6)
innerPanel.BackgroundColor3 = WOOD_MAIN
innerPanel.BorderSizePixel = 0
innerPanel.Parent = hudFrame

addVoxelBevel(innerPanel)

-- Дизайнерская пиксельная монетка
renderPixelCoin(innerPanel)

local coinsLabel = Instance.new("TextLabel")
coinsLabel.Name = "CoinsLabel"
coinsLabel.Position = UDim2.fromOffset(40, 8)
coinsLabel.Size = UDim2.new(0.55, -18, 0, 24)
coinsLabel.BackgroundTransparency = 1
coinsLabel.TextXAlignment = Enum.TextXAlignment.Left
coinsLabel.TextSize = 17
coinsLabel.TextColor3 = GOLD_MAIN
coinsLabel.Parent = innerPanel
styleVoxelText(coinsLabel, true)

-- Вдавленная плашка уровня (справа)
local levelOuter = Instance.new("Frame")
levelOuter.AnchorPoint = Vector2.new(1, 0)
levelOuter.Position = UDim2.new(1, -10, 0, 8)
levelOuter.Size = UDim2.fromOffset(82, 24)
levelOuter.BackgroundColor3 = OUTLINE
levelOuter.BorderSizePixel = 0
levelOuter.ZIndex = 3
levelOuter.Parent = innerPanel

local levelBadge = Instance.new("Frame")
levelBadge.Position = UDim2.fromOffset(2, 2)
levelBadge.Size = UDim2.new(1, -4, 1, -4)
levelBadge.BackgroundColor3 = SLOT_BG
levelBadge.BorderSizePixel = 0
levelBadge.ZIndex = 3
levelBadge.Parent = levelOuter

local levelLabel = Instance.new("TextLabel")
levelLabel.Name = "LevelLabel"
levelLabel.Size = UDim2.fromScale(1, 1)
levelLabel.BackgroundTransparency = 1
levelLabel.TextXAlignment = Enum.TextXAlignment.Center
levelLabel.TextSize = 13
levelLabel.TextColor3 = TEXT_MAIN
levelLabel.Parent = levelBadge
styleVoxelText(levelLabel, true)

-- Вдавленный пиксельный слот шкалы опыта (EXP)
local barFrame = Instance.new("Frame")
barFrame.Position = UDim2.fromOffset(10, 38)
barFrame.Size = UDim2.new(1, -20, 0, 22)
barFrame.BackgroundColor3 = OUTLINE
barFrame.BorderSizePixel = 0
barFrame.ZIndex = 3
barFrame.Parent = innerPanel

local barBg = Instance.new("Frame")
barBg.Name = "XpBarBackground"
barBg.Position = UDim2.fromOffset(2, 2)
barBg.Size = UDim2.new(1, -4, 1, -4)
barBg.BackgroundColor3 = SLOT_BG
barBg.BorderSizePixel = 0
barBg.ClipsDescendants = true
barBg.ZIndex = 3
barBg.Parent = barFrame

local barFill = Instance.new("Frame")
barFill.Name = "XpBarFill"
barFill.Size = UDim2.fromScale(0, 1)
barFill.BackgroundColor3 = XP_FILL
barFill.BorderSizePixel = 0
barFill.ZIndex = 3
barFill.Parent = barBg

local barFillShine = Instance.new("Frame")
barFillShine.Size = UDim2.new(1, 0, 0, 3)
barFillShine.BackgroundColor3 = XP_SHINE
barFillShine.BorderSizePixel = 0
barFillShine.ZIndex = 3
barFillShine.Parent = barFill

local xpTextLabel = Instance.new("TextLabel")
xpTextLabel.Name = "XpText"
xpTextLabel.Size = UDim2.fromScale(1, 1)
xpTextLabel.BackgroundTransparency = 1
xpTextLabel.TextSize = 12
xpTextLabel.TextColor3 = TEXT_MAIN
xpTextLabel.ZIndex = 5
xpTextLabel.Parent = barBg
styleVoxelText(xpTextLabel, false)

local function formatNumber(n)
	local formatted = tostring(math.floor(n))
	while true do
		local k
		formatted, k = string.gsub(formatted, "^(-?%d+)(%d%d%d)", "%1 %2")
		if k == 0 then break end
	end
	return formatted
end

local lastCoins = coinsVal.Value

local function updateStatsDisplay(animate)
	local isRu = (player:GetAttribute("Language") == "RU")
	local coins = coinsVal.Value
	local lvl = math.max(1, levelVal.Value)
	local xp = math.max(0, xpVal.Value)
	local maxXp = lvl * 50

	coinsLabel.Text = formatNumber(coins)
	levelLabel.Text = isRu and ("УР. " .. lvl) or ("LVL " .. lvl)
	xpTextLabel.Text = string.format("EXP %d / %d", xp, maxXp)

	local ratio = math.clamp(xp / maxXp, 0, 1)
	if animate then
		TweenService:Create(barFill, TweenInfo.new(0.24, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {
			Size = UDim2.fromScale(ratio, 1)
		}):Play()
	else
		barFill.Size = UDim2.fromScale(ratio, 1)
	end

	if animate and coins > lastCoins then
		coinsLabel.TextColor3 = Color3.new(1, 1, 1)
		TweenService:Create(coinsLabel, TweenInfo.new(0.35), {
			TextColor3 = GOLD_MAIN
		}):Play()
	end
	lastCoins = coins
end

coinsVal.Changed:Connect(function() updateStatsDisplay(true) end)
levelVal.Changed:Connect(function() updateStatsDisplay(true) end)
xpVal.Changed:Connect(function() updateStatsDisplay(true) end)
player:GetAttributeChangedSignal("Language"):Connect(function() updateStatsDisplay(false) end)

updateStatsDisplay(false)

local function isMenuVisible()
	local startGui = playerGui:FindFirstChild("StartMenuGui") or playerGui:FindFirstChild("StartMenu")
	if startGui and startGui:IsA("ScreenGui") and startGui.Enabled then
		for _, child in ipairs(startGui:GetChildren()) do
			if child:IsA("Frame") and child.Visible and child.BackgroundTransparency < 0.8 then
				return true
			end
		end
	end
	return false
end

RunService.Heartbeat:Connect(function()
	hudFrame.Visible = not isMenuVisible()
end)
