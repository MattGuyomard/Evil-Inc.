--!strict
-- Profil persistant de chaque joueur (ProfileStore).
-- Seul ce module ouvre, modifie la structure et ferme les sessions.
-- Les autres services passent par PlayerData.get / PlayerData.update.

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local ServerScriptService = game:GetService("ServerScriptService")

local ProfileStore = require(ServerScriptService.ServerPackages.ProfileStore)
local GameConfig = require(ReplicatedStorage.Shared.GameConfig)
local Ranks = require(ReplicatedStorage.Shared.Ranks)
local Settings = require(ReplicatedStorage.Shared.Settings)
local Signal = require(ReplicatedStorage.Shared.Signal)

-- Studio écrit dans un store séparé : aucun essai ne touche aux données publiées.
local STORE_NAME = if RunService:IsStudio() then "PlayerData_Studio" else "PlayerData"
local SCHEMA_VERSION = 2

export type Stats = {
	TasksCompleted: number,
	TasksByDepartment: { [string]: number },
	TasksById: { [string]: number },
}

export type Data = {
	SchemaVersion: number,
	Rank: number,
	XP: number,
	Department: string,
	EvilBucks: number,
	Stats: Stats,
	Settings: Settings.Settings,
	FirstJoin: number,
	LastJoin: number,
}

local TEMPLATE: Data = {
	SchemaVersion = SCHEMA_VERSION,
	Rank = Ranks.MIN_RANK,
	XP = 0,
	Department = "Facilities",
	EvilBucks = 0,
	Stats = {
		TasksCompleted = 0,
		TasksByDepartment = {},
		TasksById = {},
	},
	Settings = table.clone(Settings.DEFAULTS),
	FirstJoin = 0,
	LastJoin = 0,
}

-- Migrations : MIGRATIONS[n] transforme un profil de version n-1 en version n.
-- Ne jamais modifier une migration publiée ; en ajouter une nouvelle.
local MIGRATIONS: { [number]: (data: any) -> () } = {
	-- v2 : paramètres du joueur (audio, interface).
	[2] = function(data)
		data.Settings = Settings.sanitize(data.Settings)
	end,
}

local store = ProfileStore.New(STORE_NAME, TEMPLATE)
local profiles: { [Player]: any } = {}

local PlayerData = {
	-- (joueur, données) : profil chargé, répliqué et prêt à être modifié.
	Loaded = Signal.new() :: Signal.Signal<Player, Data>,
	-- (joueur) : la session se termine ; plus aucune modification ne sera sauvegardée.
	Releasing = Signal.new() :: Signal.Signal<Player>,
}

local function migrate(data: any)
	local version = if typeof(data.SchemaVersion) == "number" then data.SchemaVersion else 0
	while version < SCHEMA_VERSION do
		version += 1
		local step = MIGRATIONS[version]
		if step then
			step(data)
		end
		data.SchemaVersion = version
	end
end

-- Corrige les valeurs hors bornes : un profil abîmé ne doit pas casser le jeu.
local function sanitize(data: Data)
	data.Rank = Ranks.clamp(if typeof(data.Rank) == "number" then data.Rank else Ranks.MIN_RANK)
	data.XP = math.max(0, if typeof(data.XP) == "number" then data.XP else 0)
	data.EvilBucks = math.max(0, if typeof(data.EvilBucks) == "number" then math.floor(data.EvilBucks) else 0)
	data.Settings = Settings.sanitize(data.Settings)
	if typeof(data.Department) ~= "string" or not Ranks.isUnlocked(data.Rank, data.Department) then
		data.Department = Ranks.highestDepartment(data.Rank).id
	end
end

local function replicate(player: Player, data: Data)
	local attributes = GameConfig.Attributes
	player:SetAttribute(attributes.rank, data.Rank)
	player:SetAttribute(attributes.xp, data.XP)
	player:SetAttribute(attributes.department, data.Department)
	player:SetAttribute(attributes.currency, data.EvilBucks)
	player:SetAttribute(attributes.isDev, GameConfig.isDev(player))
end

local function release(player: Player)
	local profile = profiles[player]
	if profile then
		profiles[player] = nil
		PlayerData.Releasing:Fire(player)
		profile:EndSession()
	end
end

local function load(player: Player)
	local profile = store:StartSessionAsync(`Player_{player.UserId}`, {
		Cancel = function()
			return player.Parent ~= Players
		end,
	})
	if profile == nil then
		-- Autre serveur en cours de sauvegarde ou DataStore indisponible.
		if player.Parent == Players then
			player:Kick("Votre profil n'a pas pu être chargé. Merci de rejoindre à nouveau.")
		end
		return
	end
	profile:AddUserId(player.UserId)
	profile:Reconcile()
	profile.OnSessionEnd:Connect(function()
		profiles[player] = nil
		if player.Parent == Players then
			player:Kick("Votre session a été ouverte ailleurs. Merci de rejoindre à nouveau.")
		end
	end)
	if player.Parent ~= Players then
		-- Le joueur est parti pendant le chargement.
		profile:EndSession()
		return
	end

	local data = profile.Data :: Data
	migrate(data)
	sanitize(data)
	local now = os.time()
	if data.FirstJoin == 0 then
		data.FirstJoin = now
	end
	data.LastJoin = now

	profiles[player] = profile
	replicate(player, data)
	player:SetAttribute(GameConfig.Attributes.dataLoaded, true)
	PlayerData.Loaded:Fire(player, data)
end

-- Données actives du joueur, ou nil si le profil n'est pas (ou plus) chargé.
function PlayerData.get(player: Player): Data?
	local profile = profiles[player]
	if profile and profile:IsActive() then
		return profile.Data :: Data
	end
	return nil
end

-- Attend le profil (nil si le joueur part ou si le délai expire).
function PlayerData.waitFor(player: Player, timeout: number?): Data?
	local deadline = os.clock() + (timeout or 30)
	while player.Parent == Players and os.clock() < deadline do
		local data = PlayerData.get(player)
		if data then
			return data
		end
		task.wait(0.1)
	end
	return nil
end

-- Modifie le profil puis réplique les attributs. Le callback ne doit pas céder.
-- Retourne false si le profil n'est pas actif (aucune modification appliquée).
function PlayerData.update(player: Player, mutate: (data: Data) -> ()): boolean
	local data = PlayerData.get(player)
	if not data then
		return false
	end
	mutate(data)
	sanitize(data)
	replicate(player, data)
	return true
end

function PlayerData.start()
	Players.PlayerAdded:Connect(load)
	Players.PlayerRemoving:Connect(release)
	for _, player in Players:GetPlayers() do
		task.spawn(load, player)
	end
end

return PlayerData
