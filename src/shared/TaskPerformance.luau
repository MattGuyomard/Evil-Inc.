--!strict
-- Performance d'une tâche : temps de référence (« par »), note, bonus et série
-- de travail. Partagé : le serveur mesure, note et paie ; le client affiche le
-- chrono, les erreurs et la carte de récompense avec les mêmes règles.
-- Les temps de référence sont des estimations à calibrer en playtest.

export type Grade = "S" | "A" | "B" | "C"

export type Mission = { title: string, pay: number }

-- Charge utile du remote TaskResult (serveur → client), une par tâche créditée.
export type Result = {
	taskId: string,
	name: string,
	department: string,
	icon: string,
	xp: number,
	gradeXp: number,
	streakXp: number,
	pay: number,
	bonusPay: number,
	missions: { Mission },
	grade: Grade?,
	elapsed: number?,
	par: number?,
	mistakes: number,
	streak: number,
	record: ("first" | "new")?,
	best: number?,
}

-- Secondes pour une réussite « dans les temps », par geste.
local PAR: { [string]: number } = {
	scrub = 22,
	trash = 75,
	water = 20,
	squeegee = 22,
	dust = 20,
	frame = 15,
	wires = 25,
	clock = 18,
	gauge = 16,
	whiteboard = 20,
	paper_jam = 22,
	fluorescent = 32,
	camera_align = 20,
	blast_door = 22,
	generator = 28,
	carry = 45,
	package = 28,
	pack_order = 28,
	weigh = 20,
	count_inventory = 25,
	secret_shipment = 60,
	station_choice = 14,
	feeder = 20,
	inbox = 32,
	catalog = 30,
	quote = 40,
	sales_case = 30,
}

local GRADE_INFO: { [Grade]: { label: string, color: Color3, xp: number } } = {
	S = { label = "Flawless", color = Color3.fromRGB(255, 205, 64), xp = 0.25 },
	A = { label = "Great", color = Color3.fromRGB(110, 226, 140), xp = 0.10 },
	B = { label = "Good", color = Color3.fromRGB(110, 180, 255), xp = 0 },
	C = { label = "Done", color = Color3.fromRGB(190, 184, 176), xp = 0 },
}

local TaskPerformance = {}

-- Série : une tâche créditée moins de STREAK_WINDOW secondes après la
-- précédente prolonge la série ; +5 % d'XP par palier, plafonné à +25 %.
TaskPerformance.STREAK_WINDOW = 150
TaskPerformance.STREAK_MAX = 10
TaskPerformance.STREAK_STEP = 0.05
TaskPerformance.STREAK_CAP = 0.25
-- Note S : prime en EvilBucks (20 % de la paie, au moins 1).
TaskPerformance.S_PAY = 0.2

-- Attributs de Player répliqués par le serveur (lecture seule côté client).
TaskPerformance.Attributes = table.freeze({
	streak = "WorkStreak",
	streakEnds = "WorkStreakEnds", -- horloge serveur (workspace:GetServerTimeNow())
})

TaskPerformance.GradeInfo = GRADE_INFO

-- Temps de référence d'une ouverture. Les tâches de bureau dépendent de leur
-- contenu (nombre de pages, d'e-mails ou de prix à corriger).
function TaskPerformance.parFor(gesture: string, payload: { [string]: any }?, override: number?): number
	if typeof(override) == "number" and override > 0 then
		return override
	end
	if typeof(payload) == "table" then
		local page = payload.page
		if typeof(page) == "table" and typeof(page.total) == "number" then
			return math.clamp(page.total * 10 + 6, 12, 90)
		elseif typeof(payload.mails) == "table" then
			return math.clamp(#payload.mails * 4 + 8, 12, 60)
		elseif typeof(payload.changes) == "table" then
			return math.clamp(#payload.changes * 7 + 8, 12, 60)
		end
	end
	return PAR[gesture] or 30
end

function TaskPerformance.grade(elapsed: number, par: number, mistakes: number): Grade
	if mistakes == 0 and elapsed <= par then
		return "S"
	elseif mistakes <= 1 and elapsed <= par * 1.5 then
		return "A"
	elseif mistakes <= 3 and elapsed <= par * 2.5 then
		return "B"
	end
	return "C"
end

function TaskPerformance.gradeBonus(grade: Grade?): number
	return if grade then GRADE_INFO[grade].xp else 0
end

function TaskPerformance.streakBonus(streak: number): number
	return math.min(TaskPerformance.STREAK_CAP, TaskPerformance.STREAK_STEP * math.max(0, streak - 1))
end

-- Un instantané de règle serveur signale-t-il une erreur du joueur ?
-- (mauvais dossier ou prix, feuille déchirée, découpe ratée, surpression,
-- mauvaise réponse d'un dossier ou d'un aiguillage)
function TaskPerformance.isMistake(snapshot: any): boolean
	if typeof(snapshot) ~= "table" then
		return false
	end
	return snapshot.wrong ~= nil and snapshot.wrong ~= false
		or snapshot.torn == true
		or snapshot.slipped == true
		or snapshot.burst == true
		or snapshot.mistake == true
		or typeof(snapshot.feedback) == "string"
		or (snapshot.message ~= nil and snapshot.choice ~= nil)
end

function TaskPerformance.formatTime(seconds: number): string
	local total = math.max(0, math.floor(seconds + 0.5))
	return string.format("%d:%02d", total // 60, total % 60)
end

return table.freeze(TaskPerformance)
