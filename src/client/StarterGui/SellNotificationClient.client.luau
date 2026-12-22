local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local TweenService = game:GetService("TweenService")
local Workspace = game:GetService("Workspace")

local player = Players.LocalPlayer
local playerGui = player:WaitForChild("PlayerGui")
local sellNotifyEvent = ReplicatedStorage:WaitForChild("SellNotifyEvent")

local screenGui = Instance.new("ScreenGui")
screenGui.Name = "NotifyGui"
screenGui.ResetOnSpawn = false
screenGui.Parent = playerGui

-- Локальный перевод таблички и кнопки E у скупщика под выбранный язык
local function updateBuyerLocalization()
	local isRU = (player:GetAttribute("Language") == "RU")
	local npc = Workspace:FindFirstChild("MushroomBuyer")
	if not npc then return end

	local billboard = npc:FindFirstChild("BuyerNameTag", true)
	if billboard then
		local title = billboard:FindFirstChild("Title")
		local sub = billboard:FindFirstChild("Subtitle")
		if title then
			title.Text = isRU and "СКУПЩИК ГРИБОВ" or "MUSHROOM BUYER"
		end
		if sub then
			sub.Text = isRU and "[ Продать урожай ]" or "[ Sell Your Harvest ]"
		end
	end

	local prompt = npc:FindFirstChild("BuyerPrompt", true)
	if prompt then
		prompt.ObjectText = isRU and "Скупщик грибов" or "Mushroom Buyer"
		prompt.ActionText = isRU and "Продать корзину" or "Sell Basket"
	end
end

player:GetAttributeChangedSignal("Language"):Connect(updateBuyerLocalization)
task.spawn(function()
	Workspace:WaitForChild("MushroomBuyer", 10)
	task.wait(0.2)
	updateBuyerLocalization()
end)

-- Всплывающий баннер при продаже
sellNotifyEvent.OnClientEvent:Connect(function(success, message)
	local banner = Instance.new("TextLabel")
	banner.AnchorPoint = Vector2.new(0.5, 0.5)
	banner.Position = UDim2.fromScale(0.5, 0.72)
	banner.Size = UDim2.fromOffset(360, 46)
	banner.BackgroundColor3 = success and Color3.fromRGB(45, 36, 28) or Color3.fromRGB(65, 28, 28)
	banner.BackgroundTransparency = 0.15
	banner.Text = message
	banner.TextColor3 = success and Color3.fromRGB(255, 215, 100) or Color3.fromRGB(255, 140, 140)
	banner.TextSize = 19
	banner.Font = Enum.Font.GothamBlack
	banner.Parent = screenGui

	local corner = Instance.new("UICorner")
	corner.CornerRadius = UDim.new(0, 10)
	corner.Parent = banner

	local stroke = Instance.new("UIStroke")
	stroke.Color = success and Color3.fromRGB(235, 165, 65) or Color3.fromRGB(200, 75, 75)
	stroke.Thickness = 2
	stroke.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
	stroke.Parent = banner

	TweenService:Create(banner, TweenInfo.new(1.4, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {
		Position = UDim2.fromScale(0.5, 0.65),
	}):Play()

	task.wait(1.0)
	local fade = TweenService:Create(banner, TweenInfo.new(0.4), {
		BackgroundTransparency = 1,
		TextTransparency = 1,
	})
	TweenService:Create(stroke, TweenInfo.new(0.4), { Transparency = 1 }):Play()
	fade:Play()
	fade.Completed:Wait()
	banner:Destroy()
end)
