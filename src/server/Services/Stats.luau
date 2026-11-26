--!strict

local PlayerData = require(script.Parent.PlayerData)

local Stats = {}

local function nextCount(value: unknown): number
	return if typeof(value) == "number" and value >= 0 and value < math.huge then math.floor(value) + 1 else 1
end

function Stats.record(data: PlayerData.Data, taskId: string, department: string)
	local stats: PlayerData.Stats = if typeof(data.Stats) == "table" then data.Stats
		else { TasksCompleted = 0, TasksByDepartment = {}, TasksById = {} }
	local byDepartment = if typeof(stats.TasksByDepartment) == "table" then stats.TasksByDepartment else {}
	local byId = if typeof(stats.TasksById) == "table" then stats.TasksById else {}
	stats.TasksCompleted = nextCount(stats.TasksCompleted)
	byDepartment[department] = nextCount(byDepartment[department])
	byId[taskId] = nextCount(byId[taskId])
	stats.TasksByDepartment = byDepartment
	stats.TasksById = byId
	data.Stats = stats
end

return Stats
