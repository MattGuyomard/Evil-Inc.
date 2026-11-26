--!strict
-- Échelle de carrière unique : rangs 1 à 70, dix par département.
-- Atteindre le premier rang d'un département le débloque ; les départements
-- déjà débloqués restent accessibles.

export type Department = {
	id: string,
	name: string,
	subtitle: string,
	code: string,
	color: Color3,
	firstRank: number,
	lastRank: number,
}

export type Rank = {
	rank: number,
	title: string,
	department: Department,
	color: Color3,
}

local Ranks = {}

Ranks.MIN_RANK = 1
Ranks.MAX_RANK = 70
Ranks.RANKS_PER_DEPARTMENT = 10

local definitions: { { id: string, name: string, subtitle: string, code: string, color: string, titles: { string } } } = {
	{
		id = "Facilities",
		name = "Facilities",
		subtitle = "Maintenance & general services",
		code = "FA",
		color = "4285D4",
		titles = {
			"Facilities Trainee", "Custodian", "Maintenance Helper", "Handyman", "IT Helpdesk Assistant",
			"Maintenance Technician", "IT Support Technician", "Senior Technician", "Facilities Supervisor",
			"Head of Facilities",
		},
	},
	{
		id = "Supplies",
		name = "Supplies",
		subtitle = "Logistics & procurement",
		code = "SU",
		color = "E89535",
		titles = {
			"Stockroom Trainee", "Stock Clerk", "Mailroom Clerk", "Inventory Clerk", "Receiving Clerk",
			"Shipping Coordinator", "Purchasing Assistant", "Inventory Controller", "Supply Chain Supervisor",
			"Head of Supplies",
		},
	},
	{
		id = "Sales",
		name = "Sales",
		subtitle = "Sales & commerce",
		code = "SA",
		color = "D94A4A",
		titles = {
			"Sales Trainee", "Receptionist", "Sales Associate", "Account Representative", "Senior Sales Associate",
			"Account Executive", "Key Account Manager", "Contracts Manager", "Regional Sales Manager",
			"Head of Sales",
		},
	},
	{
		id = "Accounts",
		name = "Accounts",
		subtitle = "Accounting & finance",
		code = "AC",
		color = "42B883",
		titles = {
			"Accounts Trainee", "Accounts Clerk", "Bookkeeper", "Payroll Clerk", "Accounts Payable Officer",
			"Junior Accountant", "Accountant", "Senior Accountant", "Financial Controller", "Head of Accounts",
		},
	},
	{
		id = "Legal",
		name = "Legal",
		subtitle = "Legal affairs",
		code = "LE",
		color = "9656D9",
		titles = {
			"Legal Trainee", "File Clerk", "Legal Assistant", "Paralegal", "Compliance Officer", "Junior Counsel",
			"Associate Counsel", "Senior Counsel", "General Counsel", "Head of Legal",
		},
	},
	{
		id = "HR",
		name = "HR",
		subtitle = "Human resources",
		code = "HR",
		color = "D975A8",
		titles = {
			"HR Trainee", "HR Assistant", "Recruiter", "Onboarding Coordinator", "HR Officer",
			"Employee Relations Officer", "Talent Manager", "Senior HR Manager", "HR Director", "Head of HR",
		},
	},
	{
		id = "Management",
		name = "Management",
		subtitle = "Management & direction",
		code = "MG",
		color = "D4AF37",
		titles = {
			"Management Trainee", "Team Leader", "Shift Manager", "Operations Manager", "Department Head",
			"Senior Manager", "General Manager", "Assistant Branch Manager", "Deputy Branch Manager",
			"Head of Management",
		},
	},
}

local departments: { Department } = {}
local byId: { [string]: Department } = {}
local ranks: { [number]: Rank } = {}

-- Teinte du grade : du clair (stagiaire) au foncé (chef de département).
local function shade(base: Color3, index: number, count: number): Color3
	local t = (index - 1) / math.max(count - 1, 1)
	if t < 0.5 then
		return Color3.new(1, 1, 1):Lerp(base, 0.45 + t * 1.1)
	end
	return base:Lerp(Color3.new(0, 0, 0), (t - 0.5) * 0.7)
end

for index, definition in definitions do
	local firstRank = (index - 1) * Ranks.RANKS_PER_DEPARTMENT + 1
	local department: Department = {
		id = definition.id,
		name = definition.name,
		subtitle = definition.subtitle,
		code = definition.code,
		color = Color3.fromHex(definition.color),
		firstRank = firstRank,
		lastRank = firstRank + #definition.titles - 1,
	}
	table.insert(departments, department)
	byId[department.id] = department
	for offset, title in definition.titles do
		local rank = firstRank + offset - 1
		ranks[rank] = {
			rank = rank,
			title = title,
			department = department,
			color = shade(department.color, offset, #definition.titles),
		}
	end
end

function Ranks.clamp(rank: number): number
	return math.clamp(math.floor(rank), Ranks.MIN_RANK, Ranks.MAX_RANK)
end

function Ranks.get(rank: number): Rank
	return ranks[Ranks.clamp(rank)]
end

function Ranks.departments(): { Department }
	return departments
end

function Ranks.department(id: string): Department?
	return byId[id]
end

function Ranks.isUnlocked(rank: number, departmentId: string): boolean
	local department = byId[departmentId]
	return department ~= nil and rank >= department.firstRank
end

-- XP nécessaire pour passer du rang `rank` au suivant (courbe provisoire,
-- à équilibrer en Phase 3). Rang 1 : 50 XP ; rang 10 : ~340 ; rang 69 : ~4 500.
function Ranks.xpToNext(rank: number): number
	if rank >= Ranks.MAX_RANK then
		return math.huge
	end
	return math.floor(50 + 15 * (math.max(rank, 1) - 1) ^ 1.35)
end

-- Département dont `rank` est le premier rang (promotion), sinon nil.
function Ranks.departmentStartingAt(rank: number): Department?
	for _, department in departments do
		if department.firstRank == rank then
			return department
		end
	end
	return nil
end

-- Département le plus élevé débloqué par ce rang.
function Ranks.highestDepartment(rank: number): Department
	return Ranks.get(rank).department
end

return table.freeze(Ranks)
