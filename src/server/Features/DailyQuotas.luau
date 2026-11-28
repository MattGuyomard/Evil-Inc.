--!strict
-- Quotas du jour : un objectif de tâches par département, partagé par le serveur.
-- Fixé à l'ouverture d'après les joueurs présents qui ont accès au département
-- et l'horaire voté ; atteint avant la fermeture, il paie une prime à chaque
-- joueur qui y a contribué. Les points d'étoile viendront plus tard.
--
-- Réplication : ReplicatedStorage.DailyQuotas, attributs « <Département>Done »
-- et « <Département>Target » (cible 0 = pas de quota aujourd'hui).

local Players = game:GetService("Players")
local HttpService = game:GetService("HttpService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local ServerScriptService = game:GetService("ServerScriptService")

local GameConfig = require(ReplicatedStorage.Shared.GameConfig)
local OfficeDay = require(ReplicatedStorage.Shared.OfficeDay)
local Ranks = require(ReplicatedStorage.Shared.Ranks)
local TaskCatalog = require(ReplicatedStorage.Shared.TaskCatalog)
local Economy = require(ServerScriptService.Server.Services.Economy)
local GameEvents = require(ServerScriptService.Server.Services.GameEvents)
local Notify = require(ServerScriptService.Server.Services.Notify)
local PlayerData = require(ServerScriptService.Server.Services.PlayerData)

-- Tâches demandées par joueur ayant accès au département, selon l'horaire.
local PER_PLAYER: { [OfficeDay.ScheduleId]: number } = { normal = 5, short = 3, long = 6, ["24h"] = 10 }
local REWARD = 40

type Quota =
	{ done: number, target: number, met: boolean, contributors: { [Player]: true }, tasks: { [string]: number } }
-- kind: "gain" (job counted), "loss" (missed quota, later star-point losses),
-- "join" / "leave" (staff arriving or leaving the office).
export type ActivityKind = "gain" | "loss" | "join" | "leave"
type Activity = { text: string, time: string, positive: boolean, kind: ActivityKind }

local folder: Folder? = nil
local quotas: { [string]: Quota } = {}
local active = false
local activity: { Activity } = {}

local DailyQuotas = {}

local function publish(id: string)
	if not folder then
		return
	end
	local quota = quotas[id]
	folder:SetAttribute(id .. "Done", if quota then quota.done else 0)
	folder:SetAttribute(id .. "Target", if quota then quota.target else 0)
	folder:SetAttribute(id .. "Tasks", HttpService:JSONEncode(if quota then quota.tasks else {}))
end

local function log(text: string, kind: ActivityKind)
	local entry: Activity = {
		text = text,
		time = OfficeDay.formatHour(OfficeDay.minutes()),
		positive = kind == "gain" or kind == "join",
		kind = kind,
	}
	table.insert(activity, 1, entry)
	if #activity > 40 then
		table.remove(activity)
	end
	if folder then
		folder:SetAttribute("Activity", HttpService:JSONEncode(activity))
	end
end

function DailyQuotas.begin(schedule: OfficeDay.Schedule)
	quotas = {}
	activity = {}
	if folder then
		folder:SetAttribute("Activity", "[]")
		folder:SetAttribute("Reward", REWARD)
		folder:SetAttribute("Day", OfficeDay.day())
	end
	active = true
	local perPlayer = PER_PLAYER[schedule.id] or PER_PLAYER.normal
	for _, department in Ranks.departments() do
		local eligible = 0
		for _, player in Players:GetPlayers() do
			local rank = player:GetAttribute(GameConfig.Attributes.rank)
			if typeof(rank) == "number" and rank >= department.firstRank then
				eligible += 1
			end
		end
		if eligible > 0 then
			quotas[department.id] =
				{ done = 0, target = perPlayer * eligible, met = false, contributors = {}, tasks = {} }
		end
		publish(department.id)
	end
end

-- Fermeture : bilan, puis les quotas restent affichés jusqu'au lendemain.
function DailyQuotas.finish()
	if not active then
		return
	end
	active = false
	local met, total = 0, 0
	for id, quota in quotas do
		total += 1
		if quota.met then
			met += 1
		else
			log(`{id} missed the quota by {quota.target - quota.done} jobs.`, "loss")
		end
	end
	if total > 0 then
		for _, player in Players:GetPlayers() do
			Notify.send(player, if met == total then "reward" else "info", `Quotas met today: {met} of {total}.`)
		end
	end
end

local function onTask(player: Player, info: GameEvents.TaskInfo)
	local quota = active and quotas[info.department]
	if not quota or quota.met then
		return
	end
	quota.done += 1
	quota.tasks[info.taskId] = (quota.tasks[info.taskId] or 0) + 1
	local definition = TaskCatalog.get(info.taskId)
	local label = if definition then definition.name else "Job completed"
	log(`+1 {info.department} · @{player.Name} · {label}`, "gain")
	quota.contributors[player] = true
	if quota.done >= quota.target then
		quota.met = true
		for contributor in quota.contributors do
			if contributor.Parent == Players and Economy.add(contributor, REWARD, "quota") then
				Notify.send(contributor, "reward", `{info.department} quota reached!  +E${REWARD}`)
			end
		end
		for _, other in Players:GetPlayers() do
			if not quota.contributors[other] then
				Notify.send(other, "info", `{info.department} quota reached!`)
			end
		end
	end
	publish(info.department)
end

-- Public entry for other systems (e.g. star-point losses) to post to the Activity feed.
function DailyQuotas.record(text: string, kind: ActivityKind)
	log(text, kind)
end

function DailyQuotas.start()
	local created = Instance.new("Folder")
	created.Name = "DailyQuotas"
	created.Parent = ReplicatedStorage
	folder = created
	for _, department in Ranks.departments() do
		publish(department.id)
	end
	GameEvents.TaskCompleted:Connect(onTask)
	PlayerData.Loaded:Connect(function()
		-- Un nouveau serveur peut ouvrir avant le chargement du premier profil.
		if active and next(quotas) == nil then
			DailyQuotas.begin(OfficeDay.schedule())
		end
	end)
	Players.PlayerAdded:Connect(function(player)
		log(`@{player.Name} joined the office.`, "join")
	end)
	Players.PlayerRemoving:Connect(function(player)
		log(`@{player.Name} left the office.`, "leave")
		for _, quota in quotas do
			quota.contributors[player] = nil
		end
	end)
end

return DailyQuotas
