--!strict
-- Les périodes suivent UTC. Le 5 janvier 1970 est le premier lundi après l’époque Unix.
local DAY = 86400
local WEEK = 7 * DAY
local MONDAY = 4 * DAY

export type Objective = { title: string, hint: string, target: number, pay: number, kind: string, taskIds: { string }? }
export type Period = { key: number, count: number, types: { [string]: boolean }, taskCounts: { [string]: number }? }
export type State = { daily: Period?, weekly: Period? }

local daily: { Objective } = {
	{ title = "First on the Floor", hint = "Complete any three jobs.", target = 3, pay = 3, kind = "count" },
	{
		title = "Cross-Training Memo",
		hint = "Complete two different types of jobs.",
		target = 2,
		pay = 3,
		kind = "types",
	},
}
local weekly: { Objective } = {
	{ title = "Branch Dependable", hint = "Complete twelve jobs this week.", target = 12, pay = 9, kind = "count" },
	{
		title = "Broad Assignment",
		hint = "Complete four different types of jobs this week.",
		target = 4,
		pay = 9,
		kind = "types",
	},
}
local dailyExtras: { Objective } = {
	{
		title = "Water the Plants",
		hint = "Water four plants.",
		target = 4,
		pay = 3,
		kind = "tasks",
		taskIds = { "facilities.water_plants" },
	},
	{
		title = "Clean Up the Office",
		hint = "Clean five spills or patches of residue.",
		target = 5,
		pay = 3,
		kind = "tasks",
		taskIds = { "facilities.clean_floor", "facilities.clean_residue" },
	},
}

local Journal = { attribute = "WorkJournal" }

function Journal.current(isWeekly: boolean, now: number): (Objective, number, number)
	local duration = if isWeekly then WEEK else DAY
	local origin = if isWeekly then MONDAY else 0
	local key = math.floor((now - origin) / duration)
	local pool = if isWeekly then weekly else daily
	return pool[key % #pool + 1], key, origin + (key + 1) * duration
end

function Journal.progress(period: Period?, objective: Objective, key: number): number
	if typeof(period) ~= "table" or period.key ~= key then
		return 0
	end
	if objective.kind == "count" then
		local count = period.count
		return if typeof(count) == "number" and count >= 0 then math.min(objective.target, math.floor(count)) else 0
	end
	if objective.taskIds then
		local count = 0
		local counts = period.taskCounts
		if typeof(counts) == "table" then
			for _, id in objective.taskIds do
				local value = counts[id]
				if typeof(value) == "number" and value >= 0 then
					count += math.floor(value)
				end
			end
		end
		return math.min(count, objective.target)
	end
	local count = 0
	if typeof(period.types) == "table" then
		for _, recorded in period.types do
			if recorded == true then
				count += 1
			end
		end
	end
	return math.min(count, objective.target)
end

function Journal.objectives(isWeekly: boolean, now: number): ({ Objective }, number, number)
	local objective, key, boundary = Journal.current(isWeekly, now)
	return if isWeekly then { objective } else { objective, dailyExtras[1], dailyExtras[2] }, key, boundary
end

function Journal.record(state: State, taskId: string, now: number): { Objective }
	local earned: { Objective } = {}
	for _, periodName in { "daily", "weekly" } do
		local objectives, key = Journal.objectives(periodName == "weekly", now)
		local period = if periodName == "weekly" then state.weekly else state.daily
		if typeof(period) ~= "table" or period.key ~= key then
			period = { key = key, count = 0, types = {} }
			if periodName == "weekly" then
				state.weekly = period
			else
				state.daily = period
			end
		end
		for _, objective in objectives do
			local before = Journal.progress(period, objective, key)
			if before >= objective.target then
				continue
			end
			if objective.taskIds then
				if not table.find(objective.taskIds, taskId) then
					continue
				end
				local counts = period.taskCounts
				if typeof(counts) ~= "table" then
					counts = {}
					period.taskCounts = counts
				end
				local count = counts[taskId]
				counts[taskId] = (if typeof(count) == "number" and count >= 0 then math.floor(count) else 0) + 1
			elseif objective.kind == "types" then
				if typeof(period.types) ~= "table" then
					period.types = {}
				end
				period.types[taskId] = true
			else
				period.count = before + 1
			end
			if Journal.progress(period, objective, key) == objective.target then
				table.insert(earned, objective)
			end
		end
	end
	return earned
end

return table.freeze(Journal)
