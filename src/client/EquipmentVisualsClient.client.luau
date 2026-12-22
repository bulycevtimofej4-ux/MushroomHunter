local Players = game:GetService("Players")

local player = Players.LocalPlayer

local function clearEquipmentVisuals(character)
	for _, obj in ipairs(character:GetChildren()) do
		if obj.Name == "EquipVisual_Hand" or obj.Name == "EquipVisual_Feet" or obj.Name == "EquipVisual_Legacy" then
			obj:Destroy()
		end
	end
end

local function makeWeldedPart(model, parentPart, name, size, color, material, offsetCFrame)
	local p = Instance.new("Part")
	p.Name = name
	p.Size = size
	p.Color = color
	p.Material = material
	p.CanCollide = false
	p.CanQuery = false
	p.CanTouch = false
	p.Massless = true
	p.CFrame = parentPart.CFrame * offsetCFrame
	p.Parent = model

	local weld = Instance.new("WeldConstraint")
	weld.Part0 = parentPart
	weld.Part1 = p
	weld.Parent = p

	return p
end

local function attachGoldenBasket(character)
	local hand = character:FindFirstChild("LeftHand") or character:FindFirstChild("Left Arm") or character:FindFirstChild("RightHand") or character:FindFirstChild("Right Arm")
	if not hand then return end

	local model = Instance.new("Model")
	model.Name = "EquipVisual_Hand"

	local basket = makeWeldedPart(
		model,
		hand,
		"BasketBody",
		Vector3.new(1.1, 0.8, 1.1),
		Color3.fromRGB(255, 205, 55),
		Enum.Material.SmoothPlastic,
		CFrame.new(0, -0.65, 0)
	)
	basket.Reflectance = 0.2

	model.Parent = character
end

local function attachBoots(character)
	local leftFoot = character:FindFirstChild("LeftFoot") or character:FindFirstChild("Left Leg")
	local rightFoot = character:FindFirstChild("RightFoot") or character:FindFirstChild("Right Leg")
	if not leftFoot or not rightFoot then return end

	local leftLower = character:FindFirstChild("LeftLowerLeg") or leftFoot
	local rightLower = character:FindFirstChild("RightLowerLeg") or rightFoot

	local isR15 = character:FindFirstChild("LeftFoot") ~= nil

	local bootGreen = Color3.fromRGB(56, 126, 54)
	local cuffGreen = Color3.fromRGB(40, 94, 39)
	local soleDark = Color3.fromRGB(38, 34, 30)

	local model = Instance.new("Model")
	model.Name = "EquipVisual_Feet"

	local sides = {
		{ foot = leftFoot, lower = leftLower },
		{ foot = rightFoot, lower = rightLower },
	}

	for _, side in ipairs(sides) do
		local foot = side.foot
		local lower = side.lower

		local w = foot.Size.X + 0.14
		local l = foot.Size.Z + 0.34
		local bottomY = -foot.Size.Y * 0.5

		local soleHeight = 0.14
		local footBodyHeight = isR15 and (foot.Size.Y + 0.08) or 0.48
		local toeLength = l * 0.42
		local toeHeight = footBodyHeight * 0.78

		-- 1. Подошва
		makeWeldedPart(
			model,
			foot,
			"BootSole",
			Vector3.new(w + 0.04, soleHeight, l + 0.04),
			soleDark,
			Enum.Material.Rubber,
			CFrame.new(0, bottomY + soleHeight * 0.5 - 0.02, -0.12)
		)

		-- 2. Каблук
		makeWeldedPart(
			model,
			foot,
			"BootHeel",
			Vector3.new(w + 0.04, 0.08, l * 0.36),
			soleDark,
			Enum.Material.Rubber,
			CFrame.new(0, bottomY + 0.02, l * 0.32 - 0.12)
		)

		-- 3. Основная колодка ступни
		makeWeldedPart(
			model,
			foot,
			"BootFoot",
			Vector3.new(w, footBodyHeight, foot.Size.Z + 0.14),
			bootGreen,
			Enum.Material.SmoothPlastic,
			CFrame.new(0, bottomY + soleHeight + footBodyHeight * 0.5 - 0.03, -0.02)
		)

		-- 4. Вытянутый носок сапога спереди
		makeWeldedPart(
			model,
			foot,
			"BootToe",
			Vector3.new(w * 0.96, toeHeight, toeLength),
			bootGreen,
			Enum.Material.SmoothPlastic,
			CFrame.new(0, bottomY + soleHeight + toeHeight * 0.5 - 0.03, -(foot.Size.Z * 0.5) - toeLength * 0.35)
		)

		-- 5. Голенище и отворот
		if isR15 and lower ~= foot then
			local shaftHeight = lower.Size.Y * 0.78
			local shaftY = -lower.Size.Y * 0.5 + shaftHeight * 0.5

			makeWeldedPart(
				model,
				lower,
				"BootShaft",
				Vector3.new(lower.Size.X + 0.14, shaftHeight, lower.Size.Z + 0.14),
				bootGreen,
				Enum.Material.SmoothPlastic,
				CFrame.new(0, shaftY, 0)
			)

			makeWeldedPart(
				model,
				lower,
				"BootCuff",
				Vector3.new(lower.Size.X + 0.2, 0.16, lower.Size.Z + 0.2),
				cuffGreen,
				Enum.Material.SmoothPlastic,
				CFrame.new(0, shaftY + shaftHeight * 0.5, 0)
			)
		else
			-- Для R6-персонажей (если у кого-то R6)
			local shaftHeight = 0.75
			local shaftY = bottomY + soleHeight + footBodyHeight + shaftHeight * 0.5 - 0.05

			makeWeldedPart(
				model,
				foot,
				"BootShaft",
				Vector3.new(w, shaftHeight, foot.Size.Z + 0.14),
				bootGreen,
				Enum.Material.SmoothPlastic,
				CFrame.new(0, shaftY, 0)
			)

			makeWeldedPart(
				model,
				foot,
				"BootCuff",
				Vector3.new(w + 0.08, 0.16, foot.Size.Z + 0.22),
				cuffGreen,
				Enum.Material.SmoothPlastic,
				CFrame.new(0, shaftY + shaftHeight * 0.5, 0)
			)
		end
	end

	model.Parent = character
end

local function refreshCharacterVisuals()
	local character = player.Character
	if not character then return end

	clearEquipmentVisuals(character)

	local legacy = player:GetAttribute("EquippedItem") or ""
	local handItem = player:GetAttribute("EquippedHand") or (legacy == "GoldenBasket" and legacy or "")
	local feetItem = player:GetAttribute("EquippedFeet") or (legacy == "ForestBoots" and legacy or "")

	if handItem == "GoldenBasket" then
		attachGoldenBasket(character)
	end

	if feetItem == "ForestBoots" then
		attachBoots(character)
	end
end

player:GetAttributeChangedSignal("EquippedHand"):Connect(refreshCharacterVisuals)
player:GetAttributeChangedSignal("EquippedFeet"):Connect(refreshCharacterVisuals)
player:GetAttributeChangedSignal("EquippedItem"):Connect(refreshCharacterVisuals)

player.CharacterAdded:Connect(function(char)
	task.wait(0.2)
	if player.Character == char then
		refreshCharacterVisuals()
	end
end)

if player.Character then
	refreshCharacterVisuals()
end
