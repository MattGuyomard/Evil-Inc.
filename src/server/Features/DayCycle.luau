--!strict
-- Cycle de journée du bureau (serveur, seul arbitre) :
--   7:00 AM  l'entreprise ouvre : appel à la réunion (pop-up client, MeetingJoin :
--            +E$25 et téléportation), à partir du jour 2
--   7:15 AM  vote des participants sur l'horaire (MeetingVote)
--   7:30 AM  résultat : horaire du jour (paie et énergie, voir Shared.OfficeDay) ;
--            sans aucun vote, l'horaire de la veille est gardé
--   8:00 AM  ouverture aux clients : tâches permises, quotas du jour
--   fermeture selon l'horaire, puis nuit accélérée jusqu'à 7:00 AM le lendemain.
-- Le jour 1 démarre à 7:55 AM en Normal Day, sans réunion.
-- L'horloge est publiée en attributs de Workspace (base, instant, vitesse) ;
-- chacun calcule l'heure avec Shared.OfficeDay.minutes().

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local ServerScriptService = game:GetService("ServerScriptService")

local OfficeDay = require(ReplicatedStorage.Shared.OfficeDay)
local Remotes = require(ReplicatedStorage.Shared.Remotes)
local Economy = require(ServerScriptService.Server.Services.Economy)
local Notify = require(ServerScriptService.Server.Services.Notify)
local DailyQuotas = require(script.Parent.DailyQuotas)

local A = OfficeDay.Attributes
local DAY_RATE = 1 / OfficeDay.SECONDS_PER_MINUTE
local NIGHT_RATE = DAY_RATE * OfficeDay.NIGHT_SPEED
local START_MINUTES = 7 * 60 + 55 -- le serveur démarre à 7:55 AM, jour 1

local day = 1
local phase: OfficeDay.Phase = "closed"
local schedule: OfficeDay.Schedule = OfficeDay.SCHEDULES[OfficeDay.DEFAULT]
local attendees: { [Player]: boolean } = {}
local votes: { [Player]: OfficeDay.ScheduleId } = {}
local lastRequest: { [Player]: number } = {}
local seatIndex = 0

local DayCycle = {}

local function setClock(minutes: number, rate: number)
	workspace:SetAttribute(A.clockBase, minutes)
	workspace:SetAttribute(A.clockAt, workspace:GetServerTimeNow())
	workspace:SetAttribute(A.clockRate, rate)
end

local function broadcast(kind: string, message: string)
	for _, player in Players:GetPlayers() do
		Notify.send(player, kind, message)
	end
end

local function publishVotes()
	local counts: { [string]: number } = {}
	for _, choice in votes do
		counts[choice] = (counts[choice] or 0) + 1
	end
	for _, id in OfficeDay.ORDER do
		workspace:SetAttribute("Votes_" .. id, counts[id] or 0)
	end
end

-- Horaire gagnant : majorité, égalité tirée au sort, aucun vote = horaire inchangé.
local function tally(): OfficeDay.ScheduleId
	local counts: { [string]: number } = {}
	local best = 0
	for _, choice in votes do
		counts[choice] = (counts[choice] or 0) + 1
		best = math.max(best, counts[choice])
	end
	if best == 0 then
		return schedule.id
	end
	local tied = {}
	for _, id in OfficeDay.ORDER do
		if counts[id] == best then
			table.insert(tied, id)
		end
	end
	return tied[math.random(1, #tied)]
end

local function enter(nextPhase: OfficeDay.Phase)
	local previous = phase
	phase = nextPhase
	workspace:SetAttribute(A.phase, nextPhase)
	if nextPhase == "call" then
		attendees, votes, seatIndex = {}, {}, 0
		for _, player in Players:GetPlayers() do
			player:SetAttribute("MeetingVote", nil)
		end
		publishVotes()
		broadcast("info", `Morning meeting at {OfficeDay.formatHour(OfficeDay.VOTE)} in the Meeting room.`)
	elseif nextPhase == "vote" then
		for player in attendees do
			Notify.send(player, "info", "Vote for today's opening hours.")
		end
	elseif nextPhase == "result" then
		schedule = OfficeDay.SCHEDULES[tally()]
		workspace:SetAttribute(A.schedule, schedule.id)
		broadcast("info", `Today: {schedule.name}, {OfficeDay.hours(schedule)}.`)
	elseif nextPhase == "open" then
		DailyQuotas.begin(schedule)
		broadcast("reward", "The office is open!")
	elseif nextPhase == "closed" and previous == "open" then
		DailyQuotas.finish()
		broadcast("info", `The office is closed. See you tomorrow at {OfficeDay.formatHour(OfficeDay.CALL)}.`)
	end
	setClock(OfficeDay.minutes(), if nextPhase == "closed" then NIGHT_RATE else DAY_RATE)
end

local function tick()
	local minutes = OfficeDay.minutes()
	if minutes >= OfficeDay.NEXT_MORNING then
		day += 1
		workspace:SetAttribute(A.day, day)
		setClock(OfficeDay.CALL, DAY_RATE)
		minutes = OfficeDay.CALL
	end
	local expected = OfficeDay.phaseAt(minutes, schedule, day)
	if expected ~= phase then
		enter(expected)
	end
end

-- Place autour de la table de réunion, face à elle (chaises de la map).
local function meetingSpot(): CFrame?
	local office = workspace:FindFirstChild("Office")
	local map = office and office:FindFirstChild("Map")
	local room = map and map:FindFirstChild("Meeting")
	local table_ = room and room:FindFirstChild("ConferenceTable")
	if not room or not table_ or not table_:IsA("Model") then return nil end
	local center = table_:GetPivot().Position
	local chairs = {}
	for _, child in room:GetChildren() do
		if child.Name == "Chair" and child:IsA("Model") then
			table.insert(chairs, child)
		end
	end
	if #chairs == 0 then return nil end
	table.sort(chairs, function(a, b)
		local pa, pb = a:GetPivot().Position, b:GetPivot().Position
		return if pa.X == pb.X then pa.Z < pb.Z else pa.X < pb.X
	end)
	seatIndex += 1
	local chair = chairs[(seatIndex - 1) % #chairs + 1]:GetPivot().Position
	local away = Vector3.new(chair.X - center.X, 0, chair.Z - center.Z)
	away = if away.Magnitude > 0.1 then away.Unit else Vector3.new(0, 0, 1)
	local spot = Vector3.new(chair.X, chair.Y + 3, chair.Z) + away * 2.5
	return CFrame.lookAt(spot, Vector3.new(center.X, spot.Y, center.Z))
end

local function throttled(player: Player): boolean
	local now = os.clock()
	if now - (lastRequest[player] or -math.huge) < 0.3 then
		return true
	end
	lastRequest[player] = now
	return false
end

local function join(player: Player)
	if throttled(player) or (phase ~= "call" and phase ~= "vote") or attendees[player] then
		return
	end
	attendees[player] = true
	player:SetAttribute("MeetingDay", day)
	if Economy.add(player, OfficeDay.MEETING_PAY, "meeting") then
		Notify.send(player, "reward", `Joined the morning meeting  +E${OfficeDay.MEETING_PAY}`)
	end
	local character = player.Character
	local humanoid = character and character:FindFirstChildOfClass("Humanoid")
	local spot = meetingSpot()
	if character and humanoid and humanoid.Health > 0 and spot then
		humanoid.Sit = false
		character:PivotTo(spot)
	end
end

-- Le vote retenu est renvoyé au joueur (attribut MeetingVote) : le client
-- surligne la carte confirmée par le serveur, jamais un clic ignoré.
local lastVote: { [Player]: number } = {}
local function vote(player: Player, choice: unknown)
	local now = os.clock()
	if now - (lastVote[player] or -math.huge) < 0.1 or phase ~= "vote" or not attendees[player] then
		return
	end
	if typeof(choice) ~= "string" or not OfficeDay.SCHEDULES[choice :: OfficeDay.ScheduleId] then
		return
	end
	lastVote[player] = now
	votes[player] = choice :: OfficeDay.ScheduleId
	player:SetAttribute("MeetingVote", choice)
	publishVotes()
end

-- Dev Tool : saute à la prochaine étape de la journée.
function DayCycle.skip()
	local minutes = OfficeDay.minutes()
	for _, boundary in { OfficeDay.CALL, OfficeDay.VOTE, OfficeDay.RESULT, OfficeDay.OPEN, schedule.closeAt, OfficeDay.NEXT_MORNING } do
		if minutes < boundary then
			setClock(boundary, workspace:GetAttribute(A.clockRate) :: number)
			tick()
			return
		end
	end
end

function DayCycle.start()
	workspace:SetAttribute(A.day, day)
	workspace:SetAttribute(A.schedule, schedule.id)
	workspace:SetAttribute(A.phase, phase)
	setClock(START_MINUTES, NIGHT_RATE)
	publishVotes()
	Remotes.event("MeetingJoin").OnServerEvent:Connect(join)
	Remotes.event("MeetingVote").OnServerEvent:Connect(vote)
	Players.PlayerRemoving:Connect(function(player)
		attendees[player], lastRequest[player], lastVote[player] = nil, nil, nil
		if votes[player] then
			votes[player] = nil
			publishVotes()
		end
	end)
	task.spawn(function()
		while true do
			tick()
			task.wait(0.2)
		end
	end)
end

return DayCycle
