--!strict
local Kit = require(script.Parent.Kit)

local C = Kit.Colors
local GOLD = Color3.fromHex("FFC66A")
local MINT = Color3.fromHex("74EDB1")
local ProfileOverview = {}

function ProfileOverview.surface(
	parent: Instance,
	props: { [string]: any },
	rim: Color3?,
	top: Color3?,
	bottom: Color3?
): Frame
	local frame = Kit.frame(parent, props)
	frame.BackgroundColor3 = Color3.new(1, 1, 1)
	frame.BackgroundTransparency = 0
	local corner = Instance.new("UICorner")
	corner.CornerRadius = UDim.new(0, 10)
	corner.Parent = frame
	local gradient = Instance.new("UIGradient")
	gradient.Color = ColorSequence.new(top or Color3.fromHex("20362A"), bottom or Color3.fromHex("101B15"))
	gradient.Rotation = 90
	gradient.Parent = frame
	local stroke = Instance.new("UIStroke")
	stroke.Color = rim or Color3.fromHex("A98364")
	stroke.Thickness = if rim then 1.5 else 2.5
	stroke.Parent = frame
	return frame
end

local function label(
	parent: Instance,
	name: string,
	value: string,
	size: number,
	pos: UDim2,
	bounds: UDim2,
	color: Color3?,
	center: boolean?
): TextLabel
	return Kit.text(parent, value, size, {
		Name = name,
		Position = pos,
		Size = bounds,
		TextColor3 = color or C.cream,
		FontFace = Kit.titleFont(),
		TextTruncate = Enum.TextTruncate.AtEnd,
		TextXAlignment = if center then Enum.TextXAlignment.Center else Enum.TextXAlignment.Left,
	})
end

function ProfileOverview.progress(parent: Instance, props: { [string]: any }, green: boolean): (Frame, Frame)
	local track = ProfileOverview.surface(
		parent,
		props,
		Color3.fromHex("838475"),
		Color3.fromHex("0C1711"),
		Color3.fromHex("141A14")
	)
	track.ClipsDescendants = true
	local slot = Kit.frame(track, { Name = "Slot", Position = UDim2.fromOffset(3, 3), Size = UDim2.new(1, -6, 1, -6) })
	local fill = ProfileOverview.surface(
		slot,
		{ Name = "Fill", Size = UDim2.fromScale(0, 1) },
		if green then MINT else GOLD,
		if green then MINT else Color3.fromHex("FFDF8F"),
		if green then Color3.fromHex("289961") else Color3.fromHex("D78F24")
	)
	fill.Visible = false
	return track, fill
end

local function panel(parent: Instance, name: string, title: string, icon: string): Frame
	local shell = Kit.panel(parent, "EI_PanelDark", { Name = name, ImageColor3 = Color3.fromHex("E2CCAF") })
	local face = ProfileOverview.surface(shell, {
		Name = "Face",
		Position = UDim2.fromOffset(7, 7),
		Size = UDim2.new(1, -14, 1, -14),
	}, Color3.fromHex("546752"))
	local header = Kit.frame(face, {
		Name = "Header",
		Position = UDim2.fromOffset(3, 2),
		Size = UDim2.new(1, -6, 0, 44),
		BackgroundColor3 = Color3.fromHex("193C2B"),
		BackgroundTransparency = 0,
	})
	label(header, "Icon", icon, 28, UDim2.fromOffset(14, 0), UDim2.new(0, 37, 1, 0), GOLD, true)
	label(header, "Title", title, 32, UDim2.fromOffset(60, 0), UDim2.new(1, -66, 1, 0))
	return face
end

local function shortStat(parent: Instance, title: string, icon: string, column: number, line: number): TextLabel
	local tile = ProfileOverview.surface(parent, {
		Name = title:gsub("%s", ""),
		Position = UDim2.new(column / 3, 10 - column * 10 / 3, 0, 55 + line * 128),
		Size = UDim2.new(1 / 3, -40 / 3, 0, 118),
	}, Color3.fromHex("647064"), Color3.fromHex("213024"), Color3.fromHex("121B14"))
	if icon == "Clock" then
		local dial = Kit.frame(tile, {
			Name = "Clock",
			Position = UDim2.new(0.5, -12, 0, 9),
			Size = UDim2.fromOffset(24, 24),
		})
		local circle = Instance.new("UICorner")
		circle.CornerRadius = UDim.new(1, 0)
		circle.Parent = dial
		local outline = Instance.new("UIStroke")
		outline.Color, outline.Thickness = GOLD, 2
		outline.Parent = dial
		for _, hand in { { 11, 4, 2, 9 }, { 11, 12, 7, 2 } } do
			Kit.frame(dial, {
				Position = UDim2.fromOffset(hand[1], hand[2]),
				Size = UDim2.fromOffset(hand[3], hand[4]),
				BackgroundColor3 = GOLD,
				BackgroundTransparency = 0,
			})
		end
	else
		label(tile, "Icon", icon, 32, UDim2.fromOffset(0, 4), UDim2.new(1, 0, 0, 31), GOLD, true)
	end
	local value = label(tile, "Value", "—", 37, UDim2.fromOffset(4, 35), UDim2.new(1, -8, 0, 40), nil, true)
	local caption = label(tile, "Label", title, 21, UDim2.fromOffset(5, 76), UDim2.new(1, -10, 1, -79), nil, true)
	caption.TextWrapped = true
	caption.TextTruncate = Enum.TextTruncate.None
	return value
end

local function progressRow(parent: Instance, name: string, value: string, icon: string, index: number)
	local row = Kit.frame(parent, {
		Name = name,
		Position = UDim2.fromOffset(11, 54 + (index - 1) * 44),
		Size = UDim2.new(1, -22, 0, 42),
	})
	label(row, "Icon", icon, 22, UDim2.fromOffset(4, 0), UDim2.new(0, 29, 1, 0), GOLD, true)
	label(row, "Name", value, 19, UDim2.fromOffset(41, 0), UDim2.new(0.51, -44, 1, 0))
	local _, fill = ProfileOverview.progress(row, {
		Name = "Track",
		Position = UDim2.new(0.51, 0, 0.5, -9),
		Size = UDim2.new(0.35, 0, 0, 19),
	}, false)
	local percent = label(row, "Percent", "—", 19, UDim2.fromScale(0.87, 0), UDim2.new(0.13, -4, 1, 0))
	percent.TextXAlignment = Enum.TextXAlignment.Right
	return function(ratio: number?)
		local value = if ratio then math.clamp(ratio, 0, 1) else 0
		fill.Visible = value > 0
		fill.Size = UDim2.fromScale(value, 1)
		percent.Text = if ratio then string.format("%d%%", math.round(value * 100)) else "—"
	end
end

function ProfileOverview.new(parent: GuiObject, memberSince: string)
	local root = Kit.frame(parent, { Name = "Dashboard", LayoutOrder = 1 })
	local stats = panel(root, "KeyStats", "KEY STATS", "▥")
	local progress = panel(root, "Progression", "PROGRESSION", "↗")
	local recent = panel(root, "AchievementHighlight", "ACHIEVEMENT HIGHLIGHT", "★")
	local info = panel(root, "PlayerInfo", "PLAYER INFO", "▤")
	local statValues: { TextLabel } = {}
	for i, stat in
		{
			{ "Tasks Completed", "✓" },
			{ "Wages Earned", "$" },
			{ "Paydays Collected", "▣" },
			{ "Highest Rank Reached", "↗" },
			{ "Times Retired", "Clock" },
			{ "Achievements Unlocked", "🏆" },
		}
	do
		statValues[i] = shortStat(stats, stat[1], stat[2], (i - 1) % 3, (i - 1) // 3)
	end
	local career = progressRow(progress, "Career", "Career Progress", "▥", 1)
	local achievements = progressRow(progress, "Achievements", "Achievement Progress", "★", 2)
	progressRow(progress, "Titles", "Title Collection", "◆", 3)
	progressRow(progress, "Trophies", "Trophy Collection", "▤", 4)
	local highlight = ProfileOverview.surface(recent, {
		Name = "Highlight",
		Position = UDim2.fromOffset(11, 54),
		Size = UDim2.new(1, -22, 1, -64),
	}, Color3.fromHex("AC8038"), Color3.fromHex("4B391C"), Color3.fromHex("292818"))
	local medal = ProfileOverview.surface(highlight, {
		Name = "Medal",
		Position = UDim2.fromOffset(7, 5),
		Size = UDim2.new(0, 63, 1, -10),
	}, GOLD, Color3.fromHex("584022"), Color3.fromHex("2E2312"))
	label(medal, "Icon", "★", 40, UDim2.new(), UDim2.fromScale(1, 1), GOLD, true)
	local highlightName =
		label(highlight, "Name", "No achievements yet", 23, UDim2.fromOffset(85, 3), UDim2.new(1, -93, 0, 33))
	local highlightHint = label(
		highlight,
		"Description",
		"Complete milestones to earn achievements.",
		17,
		UDim2.fromOffset(85, 36),
		UDim2.new(1, -93, 1, -39),
		C.creamDim
	)
	for i, data in { { "Roblox member since", memberSince, "▦" }, { "Current Branch", "This branch", "▥" } } do
		local y = 55 + (i - 1) * 42
		label(info, "Icon", data[3], 21, UDim2.fromOffset(12, y), UDim2.fromOffset(32, 39), GOLD, true)
		label(info, "Label", data[1], 20, UDim2.fromOffset(50, y), UDim2.new(0.59, -52, 0, 39))
		local value = label(info, "Value", data[2], 20, UDim2.new(0.59, 0, 0, y), UDim2.new(0.41, -13, 0, 39), GOLD)
		value.TextXAlignment = Enum.TextXAlignment.Right
	end

	local function place(face: Frame, x: number, offset: number, y: number, width: number, gap: number, height: number)
		local shell = face.Parent :: GuiObject
		shell.Position = UDim2.new(x, offset, 0, y)
		shell.Size = UDim2.new(width, -gap, 0, height)
	end

	return {
		resize = function(width: number)
			local gap = 12
			if width >= 735 then
				place(stats, 0, 0, 0, 0.54, gap / 2, 330)
				place(recent, 0, 0, 330 + gap, 0.54, gap / 2, 158)
				place(progress, 0.54, gap / 2, 0, 0.46, gap / 2, 282)
				place(info, 0.54, gap / 2, 282 + gap, 0.46, gap / 2, 206)
				root.Size = UDim2.new(1, -5, 0, 500)
			else
				place(stats, 0, 0, 0, 1, 0, 330)
				place(progress, 0, 0, 342, 1, 0, 253)
				place(recent, 0, 0, 607, 1, 0, 146)
				place(info, 0, 0, 765, 1, 0, 153)
				root.Size = UDim2.new(1, -5, 0, 918)
			end
		end,
		refresh = function(
			jobs: number?,
			rank: number?,
			careerRatio: number?,
			completed: number?,
			total: number,
			highlightTitle: string?,
			hint: string?
		)
			statValues[1].Text = if jobs then tostring(jobs) else "—"
			statValues[4].Text = if rank then tostring(rank) else "—"
			statValues[6].Text = if completed then string.format("%d / %d", completed, total) else "—"
			career(careerRatio)
			achievements(if completed and total > 0 then completed / total else nil)
			highlightName.Text = highlightTitle or "No achievements yet"
			highlightHint.Text = hint or "Complete milestones to earn achievements."
		end,
	}
end

return ProfileOverview
