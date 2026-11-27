--!strict
-- Outils de développement.
-- * DevAction (RemoteFunction) : Dev Tool en jeu, réservé aux comptes de
--   GameConfig.isDev ; chaque action est revérifiée ici (le client ne décide rien).
-- * ServerStorage.DevTools (BindableFunction, Studio uniquement) : tests automatisés.

local HttpService = game:GetService("HttpService")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local ServerScriptService = game:GetService("ServerScriptService")
local ServerStorage = game:GetService("ServerStorage")

local GameConfig = require(ReplicatedStorage.Shared.GameConfig)
local Remotes = require(ReplicatedStorage.Shared.Remotes)
local TaskCatalog = require(ReplicatedStorage.Shared.TaskCatalog)
local Career = require(ServerScriptService.Server.Services.Career)
local Economy = require(ServerScriptService.Server.Services.Economy)
local Stats = require(ServerScriptService.Server.Services.Stats)
local GameEvents = require(ServerScriptService.Server.Services.GameEvents)
local Notify = require(ServerScriptService.Server.Services.Notify)
local PlayerData = require(ServerScriptService.Server.Services.PlayerData)
local Tasks = require(ServerScriptService.Server.Services.Tasks)

local MAX_MONEY_STEP = 1_000_000
local MAX_WALK_SPEED = 200

local DevTools = {}

local function feature(name: string): any
	local module = ServerScriptService.Server.Features:FindFirstChild(name)
	return if module then require(module) :: any else nil
end

-- Fonctionnalité qui sait lancer chaque tâche (Dev Tool).
local function starterFor(taskId: string): any
	if taskId == "facilities.clean_floor" or taskId == "facilities.clean_residue" then
		return feature("CleanTheFloor")
	end
	if taskId == "facilities.empty_trash" then
		return feature("TrashRoute")
	end
	local deskJobs = feature("DeskJobs")
	if deskJobs and deskJobs.handles(taskId) then
		return deskJobs
	end
	local officeJobs = feature("OfficeJobs")
	if officeJobs and officeJobs.handles(taskId) then
		return officeJobs
	end
	local definition = TaskCatalog.get(taskId)
	if definition and definition.trade == "Custodial" then
		return feature("Custodial")
	end
	return feature("FacilitiesIncidents")
end

local actions: { [string]: (dev: Player, ...any) -> any } = {
	tasks = function()
		local list = {}
		for _, definition in TaskCatalog.all() do
			table.insert(list, {
				id = definition.id,
				name = definition.name,
				department = definition.department,
				minRank = definition.minRank,
				icon = definition.icon,
			})
		end
		return list
	end,
	skipDay = function()
		local dayCycle = feature("DayCycle")
		if dayCycle then
			dayCycle.skip()
		end
		return dayCycle ~= nil
	end,
	startTask = function(dev, taskId: any)
		if typeof(taskId) ~= "string" or not TaskCatalog.get(taskId) then
			return false
		end
		local module = starterFor(taskId)
		local ok = module and module.devStart and module.devStart(dev, taskId)
		if not ok then
			Notify.send(dev, "denied", "This task can't be started right now.")
		end
		return ok == true
	end,
	players = function()
		local list = {}
		for _, player in Players:GetPlayers() do
			local data = PlayerData.get(player)
			local character = player.Character
			local humanoid = character and character:FindFirstChildOfClass("Humanoid")
			table.insert(list, {
				userId = player.UserId,
				name = player.Name,
				displayName = player.DisplayName,
				money = if data then data.EvilBucks else 0,
				walkSpeed = if humanoid then humanoid.WalkSpeed else 16,
			})
		end
		return list
	end,
	money = function(dev, userId: any, delta: any)
		local target = typeof(userId) == "number" and Players:GetPlayerByUserId(userId)
		if not target or typeof(delta) ~= "number" or delta ~= delta then
			return false
		end
		local amount = math.clamp(math.floor(delta), -MAX_MONEY_STEP, MAX_MONEY_STEP)
		if amount > 0 then
			return Economy.add(target, amount, "devtool")
		elseif amount < 0 then
			local balance = Economy.balance(target) or 0
			return Economy.spend(target, math.min(-amount, balance), "devtool")
		end
		return false
	end,
	walkSpeed = function(dev, userId: any, speed: any)
		local target = typeof(userId) == "number" and Players:GetPlayerByUserId(userId)
		local character = target and target.Character
		local humanoid = character and character:FindFirstChildOfClass("Humanoid")
		if not humanoid or typeof(speed) ~= "number" or speed ~= speed then
			return false
		end
		humanoid.WalkSpeed = math.clamp(speed, 0, MAX_WALK_SPEED)
		return true
	end,
}

-- Commandes de test automatisé (Studio uniquement, jamais exposées aux clients).
local studioCommands: { [string]: (player: Player, ...any) -> any } = {
	data = function(player)
		local data = PlayerData.get(player)
		return if data then HttpService:JSONEncode(data) else nil
	end,
	task = function(player, taskId: string, department: string)
		local ok = PlayerData.update(player, function(data)
			Stats.record(data, taskId, department)
		end)
		if ok then
			GameEvents.TaskCompleted:Fire(player, { taskId = taskId, department = department })
		end
		return ok
	end,
	xp = function(player, amount: number)
		return Career.addXP(player, amount, "devtools")
	end,
	complete = function(player, taskId: string)
		return Tasks.complete(player, taskId, {})
	end,
	incident = function(_, name: string)
		local incidents = feature("FacilitiesIncidents")
		local trigger = if name == "outage" then incidents.forceOutage elseif name == "frame" then incidents.forceFrame else nil
		if trigger then
			trigger()
			return true
		end
		return false
	end,
	set = function(player, field: string, value: any)
		return PlayerData.update(player, function(data)
			(data :: any)[field] = value
		end)
	end,
	dev = function(player, action: string, ...)
		local handler = actions[action]
		return if handler then handler(player, ...) else nil
	end,
}

function DevTools.start()
	local lastCall: { [Player]: number } = {}
	Players.PlayerRemoving:Connect(function(player)
		lastCall[player] = nil
	end)
	Remotes.func("DevAction").OnServerInvoke = function(player: Player, action: unknown, ...: any)
		if not GameConfig.isDev(player) or typeof(action) ~= "string" then
			return nil
		end
		local now = os.clock()
		if now - (lastCall[player] or -math.huge) < 0.15 then
			return nil
		end
		lastCall[player] = now
		local handler = actions[action]
		return if handler then handler(player, ...) else nil
	end

	if RunService:IsStudio() then
		local bindable = Instance.new("BindableFunction")
		bindable.Name = "DevTools"
		bindable.OnInvoke = function(command: string, userId: number, ...: any)
			local player = Players:GetPlayerByUserId(userId)
			local handler = studioCommands[command]
			if not player or not handler then
				return nil
			end
			return handler(player, ...)
		end
		bindable.Parent = ServerStorage
	end
end

return DevTools
