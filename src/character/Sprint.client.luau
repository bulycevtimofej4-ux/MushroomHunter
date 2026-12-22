--!strict
-- Поместить в StarterPlayer -> StarterCharacterScripts -> LocalScript

local UserInputService = game:GetService("UserInputService")
local TweenService = game:GetService("TweenService")

local character = script.Parent :: Model
local humanoid = character:WaitForChild("Humanoid") :: Humanoid
local camera = workspace.CurrentCamera

local WALK_SPEED = 11   -- плавный спокойный шаг
local SPRINT_SPEED = 24 -- обычный бег на Shift
local DEFAULT_FOV = 70
local SPRINT_FOV = 76

humanoid.WalkSpeed = WALK_SPEED
local isSprinting = false

local function setSprint(active: boolean)
	if isSprinting == active then return end
	isSprinting = active
	humanoid.WalkSpeed = if active then SPRINT_SPEED else WALK_SPEED

	if camera then
		TweenService:Create(camera, TweenInfo.new(0.25, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {
			FieldOfView = if active then SPRINT_FOV else DEFAULT_FOV
		}):Play()
	end
end

UserInputService.InputBegan:Connect(function(input, gameProcessed)
	if gameProcessed then return end
	if input.KeyCode == Enum.KeyCode.LeftShift or input.KeyCode == Enum.KeyCode.RightShift then
		setSprint(true)
	end
end)

UserInputService.InputEnded:Connect(function(input)
	if input.KeyCode == Enum.KeyCode.LeftShift or input.KeyCode == Enum.KeyCode.RightShift then
		setSprint(false)
	end
end)
