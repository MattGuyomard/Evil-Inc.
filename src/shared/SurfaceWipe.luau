--!strict

export type Layout = {
	columns: number,
	rows: number,
	halfWidth: number,
	halfHeight: number,
	goal: number,
}

local SurfaceWipe = {}

SurfaceWipe.Board = table.freeze({
	columns = 16, rows = 6, halfWidth = 1.55, halfHeight = 0.73, goal = 0.9,
})
SurfaceWipe.Glass = table.freeze({
	columns = 18, rows = 20, halfWidth = 1.35, halfHeight = 0.3, goal = 0.96,
})

function SurfaceWipe.new(width: number, height: number, layout: Layout, marks: {{number}}?)
	local columns, rows = layout.columns, layout.rows
	local cellWidth, cellHeight = width / columns, height / rows
	local first = Vector2.new((cellWidth - width) / 2, (cellHeight - height) / 2)
	local cells = {}
	for ix = 0, columns - 1 do
		for iy = 0, rows - 1 do
			local position = first + Vector2.new(ix * cellWidth, iy * cellHeight)
			local strength = 1
			for _, mark in marks or {} do
				local distance = (position - Vector2.new(mark[1], mark[2])).Magnitude
				if distance < mark[3] + 0.15 and distance > mark[3] * 0.35 then
					strength = 2
					break
				end
			end
			table.insert(cells, { strength = strength, stroke = 0 })
		end
	end

	local stroke, cleared = 0, 0
	local previous: Vector2? = nil
	local function wipe(point: Vector2, changed: {number})
		local x, y = point.X - first.X, point.Y - first.Y
		for ix = math.max(0, math.ceil((x - layout.halfWidth) / cellWidth)), math.min(columns - 1, math.floor((x + layout.halfWidth) / cellWidth)) do
			for iy = math.max(0, math.ceil((y - layout.halfHeight) / cellHeight)), math.min(rows - 1, math.floor((y + layout.halfHeight) / cellHeight)) do
				local index = ix * rows + iy + 1
				local cell = cells[index]
				if cell.strength > 0 and cell.stroke ~= stroke then
					cell.stroke = stroke
					cell.strength -= 1
					if cell.strength == 0 then
						cleared += 1
						table.insert(changed, index)
					end
				end
			end
		end
	end

	return function(input: unknown, dt: number): (boolean, number?, {number}?)
		if input == false then
			previous = nil
			return false
		end
		if typeof(input) ~= "Vector2" or not (math.abs(input.X) <= width / 2 + 0.001
			and math.abs(input.Y) <= height / 2 + 0.001) then
			return false
		end
		local changed: {number} = {}
		if previous then
			local distance = (input - previous).Magnitude
			if distance > 100 * dt + 0.5 then
				wipe(input, changed)
			else
				local steps = math.ceil(distance / 0.25)
				for i = 1, steps do
					wipe(previous:Lerp(input, i / steps), changed)
				end
			end
		else
			stroke += 1
			wipe(input, changed)
		end
		previous = input
		local coverage = cleared / (columns * rows)
		return coverage >= layout.goal, coverage, changed
	end
end

return SurfaceWipe
