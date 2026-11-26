--!strict
-- Règles communes à toutes les tâches : droit de faire la tâche (rang), récompenses
-- (XP, EvilBucks), signal TaskCompleted et déclenchement des tâches en chaîne.
-- Les fonctionnalités implémentent l'interaction et appellent Tasks.complete.
--
-- Gestes avec interface client : la fonctionnalité ouvre une session avec
-- Tasks.openGesture ; le client répond par TaskAction ; le validateur de la
-- session décide, côté serveur, si le geste est réussi.

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local ServerScriptService = game:GetService("ServerScriptService")

local GameConfig = require(ReplicatedStorage.Shared.GameConfig)
local Remotes = require(ReplicatedStorage.Shared.Remotes)
local TaskCatalog = require(ReplicatedStorage.Shared.TaskCatalog)
local Career = require(ServerScriptService.Server.Services.Career)
local Economy = require(ServerScriptService.Server.Services.Economy)
local GameEvents = require(ServerScriptService.Server.Services.GameEvents)
local Notify = require(ServerScriptService.Server.Services.Notify)
local PlayerData = require(ServerScriptService.Server.Services.PlayerData)

export type Gesture = {
	taskId: string,
	key: string, -- identifie l'incident (ex. "portrait")
	payload: { [string]: any }, -- paramètres envoyés au client
	validate: (player: Player, result: any, elapsed: number) -> boolean,
	onSuccess: (player: Player) -> (),
	onCancel: ((player: Player) -> ())?,
	maxDistance: number?,
	origin: Vector3?,
}

type Session = Gesture & { openedAt: number }

local triggerHandlers: { [string]: (source: string) -> () } = {}
local sessions: { [Player]: Session } = {}
local lastAction: { [Player]: number } = {}

local Tasks = {}

function Tasks.canDo(player: Player, taskId: string): boolean
	local definition = TaskCatalog.get(taskId)
	local data = PlayerData.get(player)
	-- Les comptes développeurs peuvent tester toutes les tâches, quel que soit leur rang.
	return definition ~= nil and data ~= nil and (data.Rank >= definition.minRank or GameConfig.isDev(player))
end

-- Explique pourquoi une tâche est refusée (rang insuffisant) au joueur.
function Tasks.deny(player: Player, taskId: string)
	local definition = TaskCatalog.get(taskId)
	if definition then
		Notify.send(player, "denied", `Rang {definition.minRank} requis pour « {definition.name} »`)
	end
end

-- Valide une tâche terminée : récompenses, signal, puis tâches en chaîne.
-- `chain` = false empêche le déclenchement (ex. plusieurs contributeurs).
function Tasks.complete(player: Player, taskId: string, chain: boolean?): boolean
	local definition = TaskCatalog.get(taskId)
	if not definition or not Tasks.canDo(player, taskId) then
		return false
	end
	Economy.add(player, definition.reward, taskId)
	Career.addXP(player, definition.xp, taskId)
	Notify.send(player, "reward", `{definition.name}  +{definition.xp} XP  +E${definition.reward}`)
	GameEvents.TaskCompleted:Fire(player, { taskId = taskId, department = definition.department })
	if chain ~= false then
		Tasks.trigger(taskId)
	end
	return true
end

-- Déclenche les tâches en chaîne de `taskId` (définies dans le catalogue).
function Tasks.trigger(taskId: string)
	local definition = TaskCatalog.get(taskId)
	for _, target in (definition and definition.triggers) or {} do
		local handler = triggerHandlers[target]
		if handler then
			task.spawn(handler, taskId)
		else
			warn(`[Tasks] Aucune fonctionnalité ne gère la tâche déclenchée {target}`)
		end
	end
end

-- Une fonctionnalité déclare comment faire apparaître une tâche « triggered ».
function Tasks.onTrigger(taskId: string, handler: (source: string) -> ())
	assert(TaskCatalog.get(taskId), `Tâche inconnue : {taskId}`)
	triggerHandlers[taskId] = handler
end

-- Joueur occupé sur l'incident `key`, s'il y en a un.
function Tasks.busy(key: string): Player?
	for player, session in sessions do
		if session.key == key then
			return player
		end
	end
	return nil
end

local function cancel(player: Player)
	local session = sessions[player]
	sessions[player] = nil
	if session and session.onCancel then
		task.spawn(session.onCancel, player)
	end
end

-- Ouvre l'interface d'un geste chez le joueur (un seul joueur par incident).
function Tasks.openGesture(player: Player, gesture: Gesture): boolean
	local current = Tasks.busy(gesture.key)
	if current and current ~= player then
		Notify.send(player, "denied", `{current.DisplayName} s'en occupe déjà.`)
		return false
	end
	cancel(player)
	local definition = TaskCatalog.get(gesture.taskId)
	assert(definition, `Tâche inconnue : {gesture.taskId}`)
	local session = table.clone(gesture) :: Session
	session.openedAt = os.clock()
	sessions[player] = session
	Remotes.event("TaskPrompt"):FireClient(player, "open", gesture.key, definition.gesture, definition.id, gesture.payload)
	return true
end

-- Ferme les interfaces ouvertes sur un incident (résolu ailleurs, panne terminée…).
function Tasks.closeGestures(key: string)
	for player, session in sessions do
		if session.key == key then
			sessions[player] = nil
			Remotes.event("TaskPrompt"):FireClient(player, "close", key)
		end
	end
end

function Tasks.start()
	Players.PlayerRemoving:Connect(function(player)
		cancel(player)
		lastAction[player] = nil
	end)
	Remotes.event("TaskAction").OnServerEvent:Connect(function(player: Player, key: unknown, result: unknown)
		local now = os.clock()
		if now - (lastAction[player] or -math.huge) < 0.2 then
			return
		end
		lastAction[player] = now
		local session = sessions[player]
		if typeof(key) ~= "string" or not session or session.key ~= key then
			return
		end
		if result == "cancel" then
			cancel(player)
			return
		end
		if session.origin and session.maxDistance then
			local character = player.Character
			local root = character and character:FindFirstChild("HumanoidRootPart")
			if not root or not root:IsA("BasePart") or (root.Position - session.origin).Magnitude > session.maxDistance then
				cancel(player)
				Remotes.event("TaskPrompt"):FireClient(player, "close", key)
				return
			end
		end
		if session.validate(player, result, now - session.openedAt) then
			sessions[player] = nil
			Remotes.event("TaskPrompt"):FireClient(player, "done", key)
			session.onSuccess(player)
		end
	end)
end

return Tasks
