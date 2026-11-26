--!strict
-- Quatre postes réservés, partagés par l'attribution des bureaux et la simulation.
export type Employee = { name: string, rank: number, activity: string, outfit: string, skin: string, hair: string }
local employees: { [string]: Employee } = {
	Workstation1 = { name = "Mara Ledger", rank = 6, activity = "Reviewing work orders", outfit = "536C68", skin = "BD886A", hair = "382820" },
	Workstation6 = { name = "Felix Crowley", rank = 15, activity = "Updating stock records", outfit = "876653", skin = "E2B38B", hair = "3D302A" },
	Workstation13 = { name = "Nora Nightwell", rank = 23, activity = "Checking service tickets", outfit = "765666", skin = "865C49", hair = "211B20" },
	Workstation22 = { name = "Desmond Slate", rank = 34, activity = "Reconciling receipts", outfit = "515D75", skin = "D7A785", hair = "58433A" },
}
return table.freeze(employees)
