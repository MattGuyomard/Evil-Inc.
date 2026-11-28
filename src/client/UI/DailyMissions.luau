--!strict
local HttpService = game:GetService("HttpService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Journal = require(ReplicatedStorage.Shared.WorkJournal)

local DailyMissions = {}

DailyMissions.milestones = table.freeze({
	table.freeze({ title = "First Assignment", hint = "Complete your first job.", target = 1, metric = "jobs" }),
	table.freeze({ title = "Office Regular", hint = "Complete twenty jobs.", target = 20, metric = "jobs" }),
	table.freeze({
		title = "Stockroom Clearance",
		hint = "Reach rank 11 to unlock Supplies.",
		target = 11,
		metric = "rank",
	}),
})

function DailyMissions.milestoneProgress(
	milestone: { target: number, metric: string },
	jobs: number?,
	rank: number?
): number?
	local value = if milestone.metric == "rank" then rank else jobs
	return if value then math.clamp(value, 0, milestone.target) else nil
end

function DailyMissions.snapshot(player: Player): any
	local raw = player:GetAttribute(Journal.attribute)
	if typeof(raw) ~= "string" then
		return nil
	end
	local ok, snapshot = pcall(HttpService.JSONDecode, HttpService, raw)
	return if ok and typeof(snapshot) == "table" and typeof(snapshot.periods) == "table" then snapshot else nil
end

function DailyMissions.rows(
	snapshot: any,
	weekly: boolean
): ({ { objective: Journal.Objective, progress: number } }, number, Journal.Period?)
	local objectives, key, boundary = Journal.objectives(weekly, workspace:GetServerTimeNow())
	local period = if weekly then snapshot.periods.weekly else snapshot.periods.daily
	local rows = {}
	for _, objective in objectives do
		table.insert(rows, { objective = objective, progress = Journal.progress(period, objective, key) })
	end
	return rows, boundary, if typeof(period) == "table" and period.key == key then period else nil
end

return DailyMissions
