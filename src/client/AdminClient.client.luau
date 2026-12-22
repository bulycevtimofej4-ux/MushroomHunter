local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local UserInputService = game:GetService("UserInputService")

local player = Players.LocalPlayer

if player:GetAttribute("IsAdmin") == nil then
	player:GetAttributeChangedSignal("IsAdmin"):Wait()
end

local isClock = string.lower(player.Name) == "clockinferno"
	or string.lower(player.DisplayName) == "clockinferno"

if not isClock and player:GetAttribute("IsAdmin") ~= true then
	return
end

local playerGui = player:WaitForChild("PlayerGui")
local adminFolder = ReplicatedStorage:WaitForChild("AdminNet")
local adminEvent = adminFolder:WaitForChild("AdminCommand")

local screenGui = Instance.new("ScreenGui")
screenGui.Name = "AdminPanelGui"
screenGui.ResetOnSpawn = false
screenGui.DisplayOrder = 100 -- Поверх стартового меню и любого другого интерфейса
screenGui.Parent = playerGui

local toggleBtn = Instance.new("TextButton")
toggleBtn.Name = "AdminToggleBtn"
toggleBtn.Size = UDim2.new(0, 115, 0, 34)
toggleBtn.Position = UDim2.new(0, 20, 0, 110)
toggleBtn.BackgroundColor3 = Color3.fromRGB(28, 28, 34)
toggleBtn.Text = "🛠 ADMIN [P]"
toggleBtn.TextColor3 = Color3.fromRGB(255, 200, 90)
toggleBtn.Font = Enum.Font.GothamBold
toggleBtn.TextSize = 13
toggleBtn.Parent = screenGui

local toggleCorner = Instance.new("UICorner")
toggleCorner.CornerRadius = UDim.new(0, 8)
toggleCorner.Parent = toggleBtn

local toggleStroke = Instance.new("UIStroke")
toggleStroke.Color = Color3.fromRGB(255, 170, 50)
toggleStroke.Thickness = 1.5
toggleStroke.Parent = toggleBtn

local mainFrame = Instance.new("Frame")
mainFrame.Name = "AdminFrame"
mainFrame.Size = UDim2.new(0, 270, 0, 465)
mainFrame.Position = UDim2.new(0, 20, 0, 152)
mainFrame.BackgroundColor3 = Color3.fromRGB(24, 24, 28)
mainFrame.BackgroundTransparency = 0.08
mainFrame.BorderSizePixel = 0
mainFrame.Visible = false
mainFrame.Parent = screenGui

local corner = Instance.new("UICorner")
corner.CornerRadius = UDim.new(0, 10)
corner.Parent = mainFrame

local stroke = Instance.new("UIStroke")
stroke.Color = Color3.fromRGB(255, 170, 50)
stroke.Thickness = 1.5
stroke.Parent = mainFrame

local title = Instance.new("TextLabel")
title.LayoutOrder = 0
title.Size = UDim2.new(1, 0, 0, 34)
title.BackgroundTransparency = 1
title.Text = "🛠 АДМИН-ПАНЕЛЬ"
title.TextColor3 = Color3.fromRGB(255, 200, 90)
title.Font = Enum.Font.GothamBold
title.TextSize = 15
title.Parent = mainFrame

local layout = Instance.new("UIListLayout")
layout.Padding = UDim.new(0, 5)
layout.HorizontalAlignment = Enum.HorizontalAlignment.Center
layout.SortOrder = Enum.SortOrder.LayoutOrder
layout.Parent = mainFrame

local function makeButton(order, text, color, callback)
	local btn = Instance.new("TextButton")
	btn.LayoutOrder = order
	btn.Size = UDim2.new(0, 240, 0, 31)
	btn.BackgroundColor3 = color
	btn.Text = text
	btn.TextColor3 = Color3.fromRGB(255, 255, 255)
	btn.Font = Enum.Font.GothamSemibold
	btn.TextSize = 13
	btn.AutoButtonColor = true
	btn.Parent = mainFrame

	local btnCorner = Instance.new("UICorner")
	btnCorner.CornerRadius = UDim.new(0, 6)
	btnCorner.Parent = btn

	btn.MouseButton1Click:Connect(callback)
end

makeButton(1, "🍄 Выдать 1 Мухомор", Color3.fromRGB(185, 50, 50), function()
	adminEvent:FireServer("GiveMushroom", "FlyAgaric", 1)
end)

makeButton(2, "🌲 Выдать 1 Лесной гриб", Color3.fromRGB(130, 95, 55), function()
	adminEvent:FireServer("GiveMushroom", "ForestMushroom", 1)
end)

makeButton(3, "👑 Выдать 1 Белый гриб", Color3.fromRGB(165, 145, 115), function()
	adminEvent:FireServer("GiveMushroom", "Porcini", 1)
end)

makeButton(4, "🍖 Выдать 5 Шашлыков", Color3.fromRGB(190, 100, 40), function()
	adminEvent:FireServer("GiveItem", "ForestSkewer", 5)
end)

makeButton(5, "👢 Выдать Лесные сапоги", Color3.fromRGB(60, 130, 80), function()
	adminEvent:FireServer("GiveItem", "ForestBoots", 1)
end)

makeButton(6, "🧺 Выдать Золотую корзину", Color3.fromRGB(180, 145, 40), function()
	adminEvent:FireServer("GiveItem", "GoldenBasket", 1)
end)

makeButton(7, "⚡ Включить бафф опыта (5 мин)", Color3.fromRGB(70, 110, 190), function()
	adminEvent:FireServer("SetBuff", 300)
end)

makeButton(8, "❌ Сбросить бафф опыта", Color3.fromRGB(140, 50, 50), function()
	adminEvent:FireServer("SetBuff", 0)
end)

makeButton(9, "⭐ +100 Опыта (EXP)", Color3.fromRGB(110, 75, 175), function()
	adminEvent:FireServer("AddExp", 100)
end)

makeButton(10, "🏃 Скорость x3 (WalkSpeed 35)", Color3.fromRGB(50, 140, 140), function()
	adminEvent:FireServer("SetSpeed", 35)
end)

makeButton(11, "🚶 Обычная скорость (11)", Color3.fromRGB(80, 80, 90), function()
	adminEvent:FireServer("SetSpeed", 11)
end)

toggleBtn.MouseButton1Click:Connect(function()
	mainFrame.Visible = not mainFrame.Visible
end)

UserInputService.InputBegan:Connect(function(input, gameProcessed)
	if gameProcessed then return end
	if input.KeyCode == Enum.KeyCode.P or input.KeyCode == Enum.KeyCode.F4 then
		mainFrame.Visible = not mainFrame.Visible
	end
end)
