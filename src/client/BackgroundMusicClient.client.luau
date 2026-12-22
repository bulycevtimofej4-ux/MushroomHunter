local Players = game:GetService("Players")
local SoundService = game:GetService("SoundService")
local TweenService = game:GetService("TweenService")
local ContentProvider = game:GetService("ContentProvider")

local player = Players.LocalPlayer

-- Официальные треки Roblox APM (работают во всех плейсах без ограничений)
local TRACKS = {
	Lobby = {
		"rbxassetid://1848354536", -- Relaxed Scene (уютная гитара/пианино для лагеря)
		"rbxassetid://1837879082", -- Cozy Acoustic
	},
	Forest = {
		"rbxassetid://1841647093", -- Forest Walk / Adventure
		"rbxassetid://1836798374", -- Nature / Woodland
	},
}

local DEFAULT_VOLUME = 0.35
local FADE_TIME = 1.5

local musicFolder = SoundService:FindFirstChild("GameMusic") or Instance.new("Folder")
musicFolder.Name = "GameMusic"
musicFolder.Parent = SoundService

local lobbySound = Instance.new("Sound")
lobbySound.Name = "LobbyMusic"
lobbySound.Volume = 0
lobbySound.Looped = true
lobbySound.Parent = musicFolder

local forestSound = Instance.new("Sound")
forestSound.Name = "ForestMusic"
forestSound.Volume = 0
forestSound.Looped = true
forestSound.Parent = musicFolder

local currentZone = nil
local activeTween = nil

local function getTargetVolume()
	if player:GetAttribute("MusicMuted") == true then
		return 0
	end
	local customVol = player:GetAttribute("MusicVolume")
	if type(customVol) == "number" then
		return math.clamp(customVol, 0, 1)
	end
	return DEFAULT_VOLUME
end

local function loadWorkingTrack(soundObj, list)
	for _, id in ipairs(list) do
		soundObj.SoundId = id
		pcall(function()
			ContentProvider:PreloadAsync({ soundObj })
		end)
		task.wait(0.2)
		if soundObj.TimeLength > 0 then
			print("[Music] Загружен трек для " .. soundObj.Name .. ": " .. id)
			return true
		else
			warn("[Music] Трек недоступен, пробую следующий:", id)
		end
	end
	return false
end

local function detectZone()
	if player:GetAttribute("InForest") == true then
		return "Forest"
	end
	if player:GetAttribute("InLobby") == true then
		return "Lobby"
	end

	local char = player.Character
	local root = char and char:FindFirstChild("HumanoidRootPart")
	if not root then
		return "Lobby"
	end

	local lobbyModel = workspace:FindFirstChild("Lobby") or workspace:FindFirstChild("SpawnLocation")
	if lobbyModel then
		local lobbyPos = lobbyModel:IsA("BasePart") and lobbyModel.Position or lobbyModel:GetPivot().Position
		if (root.Position - lobbyPos).Magnitude < 130 then
			return "Lobby"
		end
	end

	return "Forest"
end

local function switchZone(newZone, instant)
	if currentZone == newZone then
		return
	end
	currentZone = newZone
	local vol = getTargetVolume()

	local targetIn = (newZone == "Lobby") and lobbySound or forestSound
	local targetOut = (newZone == "Lobby") and forestSound or lobbySound

	if not targetIn.IsPlaying then
		targetIn:Play()
	end

	if instant then
		targetIn.Volume = vol
		targetOut.Volume = 0
	else
		TweenService:Create(targetIn, TweenInfo.new(FADE_TIME), { Volume = vol }):Play()
		TweenService:Create(targetOut, TweenInfo.new(FADE_TIME), { Volume = 0 }):Play()
	end
end

local function updateVolumeImmediately()
	local vol = getTargetVolume()
	if currentZone == "Lobby" then
		lobbySound.Volume = vol
		forestSound.Volume = 0
	elseif currentZone == "Forest" then
		forestSound.Volume = vol
		lobbySound.Volume = 0
	end
end

player:GetAttributeChangedSignal("MusicMuted"):Connect(updateVolumeImmediately)
player:GetAttributeChangedSignal("MusicVolume"):Connect(updateVolumeImmediately)

task.spawn(function()
	loadWorkingTrack(lobbySound, TRACKS.Lobby)
	loadWorkingTrack(forestSound, TRACKS.Forest)

	-- Сразу включаем текущую зону без задержки
	switchZone(detectZone(), true)

	while true do
		task.wait(0.8)
		switchZone(detectZone(), false)
	end
end)
