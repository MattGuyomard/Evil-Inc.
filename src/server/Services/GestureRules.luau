--!strict

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local SurfaceWipe = require(ReplicatedStorage.Shared.SurfaceWipe)

local Rules = {}

local function finite(n: number): boolean
	return math.abs(n) < math.huge
end

local function point3(value: any): Vector3?
	return if typeof(value) == "Vector3" and finite(value.X) and finite(value.Y) and finite(value.Z) then value else nil
end

function Rules.gauge(low: number, high: number)
	local pressure, stable = 0.1, 0
	return function(held: any, dt: number): (boolean, any?)
		if typeof(held) ~= "boolean" then
			return false
		end
		pressure = math.clamp(pressure + (if held then 0.42 else -0.3) * dt, 0, 1)
		local burst = pressure >= 0.98
		if burst then
			pressure, stable = 0.3, 0
		elseif pressure >= low and pressure <= high then
			stable += dt
		else
			stable = math.max(0, stable - dt * 0.5)
		end
		return stable >= 2.5, { pressure = pressure, progress = stable / 2.5, burst = burst }
	end
end

function Rules.whiteboard(width: number, height: number)
	local step = SurfaceWipe.new(width, height, SurfaceWipe.Board)
	return function(input: any, dt: number): (boolean, any?)
		local success, progress = step(input, dt)
		return success, if progress then { progress = progress } else nil
	end
end

function Rules.stationChoice(expected: number, responses: {string}, onWrong: ((number) -> ())?)
	local retryAt = 0
	return function(input: any, _: number): (boolean, any?)
		if typeof(input) ~= "number" or not (input >= 1 and input <= #responses and input % 1 == 0) then
			return false
		end
		local now = os.clock()
		if now < retryAt then return false end
		if input == expected then return true end
		retryAt = now + 1.2
		if onWrong then onWrong(input) end
		return false, { message = responses[input], choice = input }
	end
end


-- Dépoussiérage en panneau 2D : écran (10 × 8 cellules) et clavier (10 × 3),
-- coordonnées du panneau (unités, origine au centre, Y vers le haut).
Rules.DustLayout = table.freeze({
	screen = { center = Vector2.new(0, 0.55), size = Vector2.new(2.5, 1.85), rows = 8 },
	keyboard = { center = Vector2.new(0, -1.55), size = Vector2.new(3.1, 0.62), rows = 3 },
	radius = 0.34,
})
function Rules.dust()
	local cells = {}
	for _, region in { Rules.DustLayout.screen, Rules.DustLayout.keyboard } do
		for ix = 0, 9 do
			for iy = 0, region.rows - 1 do
				local offset = Vector2.new(region.size.X * ((ix + 0.5) / 10 - 0.5), region.size.Y * ((iy + 0.5) / region.rows - 0.5))
				table.insert(cells, { pos = region.center + offset, amount = 1 })
			end
		end
	end
	local radius = Rules.DustLayout.radius
	local cleared, removed = 0, 0
	return function(input: any, dt: number): (boolean, any?)
		if typeof(input) ~= "Vector2" or math.abs(input.X) > 2.2 or math.abs(input.Y) > 2.2 then
			return false
		end
		local amounts = {}
		for i, cell in cells do
			local distance = (cell.pos - input).Magnitude
			if cell.amount > 0 and distance < radius then
				local before = cell.amount
				cell.amount = math.max(0, cell.amount - dt * 2.8 * (1 - distance / radius * 0.6))
				removed += before - cell.amount
				if cell.amount == 0 then
					cleared += 1
				end
			end
			amounts[i] = cell.amount
		end
		return cleared / #cells >= 0.92, { progress = removed / #cells, amounts = amounts }
	end
end

return Rules
