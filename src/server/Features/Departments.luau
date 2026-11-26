--!strict
-- Departments : classement par département des tâches terminées.
-- Jeu publié : OrderedDataStore ; Studio : résultats de la session uniquement.
local Module = {}

function Module.start()
	local DataStoreService = game:GetService("DataStoreService")
	local Players = game:GetService("Players")
	local ReplicatedStorage = game:GetService("ReplicatedStorage")
	local ServerScriptService = game:GetService("ServerScriptService")

	local Remotes = require(ReplicatedStorage.Shared.Remotes)
	local Ranks = require(ReplicatedStorage.Shared.Ranks)
	local GameEvents = require(ServerScriptService.Server.Services.GameEvents)
	local PlayerData = require(ServerScriptService.Server.Services.PlayerData)
	local RunService = game:GetService("RunService")

	local BOARD_SIZE = 5
	local CACHE_SECONDS = 30
	local inStudio = RunService:IsStudio()
	local store = if inStudio then nil else DataStoreService:GetOrderedDataStore("DepartmentJobsV1", "Facilities")

	type Row = { userId: number, name: string, count: number }
	local session: { [number]: Row } = {}
	local names: { [number]: string } = {}
	local lastRequest: { [Player]: number } = {}
	local cached: { Row }? = nil
	local cachedAt = -math.huge
	local loading = false
	local saveFailed = false

	local function sessionBoard(): { Row }
		local rows: { Row } = {}
		for _, row in session do
			table.insert(rows, row)
		end
		table.sort(rows, function(a, b)
			return a.count > b.count or (a.count == b.count and a.userId < b.userId)
		end)
		while #rows > BOARD_SIZE do
			table.remove(rows)
		end
		return rows
	end

	local function getName(userId: number): string
		local online = Players:GetPlayerByUserId(userId)
		if online then
			return online.Name
		end
		if not names[userId] then
			local success, value = pcall(Players.GetNameFromUserIdAsync, Players, userId)
			if success then
				names[userId] = value
			end
		end
		return names[userId] or ("Player %d"):format(userId)
	end

	local function facilitiesBoard(): ({ Row }, string)
		if store == nil then
			return sessionBoard(), "session"
		end
		if cached and os.clock() - cachedAt < CACHE_SECONDS then
			return cached, if saveFailed then "delayed" else "global"
		end
		if loading then
			return cached or sessionBoard(), if cached then "delayed" else "fallback"
		end
		loading = true
		local success, pages = pcall(function()
			return store:GetSortedAsync(false, BOARD_SIZE, 1)
		end)
		if not success then
			loading = false
			return cached or sessionBoard(), if cached then "delayed" else "fallback"
		end
		local rows: { Row } = {}
		for _, entry in pages:GetCurrentPage() do
			local userId = tonumber(entry.key)
			if userId then
				table.insert(rows, { userId = userId, count = entry.value, name = getName(userId) })
			end
		end
		cached = rows
		cachedAt = os.clock()
		loading = false
		return rows, if saveFailed then "delayed" else "global"
	end

	-- Seules les tâches validées par le serveur créditent le classement.
	GameEvents.TaskCompleted:Connect(function(player, info)
		if info.department ~= "Facilities" or player.Parent ~= Players then
			return
		end
		local userId = player.UserId
		local row = session[userId]
		session[userId] = { userId = userId, count = (if row then row.count else 0) + 1, name = player.Name }
		player:SetAttribute("FacilitiesJobsThisSession", session[userId].count)
		if store then
			local ok, err = pcall(function()
				store:IncrementAsync(tostring(userId), 1)
			end)
			if not ok then
				saveFailed = true
				warn("[Departments] Failed to save completed job:", err)
			else
				cachedAt = -math.huge
				player:SetAttribute("FacilitiesBoardVersion", (player:GetAttribute("FacilitiesBoardVersion") :: number? or 0) + 1)
			end
		end
	end)

	local query = Remotes.func("GetDepartmentBoard")
	query.OnServerInvoke = function(player: Player, department: unknown)
		if typeof(department) ~= "string" or not Ranks.department(department) then
			return {}, "empty", nil
		end
		local now = os.clock()
		if department == "Facilities" then
			if now - (lastRequest[player] or -math.huge) < 1 then
				return nil, "busy", nil
			end
			lastRequest[player] = now
		end
		local rows, scope = {}, "empty"
		if department == "Facilities" then
			rows, scope = facilitiesBoard()
			if scope == "session" or scope == "fallback" then
				local personal = session[player.UserId]
				return rows, scope, if personal then personal.count else 0
			end
		end
		local profile = PlayerData.get(player)
		local counts = if profile and typeof(profile.Stats) == "table" then profile.Stats.TasksByDepartment else nil
		local count = if typeof(counts) == "table" then counts[department] else nil
		local personal = if typeof(count) == "number" and count >= 0 and count < math.huge then math.floor(count)
			elseif profile then 0 else nil
		return rows, scope, personal
	end
	Players.PlayerRemoving:Connect(function(player)
		lastRequest[player] = nil
	end)
end

return Module
