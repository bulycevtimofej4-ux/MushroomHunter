local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local returnEvent = ReplicatedStorage:FindFirstChild("ReturnToLobbyEvent")
if not returnEvent then
	returnEvent = Instance.new("RemoteEvent")
	returnEvent.Name = "ReturnToLobbyEvent"
	returnEvent.Parent = ReplicatedStorage
end

local cooldowns = {}

local function getLobbySpawn()
	local lobby = workspace:FindFirstChild("Floating Lobby")
	if lobby then
		local spawnLoc = lobby:FindFirstChildWhichIsA("SpawnLocation", true)
		if spawnLoc then
			return spawnLoc
		end
	end
	for _, obj in ipairs(workspace:GetDescendants()) do
		if obj:IsA("SpawnLocation") and obj.Enabled then
			return obj
		end
	end
	return nil
end

returnEvent.OnServerEvent:Connect(function(player)
	local now = tick()
	if cooldowns[player] and now - cooldowns[player] < 3 then
		return
	end
	cooldowns[player] = now

	local character = player.Character
	local rootPart = character and character:FindFirstChild("HumanoidRootPart")
	local humanoid = character and character:FindFirstChildWhichIsA("Humanoid")
	if not rootPart or not humanoid or humanoid.Health <= 0 then
		return
	end

	local lobbySpawn = getLobbySpawn()
	if not lobbySpawn then
		warn("[LobbyReturnServer] SpawnLocation в Floating Lobby не найден!")
		return
	end

	-- Подгружаем область лобби при включенном StreamingEnabled
	if workspace.StreamingEnabled then
		pcall(function()
			player:RequestStreamAroundAsync(lobbySpawn.Position)
		end)
	end

	-- Сбрасываем инерцию и ставим персонажа ровно над спавном
	rootPart.AssemblyLinearVelocity = Vector3.zero
	rootPart.AssemblyAngularVelocity = Vector3.zero
	character:PivotTo(lobbySpawn.CFrame * CFrame.new(0, 3.5, 0))
end)

Players.PlayerRemoving:Connect(function(player)
	cooldowns[player] = nil
end)
