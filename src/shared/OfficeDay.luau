--!strict
-- Journée de bureau partagée par tout le serveur : horloge, phase, horaires votés.
-- Le serveur (Features.DayCycle) écrit les attributs de Workspace ; serveur et
-- clients lisent l'heure ici avec workspace:GetServerTimeNow().
--
-- Minutes comptées depuis minuit du jour de travail, sans retour à zéro :
-- une journée 24 h ferme à 1960 (8:40 AM le lendemain). Le jour suivant commence
-- à 1980 (9:00 AM le lendemain), qui redevient 540.

local OfficeDay = {}

OfficeDay.SECONDS_PER_MINUTE = 1.5 -- une minute de bureau = 1,5 s réelle
OfficeDay.NIGHT_SPEED = 5 -- bureau fermé : le temps passe 5 fois plus vite

OfficeDay.CALL = 9 * 60 -- 9:00 AM : appel à la réunion
OfficeDay.VOTE = 9 * 60 + 15 -- 9:15 AM : début du vote
OfficeDay.RESULT = 9 * 60 + 30 -- 9:30 AM : résultat
OfficeDay.OPEN = 10 * 60 -- 10:00 AM : ouverture
OfficeDay.NEXT_MORNING = 24 * 60 + 9 * 60 -- 9:00 AM le lendemain

OfficeDay.MEETING_PAY = 25

export type ScheduleId = "short" | "long" | "24h"
export type Schedule = {
	id: ScheduleId,
	name: string,
	closeAt: number,
	pay: number, -- multiplicateur des EvilBucks des tâches
	energyCost: number, -- multiplicateur de l'énergie dépensée par tâche
	recovery: number, -- multiplicateur de la récupération d'énergie
}
export type Phase = "closed" | "call" | "vote" | "result" | "open"

OfficeDay.ORDER = table.freeze({ "short", "long", "24h" } :: { ScheduleId })
OfficeDay.SCHEDULES = table.freeze({
	short = table.freeze({ id = "short", name = "Short Day", closeAt = 16 * 60, pay = 0.85, energyCost = 0.75, recovery = 1.25 }),
	long = table.freeze({ id = "long", name = "Long Day", closeAt = 22 * 60, pay = 1.25, energyCost = 1.25, recovery = 0.75 }),
	["24h"] = table.freeze({ id = "24h", name = "24-Hour Day", closeAt = 24 * 60 + 8 * 60 + 40, pay = 1.5, energyCost = 1.5, recovery = 0.5 }),
} :: { [ScheduleId]: Schedule })
OfficeDay.DEFAULT = "long" :: ScheduleId

-- Attributs de Workspace (écrits par le serveur)
OfficeDay.Attributes = table.freeze({
	clockBase = "DayClockBase", -- minutes au moment clockAt
	clockAt = "DayClockAt", -- heure serveur de référence
	clockRate = "DayClockRate", -- minutes de bureau par seconde réelle
	day = "DayNumber",
	phase = "DayPhase",
	schedule = "DaySchedule",
})
local A = OfficeDay.Attributes

local WEEKDAYS = { "MONDAY", "TUESDAY", "WEDNESDAY", "THURSDAY", "FRIDAY", "SATURDAY", "SUNDAY" }

-- Vrai quand le cycle de journée tourne (attributs publiés par le serveur).
function OfficeDay.running(): boolean
	return typeof(workspace:GetAttribute(A.clockAt)) == "number"
end

function OfficeDay.minutes(): number
	local base, at, rate = workspace:GetAttribute(A.clockBase), workspace:GetAttribute(A.clockAt), workspace:GetAttribute(A.clockRate)
	if typeof(base) ~= "number" or typeof(at) ~= "number" or typeof(rate) ~= "number" then
		return OfficeDay.OPEN
	end
	return base + (workspace:GetServerTimeNow() - at) * rate
end

function OfficeDay.day(): number
	local day = workspace:GetAttribute(A.day)
	return if typeof(day) == "number" then day else 1
end

function OfficeDay.phase(): Phase
	local phase = workspace:GetAttribute(A.phase)
	return if typeof(phase) == "string" then phase :: Phase else "open"
end

function OfficeDay.schedule(): Schedule
	local id = workspace:GetAttribute(A.schedule)
	return OfficeDay.SCHEDULES[if typeof(id) == "string" and OfficeDay.SCHEDULES[id :: ScheduleId] then id :: ScheduleId else OfficeDay.DEFAULT]
end

-- Sans cycle de journée (tests isolés), le bureau est considéré ouvert.
function OfficeDay.isOpen(): boolean
	return not OfficeDay.running() or OfficeDay.phase() == "open"
end

function OfficeDay.weekday(day: number): string
	return WEEKDAYS[(math.max(1, math.floor(day)) - 1) % 7 + 1]
end

-- « 9:05 AM »
function OfficeDay.formatHour(minutes: number): string
	local total = math.floor(minutes) % 1440
	local hour, minute = total // 60, total % 60
	local suffix = if hour < 12 then "AM" else "PM"
	local twelve = hour % 12
	return string.format("%d:%02d %s", if twelve == 0 then 12 else twelve, minute, suffix)
end

-- « 10:00 AM – 4:00 PM »
function OfficeDay.hours(schedule: Schedule): string
	return `{OfficeDay.formatHour(OfficeDay.OPEN)} – {OfficeDay.formatHour(schedule.closeAt)}`
end

-- Phase correspondant à une heure, pour un horaire donné.
function OfficeDay.phaseAt(minutes: number, schedule: Schedule): Phase
	if minutes >= OfficeDay.CALL and minutes < OfficeDay.VOTE then
		return "call"
	elseif minutes >= OfficeDay.VOTE and minutes < OfficeDay.RESULT then
		return "vote"
	elseif minutes >= OfficeDay.RESULT and minutes < OfficeDay.OPEN then
		return "result"
	elseif minutes >= OfficeDay.OPEN and minutes < schedule.closeAt then
		return "open"
	end
	return "closed"
end

return table.freeze(OfficeDay)
