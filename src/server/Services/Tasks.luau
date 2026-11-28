--!strict
-- Règles communes à toutes les tâches : droit de faire la tâche (rang), récompenses
-- (XP, EvilBucks), signal TaskCompleted et déclenchement des tâches en chaîne.
-- Les fonctionnalités implémentent l'interaction et appellent Tasks.complete.
--
-- Gestes avec interface client : la fonctionnalité ouvre une session avec
-- Tasks.openGesture ; le client répond par TaskAction ; le validateur de la
-- session décide, côté serveur, si le geste est réussi.

local HttpService = game:GetService("HttpService")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local ServerScriptService = game:GetService("ServerScriptService")

local GameConfig = require(ReplicatedStorage.Shared.GameConfig)
local OfficeDay = require(ReplicatedStorage.Shared.OfficeDay)
local Remotes = require(ReplicatedStorage.Shared.Remotes)
local TaskCatalog = require(ReplicatedStorage.Shared.TaskCatalog)
local WorkJournal = require(ReplicatedStorage.Shared.WorkJournal)
local Energy = require(script.Parent.Energy)
local Career = require(ServerScriptService.Server.Services.Career)
local Stats = require(ServerScriptService.Server.Services.Stats)
local GameEvents = require(ServerScriptService.Server.Services.GameEvents)
local Notify = require(ServerScriptService.Server.Services.Notify)
local PlayerData = require(ServerScriptService.Server.Services.PlayerData)

export type Gesture = {
	taskId: string,
	key: string, -- identifie l'incident (ex. "portrait")
	payload: { [string]: any }, -- paramètres envoyés au client
	validate: ((player: Player, result: any, elapsed: number) -> boolean)?,
	step: ((input: any, dt: number) -> (boolean, any?))?,
	isCurrent: () -> boolean,
	onSuccess: (player: Player) -> (),
	onStage: ((player: Player) -> boolean)?,
	canContinue: ((player: Player) -> boolean)?,
	onCancel: ((player: Player) -> ())?,
	maxDistance: number?,
	origin: Vector3?,
}

type Session = Gesture & { openedAt: number, lastInputAt: number, token: string, occurrence: {} }

local MAX_SESSION_TIME = 180
local occurrences: { [string]: {} } = {}
local credited: { [{}]: boolean } = setmetatable({}, { __mode = "k" })

local triggerHandlers: { [string]: (source: string) -> () } = {}
local sessions: { [Player]: Session } = {}
local lastAction: { [Player]: number } = {}

local Tasks = {}

function Tasks.markPrompt(prompt: ProximityPrompt, taskId: string, continuation: boolean?)
	prompt:SetAttribute("TaskId", taskId)
	if not continuation then
		prompt:AddTag("OfficeTaskPrompt")
	end
end

-- Droit de rang seul (une tâche commencée avant la fermeture peut se terminer).
local function ranked(player: Player, taskId: string): boolean
	local definition = TaskCatalog.get(taskId)
	local data = PlayerData.get(player)
	-- Les comptes développeurs peuvent tester toutes les tâches, quel que soit leur rang.
	return definition ~= nil and data ~= nil and (data.Rank >= definition.minRank or GameConfig.isDev(player))
end

-- Droit de commencer une tâche : bureau ouvert et rang suffisant.
function Tasks.canDo(player: Player, taskId: string): boolean
	return OfficeDay.isOpen() and ranked(player, taskId)
end

-- Explique pourquoi une tâche est refusée (bureau fermé ou rang insuffisant).
function Tasks.deny(player: Player, taskId: string)
	if not OfficeDay.isOpen() then
		Notify.send(player, "denied", `The office is closed. It opens at {OfficeDay.formatHour(OfficeDay.OPEN)}.`)
		return
	end
	local definition = TaskCatalog.get(taskId)
	if definition then
		Notify.send(player, "denied", `Rank {definition.minRank} required for "{definition.name}"`)
	end
end

-- Valide une tâche terminée : récompenses, signal, puis tâches en chaîne.
-- `chain` = false empêche le déclenchement (ex. plusieurs contributeurs).
function Tasks.complete(player: Player, taskId: string, occurrence: {}, chain: boolean?): boolean
	local definition = TaskCatalog.get(taskId)
	local data = PlayerData.get(player)
	if credited[occurrence] or not definition or not data or not ranked(player, taskId) then
		return false
	end
	local oldRank = data.Rank
	-- paie selon l'horaire voté le matin (journée courte, longue ou 24 h)
	local payout = math.max(1, math.floor(definition.reward * OfficeDay.schedule().pay + 0.5))
	local now = os.time()
	local journalRewards: { WorkJournal.Objective } = {}
	local journalPay = 0
	local ok = PlayerData.update(player, function(profile)
		Career.applyXP(profile, definition.xp)
		Stats.record(profile, taskId, definition.department)
		journalRewards = WorkJournal.record(profile.WorkJournal, taskId, now)
		for _, objective in journalRewards do
			journalPay += objective.pay
		end
		profile.EvilBucks += payout + journalPay
		credited[occurrence] = true
	end)
	if not ok then
		return false
	end
	Energy.completeTask(player)
	PlayerData.publishJournal(player, data)
	GameEvents.CurrencyChanged:Fire(player, data.EvilBucks, payout + journalPay, taskId)
	Career.notifyXP(player, oldRank, data.Rank, data.XP, definition.xp, taskId)
	Notify.send(player, "reward", `{definition.name}  +{definition.xp} XP  +E${payout}`)
	for _, objective in journalRewards do
		Notify.send(player, "reward", `Mission complete: {objective.title}  +E${objective.pay}`)
	end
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
			warn(`[Tasks] No feature handles the triggered task {target}`)
		end
	end
end

-- Une fonctionnalité déclare comment faire apparaître une tâche « triggered ».
function Tasks.onTrigger(taskId: string, handler: (source: string) -> ())
	assert(TaskCatalog.get(taskId), `Unknown task: {taskId}`)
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
		Notify.send(player, "denied", `{current.DisplayName} is already on it.`)
		return false
	end
	cancel(player)
	local definition = TaskCatalog.get(gesture.taskId)
	assert(definition, `Unknown task: {gesture.taskId}`)
	local session = table.clone(gesture) :: Session
	session.openedAt = os.clock()
	session.lastInputAt = session.openedAt
	session.token = HttpService:GenerateGUID(false)
	session.occurrence = occurrences[gesture.key] or {}
	occurrences[gesture.key] = session.occurrence
	sessions[player] = session
	local prompt = Remotes.event("TaskPrompt")
	prompt:FireClient(player, "open", session.token, definition.gesture, definition.id, gesture.payload)
	task.delay(MAX_SESSION_TIME, function()
		if sessions[player] == session then
			cancel(player)
			prompt:FireClient(player, "close", session.token)
		end
	end)
	return true
end

-- Ferme les interfaces ouvertes sur un incident (résolu ailleurs, panne terminée…).
function Tasks.closeGestures(key: string)
	occurrences[key] = nil
	for player, session in sessions do
		if session.key == key then
			sessions[player] = nil
			Remotes.event("TaskPrompt"):FireClient(player, "close", session.token)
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
		local session = sessions[player]
		if typeof(key) ~= "string" or not session or session.token ~= key then
			return
		end
		if result == "cancel" then
			cancel(player)
			return
		end
		if now - (lastAction[player] or -math.huge) < 0.035 then
			return
		end
		lastAction[player] = now
		local prompt = Remotes.event("TaskPrompt")
		if
			not session.isCurrent()
			or not ranked(player, session.taskId)
			or (session.canContinue and not session.canContinue(player))
		then
			cancel(player)
			prompt:FireClient(player, "close", key)
			return
		end
		if session.origin and session.maxDistance then
			local character = player.Character
			local root = character and character:FindFirstChild("HumanoidRootPart")
			local humanoid = character and character:FindFirstChildOfClass("Humanoid")
			if
				not humanoid
				or humanoid.Health <= 0
				or not root
				or not root:IsA("BasePart")
				or not ((root.Position - session.origin).Magnitude <= session.maxDistance)
			then
				cancel(player)
				Remotes.event("TaskPrompt"):FireClient(player, "close", key)
				return
			end
		end
		local succeeded = false
		if session.step then
			if typeof(result) ~= "table" then
				return
			end
			local count = #result
			if count < 1 or count > 16 then
				return
			end
			local dt = math.min(now - session.lastInputAt, 0.09) / count
			session.lastInputAt = now
			local snapshot
			for i = 1, count do
				local finished, state = session.step(result[i], dt)
				snapshot = state or snapshot
				if finished then
					succeeded = true
					break
				end
			end
			if snapshot and not succeeded then
				prompt:FireClient(player, "state", key, nil, nil, snapshot)
			end
		elseif session.validate then
			succeeded = session.validate(player, result, now - session.openedAt)
		end
		if succeeded then
			if session.onStage then
				local advanced = session.onStage(player)
				sessions[player] = nil
				prompt:FireClient(player, if advanced then "stageDone" else "close", key)
				return
			end
			local ok = Tasks.complete(player, session.taskId, session.occurrence)
			if ok then
				session.onSuccess(player)
				occurrences[session.key] = nil
				sessions[player] = nil
				prompt:FireClient(player, "done", key)
			else
				cancel(player)
				prompt:FireClient(player, "close", key)
			end
		end
	end)
end

return Tasks
