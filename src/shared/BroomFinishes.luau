--!strict
-- Nuancier commun aux échantillons, au balai porté et au panneau de nettoyage.
export type Finish = { id: string, name: string, price: number, handle: Color3, head: Color3, bristles: Color3 }

local finishes: { Finish } = {
	{ id = "standard", name = "Standard Issue", price = 0,
		handle = Color3.fromRGB(136, 94, 55), head = Color3.fromRGB(74, 88, 74), bristles = Color3.fromRGB(180, 141, 78) },
	{ id = "archives", name = "Archive Green", price = 8,
		handle = Color3.fromHex("215F55"), head = Color3.fromHex("D3A456"), bristles = Color3.fromHex("C7B991") },
	{ id = "signal", name = "Signal Lacquer", price = 18,
		handle = Color3.fromHex("B44533"), head = Color3.fromHex("303642"), bristles = Color3.fromHex("E2AE58") },
}
local byId: { [string]: Finish } = {}
for _, finish in finishes do
	byId[finish.id] = table.freeze(finish)
end
return table.freeze({
	all = table.freeze(finishes),
	byId = table.freeze(byId),
	default = finishes[1],
	equippedAttribute = "BroomFinish",
	ownedAttribute = function(id: string): string return "OwnsBroomFinish_" .. id end,
})
