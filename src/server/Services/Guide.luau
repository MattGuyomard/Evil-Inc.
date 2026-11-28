--!strict
-- Chemin en pointillés : le serveur indique au joueur la prochaine étape d'une
-- tâche (objet à aller chercher, endroit où déposer…). Le client trace le chemin
-- et affiche la fiche de la tâche en haut à droite (Controllers/Guide). Une seule
-- cible par joueur ; nil efface le chemin.
-- La croix de la fiche envoie TaskGuideCancel : le serveur appelle le `onCancel`
-- de l'étape en cours (abandon de la sélection, la tâche reste à faire).

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Remotes = require(ReplicatedStorage.Shared.Remotes)

export type Info = {
	taskId: string?,
	step: string?,
	onCancel: (() -> ())?,
	position: Vector3?,
}

type Entry = { target: Instance, info: Info? }

local Guide = {}

local current: { [Player]: Entry } = {}
local lastCancel: { [Player]: number } = {}

function Guide.show(player: Player, target: Instance, label: string, info: Info?)
	current[player] = { target = target, info = info }
	Remotes.event("TaskGuide")
		:FireClient(player, target, label, info and info.taskId, info and info.step, info and info.position)
end

function Guide.canReplace(player: Player): boolean
	local entry = current[player]
	return not (entry and entry.info and entry.info.onCancel)
end

function Guide.clear(player: Player, target: Instance?)
	-- `target` : n'efface que si le chemin affiché mène encore à cet objet.
	local entry = current[player]
	if target and (not entry or entry.target ~= target) then
		return
	end
	current[player] = nil
	if player.Parent then
		Remotes.event("TaskGuide"):FireClient(player, nil, nil)
	end
end

Remotes.event("TaskGuideCancel").OnServerEvent:Connect(function(player: Player)
	local now = os.clock()
	if now - (lastCancel[player] or 0) < 0.5 then
		return
	end
	lastCancel[player] = now
	local entry = current[player]
	if not entry then
		-- fiche périmée côté client : on la referme simplement
		Remotes.event("TaskGuide"):FireClient(player, nil, nil)
		return
	end
	current[player] = nil
	local onCancel = entry.info and entry.info.onCancel
	if onCancel then
		local ok, err = pcall(onCancel)
		if not ok then
			warn("[Guide] onCancel:", err)
		end
	end
	-- onCancel a pu relancer un guidage : n'efface que s'il n'y en a pas de nouveau
	if not current[player] then
		Guide.clear(player)
	end
end)

Players.PlayerRemoving:Connect(function(player)
	current[player] = nil
	lastCancel[player] = nil
end)

return Guide
