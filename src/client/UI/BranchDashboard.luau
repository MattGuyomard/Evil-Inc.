--!strict
local Kit = require(script.Parent.Kit)

local C = Kit.Colors
local GOLD = Color3.fromHex("FFD16E")
local MINT = Color3.fromHex("9DF2B1")
local RIM = Color3.fromHex("B5906C")
local BranchDashboard = {}
export type IconName = "Bars" | "People" | "Coins"

local function round(frame: GuiObject, radius: number)
	local corner = Instance.new("UICorner")
	corner.CornerRadius = UDim.new(0, radius)
	corner.Parent = frame
end

function BranchDashboard.panel(parent: Instance, props: { [string]: any }): Frame
	local frame = Kit.frame(parent, props)
	frame.BackgroundColor3 = Color3.new(1, 1, 1)
	frame.BackgroundTransparency = 0
	round(frame, 14)
	local tint = Instance.new("UIGradient")
	tint.Rotation = 90
	tint.Color = ColorSequence.new(Color3.fromHex("233B32"), Color3.fromHex("0D2019"))
	tint.Parent = frame
	local rim = Instance.new("UIStroke")
	rim.Thickness = 3
	rim.Color = RIM
	rim.Parent = frame
	return frame
end

local function label(
	parent: Instance,
	name: string,
	value: string,
	size: number,
	position: UDim2,
	bounds: UDim2,
	color: Color3?
)
	return Kit.text(parent, value, math.round(size * 1.31), {
		Name = name,
		Position = position,
		Size = bounds,
		TextColor3 = color or C.cream,
		FontFace = Kit.titleFont(),
		TextTruncate = Enum.TextTruncate.AtEnd,
	})
end

local function gradient(parent: GuiObject, first: Color3, last: Color3)
	parent.BackgroundColor3 = Color3.new(1, 1, 1)
	parent.BackgroundTransparency = 0
	local colors = Instance.new("UIGradient")
	colors.Color = ColorSequence.new(first, last)
	colors.Rotation = 90
	colors.Parent = parent
end

local function progress(parent: Instance, position: UDim2, size: UDim2): Frame
	local track = Kit.frame(parent, {
		Name = "Progress",
		Position = position,
		Size = size,
		BackgroundColor3 = Color3.fromHex("102E24"),
		BackgroundTransparency = 0,
	})
	round(track, 7)
	local stroke = Instance.new("UIStroke")
	stroke.Color = Color3.fromHex("9B8B72")
	stroke.Thickness = 2
	stroke.Parent = track
	local fill = Kit.frame(track, { Name = "Fill", Size = UDim2.fromScale(0, 1) })
	round(fill, 6)
	gradient(fill, Color3.fromHex("FFE08F"), Color3.fromHex("EDA93A"))
	fill.Visible = false
	return fill
end

local function bars(icon: Frame)
	for i = 1, 3 do
		local height = 6 + i * 7
		local bar = Kit.frame(icon, {
			Position = UDim2.fromOffset((i - 1) * 10, 30 - height),
			Size = UDim2.fromOffset(7, height),
		})
		round(bar, 1)
		gradient(bar, C.cream, Color3.fromHex("D9AA73"))
	end
end

function BranchDashboard.icon(parent: Instance, name: IconName, position: UDim2): Frame
	local icon = Kit.frame(parent, { Name = name, Position = position, Size = UDim2.fromOffset(36, 34) })
	local shade = Color3.fromHex("D9AA73")
	if name == "Bars" then
		bars(icon)
	elseif name == "People" then
		for _, person in { { 0, 8, 8 }, { 27, 8, 8 }, { 11, 1, 14 } } do
			local x, y, size = person[1], person[2], person[3]
			local head = Kit.frame(icon, { Position = UDim2.fromOffset(x, y), Size = UDim2.fromOffset(size, size) })
			round(head, size)
			gradient(head, C.cream, shade)
			local body = Kit.frame(icon, {
				Position = UDim2.fromOffset(x - 1, y + size + 2),
				Size = UDim2.fromOffset(size + 2, size + 1),
			})
			round(body, 4)
			gradient(body, C.cream, shade)
		end
	else
		for _, stack in { { 15, 4, 4 }, { 1, 14, 3 } } do
			for layer = stack[3], 0, -1 do
				local coin = Kit.frame(icon, {
					Position = UDim2.fromOffset(stack[1], stack[2] + layer * 4),
					Size = UDim2.fromOffset(18, 7),
				})
				round(coin, 8)
				gradient(coin, C.cream, shade)
			end
		end
	end
	return icon
end

local function metric(parent: Instance, key: string, title: string, icon: IconName)
	local panel = BranchDashboard.panel(parent, { Name = key })
	BranchDashboard.icon(panel, icon, UDim2.fromOffset(14, 19))
	label(panel, "Title", title, 19, UDim2.fromOffset(60, 12), UDim2.new(1, -68, 0, 26))
	local value = label(panel, "Value", "—", 31, UDim2.fromOffset(60, 41), UDim2.new(1, -69, 0, 38))
	return panel, value
end

local function rows(parent: Instance, name: string, title: string, items: { { string } })
	local panel = BranchDashboard.panel(parent, { Name = name })
	label(panel, "Title", title, 23, UDim2.fromOffset(17, 6), UDim2.new(1, -34, 0, 32), GOLD)
	local values: { [string]: TextLabel } = {}
	for index, item in items do
		local y = 43 + 39 * (index - 1)
		local row = Kit.frame(panel, {
			Name = item[1],
			Position = UDim2.fromOffset(12, y),
			Size = UDim2.new(1, -24, 0, 36),
			BackgroundColor3 = if index % 2 == 1 then Color3.fromHex("12261D") else Color3.fromHex("1B3228"),
			BackgroundTransparency = 0.25,
		})
		round(row, 7)
		label(row, "Icon", item[2], 18, UDim2.fromOffset(10, 0), UDim2.fromOffset(26, 36))
		label(row, "Label", item[1], 17, UDim2.fromOffset(42, 0), UDim2.new(0.68, -44, 1, 0))
		local value = label(row, "Value", "—", 17, UDim2.fromScale(0.68, 0), UDim2.new(0.32, -8, 1, 0))
		value.TextXAlignment = Enum.TextXAlignment.Right
		values[item[1]] = value
	end
	return panel, values
end

function BranchDashboard.mount(parent: GuiObject)
	local surface = Kit.frame(parent, { Name = "Dashboard", Size = UDim2.new(1, 0, 0, 0) })
	local tier = BranchDashboard.panel(surface, {
		Name = "CompanyTier",
		Size = UDim2.new(1, 0, 0, 122),
	})
	label(tier, "Title", "COMPANY TIER", 23, UDim2.fromOffset(22, 10), UDim2.new(0.57, -23, 0, 30), GOLD)
	label(
		tier,
		"Stars",
		"★ ★ ★ ★ ★",
		35,
		UDim2.fromOffset(24, 39),
		UDim2.new(0.57, -24, 0, 39),
		Color3.fromHex("7C7C64")
	)
	progress(tier, UDim2.fromOffset(25, 93), UDim2.new(0.35, -25, 0, 13))
	label(tier, "Tier", "Tier — / 5", 17, UDim2.new(0.35, 10, 0, 84), UDim2.new(0.16, -10, 0, 30))
	local tierGuide = Kit.button(tier, {
		name = "TierGuide",
		text = "i",
		color = C.tabIdle,
		textSize = 17,
		size = UDim2.fromOffset(31, 29),
		position = UDim2.new(0.51, 0, 0, 83),
	})
	local divider = Kit.frame(tier, {
		Position = UDim2.new(0.58, 0, 0, 20),
		Size = UDim2.fromOffset(1, 82),
		BackgroundColor3 = RIM,
		BackgroundTransparency = 0.45,
	})
	divider.Name = "RatingDivider"
	local ratingTitle =
		label(tier, "RatingTitle", "COMPANY RATING", 22, UDim2.new(0.59, 0, 0, 12), UDim2.new(0.39, 0, 0, 29), GOLD)
	ratingTitle.TextXAlignment = Enum.TextXAlignment.Center
	local rating = label(tier, "Rating", "— / 100", 41, UDim2.new(0.59, 0, 0, 44), UDim2.new(0.39, 0, 0, 49), MINT)
	rating.TextXAlignment = Enum.TextXAlignment.Center
	local laurels = Kit.frame(tier, { Name = "Laurels", Size = UDim2.fromScale(1, 1) })
	for _, side in { -1, 1 } do
		local x = if side == -1 then 0.65 else 0.93
		for index = 0, 6 do
			local leaf = Kit.frame(laurels, {
				Name = "Leaf",
				Position = UDim2.new(x, side * 17 * math.sin(index * math.pi / 6), 0, 27 + 10 * index),
				Size = UDim2.fromOffset(6, 15),
				Rotation = side * (35 - 14 * index),
			})
			round(leaf, 6)
			gradient(leaf, GOLD, RIM)
		end
	end
	local workforce, workforceValue = metric(surface, "Workforce", "WORKFORCE", "People")
	local customers = metric(surface, "Customers", "CUSTOMERS", "People")
	local profit = metric(surface, "Profit", "PROFIT (TODAY)", "Coins")
	local quotaPanel, quotaValue = metric(surface, "Quota", "QUOTA PROGRESS", "Bars")
	local quotaFill = progress(quotaPanel, UDim2.new(0, 16, 1, -31), UDim2.new(1, -32, 0, 15))
	for _, panel in { workforce, customers, profit } do
		local trend =
			label(panel, "Trend", "No trend data", 13, UDim2.new(0, 16, 1, -38), UDim2.new(1, -32, 0, 22), C.creamDim)
		trend.TextXAlignment = Enum.TextXAlignment.Center
		Kit.frame(panel, {
			Name = "TrendBaseline",
			Position = UDim2.new(0, 16, 1, -14),
			Size = UDim2.new(1, -32, 0, 1),
			BackgroundTransparency = 0.45,
			BackgroundColor3 = MINT,
		})
	end
	local stats, statValues = rows(surface, "KeyStatistics", "KEY STATISTICS", {
		{ "Branch status", "▣" },
		{ "Office size", "◇" },
		{ "Offices", "▤" },
		{ "Equipment", "⚙" },
		{ "Active projects", "◆" },
	})
	local glance, todayValues = rows(surface, "TodayAtAGlance", "TODAY AT A GLANCE", {
		{ "Customers served", "+" },
		{ "Customers lost", "−" },
		{ "Quota jobs completed", "✓" },
		{ "Mistakes", "!" },
		{ "Rating change", "★" },
	})
	local cards = { workforce, customers, profit, quotaPanel }
	return {
		tierGuide = tierGuide,
		resize = function(width: number, mobile: boolean)
			local columns = if width < 800 then 2 else 4
			local gap = 12
			local cardHeight = if mobile then 114 else 174
			laurels.Visible = width >= 900
			for index, card in cards do
				card.Position = UDim2.new(
					(index - 1) % columns / columns,
					gap * ((index - 1) % columns) / columns,
					0,
					137 + (index - 1) // columns * (cardHeight + gap)
				)
				card.Size = UDim2.new(1 / columns, -gap * (columns - 1) / columns, 0, cardHeight)
			end
			local bottomY = 137 + (4 / columns) * (cardHeight + gap)
			local inline = width >= 660
			local statsHeight = 250
			stats.Position = UDim2.fromOffset(0, bottomY)
			stats.Size = UDim2.new(if inline then 0.5 else 1, if inline then -gap / 2 else 0, 0, statsHeight)
			glance.Position = if inline
				then UDim2.new(0.5, gap / 2, 0, bottomY)
				else UDim2.fromOffset(0, bottomY + statsHeight + gap)
			glance.Size = stats.Size
			surface.Size = UDim2.new(1, 0, 0, bottomY + (if inline then statsHeight else statsHeight * 2 + gap))
		end,
		refresh = function(online: number, status: string, done: number?, target: number?)
			workforceValue.Text = tostring(online)
			statValues["Branch status"].Text = status
			statValues["Branch status"].TextColor3 = if status == "Open" then MINT else C.cream
			quotaValue.Text = if done and target and target > 0 then `{done} / {target}` else "—"
			todayValues["Quota jobs completed"].Text = if done and target and target > 0 then tostring(done) else "—"
			local ratio = if done and target and target > 0 then math.clamp(done / target, 0, 1) else 0
			quotaFill.Size = UDim2.fromScale(ratio, 1)
			quotaFill.Visible = ratio > 0
		end,
	}
end

return BranchDashboard
