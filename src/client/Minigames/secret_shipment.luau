--!strict
-- Prepare a Secret Shipment : enchaîne trois panneaux existants dans la même
-- tâche, au rythme du serveur (GestureRules.secretShipment, champ phase) :
-- 1. pack_order (emballer), 2. weigh (peser), 3. count_inventory en mode code
-- (étiqueter avec le code secret).

local PackOrder = require(script.Parent.pack_order) :: any
local Weigh = require(script.Parent.weigh) :: any
local CountInventory = require(script.Parent.count_inventory) :: any

local Module = {}
Module.mode = "panel"

local CAPTIONS = { "Secret Shipment · 1/3 Pack", "Secret Shipment · 2/3 Weigh", "Secret Shipment · 3/3 Label" }

function Module.start(ctx: any)
	local payload = ctx.payload
	local phase = 1
	local function subContext(index: number): any
		local sub = table.clone(ctx)
		sub.caption = CAPTIONS[index]
		sub.payload = if index == 1 then { shown = payload.shown, wanted = payload.wanted }
			elseif index == 2 then { target = payload.target }
			else { code = payload.code, final = true }
		return sub
	end
	local builders = { PackOrder, Weigh, CountInventory }
	local current = builders[1].start(subContext(1))

	local result = {}
	result.finishDelay = 1.4
	function result.sync(state: any)
		if typeof(state) ~= "table" then return end
		if typeof(state.phase) == "number" and state.phase > phase and builders[state.phase] then
			-- étape validée : petit tampon puis panneau suivant
			ctx.sound("snap", 0.5, 1.1)
			current.stop()
			phase = state.phase
			current = builders[phase].start(subContext(phase))
			return
		end
		current.sync(state)
	end
	function result.confirm()
		current.confirm()
	end
	function result.stop()
		current.stop()
	end
	return result
end

return Module
