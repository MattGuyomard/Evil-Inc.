--!strict
local Kit = require(script.Parent.Kit)

local LauncherIcons = {}
local CREAM = Kit.Colors.cream

local function shape(
	parent: Instance,
	x: number,
	y: number,
	w: number,
	h: number,
	color: Color3,
	radius: number?,
	outline: boolean?,
	rotation: number?
)
	local part = Kit.frame(parent, {
		Position = UDim2.fromOffset(x, y),
		Size = UDim2.fromOffset(w, h),
		Rotation = rotation or 0,
		BackgroundColor3 = color,
		BackgroundTransparency = if outline then 1 else 0,
	})
	if radius then
		local corner = Instance.new("UICorner")
		corner.CornerRadius = UDim.new(0, radius)
		corner.Parent = part
	end
	if outline then
		local stroke = Instance.new("UIStroke")
		stroke.Thickness, stroke.Color = 2, color
		stroke.Parent = part
	end
end

function LauncherIcons.draw(parent: Instance, name: string, position: UDim2, anchor: Vector2, mobile: boolean)
	local icon = Kit.frame(parent, {
		Name = "Icon",
		Position = position,
		AnchorPoint = anchor,
		Size = UDim2.fromOffset(32, 32),
	})
	local ink = if mobile and name == "Skills" then Kit.Colors.creamDim else CREAM
	local accent = if mobile and name ~= "Skills" then Kit.Colors.amber else ink
	local function mark(
		x: number,
		y: number,
		w: number,
		h: number,
		radius: number?,
		outline: boolean?,
		rotation: number?,
		color: Color3?
	)
		shape(icon, x, y, w, h, color or ink, radius, outline, rotation)
	end
	if name == "Branch" then
		mark(12, 2, 8, 8, 4, true)
		mark(15, 10, 2, 8)
		mark(6, 16, 20, 2, 1)
		mark(6, 17, 2, 6)
		mark(24, 17, 2, 6)
		mark(3, 22, 8, 8, 4)
		mark(21, 22, 8, 8, 4)
	elseif name == "Missions" then
		mark(6, 6, 20, 24, 3, true)
		mark(12, 3, 8, 6, 2)
		for y = 13, 23, 10 do
			mark(10, y, 4, 2, nil, nil, 40)
			mark(12, y - 2, 6, 2, nil, nil, -47)
			mark(19, y, 4, 2, 1)
		end
	elseif name == "Profile" then
		mark(2, 6, 28, 21, 3, true)
		mark(7, 10, 7, 7, 4)
		mark(5, 18, 11, 5, 2)
		mark(18, 12, 8, 2, 1)
		mark(18, 18, 8, 2, 1)
	elseif name == "Departments" then
		mark(2, 29, 28, 2, 1)
		mark(11, 6, 11, 23, 1, true)
		mark(4, 16, 7, 13, 1, true)
		mark(22, 13, 6, 16, 1, true)
		mark(16, 1, 2, 6)
		for y = 10, 24, 5 do
			mark(14, y, 5, 2, 1)
		end
	elseif name == "Skills" then
		mark(8, 13, 16, 9, 2)
		mark(7, 5, 18, 18, 1, nil, 45)
		mark(26, 14, 2, 10, 1, nil, nil, accent)
		mark(25, 23, 4, 4, 2, nil, nil, accent)
	elseif name == "Invite" then
		mark(18, 5, 8, 8, 4, nil, nil, accent)
		mark(16, 16, 14, 9, 4, nil, nil, accent)
		mark(7, 7, 8, 8, 4)
		mark(3, 17, 16, 10, 5)
	elseif name == "Rewards" then
		mark(4, 6, 24, 23, 3, true)
		mark(4, 12, 24, 2)
		mark(9, 3, 3, 7, 1)
		mark(20, 3, 3, 7, 1)
		for y = 17, 23, 6 do
			for x = 9, 21, 6 do
				mark(x, y, 3, 3, 1, nil, nil, accent)
			end
		end
	elseif name == "Notes" then
		mark(5, 4, 22, 24, 2, true)
		for y = 10, 22, 6 do
			mark(9, y, 14, 2, 1, nil, nil, accent)
		end
	end
	return icon
end

return LauncherIcons
