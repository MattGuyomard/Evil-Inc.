--!strict
-- Bus d'événements serveur. Les systèmes émetteurs ignorent qui écoute :
-- quêtes, succès, statistiques et analytics s'y abonnent sans modifier le reste.
-- Ces signaux sont internes au serveur : aucun client ne peut les déclencher.

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Signal = require(ReplicatedStorage.Shared.Signal)

export type TaskInfo = {
	taskId: string, -- identifiant stable de la définition, ex. "facilities.clean_floor"
	department: string, -- id de département (voir Shared.Ranks)
	grade: string?, -- note S/A/B/C (Shared.TaskPerformance), absente sans mesure
	streak: number?, -- série de travail après cette tâche
}

local GameEvents = {
	-- Une tâche a été validée par le serveur.
	TaskCompleted = Signal.new() :: Signal.Signal<Player, TaskInfo>,
	-- Solde de EvilBucks modifié : (joueur, nouveau solde, variation, raison).
	CurrencyChanged = Signal.new() :: Signal.Signal<Player, number, number, string>,
	-- XP modifiée : (joueur, nouvelle XP, variation, raison).
	XPChanged = Signal.new() :: Signal.Signal<Player, number, number, string>,
	-- Rang modifié : (joueur, nouveau rang, ancien rang).
	RankChanged = Signal.new() :: Signal.Signal<Player, number, number>,
	-- Département d'affectation modifié : (joueur, nouveau, ancien).
	DepartmentChanged = Signal.new() :: Signal.Signal<Player, string, string>,
}

return table.freeze(GameEvents)
