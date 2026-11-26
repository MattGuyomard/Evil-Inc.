--!strict
-- Paramètres du joueur (audio, interface) : lecture et sauvegarde dans le profil.
-- Crée aussi les SoundGroups partagés (Music, SFX, Ambience) ; chaque client
-- règle leur volume localement selon ses paramètres.

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local ServerScriptService = game:GetService("ServerScriptService")
local SoundService = game:GetService("SoundService")

local Remotes = require(ReplicatedStorage.Shared.Remotes)
local Settings = require(ReplicatedStorage.Shared.Settings)
local PlayerData = require(ServerScriptService.Server.Services.PlayerData)

local GROUPS = { "Music", "SFX", "Ambience" }

local SettingsService = {}

function SettingsService.start()
	for _, name in GROUPS do
		if not SoundService:FindFirstChild(name) then
			local group = Instance.new("SoundGroup")
			group.Name = name
			group.Parent = SoundService
		end
	end

	Remotes.func("GetSettings").OnServerInvoke = function(player: Player)
		local data = PlayerData.waitFor(player, 20)
		return if data then data.Settings else Settings.DEFAULTS
	end

	local lastSave: { [Player]: number } = {}
	Players.PlayerRemoving:Connect(function(player)
		lastSave[player] = nil
	end)
	Remotes.event("SaveSettings").OnServerEvent:Connect(function(player: Player, input: unknown)
		local now = os.clock()
		if now - (lastSave[player] or -math.huge) < 0.5 then
			return
		end
		lastSave[player] = now
		local clean = Settings.sanitize(input)
		PlayerData.update(player, function(data)
			data.Settings = clean
		end)
	end)
end

return SettingsService
