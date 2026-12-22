local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Workspace = game:GetService("Workspace")

local tpEvent = ReplicatedStorage:FindFirstChild("PortalTeleportEvent")
if not tpEvent then
	tpEvent = Instance.new("RemoteEvent")
	tpEvent.Name = "PortalTeleportEvent"
	tpEvent.Parent = ReplicatedStorage
end

local sunsetSpawn = Workspace:FindFirstChild("Spawn_SunsetWoods", true)
if not sunsetSpawn then
	local start = os.clock()
	repeat
		task.wait(0.2)
		sunsetSpawn = Workspace:FindFirstChild("Spawn_SunsetWoods", true)
	until sunsetSpawn or (os.clock() - start > 5)
end

local SUNSET_POS = sunsetSpawn and sunsetSpawn.Position or nil

tpEvent.OnServerEvent:Connect(function(player, locationId)
	if locationId ~= "SunsetWoods" then return end
	if not SUNSET_POS then
		tpEvent:FireClient(player, "Finish")
		return
	end

	local char = player.Character
	local root = char and char:FindFirstChild("HumanoidRootPart")
	if not root then
		tpEvent:FireClient(player, "Finish")
		return
	end

	-- Фиксируем игрока, чтобы физика не дёргалась во время загрузки
	root.Anchored = true

	-- Ждём полной загрузки чанка вокруг точки (таймаут 5 сек)
	pcall(function()
		player:RequestStreamAroundAsync(SUNSET_POS, 5)
	end)

	char:PivotTo(CFrame.new(SUNSET_POS + Vector3.new(0, 4, 0)))

	-- Даём клиенту 0.8 сек спокойно дорисовать воксели под чёрным экраном
	task.wait(0.8)

	root.Anchored = false
	tpEvent:FireClient(player, "Finish")
end)
