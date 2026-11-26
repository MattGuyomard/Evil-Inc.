--!strict
-- Paramètres côté client : valeurs actives (aperçu), valeurs sauvegardées,
-- application des volumes (SoundGroups) et signal de changement pour les
-- autres contrôleurs (repères, titres, HUD, échelle d'interface).

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local SoundService = game:GetService("SoundService")

local Remotes = require(ReplicatedStorage.Shared.Remotes)
local Settings = require(ReplicatedStorage.Shared.Settings)
local Signal = require(ReplicatedStorage.Shared.Signal)

local ClientSettings = {
	Changed = Signal.new() :: Signal.Signal<Settings.Settings>,
}

local saved: Settings.Settings = table.clone(Settings.DEFAULTS)
local active: Settings.Settings = table.clone(Settings.DEFAULTS)
local loaded = false

local function applyAudio(values: Settings.Settings)
	local function setGroup(name: string, volume: number)
		local group = SoundService:FindFirstChild(name)
		if group and group:IsA("SoundGroup") then
			group.Volume = if values.Muted then 0 else volume
		end
	end
	setGroup("Music", values.MusicVolume)
	setGroup("SFX", values.SfxVolume)
	setGroup("Ambience", values.AmbienceVolume)
end

function ClientSettings.get(): Settings.Settings
	return active
end

-- Aperçu immédiat (non sauvegardé).
function ClientSettings.preview(values: Settings.Settings)
	active = Settings.sanitize(values)
	applyAudio(active)
	ClientSettings.Changed:Fire(active)
end

-- Sauvegarde les valeurs actives dans le profil.
function ClientSettings.apply()
	saved = table.clone(active)
	Remotes.event("SaveSettings"):FireServer(saved)
end

-- Revient aux dernières valeurs sauvegardées.
function ClientSettings.revert()
	ClientSettings.preview(saved)
end

function ClientSettings.load()
	if loaded then
		return
	end
	loaded = true
	local ok, result = pcall(function()
		return Remotes.func("GetSettings"):InvokeServer()
	end)
	saved = Settings.sanitize(if ok then result else nil)
	-- Les SoundGroups sont créés par le serveur : on réapplique quand ils arrivent.
	SoundService.ChildAdded:Connect(function()
		applyAudio(active)
	end)
	ClientSettings.preview(saved)
end

return ClientSettings
