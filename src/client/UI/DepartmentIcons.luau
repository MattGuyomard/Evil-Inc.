--!strict
-- Pictogrammes du registre, dessinés dans une grille de 32 px.
local Kit = require(script.Parent.Kit)

type Shape = { number }
local shapes: { [string]: { Shape } } = {
	Facilities = { {19, 10, 4, 18, 23, 2}, {15, 20, 14, 4, 0, 2}, {15, 25, 16, 3, 0, 1},
		{8, 28, 3, 8, 24}, {13, 28, 3, 8, 8}, {18, 28, 3, 8, -8}, {23, 28, 3, 8, -24} },
	Supplies = { {16, 18, 23, 19, 0, 3}, {16, 7, 24, 4, 0, 2}, {16, 15, 4, 9, 0, 1, 1},
		{16, 11, 22, 2, 0, 0, 1}, {23, 22, 5, 2, 0, 0, 1} },
	Sales = { {5.5, 13.5, 8, 4, -68, 2}, {9, 7.5, 9, 4, -38, 2}, {16, 5.5, 10, 4, 0, 2},
		{23, 7.5, 9, 4, 38, 2}, {26.5, 13.5, 8, 4, 68, 2},
		{5, 19, 6, 10, 0, 3}, {27, 19, 6, 10, 0, 3}, {24, 25, 8, 3, -37, 1}, {19, 28, 7, 4, 0, 2} },
	Accounts = { {16, 16, 24, 26, 0, 2}, {16, 8, 16, 5, 0, 1, 1},
		{16, 16, 16, 3, 0, 0, 1}, {16, 21, 16, 3, 0, 0, 1}, {16, 26, 16, 3, 0, 0, 1},
		{13, 21, 2, 13}, {19, 21, 2, 13} },
	Legal = { {19, 11, 14, 10, -43, 1}, {14, 7, 7, 11, -43, 1}, {24, 15, 7, 11, -43, 1},
		{11, 18, 21, 4, -43, 1}, {18, 27, 21, 5, 0, 2} },
	HR = { {16, 18, 28, 20, 0, 3}, {16, 7, 5, 10, 0, 2}, {9, 15, 7, 7, 0, 4, 1},
		{9, 23, 11, 7, 0, 3, 1}, {22, 15, 10, 2, 0, 1, 1}, {22, 21, 10, 2, 0, 1, 1} },
	Management = { {16, 18, 29, 20, 0, 3}, {16, 6, 12, 8, 0, 3}, {16, 7, 6, 4, 0, 1, 1},
		{16, 17, 29, 2, 0, 0, 1}, {16, 18, 6, 6, 0, 1} },
	Tasks = { {16, 17, 23, 27, 0, 3}, {16, 7, 11, 8, 0, 2}, {16, 6, 4, 4, 0, 2, 1},
		{16, 14, 14, 2, 0, 1, 1}, {16, 19, 14, 2, 0, 1, 1}, {16, 24, 14, 2, 0, 1, 1} },
	Workers = { {5, 11, 7, 7, 0, 4}, {27, 11, 7, 7, 0, 4}, {16, 9, 9, 9, 0, 5},
		{5, 22, 9, 10, 0, 4}, {27, 22, 9, 10, 0, 4}, {16, 23, 13, 13, 0, 5} },
	Check = { {9, 18, 11, 4, 45, 1}, {19, 15, 18, 4, -45, 1} },
	Locked = { {16, 11, 13, 14, 0, 6}, {16, 11, 7, 8, 0, 4, 1},
		{16, 20, 20, 15, 0, 3}, {16, 20, 3, 6, 0, 1, 1} },
}

return function(parent: GuiObject, id: string, size: number, position: UDim2, color: Color3, cutout: Color3): Frame
	local icon = Kit.frame(parent, {
		Name = id .. "Icon", Position = position, Size = UDim2.fromOffset(size, size), AnchorPoint = Vector2.new(0, 0.5),
	})
	for _, shape in shapes[id] do
		local x, y, width, height, rotation, radius, hollow = table.unpack(shape)
		local piece = Kit.frame(icon, {
			AnchorPoint = Vector2.new(0.5, 0.5),
			Position = UDim2.fromScale(x / 32, y / 32),
			Size = UDim2.fromScale(width / 32, height / 32),
			Rotation = rotation or 0,
			BackgroundTransparency = 0,
			BackgroundColor3 = if hollow then cutout else color,
		})
		if radius and radius > 0 then
			local corner = Instance.new("UICorner")
			corner.CornerRadius = UDim.new(0, radius * size / 32)
			corner.Parent = piece
		end
	end
	return icon
end
