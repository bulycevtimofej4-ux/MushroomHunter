local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local TweenService = game:GetService("TweenService")
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")

local player = Players.LocalPlayer
local playerGui = player:WaitForChild("PlayerGui")
local returnEvent = ReplicatedStorage:WaitForChild("ReturnToLobbyEvent")

local isTeleporting = false
local isConfirmOpen = false
local canShowButton = false

-- Единая тёплая воксельная палитра
local OUTLINE     = Color3.fromRGB(22, 16, 12)
local WOOD_MAIN   = Color3.fromRGB(78, 56, 38)
local WOOD_HOVER  = Color3.fromRGB(96, 70, 48)
local WOOD_LIGHT  = Color3.fromRGB(115, 85, 58)
local WOOD_DARK   = Color3.fromRGB(48, 34, 23)
local SLOT_BG     = Color3.fromRGB(44, 32, 22)
local SLOT_INNER  = Color3.fromRGB(34, 24, 17)
local TEXT_MAIN   = Color3.fromRGB(255, 248, 232)
local TEXT_SUB    = Color3.fromRGB(205, 185, 155)
local TEXT_GOLD   = Color3.fromRGB(255, 212, 82)
local GREEN_MAIN  = Color3.fromRGB(68, 162, 62)
local GREEN_HOVER = Color3.fromRGB(82, 184, 74)
local GREEN_LIGHT = Color3.fromRGB(115, 215, 95)
local GREEN_DARK  = Color3.fromRGB(38, 98, 36)

local function styleVoxelText(label, isHeader)
	label.Font = isHeader and Enum.Font.GothamBlack or Enum.Font.GothamBold
	label.ZIndex = math.max(label.ZIndex, 4)

	local stroke = Instance.new("UIStroke")
	stroke.Color = OUTLINE
	stroke.Thickness = isHeader and 2.1 or 1.5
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

local function addVoxelBevel(parent, lightCol, darkCol, bottomSize)
	local top = Instance.new("Frame")
	top.Size = UDim2.new(1, 0, 0, 3)
	top.BackgroundColor3 = lightCol or WOOD_LIGHT
	top.BorderSizePixel = 0
	top.ZIndex = parent.ZIndex + 1
	top.Parent = parent

	local left = Instance.new("Frame")
	left.Size = UDim2.new(0, 3, 1, 0)
	left.BackgroundColor3 = lightCol or WOOD_LIGHT
	left.BorderSizePixel = 0
	left.ZIndex = parent.ZIndex + 1
	left.Parent = parent

	local bottom = Instance.new("Frame")
	bottom.AnchorPoint = Vector2.new(0, 1)
	bottom.Position = UDim2.fromScale(0, 1)
	bottom.Size = UDim2.new(1, 0, 0, bottomSize or 4)
	bottom.BackgroundColor3 = darkCol or WOOD_DARK
	bottom.BorderSizePixel = 0
	bottom.ZIndex = parent.ZIndex + 1
	bottom.Parent = parent

	local right = Instance.new("Frame")
	right.AnchorPoint = Vector2.new(1, 0)
	right.Position = UDim2.fromScale(1, 0)
	right.Size = UDim2.new(0, 3, 1, 0)
	right.BackgroundColor3 = darkCol or WOOD_DARK
	right.BorderSizePixel = 0
	right.ZIndex = parent.ZIndex + 1
	right.Parent = parent
end

local screenGui = Instance.new("ScreenGui")
screenGui.Name = "LobbyReturnGui"
screenGui.ResetOnSpawn = false
screenGui.IgnoreGuiInset = true
screenGui.DisplayOrder = 25
screenGui.Parent = playerGui

-- Воксельная кнопка в левом нижнем углу (выровнена по высоте с BAG)
local returnOuter = Instance.new("Frame")
returnOuter.Name = "ReturnLobbyFrame"
returnOuter.Size = UDim2.fromOffset(164, 48)
returnOuter.Position = UDim2.new(0, 22, 1, -18)
returnOuter.AnchorPoint = Vector2.new(0, 1)
returnOuter.BackgroundColor3 = OUTLINE
returnOuter.BorderSizePixel = 0
returnOuter.Visible = false
returnOuter.Parent = screenGui

local returnButton = Instance.new("TextButton")
returnButton.Name = "ReturnLobbyButton"
returnButton.Position = UDim2.fromOffset(3, 3)
returnButton.Size = UDim2.new(1, -6, 1, -6)
returnButton.BackgroundColor3 = WOOD_MAIN
returnButton.BorderSizePixel = 0
returnButton.AutoButtonColor = false
returnButton.TextSize = 14
returnButton.TextColor3 = TEXT_MAIN
returnButton.ZIndex = 2
returnButton.Parent = returnOuter
styleVoxelText(returnButton, true)
addVoxelBevel(returnButton, WOOD_LIGHT, WOOD_DARK, 4)

-- Затемнение фона под окном подтверждения
local modalOverlay = Instance.new("Frame")
modalOverlay.Name = "ConfirmOverlay"
modalOverlay.Size = UDim2.fromScale(1, 1)
modalOverlay.BackgroundColor3 = Color3.fromRGB(10, 8, 6)
modalOverlay.BackgroundTransparency = 0.45
modalOverlay.BorderSizePixel = 0
modalOverlay.ZIndex = 40
modalOverlay.Visible = false
modalOverlay.Parent = screenGui

-- Воксельная карточка подтверждения
local dialogOuter = Instance.new("Frame")
dialogOuter.Name = "ConfirmDialogOuter"
dialogOuter.Size = UDim2.fromOffset(348, 174)
dialogOuter.Position = UDim2.fromScale(0.5, 0.5)
dialogOuter.AnchorPoint = Vector2.new(0.5, 0.5)
dialogOuter.BackgroundColor3 = OUTLINE
dialogOuter.BorderSizePixel = 0
dialogOuter.ZIndex = 41
dialogOuter.Parent = modalOverlay

local dialogFrame = Instance.new("Frame")
dialogFrame.Name = "ConfirmDialog"
dialogFrame.Position = UDim2.fromOffset(4, 4)
dialogFrame.Size = UDim2.new(1, -8, 1, -8)
dialogFrame.BackgroundColor3 = WOOD_MAIN
dialogFrame.BorderSizePixel = 0
dialogFrame.ZIndex = 41
dialogFrame.Parent = dialogOuter
addVoxelBevel(dialogFrame, WOOD_LIGHT, WOOD_DARK, 5)

-- Вдавленная подложка под текст вопроса
local textBox = Instance.new("Frame")
textBox.Position = UDim2.fromOffset(10, 10)
textBox.Size = UDim2.new(1, -20, 0, 88)
textBox.BackgroundColor3 = SLOT_BG
textBox.BorderSizePixel = 0
textBox.ZIndex = 42
textBox.Parent = dialogFrame
addVoxelBevel(textBox, WOOD_DARK, WOOD_LIGHT, 3)

local titleLabel = Instance.new("TextLabel")
titleLabel.Name = "Title"
titleLabel.Size = UDim2.new(1, -20, 0, 26)
titleLabel.Position = UDim2.fromOffset(10, 10)
titleLabel.BackgroundTransparency = 1
titleLabel.TextSize = 16
titleLabel.TextColor3 = TEXT_GOLD
titleLabel.ZIndex = 44
titleLabel.Parent = textBox
styleVoxelText(titleLabel, true)

local descLabel = Instance.new("TextLabel")
descLabel.Name = "Description"
descLabel.Size = UDim2.new(1, -20, 0, 40)
descLabel.Position = UDim2.fromOffset(10, 38)
descLabel.BackgroundTransparency = 1
descLabel.TextSize = 13
descLabel.TextColor3 = TEXT_SUB
descLabel.TextWrapped = true
descLabel.ZIndex = 44
descLabel.Parent = textBox
styleVoxelText(descLabel, false)

-- Кнопка ДА (зелёная воксельная)
local yesOuter = Instance.new("Frame")
yesOuter.Size = UDim2.new(0.5, -14, 0, 46)
yesOuter.Position = UDim2.new(0, 10, 1, -56)
yesOuter.BackgroundColor3 = OUTLINE
yesOuter.BorderSizePixel = 0
yesOuter.ZIndex = 42
yesOuter.Parent = dialogFrame

local yesButton = Instance.new("TextButton")
yesButton.Name = "YesButton"
yesButton.Position = UDim2.fromOffset(2, 2)
yesButton.Size = UDim2.new(1, -4, 1, -4)
yesButton.BackgroundColor3 = GREEN_MAIN
yesButton.BorderSizePixel = 0
yesButton.AutoButtonColor = false
yesButton.TextSize = 13
yesButton.TextColor3 = TEXT_MAIN
yesButton.ZIndex = 43
yesButton.Parent = yesOuter
styleVoxelText(yesButton, true)
addVoxelBevel(yesButton, GREEN_LIGHT, GREEN_DARK, 4)

-- Кнопка ОТМЕНА (тёмно-деревянная воксельная)
local cancelOuter = Instance.new("Frame")
cancelOuter.Size = UDim2.new(0.5, -14, 0, 46)
cancelOuter.Position = UDim2.new(0.5, 4, 1, -56)
cancelOuter.BackgroundColor3 = OUTLINE
cancelOuter.BorderSizePixel = 0
cancelOuter.ZIndex = 42
cancelOuter.Parent = dialogFrame

local cancelButton = Instance.new("TextButton")
cancelButton.Name = "CancelButton"
cancelButton.Position = UDim2.fromOffset(2, 2)
cancelButton.Size = UDim2.new(1, -4, 1, -4)
cancelButton.BackgroundColor3 = SLOT_INNER
cancelButton.BorderSizePixel = 0
cancelButton.AutoButtonColor = false
cancelButton.TextSize = 13
cancelButton.TextColor3 = TEXT_SUB
cancelButton.ZIndex = 43
cancelButton.Parent = cancelOuter
styleVoxelText(cancelButton, true)
addVoxelBevel(cancelButton, WOOD_LIGHT, WOOD_DARK, 4)

-- Чёрный экран для перехода
local fadeFrame = Instance.new("Frame")
fadeFrame.Name = "TransitionFade"
fadeFrame.Size = UDim2.fromScale(1, 1)
fadeFrame.BackgroundColor3 = Color3.fromRGB(10, 10, 12)
fadeFrame.BackgroundTransparency = 1
fadeFrame.BorderSizePixel = 0
fadeFrame.ZIndex = 100
fadeFrame.Visible = false
fadeFrame.Parent = screenGui

local function updateLanguage()
	local lang = player:GetAttribute("Language") or "EN"
	if lang == "RU" then
		returnButton.Text = "В ЛОББИ [H]"
		titleLabel.Text = "ВЕРНУТЬСЯ В ЛОББИ?"
		descLabel.Text = "Все собранные грибы останутся в рюкзаке."
		yesButton.Text = "ДА [ENTER]"
		cancelButton.Text = "ОТМЕНА [H]"
	else
		returnButton.Text = "LOBBY [H]"
		titleLabel.Text = "RETURN TO LOBBY?"
		descLabel.Text = "Collected mushrooms will stay in your bag."
		yesButton.Text = "YES [ENTER]"
		cancelButton.Text = "CANCEL [H]"
	end
end

updateLanguage()
player:GetAttributeChangedSignal("Language"):Connect(updateLanguage)

local function setConfirmOpen(state)
	if isTeleporting or not canShowButton then
		isConfirmOpen = false
		modalOverlay.Visible = false
		return
	end
	isConfirmOpen = state
	modalOverlay.Visible = state
end

local function confirmAndTeleport()
	if isTeleporting then return end
	local character = player.Character
	local humanoid = character and character:FindFirstChildWhichIsA("Humanoid")
	if not humanoid or humanoid.Health <= 0 then return end

	isTeleporting = true
	isConfirmOpen = false
	modalOverlay.Visible = false
	returnOuter.Visible = false

	fadeFrame.Visible = true
	local fadeIn = TweenService:Create(fadeFrame, TweenInfo.new(0.35, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {
		BackgroundTransparency = 0
	})
	fadeIn:Play()
	fadeIn.Completed:Wait()

	returnEvent:FireServer()
	task.wait(0.45)

	local fadeOut = TweenService:Create(fadeFrame, TweenInfo.new(0.4, Enum.EasingStyle.Quad, Enum.EasingDirection.In), {
		BackgroundTransparency = 1
	})
	fadeOut:Play()
		fadeOut.Completed:Wait()
	fadeFrame.Visible = false
	isTeleporting = false
end
returnButton.MouseEnter:Connect(function()
	returnButton.BackgroundColor3 = WOOD_HOVER
end)
returnButton.MouseLeave:Connect(function()
	returnButton.BackgroundColor3 = WOOD_MAIN
end)
yesButton.MouseEnter:Connect(function()
	yesButton.BackgroundColor3 = GREEN_HOVER
end)
yesButton.MouseLeave:Connect(function()
	yesButton.BackgroundColor3 = GREEN_MAIN
end)
cancelButton.MouseEnter:Connect(function()
	cancelButton.BackgroundColor3 = SLOT_BG
end)
cancelButton.MouseLeave:Connect(function()
	cancelButton.BackgroundColor3 = SLOT_INNER
end)
returnButton.MouseButton1Click:Connect(function()
	if canShowButton and not isTeleporting then
		setConfirmOpen(true)
	end
end)
yesButton.MouseButton1Click:Connect(confirmAndTeleport)
cancelButton.MouseButton1Click:Connect(function()
	setConfirmOpen(false)
end)
UserInputService.InputBegan:Connect(function(input, gameProcessed)
	if gameProcessed then return end
	if isTeleporting or not canShowButton then return end
	if input.KeyCode == Enum.KeyCode.H then
		setConfirmOpen(not isConfirmOpen)
	elseif isConfirmOpen and (input.KeyCode == Enum.KeyCode.Return or input.KeyCode == Enum.KeyCode.KeypadEnter) then
		confirmAndTeleport()
	elseif isConfirmOpen and input.KeyCode == Enum.KeyCode.Escape then
		setConfirmOpen(false)
	end
end)
local cachedLobbyPos = nil
local function getLobbyAnchorPosition()
	local lobby = workspace:FindFirstChild("Floating Lobby")
	if lobby then
		local portal = lobby:FindFirstChild("Portal_SunsetWoods", true)
		if portal then
			cachedLobbyPos = portal:GetPivot().Position
			return cachedLobbyPos
		end
		local spawnLoc = lobby:FindFirstChildWhichIsA("SpawnLocation", true)
		if spawnLoc then
			cachedLobbyPos = spawnLoc.Position
			return cachedLobbyPos
		end
	end
	return cachedLobbyPos
end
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
	if isTeleporting then return end
	local character = player.Character
	local rootPart = character and character:FindFirstChild("HumanoidRootPart")
	if not rootPart or isMenuVisible() then
		canShowButton = false
		returnOuter.Visible = false
		if isConfirmOpen then
			setConfirmOpen(false)
		end
		return
	end
	local lobbyPos = getLobbyAnchorPosition()
	if lobbyPos then
		local dist = (rootPart.Position - lobbyPos).Magnitude
		canShowButton = dist > 85
	else
		canShowButton = true
	end
	returnOuter.Visible = canShowButton
	if not canShowButton and isConfirmOpen then
		setConfirmOpen(false)
	end
end)
