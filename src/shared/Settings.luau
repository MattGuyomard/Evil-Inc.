--!strict
-- Paramètres joueur : valeurs par défaut et validation (partagées client/serveur).

export type Settings = {
	MusicVolume: number,
	SfxVolume: number,
	AmbienceVolume: number,
	Muted: boolean,
	ShowTaskMarkers: boolean,
	ShowPlayerTitles: boolean,
	UiScale: number,
	HideHud: boolean,
	-- Animations réduites (s'ajoute au réglage système de Roblox).
	ReduceMotion: boolean,
	-- Accueil des nouveaux employés terminé ou passé.
	TutorialDone: boolean,
}

local Settings = {}

Settings.DEFAULTS = table.freeze({
	MusicVolume = 0.85,
	SfxVolume = 0.5,
	AmbienceVolume = 0.35,
	Muted = false,
	ShowTaskMarkers = true,
	ShowPlayerTitles = true,
	UiScale = 1,
	HideHud = false,
	ReduceMotion = false,
	TutorialDone = false,
} :: Settings)

local RANGES: { [string]: NumberRange } = {
	MusicVolume = NumberRange.new(0, 1),
	SfxVolume = NumberRange.new(0, 1),
	AmbienceVolume = NumberRange.new(0, 1),
	UiScale = NumberRange.new(0.8, 1.2),
}

-- Retourne une copie valide de `input` : champs inconnus ignorés, valeurs bornées,
-- valeurs absentes ou de mauvais type remplacées par les défauts.
function Settings.sanitize(input: any): Settings
	local result = table.clone(Settings.DEFAULTS) :: any
	if typeof(input) ~= "table" then
		return result
	end
	for key, default in Settings.DEFAULTS :: any do
		local value = input[key]
		if typeof(value) == typeof(default) then
			if typeof(value) == "number" then
				local range = RANGES[key]
				if value ~= value then -- NaN
					value = default
				elseif range then
					value = math.clamp(value, range.Min, range.Max)
				end
			end
			result[key] = value
		end
	end
	return result
end

return table.freeze(Settings)
