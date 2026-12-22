local Players = game:GetService("Players")
local player = Players.LocalPlayer
local playerGui = player:WaitForChild("PlayerGui")

-- Создаем автономный интерфейс для отображения эффектов
local screenGui = Instance.new("ScreenGui")
screenGui.Name = "BuffIndicatorGui"
screenGui.ResetOnSpawn = false
screenGui.Parent = playerGui

local buffFrame = Instance.new("Frame")
buffFrame.Name = "BuffFrame"
buffFrame.Size = UDim2.new(0, 260, 0, 38)
buffFrame.Position = UDim2.new(1, -280, 1, -135) -- Над окном уровня в правом нижнем углу
buffFrame.BackgroundColor3 = Color3.fromRGB(32, 26, 20)
buffFrame.BackgroundTransparency = 0.15
buffFrame.BorderSizePixel = 0
buffFrame.Visible = false
buffFrame.Parent = screenGui

local corner = Instance.new("UICorner")
corner.CornerRadius = UDim.new(0, 8)
corner.Parent = buffFrame

local stroke = Instance.new("UIStroke")
stroke.Color = Color3.fromRGB(255, 175, 65)
stroke.Thickness = 1.5
stroke.Parent = buffFrame

local label = Instance.new("TextLabel")
label.Size = UDim2.new(1, -16, 1, 0)
label.Position = UDim2.new(0, 8, 0, 0)
label.BackgroundTransparency = 1
label.TextColor3 = Color3.fromRGB(255, 220, 130)
label.Font = Enum.Font.GothamBold
label.TextSize = 14
label.TextXAlignment = Enum.TextXAlignment.Center
label.Text = ""
label.Parent = buffFrame

local function formatTime(seconds)
	local mins = math.floor(seconds / 60)
	local secs = seconds % 60
	return string.format("%02d:%02d", mins, secs)
end

-- Обновляем надпись каждую секунду на основе атрибута ExpBoostEndTime
task.spawn(function()
	while true do
		local endTime = player:GetAttribute("ExpBoostEndTime") or 0
		local remaining = math.max(0, math.floor(endTime - os.time()))

		if remaining > 0 then
			buffFrame.Visible = true
			label.Text = "🍖 Шашлык: +20% ОПЫТ (" .. formatTime(remaining) .. ")"
		else
			buffFrame.Visible = false
		end

		task.wait(0.5)
	end
end)
