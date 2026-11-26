--!strict
-- Accès aux ressources importées dans le place (gestionnaire de contenus) :
-- ReplicatedStorage.Sounds_Folder et AssetLibrary.Sounds (Sound), ReplicatedStorage.UI_Folder (Decal).
-- Les noms correspondent aux fichiers Kenney d'origine.

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local SoundService = game:GetService("SoundService")

local Assets = {}

-- Sons utilisés par le jeu, par rôle (un rôle peut avoir plusieurs variantes).
Assets.Sounds = table.freeze({
	click = { "pepSound1", "pepSound2", "pepSound3" },
	menuClick = { "switch_clickSmall" },
	focusIn = { "phaserUp3" },
	focusOut = { "phaserDown2" },
	success = { "threeTone1", "powerUp2" },
	fail = { "lowDown" },
	tick = { "laserRetro_000", "laserRetro_002" },
	wireGrab = { "impactMetal_004" },
	wireConnect = { "zap1" },
	wireWrong = { "zapTwoTone" },
	lever = { "impactMetal_000" },
	powerDown = { "lowFrequency_explosion_000" },
	powerUp = { "powerUp1" },
	door = { "doorOpen_001" },
	doorClose = { "doorClose_001" },
	steam = { "thrusterFire_001" },
	brew = { "slime_000" },
	-- Bruitages ProSoundEffects (Creator Store, licence Roblox).
	pour = { "pse_pour" },
	trashRustle = { "pse_trashRustle" },
	bagFlutter = { "pse_bagFlutter" },
	bagDrop = { "pse_bagDrop" },
	squeak = { "pse_squeak" },
	airSpray = { "pse_airSpray" },
	splash = { "pse_splash" },
	wipe = { "pse_wipe" },
	-- Bibliothèque ReplicatedStorage.AssetLibrary.Sounds (panneaux de tâches façon Among Us).
	panelOpen = { "whoosh_synth_1" },
	panelClose = { "whoosh_swish_2" },
	paperGrab = { "paper_scrunch_1" },
	paperDrop = { "paper_newspaperDrop" },
	plasticRip = { "paper_plasticRip" },
	plasticStretch = { "rubber_sheetDrag" },
	knot = { "switch_springSnip" },
	snap = { "switch_clickSmall" },
	binKnock = { "impact_trashCanKick_1" },
	taskDone = { "success_pathComplete" },
	stageDone = { "success_eggCollect" },
	denied = { "alarm_scifiDenied" },
	sprayBottle = { "clean_sprayBottle_1", "clean_sprayBottle_2" },
	creatureGlop = { "creature_glopWet" },
	creatureGrowl = { "creature_growlBeastly_1", "creature_growlBeastly_2" },
	keyTap = { "office_keycapTap" },
	toggle = { "switch_toggleMetal" },
	clockTick = { "clock_mantleClick_1", "clock_mantleClick_2" },
	steamHiss = { "steam_burstRelease" },
	marker = { "rubber_sheetDrag" },
	cash = { "money_cashRegister" },
	reactorHum = { "spaceEngineLow_000" },
	computerHum = { "computerNoise_001" },
})

-- Groupe de volume par rôle (les autres rôles vont dans « SFX »).
local AMBIENCE_ROLES = { reactorHum = true, computerHum = true }

function Assets.groupFor(role: string): SoundGroup?
	local group = SoundService:FindFirstChild(if AMBIENCE_ROLES[role] then "Ambience" else "SFX")
	return if group and group:IsA("SoundGroup") then group else nil
end

-- Icônes (pack Kenney Generic Items) pour les repères de tâches.
Assets.Icons = table.freeze({
	clock = "genericItem_color_087",
	frame = "genericItem_color_010",
	reactor = "genericItem_color_077",
	espresso = "genericItem_color_124",
	clean = "genericItem_color_003",
	wrench = "genericItem_color_004",
	trash = "genericItem_color_038",
	water = "genericItem_color_118",
	squeegee = "genericItem_color_014",
	computer = "genericItem_color_051",
})

-- Les sons sont cherchés dans Sounds_Folder puis dans AssetLibrary.Sounds.
local function findSound(name: string): Sound?
	local primary = ReplicatedStorage:FindFirstChild("Sounds_Folder")
	local found = primary and primary:FindFirstChild(name)
	if not found then
		local library = ReplicatedStorage:FindFirstChild("AssetLibrary")
		local sounds = library and library:FindFirstChild("Sounds")
		found = sounds and sounds:FindFirstChild(name)
	end
	return if found and found:IsA("Sound") then found else nil
end

-- Sound modèle pour un rôle (variante au hasard), ou nil s'il manque.
function Assets.sound(role: string): Sound?
	local names = Assets.Sounds[role]
	if not names then
		return nil
	end
	return findSound(names[math.random(1, #names)])
end

-- Joue un son d'interface (client) ou dans le monde si `parent` est une pièce.
-- `length` coupe les fichiers longs (fondu court) pour n'en garder que l'attaque.
function Assets.play(role: string, parent: Instance?, volume: number?, pitch: number?, length: number?): Sound?
	local template = Assets.sound(role)
	if not template then
		return nil
	end
	local sound = template:Clone()
	sound.SoundGroup = Assets.groupFor(role)
	sound.Volume = volume or template.Volume
	sound.PlaybackSpeed = pitch or 1
	sound.Parent = parent or SoundService
	if parent and parent:IsA("BasePart") then
		sound.RollOffMaxDistance = 60
	end
	sound:Play()
	if length then
		task.delay(length, function()
			if sound.Parent then
				sound:Stop()
				sound:Destroy()
			end
		end)
	end
	sound.Ended:Once(function()
		sound:Destroy()
	end)
	task.delay(math.max(sound.TimeLength, 1) + 2, function()
		if sound.Parent then
			sound:Destroy()
		end
	end)
	return sound
end

-- Image (rbxassetid) d'une icône ou d'un élément d'interface par nom de fichier.
function Assets.image(name: string): string
	local folder = ReplicatedStorage:FindFirstChild("UI_Folder")
	local decal = folder and folder:FindFirstChild(name)
	return if decal and decal:IsA("Decal") then decal.Texture else ""
end

return table.freeze(Assets)
