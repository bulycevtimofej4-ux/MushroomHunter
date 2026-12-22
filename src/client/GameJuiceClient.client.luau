local Players = game:GetService("Players")
local Debris = game:GetService("Debris")

local player = Players.LocalPlayer

-- Звуки из стандартной библиотеки Roblox (проигрываются локально для игрока)
local SOUNDS = {
	PickMushroom = { Id = "rbxassetid://9118823101", Volume = 0.65, Pitch = 1.2 },  -- Чёткий звук среза/сбора
	PickPoison   = { Id = "rbxassetid://9118823101", Volume = 0.85, Pitch = 0.45 }, -- Глухой звук разочарования/яда (поганка)
	CookItem     = { Id = "rbxassetid://9113420777", Volume = 0.7,  Pitch = 1.0 },  -- Звук готовки / шипения
	LevelUp      = { Id = "rbxassetid://4612375233", Volume = 0.85, Pitch = 1.0 },  -- Фанфары повышения уровня
}

local function playSound(soundData)
	local s = Instance.new("Sound")
	s.SoundId = soundData.Id
	s.Volume = soundData.Volume
	s.PlaybackSpeed = soundData.Pitch
	s.Parent = workspace
	s:Play()
	Debris:AddItem(s, 4)
end

-- Вспышка частиц вокруг персонажа
local function emitParticles(colorStart, colorEnd, count, speed, lifetime)
	local char = player.Character
	local root = char and char:FindFirstChild("HumanoidRootPart")
	if not root then return end

	local att = Instance.new("Attachment")
	att.Parent = root

	local emitter = Instance.new("ParticleEmitter")
	emitter.Color = ColorSequence.new(colorStart, colorEnd)
	emitter.Size = NumberSequence.new({
		NumberSequenceKeypoint.new(0, 0.45),
		NumberSequenceKeypoint.new(1, 0),
	})
	emitter.Transparency = NumberSequence.new({
		NumberSequenceKeypoint.new(0, 0.1),
		NumberSequenceKeypoint.new(1, 1),
	})
	emitter.LightEmission = 0.6
	emitter.Speed = NumberRange.new(speed * 0.7, speed)
	emitter.SpreadAngle = Vector2.new(360, 360)
	emitter.Lifetime = NumberRange.new(lifetime * 0.8, lifetime)
	emitter.Rate = 0
	emitter.Parent = att

	emitter:Emit(count)
	Debris:AddItem(att, lifetime + 0.5)
end

-- 1. Отслеживаем сбор грибов (отдельно поганку и обычные) и повышение уровня
task.spawn(function()
	local leaderstats = player:WaitForChild("leaderstats", 15)
	local invFolder = player:WaitForChild("MushroomInventory", 15)
	if not leaderstats then return end

	local lastPoisonTime = 0
	if invFolder then
		local deathCapVal = invFolder:WaitForChild("DeathCap", 15)
		if deathCapVal and deathCapVal:IsA("IntValue") then
			local lastCap = deathCapVal.Value
			deathCapVal.Changed:Connect(function(newVal)
				if newVal > lastCap then
					lastPoisonTime = tick()
					playSound(SOUNDS.PickPoison)
					emitParticles(
						Color3.fromRGB(135, 175, 85),
						Color3.fromRGB(75, 95, 45),
						16,
						6,
						0.8
					)
				end
				lastCap = newVal
			end)
		end
	end

	local bagStat = leaderstats:WaitForChild("Грибы", 15)
	if bagStat then
		local lastBag = bagStat.Value
		bagStat.Changed:Connect(function(newVal)
			if newVal > lastBag then
				-- Если только что собрали поганку, не играем весёлый звук
				if (tick() - lastPoisonTime) > 0.15 then
					playSound(SOUNDS.PickMushroom)
					emitParticles(
						Color3.fromRGB(130, 255, 130),
						Color3.fromRGB(255, 240, 120),
						14,
						8,
						0.6
					)
				end
			end
			lastBag = newVal
		end)
	end

	local levelStat = leaderstats:WaitForChild("Уровень", 15)
	if levelStat then
		local lastLevel = levelStat.Value
		levelStat.Changed:Connect(function(newLvl)
			if newLvl > lastLevel then
				playSound(SOUNDS.LevelUp)
				emitParticles(
					Color3.fromRGB(255, 215, 60),
					Color3.fromRGB(255, 130, 40),
					35,
					14,
					1.1
				)
			end
			lastLevel = newLvl
		end)
	end
end)

-- 2. Отслеживаем готовку шашлыка на костре
task.spawn(function()
	local ownedFolder = player:WaitForChild("OwnedItems", 15)
	if not ownedFolder then return end

	local function watchSkewer(obj)
		if obj.Name ~= "ForestSkewer" or not obj:IsA("IntValue") then return end
		local lastCount = obj.Value
		obj.Changed:Connect(function(newCount)
			if newCount > lastCount then
				playSound(SOUNDS.CookItem)
				emitParticles(
					Color3.fromRGB(255, 150, 40),
					Color3.fromRGB(255, 60, 20),
					22,
					10,
					0.8
				)
			end
			lastCount = newCount
		end)
	end

	for _, child in ipairs(ownedFolder:GetChildren()) do
		watchSkewer(child)
	end

	ownedFolder.ChildAdded:Connect(function(child)
		if child.Name == "ForestSkewer" and child:IsA("IntValue") then
			playSound(SOUNDS.CookItem)
			emitParticles(
				Color3.fromRGB(255, 150, 40),
				Color3.fromRGB(255, 60, 20),
				22,
				10,
				0.8
			)
			watchSkewer(child)
		end
	end)
end)
