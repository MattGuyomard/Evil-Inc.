--!strict
-- Catalogue des tâches : la seule source de vérité pour les règles d'une tâche
-- (département, corps de métier, rang minimum, récompenses, apparition, chaînes).
-- Les fonctionnalités (Server/Features) implémentent l'interaction ; le service
-- Tasks applique les règles et les récompenses.

export type Gesture = "scrub" | "clock" | "frame" | "wires" | "gauge" | "trash" | "squeegee" | "water" | "dust" | "whiteboard" | "station_choice" | "carry"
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
		description = "Scrub the stain with the broom and rinse it in the bucket.",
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
		id = "facilities.clean_residue",
		name = "Clean Suspicious Residue",
		description = "Something green leaked out of the Lab. Scrub it off before it gets ideas.",
		department = "Facilities",
		trade = "Custodial",
		minRank = 6,
		xp = 34,
		reward = 5,
		gesture = "scrub",
		icon = "clean",
		spawn = "random",
	},
	{
		id = "facilities.empty_trash",
		name = "Empty the Trash",
		description = "Pack the bag, take it to the cart and fit a clean bag.",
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
		description = "Spread water over all the soil with the watering can.",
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
		description = "Spray, scrub the streaks, then dry the glass with the squeegee.",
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
		description = "A monitor is covered in dust: blow off the screen and keyboard.",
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
		description = "A frame is crooked: center the level's bubble.",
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
		description = "Reconnect the backup reactor's wires, then pull the lever.",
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
		description = "The outage stopped the clocks: set them to office time.",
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
		description = "Purge the boiler: keep the needle in the green zone.",
		department = "Facilities",
		trade = "Maintenance",
		minRank = 3,
		xp = 14,
		reward = 2,
		gesture = "gauge",
		icon = "espresso",
		spawn = "triggered",
	},
	{
		id = "facilities.erase_plan",
		name = "Erase the Plan",
		description = "Erase the domination plan from the whiteboard.",
		department = "Facilities",
		trade = "Custodial",
		minRank = 2,
		xp = 13,
		reward = 2,
		gesture = "whiteboard",
		icon = "clean",
		spawn = "random",
	},
	{
		id = "facilities.clear_paper_jam",
		name = "Clear the Paper Jam",
		description = "A copier in Printing is jammed. Open the hatch and pull the sheet out gently.",
		department = "Facilities",
		trade = "Maintenance",
		minRank = 6,
		xp = 36,
		reward = 5,
		gesture = "paper_jam",
		icon = "computer",
		spawn = "random",
	},
	{
		id = "facilities.replace_tube",
		name = "Replace Fluorescent Tubes",
		description = "A ceiling light is flickering. Unscrew the cover, swap the tube with a quarter turn.",
		department = "Facilities",
		trade = "Maintenance",
		minRank = 7,
		xp = 40,
		reward = 6,
		gesture = "fluorescent",
		icon = "wrench",
		spawn = "random",
	},
	{
		id = "facilities.fix_cameras",
		name = "Fix the Security Cameras",
		description = "A security camera got knocked out of line. Re-center and straighten its feed until the signal locks.",
		department = "Facilities",
		trade = "Technical",
		minRank = 8,
		xp = 44,
		reward = 6,
		gesture = "camera_align",
		icon = "computer",
		spawn = "random",
	},
	{
		id = "facilities.repair_blast_door",
		name = "Repair the Blast Doors",
		description = "The Lab blast door is stuck halfway. Pump the hydraulics and punch in the override code.",
		department = "Facilities",
		trade = "Technical",
		minRank = 9,
		xp = 48,
		reward = 7,
		gesture = "blast_door",
		icon = "reactor",
		spawn = "random",
	},
	{
		id = "facilities.calibrate_generator",
		name = "Calibrate the Backup Generator",
		description = "The backup generator is drifting. Keep all three needles in the green at once.",
		department = "Facilities",
		trade = "Technical",
		minRank = 10,
		xp = 55,
		reward = 8,
		gesture = "generator",
		icon = "reactor",
		spawn = "random",
	},
	{
		id = "supplies.deliver_files",
		name = "Deliver Internal Files",
		description = "Pick up a file stack at the Mailroom and deliver it to the right desk.",
		department = "Supplies",
		trade = "Mailroom",
		minRank = 12,
		xp = 60,
		reward = 8,
		gesture = "carry",
		icon = "frame",
		spawn = "random",
	},
	{
		id = "supplies.inspect_package",
		name = "Inspect Suspicious Packages",
		description = "A package in the Stockroom is making noises. Find the source, cut it open, deal with whatever is inside.",
		department = "Supplies",
		trade = "Stockroom",
		minRank = 15,
		xp = 70,
		reward = 10,
		gesture = "package",
		icon = "trash",
		spawn = "random",
	},
	{
		id = "facilities.feed_specimens",
		name = "Feed the Specimens",
		description = "Read the terrarium display and dispense the right portion.",
		department = "Facilities",
		trade = "Maintenance",
		minRank = 4,
		xp = 18,
		reward = 3,
		gesture = "station_choice",
		icon = "water",
		spawn = "random",
	},
	{
		id = "supplies.sort_capsule",
		name = "Sort the Pneumatic Mail",
		description = "Read the capsule's label and drop it in the right department's cubby.",
		department = "Supplies",
		trade = "Mailroom",
		minRank = 11,
		xp = 16,
		reward = 3,
		gesture = "station_choice",
		icon = "frame",
		spawn = "random",
	},
	{
		id = "supplies.restock_cola",
		name = "Restock Evil Cola",
		description = "Grab a crate from the Stockroom, then deliver it to the Break Room vending machine.",
		department = "Supplies",
		trade = "Stockroom",
		minRank = 11,
		xp = 20,
		reward = 4,
		gesture = "carry",
		icon = "espresso",
		spawn = "random",
	},
}

local byId: { [string]: TaskDef } = {}
for _, definition in definitions do
	assert(byId[definition.id] == nil, `Duplicate task: {definition.id}`)
	byId[definition.id] = table.freeze(definition)
end
for _, definition in definitions do
	for _, target in definition.triggers or {} do
		assert(byId[target], `{definition.id} triggers an unknown task: {target}`)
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
