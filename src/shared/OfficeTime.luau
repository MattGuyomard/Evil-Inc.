--!strict
-- Heure du bureau, identique pour tous : soirée de travail de 17:00 à 19:00
-- qui boucle, une minute de bureau toutes les 6 secondes réelles.
-- Le serveur fixe l'origine (attribut Workspace.OfficeEpoch) ; chacun calcule
-- l'heure avec workspace:GetServerTimeNow().

local RunService = game:GetService("RunService")

local SECONDS_PER_MINUTE = 6
local START_MINUTES = 17 * 60
local SPAN_MINUTES = 120
local ATTRIBUTE = "OfficeEpoch"

local OfficeTime = {}

function OfficeTime.start()
	assert(RunService:IsServer(), "OfficeTime.start est réservé au serveur")
	if workspace:GetAttribute(ATTRIBUTE) == nil then
		workspace:SetAttribute(ATTRIBUTE, workspace:GetServerTimeNow())
	end
end

-- Minutes depuis minuit (fractionnaires).
function OfficeTime.minutes(): number
	local epoch = workspace:GetAttribute(ATTRIBUTE)
	local elapsed = workspace:GetServerTimeNow() - (if typeof(epoch) == "number" then epoch else 0)
	return START_MINUTES + (elapsed / SECONDS_PER_MINUTE) % SPAN_MINUTES
end

-- Écart en minutes entre deux heures sur un cadran de 12 h (0 à 360).
function OfficeTime.dialDifference(a: number, b: number): number
	local difference = math.abs(a - b) % 720
	return math.min(difference, 720 - difference)
end

function OfficeTime.format(minutes: number): string
	local total = math.floor(minutes) % 1440
	return string.format("%02d:%02d", total // 60, total % 60)
end

return table.freeze(OfficeTime)
