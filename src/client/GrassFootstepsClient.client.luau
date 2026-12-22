local Players = game:GetService("Players")
local player = Players.LocalPlayer

-- Настоящий мягкий звук шагов по траве из стандартных ассетов Roblox
local GRASS_STEP_ID = "rbxassetid://9114222045"

local function setupCharacterFootsteps(character)
	local rootPart = character:WaitForChild("HumanoidRootPart", 10)
	local humanoid = character:WaitForChild("Humanoid", 10)
	if not (rootPart and humanoid) then return end

	local runningSound = rootPart:WaitForChild("Running", 10)
	if not runningSound or not runningSound:IsA("Sound") then return end

	local function updateStepSound()
		local floor = humanoid.FloorMaterial
		if floor == Enum.Material.Concrete or floor == Enum.Material.Cobblestone or floor == Enum.Material.Slate then
			runningSound.SoundId = "rbxasset://sounds/action_footsteps_plastic.mp3"
			runningSound.Volume = 0.45
		else
			runningSound.SoundId = GRASS_STEP_ID
			runningSound.Volume = 0.4
		end
	end

	updateStepSound()
	humanoid:GetPropertyChangedSignal("FloorMaterial"):Connect(updateStepSound)
	runningSound:GetPropertyChangedSignal("SoundId"):Connect(function()
		if runningSound.SoundId == "rbxasset://sounds/action_footsteps_plastic.mp3" then
			updateStepSound()
		end
	end)
end

player.CharacterAdded:Connect(setupCharacterFootsteps)
if player.Character then
	setupCharacterFootsteps(player.Character)
end
