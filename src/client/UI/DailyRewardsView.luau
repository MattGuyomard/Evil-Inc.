--!strict
local Kit = require(script.Parent.Kit)

local DailyRewardsView = {}
local WIDTH, HEIGHT = 1536, 1024
local CREAM = Color3.fromHex("FFEBBC")
local GOLD = Color3.fromHex("FFD366")
local MINT = Color3.fromHex("C2E89B")
local GREEN_TOP, GREEN_BOTTOM = Color3.fromHex("153324"), Color3.fromHex("061610")
local STEEL, BRASS = Color3.fromHex("C0A383"), Color3.fromHex("E3A72A")
local CENTER = Enum.TextXAlignment.Center

-- The preview uses the sample streak in the supplied artwork.
local PREVIEW_SECONDS = 13 * 3600 + 38 * 60 + 21
local REWARDS = {
	{ "Cash", "E$150", "Wallet credit" },
	{ "☕", "Coffee Rush", "10-minute boost" },
	{ "Cash", "E$150", "Wallet credit" },
	{ "⚡", "Second Wind", "10-minute boost" },
	{ "Cash", "E$250", "Wallet credit" },
	{ "★", "Double XP", "10-minute boost" },
}

local function box(parent: Instance, name: string, x: number, y: number, w: number, h: number)
	return Kit.frame(parent, { Name = name, Position = UDim2.fromOffset(x, y), Size = UDim2.fromOffset(w, h) })
end

local function surface(frame: Frame, radius: number, top: Color3, bottom: Color3, rim: Color3?, thickness: number?)
	frame.BackgroundColor3 = Color3.new(1, 1, 1)
	frame.BackgroundTransparency = 0
	local corner = Instance.new("UICorner")
	corner.CornerRadius = UDim.new(0, radius)
	corner.Parent = frame
	local gradient = Instance.new("UIGradient")
	gradient.Color = ColorSequence.new(top, bottom)
	gradient.Rotation = 90
	gradient.Parent = frame
	if rim then
		local stroke = Instance.new("UIStroke")
		stroke.Color = rim
		stroke.Thickness = thickness or 2
		stroke.Parent = frame
	end
end

local function plate(parent: Instance, name: string, x: number, y: number, w: number, h: number, gold: boolean)
	local border = box(parent, name, x, y, w, h)
	local metal = if gold then BRASS else STEEL
	surface(border, 23, metal, metal:Lerp(Color3.new(), 0.74), metal, if gold then 4 else 2)
	local inset = box(border, "Screen", 6, 6, w - 12, h - 12)
	surface(inset, 18, GREEN_TOP, GREEN_BOTTOM, if gold then GOLD else CREAM, 2)
	for y = 13, h - 25, 7 do
		local scanline = box(inset, "Scanline", 11, y, w - 34, 1)
		scanline.BackgroundColor3 = Color3.fromHex("85BB67")
		scanline.BackgroundTransparency = 0.94
	end
	return inset
end

local function text(
	parent: Instance,
	name: string,
	value: string,
	size: number,
	x: number,
	y: number,
	w: number,
	h: number,
	color: Color3?,
	align: Enum.TextXAlignment?
)
	return Kit.text(parent, value, math.round(size * 1.34), {
		Name = name,
		Position = UDim2.fromOffset(x, y),
		Size = UDim2.fromOffset(w, h),
		FontFace = Kit.titleFont(),
		TextColor3 = color or CREAM,
		TextXAlignment = align or CENTER,
		TextStrokeColor3 = Color3.fromHex("100C08"),
		TextStrokeTransparency = 0.68,
	})
end

local function sparkle(parent: Instance, x: number, y: number)
	local glow = box(parent, "Sparkle", x, y, 22, 24)
	surface(box(glow, "Vertical", 9, 0, 4, 24), 2, GOLD, Color3.fromHex("DE9E2E"))
	surface(box(glow, "Horizontal", 0, 10, 22, 4), 2, CREAM, BRASS)
	surface(box(glow, "Center", 7, 8, 8, 8), 2, CREAM, GOLD)
end

local function stripes(parent: Instance, x: number, y: number, w: number, h: number, colors: { Color3 })
	Kit.stripes(parent, colors, { Position = UDim2.fromOffset(x, y), Size = UDim2.fromOffset(w, h) })
end

local function banknote(parent: Instance, x: number, y: number, tilt: number?, tint: Color3?)
	local note = box(parent, "Banknote", x, y, 78, 53)
	note.Rotation = tilt or 0
	surface(note, 5, Color3.fromHex("BCDF81"), tint or Color3.fromHex("548931"), MINT)
	local ink = Color3.fromHex("3F6C29")
	local inner = box(note, "Print", 4, 5, 70, 37)
	surface(inner, 6, Color3.fromHex("ACD679"), Color3.fromHex("76A445"), ink)
	text(inner, "Currency", "$", 23, 4, 0, 25, 36, ink)
	local band = box(note, "Band", 32, -1, 18, 54)
	surface(band, 1, Color3.fromHex("FFF0AC"), Color3.fromHex("DE9F24"))
end

local function calendar(parent: Instance)
	local gold = Color3.fromHex("F9D47E")
	local page = box(parent, "Calendar", 58, 21, 50, 47)
	page.BackgroundTransparency = 1
	local outline = Instance.new("UIStroke")
	outline.Color, outline.Thickness = gold, 4
	outline.Parent = page
	local corner = Instance.new("UICorner")
	corner.CornerRadius = UDim.new(0, 4)
	corner.Parent = page
	for index = 0, 1 do
		local ring = box(page, "Binding", 8 + index * 26, -10, 7, 17)
		surface(ring, 3, CREAM, gold)
	end
	for index = 0, 5 do
		local cell = box(page, "Date", 9 + index % 3 * 12, 15 + index // 3 * 13, 8, 8)
		surface(cell, 1, CREAM, gold)
	end
end

local function card(parent: Instance, index: number, reward: { string })
	local x = 53 + (index - 1) % 3 * 333
	local y = if index <= 3 then 350 else 592
	local w = 321
	local h = if index <= 3 then 228 else 218
	local featured = index == 2
	local claimed = index == 1
	local body = plate(parent, `Day{index}`, x, y, w, h, featured)
	local header = box(body, "DayHeader", 5, 4, w - 22, 39)
	surface(
		header,
		13,
		if featured then Color3.fromHex("76501B") else Color3.fromHex("44463B"),
		if featured then Color3.fromHex("3C2408") else Color3.fromHex("20241D"),
		if featured then BRASS else Color3.fromHex("747361")
	)
	text(header, "Day", `DAY {index}`, 25, 0, 0, w - 22, 36, if claimed then Color3.fromHex("CABC9F") else CREAM)
	if featured then
		local badge = box(header, "Next", 221, 6, 72, 28)
		surface(badge, 4, CREAM, BRASS, GOLD)
		text(badge, "Label", "NEXT", 21, 0, 0, 72, 27, Color3.fromHex("211608"))
	else
		stripes(header, 230, 0, 65, 39, { Color3.fromHex("626554"), Color3.fromHex("53564A") })
	end
	if reward[1] == "Cash" then
		banknote(body, 116, 64, nil, if claimed then Color3.fromHex("3B6229") else nil)
	else
		text(body, "RewardIcon", reward[1], if reward[1] == "☕" then 68 else 78, 0, 47, w - 12, 80, GOLD)
	end
	text(
		body,
		"Prize",
		reward[2],
		28,
		0,
		if claimed then 126 else 132,
		w - 12,
		35,
		if claimed then Color3.fromHex("CABC9F") else CREAM
	)
	text(body, "PrizeDetail", reward[3], 23, 0, if claimed then 157 else 168, w - 12, 29, Color3.fromHex("D2CFB7"))
	if claimed then
		local check = box(header, "Check", 241, 1, 55, 47)
		surface(check, 12, Color3.fromHex("315B2F"), Color3.fromHex("0C2615"), Color3.fromHex("71A953"), 3)
		text(check, "Checkmark", "✓", 34, 0, 0, 55, 43, MINT)
		local ribbon = box(body, "Claimed", 63, 185, 183, 27)
		surface(ribbon, 5, Color3.fromHex("1C572A"), Color3.fromHex("0C2819"), Color3.fromHex("40633D"))
		text(ribbon, "Label", "CLAIMED", 20, 0, 0, 183, 27, MINT)
	end
end

local function weeklyBonus(board: Instance)
	local body = plate(board, "Day7", 1054, 348, 430, 462, true)
	local header = box(body, "DayHeader", 6, 4, 406, 65)
	surface(header, 15, Color3.fromHex("755018"), Color3.fromHex("342207"), GOLD, 3)
	text(header, "Day", "★  DAY 7  ★", 45, 0, 0, 406, 61, GOLD)
	local ribbon = box(body, "WeeklyBonus", 83, 80, 252, 38)
	surface(ribbon, 5, Color3.fromHex("A63620"), Color3.fromHex("4E1008"), BRASS, 3)
	text(ribbon, "Label", "WEEKLY BONUS", 26, 0, 0, 252, 36)

	local rays = box(body, "CashRays", 89, 135, 240, 190)
	for index = 0, 7 do
		local ray = box(rays, "Ray", 117, -7, 6, 204)
		ray.Rotation = index * 22.5
		surface(ray, 3, Color3.fromHex("2D3D19"), Color3.fromHex("283218"))
	end
	local cash = box(body, "CashStack", 134, 165, 150, 132)
	local enlarged = Instance.new("UIScale")
	enlarged.Scale = 1.36
	enlarged.Parent = cash
	for _, stack in { { -9, 53, -14 }, { 48, 53, -14 }, { 20, 21, 12 } } do
		for layer = 3, 0, -1 do
			banknote(cash, stack[1], stack[2] + layer * 5, stack[3])
		end
	end
	sparkle(body, 120, 171)
	sparkle(body, 319, 205)
	for _, side in { -1, 1 } do
		for index = 0, 6 do
			local angle = math.rad(13 * index)
			local leaf = box(body, "LaurelLeaf", 202 + side * (108 + 32 * math.cos(angle)), 321 + index * 15, 9, 22)
			leaf.Rotation = side * (24 + index * 8)
			surface(leaf, 6, CREAM, BRASS)
		end
	end
	text(body, "Prize", "E$750", 56, 83, 321, 252, 63, GOLD)
	text(body, "PrizeDetail", "Weekly bonus", 30, 90, 383, 238, 42)
end

function DailyRewardsView.mount(parent: GuiObject)
	local board = Kit.panel(parent, "EI_PanelWood", {
		Name = "Board",
		Position = UDim2.fromScale(0.5, 0.5),
		AnchorPoint = Vector2.new(0.5, 0.5),
		Size = UDim2.fromOffset(WIDTH, HEIGHT),
		SliceScale = 1,
	})
	local zoom = Instance.new("UIScale")
	zoom.Parent = board
	Kit.image(
		board,
		"EI_Logo",
		{ Name = "Logo", Position = UDim2.fromOffset(77, 21), Size = UDim2.fromOffset(236, 120) }
	)
	local stripesColors = { Color3.fromHex("D69638"), Color3.fromHex("9C2C20"), Color3.fromHex("BD5B23") }
	stripes(board, 313, 31, 117, 106, stripesColors)
	local divider = box(board, "Divider", 464, 43, 2, 84)
	surface(divider, 0, CREAM, BRASS)
	text(board, "Title", "DAILY REWARDS", 77, 480, 28, 598, 112)
	Kit.image(
		board,
		"EI_CRT",
		{ Name = "CRT", Position = UDim2.fromOffset(1168, 26), Size = UDim2.fromOffset(236, 123) }
	)
	local close = Kit.button(board, {
		name = "Close",
		text = "X",
		color = Kit.Colors.red,
		textSize = 38,
		sound = "silent",
		position = UDim2.fromOffset(1426, 32),
		size = UDim2.fromOffset(72, 67),
	})

	local preview = plate(board, "Preview", 41, 157, 1454, 54, true)
	text(preview, "Label", "7-DAY REWARD PREVIEW", 30, 36, 0, 850, 41, GOLD, Enum.TextXAlignment.Left)
	stripes(preview, 1350, 3, 79, 36, { Color3.fromHex("577449"), Color3.fromHex("455D36"), Color3.fromHex("344C2E") })

	local status = plate(board, "Status", 41, 225, 1454, 99, false)
	calendar(status)
	text(status, "NextUnlock", "DAY 2 UNLOCKS IN", 38, 153, 0, 340, 86, nil, Enum.TextXAlignment.Left)
	local hours = PREVIEW_SECONDS // 3600
	local minutes = PREVIEW_SECONDS // 60 % 60
	local seconds = PREVIEW_SECONDS % 60
	for index, unit in { "HOURS", "MINUTES", "SECONDS" } do
		local x = 504 + (index - 1) * 167
		local chip = box(status, unit, x, 8, 133, 67)
		surface(chip, 16, Color3.fromHex("1A472B"), GREEN_BOTTOM, Color3.fromHex("85BB67"), 3)
		text(chip, "Value", string.format("%02d", ({ hours, minutes, seconds })[index]), 43, 0, -6, 133, 52)
		text(chip, "Unit", unit, 19, 0, 42, 133, 20)
		if index < 3 then
			text(status, "Separator", ":", 47, x + 133, 0, 34, 75)
		end
	end
	stripes(status, 996, 17, 54, 52, { Color3.fromHex("627550"), Color3.fromHex("4C5D3D") })
	local streak = box(status, "Streak", 1059, 9, 359, 63)
	surface(streak, 19, Color3.fromHex("352B1B"), Color3.fromHex("16140F"), STEEL, 3)
	text(streak, "Flame", "🔥", 36, 18, 0, 62, 60, GOLD)
	text(streak, "Label", "Current streak:", 25, 86, 0, 164, 60)
	text(streak, "Days", "1 day", 31, 250, 0, 96, 60, GOLD)

	for index, reward in REWARDS do
		card(board, index, reward)
	end
	weeklyBonus(board)
	local claim, claimSkin = Kit.button(board, {
		name = "Claim",
		color = Color3.fromHex("827568"),
		size = UDim2.fromOffset(995, 99),
		position = UDim2.fromOffset(271, 837),
		sound = "silent",
	})
	claim.Interactable, claim.Selectable = false, false
	local gift = box(claimSkin, "Gift", 209, 22, 50, 53)
	local pewter = Color3.fromHex("B4A48D")
	for _, x in { 0, 27 } do
		surface(box(gift, "Box", x, 23, 22, 27), 3, STEEL, pewter)
	end
	surface(box(gift, "Lid", -2, 11, 54, 10), 3, STEEL, pewter)
	for index = 0, 1 do
		local bow = box(gift, "Bow", 10 + index * 14, 0, 15, 12)
		bow.Rotation = if index == 0 then 26 else -26
		surface(bow, 6, STEEL, pewter)
	end
	local metal = Color3.fromHex("9B8D7B")
	for _, x in { 24, 891 } do
		stripes(claimSkin, x, 9, 86, 77, { metal, metal })
	end
	local claimTime = string.format("%02d:%02d:%02d", hours, minutes, seconds)
	text(claimSkin, "Label", "CLAIM AVAILABLE IN " .. claimTime, 43, 270, 0, 555, 86, Color3.fromHex("CEBBA3"))
	local footer = text(board, "Footer", "Come back tomorrow to claim your next reward.", 25, 490, 938, 556, 44)
	footer.FontFace = Font.new(Kit.labelFont().Family, Enum.FontWeight.Medium, Enum.FontStyle.Italic)
	for _, x in { 316, 1049 } do
		surface(box(board, "FooterRule", x, 965, 172, 2), 0, GOLD, BRASS)
	end
	for _, x in { 66, 1324 } do
		Kit.image(board, "EI_Emblem", {
			Name = "Emblem",
			Position = UDim2.fromOffset(x, 847),
			Size = UDim2.fromOffset(155, 120),
			ImageColor3 = Color3.fromHex("B76F47"),
			ImageTransparency = 0.38,
		})
	end

	return {
		close = close,
		resize = function(width: number, height: number, mobile: boolean)
			local padding = if mobile then 12 else 0
			zoom.Scale = math.min(math.max(1, width - padding) / WIDTH, math.max(1, height - padding) / HEIGHT)
			close.Visible = not mobile
		end,
	}
end

return DailyRewardsView
