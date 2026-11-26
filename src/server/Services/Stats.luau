--!strict
-- Statistiques persistantes alimentées par les signaux de jeu.
-- Les succès et les quêtes liront ces compteurs.

local ServerScriptService = game:GetService("ServerScriptService")

local GameEvents = require(ServerScriptService.Server.Services.GameEvents)
local PlayerData = require(ServerScriptService.Server.Services.PlayerData)

local Stats = {}

function Stats.start()
	GameEvents.TaskCompleted:Connect(function(player, info)
		PlayerData.update(player, function(data)
			local stats = data.Stats
			stats.TasksCompleted += 1
			stats.TasksByDepartment[info.department] = (stats.TasksByDepartment[info.department] or 0) + 1
			stats.TasksById[info.taskId] = (stats.TasksById[info.taskId] or 0) + 1
		end)
	end)
end

return Stats
