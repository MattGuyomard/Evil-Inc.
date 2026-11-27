--!strict

local Rules = {}
export type Dirt = { point: Vector2, strength: number }
export type Soil = { point: Vector2, moisture: number, target: number }

local function valid(p: unknown, limit: number): Vector2?
	return if typeof(p) == "Vector2" and math.abs(p.X) <= limit and math.abs(p.Y) <= limit then p else nil
end

-- Un saut de pointeur n'efface jamais tout ce qui se trouve entre deux échantillons.
local function sweep(from: Vector2, to: Vector2, dt: number, visit: (Vector2) -> ())
	local distance = (to - from).Magnitude
	if distance > 80 * dt + 0.45 then return end
	for i = 1, math.ceil(distance / 0.13) do
		visit(from:Lerp(to, i / math.ceil(distance / 0.13)))
	end
end

function Rules.floor(cells: {Dirt}, bucket: Vector2, getWear: () -> number, setWear: (number) -> ())
	local previous: Vector2? = nil
	local contacts: {[number]: boolean} = {}
	local function snapshot(rinsed: boolean?)
		local strength, clean = {}, 0
		for i, cell in cells do
			strength[i] = cell.strength
			if cell.strength == 0 then clean += 1 end
		end
		return { strength = strength, progress = clean / #cells, wear = getWear(), rinsed = rinsed }
	end
	return function(input: unknown, dt: number): (boolean, any?)
		if input == false then
			previous = nil
			table.clear(contacts)
			return false
		end
		local point = valid(input, 4.8)
		if not point then return false end
		local _ = bucket
		local last = previous
		previous = point
		if not last or (point - last).Magnitude < 0.035 then return false end
		-- le balai reste propre (27 novembre 2026 : plus de rinçage au seau)
		sweep(last, point, dt, function(p)
			for i, cell in cells do
				local offset = cell.point - p
				local contact = math.abs(offset.X) <= 0.65 and math.abs(offset.Y) <= 0.24
				if contact and not contacts[i] and cell.strength > 0 then
					cell.strength -= 1
				end
				contacts[i] = contact
			end
		end)
		if getWear() ~= 0 then setWear(0) end
		local state = snapshot()
		return state.progress >= 0.95, state
	end
end

function Rules.water(zones: {Soil}, getWater: () -> number, setWater: (number) -> ())
	return function(input: any, dt: number): (boolean, any?)
		if typeof(input) ~= "table" or (input.tool ~= "pour" and input.tool ~= "sponge") then return false end
		local point = valid(input.point, 1)
		if not point or point.Magnitude > 1 then return false end
		local nearest, distance = zones[1], math.huge
		for _, zone in zones do
			local d = (point - zone.point).Magnitude
			if d < distance then nearest, distance = zone, d end
		end
		if input.tool == "pour" then
			-- arrosoir à contenance infinie (27 novembre 2026)
			local _ = getWater
			local _2 = setWater
			nearest.moisture = math.min(1.25, nearest.moisture + dt * 0.69)
		elseif nearest.moisture > nearest.target + 0.18 then
			nearest.moisture = math.max(nearest.target + 0.09, nearest.moisture - dt * 0.97)
		end
		local moisture, ready = {}, 0
		for index, zone in zones do
			moisture[index] = zone.moisture
			if zone.moisture >= zone.target and zone.moisture <= zone.target + 0.18 then ready += 1 end
		end
		return ready == #zones, { moisture = moisture, progress = ready / #zones }
	end
end

export type GlassCell = { point: Vector2, dirt: number, wet: boolean, foam: boolean, kind: number }
function Rules.glass(cells: {GlassCell}, event: { fired: boolean, threshold: number, point: Vector2 },
	width: number, height: number)
	local previous: Vector2? = nil
	local previousTool: string? = nil
	local touches: {[number]: boolean} = {}
	local initial = 0
	for _, cell in cells do if cell.dirt > 0 then initial += 1 end end
	return function(input: any, dt: number): (boolean, any?)
		if input == false then
			previous = nil
			table.clear(touches)
			return false
		end
		if typeof(input) ~= "table" then return false end
		local tool = input.tool
		if tool ~= "spray" and tool ~= "sponge" and tool ~= "blade" then return false end
		local point = valid(input.point, math.max(width, height))
		if not point or math.abs(point.X) > width / 2 or math.abs(point.Y) > height / 2 then return false end
		local last = previous
		if previousTool ~= tool then
			last = nil
			table.clear(touches)
		end
		previous, previousTool = point, tool
		local function apply(p: Vector2)
			for i, cell in cells do
				local offset = cell.point - p
				local contact = if tool == "blade" then math.abs(offset.X) <= 1.45 and math.abs(offset.Y) <= 0.41
					else offset.Magnitude <= (if tool == "spray" then 1.04 else 0.93)
				if contact and not touches[i] then
					-- savon (spray) sur la saleté, puis la raclette enlève saleté et savon
					if tool == "spray" and cell.dirt > 0 then
						cell.foam = true
					elseif tool == "sponge" and cell.foam and cell.dirt > 0 then
						cell.dirt -= 1
						cell.wet = true
					elseif tool == "blade" and cell.foam then
						cell.dirt, cell.foam, cell.wet = 0, false, false
					elseif tool == "blade" and cell.dirt == 0 and cell.wet then
						cell.foam, cell.wet = false, false
					end
				end
				touches[i] = contact
			end
		end
		if tool == "spray" then
			if last then sweep(last, point, dt, apply) else apply(point) end
		elseif last and (last - point).Magnitude >= 0.035 then
			sweep(last, point, dt, apply)
		end
		local dirty = 0
		for _, cell in cells do if cell.dirt > 0 then dirty += 1 end end
		local reaction = not event.fired and initial - dirty >= event.threshold
		if reaction then
			event.fired = true
			for _, cell in cells do
				if (cell.point - event.point).Magnitude <= 1.05 then
					cell.dirt, cell.foam, cell.wet, cell.kind = 2, false, false, 1
				end
			end
		end
		local grid, dry, needsSpray, needsScrub = {}, 0, 0, 0
		for i, cell in cells do
			if cell.dirt == 0 and not cell.wet then dry += 1 end
			if cell.dirt > 0 then
				if cell.foam then needsScrub += 1 else needsSpray += 1 end
			end
			grid[i] = if cell.dirt > 0 then (if cell.foam then 4 else cell.kind) elseif cell.wet then 5 else 0
		end
		local progress = dry / #cells
		return progress >= 0.95 and (event.fired or needsSpray + needsScrub == 0),
			{ grid = grid, progress = progress, reaction = reaction, needsSpray = needsSpray, needsScrub = needsScrub }
	end
end

export type DragItem = { start: Vector2, target: Vector2, radius: number }
-- Dépôt accepté près de la cible (rayon × 1,6), ou au-delà de 60 % du chemin
-- départ → cible sans trop s'écarter de l'axe (le nœud n'a pas à monter jusqu'en haut).
local function reached(item: DragItem, point: Vector2): boolean
	if (point - item.target).Magnitude <= item.radius * 1.6 then return true end
	local path = item.target - item.start
	local length = path.Magnitude
	if length < 1e-3 then return false end
	local along = (point - item.start):Dot(path.Unit)
	local aside = math.abs((point - item.start):Cross(path.Unit))
	return along >= length * 0.6 and aside <= item.radius * 1.6
end

function Rules.trash(papers: {DragItem}, handles: {DragItem}, lift: {DragItem}, corners: {DragItem}, install: boolean)
	local stages = if install then {corners} else {papers, handles, lift}
	local phase, index = 1, 0
	local done: {[number]: boolean} = {}
	local previous: Vector2? = nil
	local travel = 0
	local function feedback(point: Vector2?)
		local expected = stages[phase]
		local count = 0
		local completed = {}
		for i in expected do
			completed[i] = done[i] == true
			if completed[i] then count += 1 end
		end
		return { phase = phase, selected = index, point = point, done = completed,
			progress = ((phase - 1) + count / #expected) / #stages }
	end
	return function(input: any, dt: number): (boolean, any?)
		if typeof(input) ~= "table" then return false end
		local point = valid(input.point, 4)
		local items = stages[phase]
		if input.action == "down" and point then
			index, travel, previous = 0, 0, nil
			local nearest = math.huge
			for i, item in items do
				local distance = (item.start - point).Magnitude
				if not done[i] and distance < math.min(nearest, 0.42) then
					index, nearest = i, distance
				end
			end
			previous = point
		elseif index > 0 and input.action == "move" and point and previous then
			local delta = (point - previous).Magnitude
			if delta <= 80 * dt + 0.55 then travel += delta end
			previous = point
		elseif index > 0 and input.action == "up" then
			local item = items[index]
			if point and reached(item, point) and travel >= (item.target - item.start).Magnitude * 0.45 then
				done[index] = true
			end
			index, previous = 0, nil
			local count = 0
			for _ in done do count += 1 end
			if count == #items then
				if phase == #stages then return true end
				phase += 1
				table.clear(done)
			end
		end
		return false, feedback(previous)
	end
end

return Rules
