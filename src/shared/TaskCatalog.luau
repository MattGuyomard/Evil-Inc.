--!strict
-- Catalogue des tâches : la seule source de vérité pour les règles d'une tâche
-- (département, corps de métier, rang minimum, récompenses, apparition, chaînes).
-- Les fonctionnalités (Server/Features) implémentent l'interaction ; le service
-- Tasks applique les règles et les récompenses.

export type Gesture = "scrub" | "clock" | "frame" | "wires" | "gauge" | "trash" | "squeegee" | "water" | "dust"
export type Spawn = "random" | "triggered"

export type TaskDef = {
	id: string,
	name: string,
	description: string,
	department: string, -- id de Shared.Ranks
	trade: string, -- corps de métier
	minRank: number,
	xp: number,
	reward: number, -- EvilBucks
	gesture: Gesture,
	icon: string, -- clé de Shared.Assets.Icons pour les repères
	spawn: Spawn,
	-- Tâches déclenchées quand celle-ci est terminée (chaînes).
	triggers: { string }?,
}

local definitions: { TaskDef } = {
	{
		id = "facilities.clean_floor",
		name = "Clean the Floor",
		description = "Frotte une tache de café au balai.",
		department = "Facilities",
		trade = "Custodial",
		minRank = 1,
		xp = 12,
		reward = 2,
		gesture = "scrub",
		icon = "clean",
		spawn = "random",
	},
	{
		id = "facilities.empty_trash",
		name = "Empty the Trash",
		description = "Une corbeille déborde : sors le sac, noue-le et jette-le dans le chariot.",
		department = "Facilities",
		trade = "Custodial",
		minRank = 1,
		xp = 12,
		reward = 2,
		gesture = "trash",
		icon = "trash",
		spawn = "random",
	},
	{
		id = "facilities.water_plants",
		name = "Water the Plants",
		description = "Une plante a soif : arrose-la sans faire déborder le pot.",
		department = "Facilities",
		trade = "Custodial",
		minRank = 1,
		xp = 10,
		reward = 2,
		gesture = "water",
		icon = "water",
		spawn = "random",
	},
	{
		id = "facilities.clean_tank_glass",
		name = "Clean the Tank Glass",
		description = "La vitre du bassin est couverte de buée et de traces de ventouses : passe la raclette.",
		department = "Facilities",
		trade = "Custodial",
		minRank = 2,
		xp = 15,
		reward = 3,
		gesture = "squeegee",
		icon = "squeegee",
		spawn = "random",
	},
	{
		id = "facilities.dust_computer",
		name = "Dust a Computer",
		description = "Un écran est couvert de poussière : souffle l'écran et le clavier.",
		department = "Facilities",
		trade = "Custodial",
		minRank = 2,
		xp = 12,
		reward = 2,
		gesture = "dust",
		icon = "computer",
		spawn = "random",
	},
	{
		id = "facilities.straighten_frame",
		name = "Straighten a Crooked Frame",
		description = "Un cadre est de travers : centre la bulle du niveau.",
		department = "Facilities",
		trade = "Maintenance",
		minRank = 3,
		xp = 16,
		reward = 2,
		gesture = "frame",
		icon = "frame",
		spawn = "random",
	},
	{
		id = "facilities.restore_power",
		name = "Restore Power",
		description = "Rebranche les fils du réacteur de secours, puis abaisse le levier.",
		department = "Facilities",
		trade = "Technical",
		minRank = 5,
		xp = 40,
		reward = 7,
		gesture = "wires",
		icon = "reactor",
		spawn = "random",
		triggers = { "facilities.set_clocks", "facilities.reboot_espresso" },
	},
	{
		id = "facilities.set_clocks",
		name = "Set the Wall Clocks",
		description = "La panne a arrêté les horloges : remets-les à l'heure du bureau.",
		department = "Facilities",
		trade = "Maintenance",
		minRank = 3,
		xp = 14,
		reward = 2,
		gesture = "clock",
		icon = "clock",
		spawn = "triggered",
	},
	{
		id = "facilities.reboot_espresso",
		name = "Reboot the Espresso Machine",
		description = "Purge la chaudière : garde l'aiguille dans la zone verte.",
		department = "Facilities",
		trade = "Maintenance",
		minRank = 3,
		xp = 14,
		reward = 2,
		gesture = "gauge",
		icon = "espresso",
		spawn = "triggered",
	},
}

local byId: { [string]: TaskDef } = {}
for _, definition in definitions do
	assert(byId[definition.id] == nil, `Tâche en double : {definition.id}`)
	byId[definition.id] = table.freeze(definition)
end
for _, definition in definitions do
	for _, target in definition.triggers or {} do
		assert(byId[target], `{definition.id} déclenche une tâche inconnue : {target}`)
	end
end

local TaskCatalog = {}

function TaskCatalog.get(id: string): TaskDef?
	return byId[id]
end

function TaskCatalog.all(): { TaskDef }
	return definitions
end

function TaskCatalog.forDepartment(department: string): { TaskDef }
	local result = {}
	for _, definition in definitions do
		if definition.department == department then
			table.insert(result, definition)
		end
	end
	return result
end

return table.freeze(TaskCatalog)
