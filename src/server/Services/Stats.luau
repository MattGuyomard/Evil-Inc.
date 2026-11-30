--!strict

local PlayerData = require(script.Parent.PlayerData)

local Stats = {}

local function nextCount(value: unknown): number
	return if typeof(value) == "number" and value >= 0 and value < math.huge then math.floor(value) + 1 else 1
end

function Stats.record(data: PlayerData.Data, taskId: string, department: string)
	local stats: PlayerData.Stats = if typeof(data.Stats) == "table" then data.Stats
		else { TasksCompleted = 0, TasksByDepartment = {}, TasksById = {}, BestTimes = {}, BestStreak = 0 }
	local byDepartment = if typeof(stats.TasksByDepartment) == "table" then stats.TasksByDepartment else {}
	local byId = if typeof(stats.TasksById) == "table" then stats.TasksById else {}
	stats.TasksCompleted = nextCount(stats.TasksCompleted)
	byDepartment[department] = nextCount(byDepartment[department])
	byId[taskId] = nextCount(byId[taskId])
	stats.TasksByDepartment = byDepartment
	stats.TasksById = byId
	data.Stats = stats
end

-- Meilleur temps d'une tâche : "first" au premier passage noté, "new" si battu.
-- Retourne aussi le record en vigueur (secondes, arrondi au dixième).
function Stats.recordBest(data: PlayerData.Data, taskId: string, seconds: number): (("first" | "new")?, number)
	local stats = data.Stats
	local bests = if typeof(stats.BestTimes) == "table" then stats.BestTimes else {}
	stats.BestTimes = bests
	local rounded = math.max(0.1, math.floor(seconds * 10 + 0.5) / 10)
	local previous = bests[taskId]
	if typeof(previous) ~= "number" or not (previous > 0 and previous < math.huge) then
		bests[taskId] = rounded
		return "first", rounded
	elseif rounded < previous then
		bests[taskId] = rounded
		return "new", rounded
	end
	return nil, previous
end

-- Plus longue série de travail ; vrai si elle vient d'être battue.
function Stats.recordStreak(data: PlayerData.Data, streak: number): boolean
	local stats = data.Stats
	local best = if typeof(stats.BestStreak) == "number" then stats.BestStreak else 0
	if streak > best then
		stats.BestStreak = streak
		return best > 0
	end
	return false
end

return Stats
