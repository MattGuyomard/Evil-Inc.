--!strict
local Players = game:GetService("Players")
local GuiService = game:GetService("GuiService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")

local Shared = ReplicatedStorage.Shared
local OfficeDay = require(Shared.OfficeDay)
local Ranks = require(Shared.Ranks)
local GameConfig = require(Shared.GameConfig)
local Kit = require(script.Parent.Kit)
local MobileMenu = require(script.Parent.MobileMenu)
local BranchDashboard = require(script.Parent.BranchDashboard)
local C = Kit.Colors
local MINT = Color3.fromHex("9BD9B4")
local SLOT = Color3.fromHex("23302A")
local GAP = 9
local BranchView = {}

local function order(parent: Instance): number
	return #parent:GetChildren()
end

local function stack(parent: Instance): (Frame, UIListLayout)
	local frame = Kit.frame(
		parent,
		{ LayoutOrder = order(parent), Size = UDim2.new(1, 0, 0, 0), AutomaticSize = Enum.AutomaticSize.Y }
	)
	local list = Instance.new("UIListLayout")
	list.SortOrder = Enum.SortOrder.LayoutOrder
	list.Padding = UDim.new(0, GAP)
	list.Parent = frame
	return frame, list
end

local function text(parent: Instance, value: string, size: number?, color: Color3?): TextLabel
	return Kit.text(parent, value, size or 16, {
		LayoutOrder = order(parent),
		Size = UDim2.new(1, 0, 0, 0),
		AutomaticSize = Enum.AutomaticSize.Y,
		TextWrapped = true,
		TextColor3 = color or C.cream,
		TextYAlignment = Enum.TextYAlignment.Top,
	})
end

local function padding(parent: Instance, top: number, side: number)
	local pad = Instance.new("UIPadding")
	pad.PaddingTop = UDim.new(0, top)
	pad.PaddingBottom = UDim.new(0, top)
	pad.PaddingLeft = UDim.new(0, side)
	pad.PaddingRight = UDim.new(0, side)
	pad.Parent = parent
end

local function section(parent: Instance, title: string): Frame
	local panel = BranchDashboard.panel(parent, {
		LayoutOrder = order(parent),
		Size = UDim2.new(1, 0, 0, 0),
		AutomaticSize = Enum.AutomaticSize.Y,
	})
	local inner = stack(panel)
	padding(inner, 12, 13)
	local label = text(inner, title, 17, C.amber)
	label.FontFace = Kit.titleFont()
	return inner
end

local function pair(parent: Instance, name: string, value: string, color: Color3?): TextLabel
	local row = stack(parent)
	row.BackgroundColor3 = SLOT
	row.BackgroundTransparency = 0.35
	local list = row:FindFirstChildOfClass("UIListLayout") :: UIListLayout
	list.FillDirection = Enum.FillDirection.Horizontal
	list.Padding = UDim.new(0, 4)
	padding(row, 6, 8)
	local label = text(row, name, 15)
	label.Size = UDim2.new(0.58, -4, 0, 0)
	local detail = text(row, value, 15, color or C.creamDim)
	detail.Size = UDim2.new(0.42, -4, 0, 0)
	detail.TextXAlignment = Enum.TextXAlignment.Right
	return detail
end

local function note(parent: Instance, value: string): TextLabel
	return text(parent, value, 15, C.creamDim)
end

local function tableRow(parent: Instance, cells: { string }, firstWidth: number, header: boolean?)
	local row, list = stack(parent)
	row.BackgroundColor3 = if header then C.tealHeader else SLOT
	row.BackgroundTransparency = 0.15
	list.FillDirection = Enum.FillDirection.Horizontal
	list.Padding = UDim.new()
	padding(row, 7, 8)
	for i, cell in cells do
		local label = text(row, cell, 14, if header then C.amber else C.cream)
		label.Size = UDim2.new(if i == 1 then firstWidth else (1 - firstWidth) / (#cells - 1), 0, 0, 0)
		label.TextXAlignment = if i == 1 then Enum.TextXAlignment.Left else Enum.TextXAlignment.Center
	end
end

local function button(
	parent: Instance,
	name: string,
	label: string,
	width: UDim2
): (ImageButton, ImageLabel, TextLabel?)
	local b, skin, caption = Kit.button(parent, {
		name = name,
		text = label,
		textSize = 17,
		color = C.tabIdle,
		size = width,
		tab = true,
	})
	b.LayoutOrder = order(parent)
	return b, skin, caption
end

local function unavailable(parent: Instance, name: string, label: string, width: UDim2?)
	local b, _, caption = button(parent, name, label, width or UDim2.new(1, 0, 0, 36))
	b.Selectable = false
	b.Interactable = false
	if caption then
		caption.TextColor3 = C.creamDim
	end
end

local function meter(parent: Instance): Frame
	local track = Kit.frame(parent, {
		Name = "ProgressTrack",
		LayoutOrder = order(parent),
		Size = UDim2.new(1, 0, 0, 7),
		BackgroundColor3 = C.track,
		BackgroundTransparency = 0,
	})
	return Kit.frame(
		track,
		{ Name = "Fill", Size = UDim2.fromScale(0, 1), BackgroundColor3 = MINT, BackgroundTransparency = 0 }
	)
end

local function money(value: number): string
	local digits = tostring(math.floor(value)):reverse():gsub("(%d%d%d)", "%1,"):reverse():gsub("^,", "")
	return "E$" .. digits
end

type Group = { label: string, icon: string, names: { string }, pages: { string } }
local GROUPS: { Group } = {
	{
		label = "Overview",
		icon = "▥",
		names = { "Summary", "Reports", "Projections" },
		pages = { "Summary", "Reports", "Projections" },
	},
	{ label = "Company", icon = "◇", names = { "Plan" }, pages = { "Plan" } },
	{ label = "Workforce", icon = "♟", names = {}, pages = { "Workforce" } },
	{
		label = "Finances",
		icon = "$",
		names = { "Overview", "Bills & agreements" },
		pages = { "MoneyOverview", "Bills" },
	},
	{
		label = "Growth",
		icon = "↗",
		names = { "Next Tier", "Sites", "Builders Club" },
		pages = { "NextTier", "Sites", "BuildersClub" },
	},
	{ label = "Rating", icon = "★", names = {}, pages = { "Rating" } },
	{ label = "Upgrades", icon = "⚙", names = {}, pages = { "Upgrades" } },
}

type Columns = { list: UIListLayout, items: { GuiObject }, minimum: number }

function BranchView.new(overlay: Frame, player: Player)
	local window = Kit.panel(overlay, "EI_PanelWood", {
		Name = "BranchWindow",
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.fromScale(0.5, 0.5),
		SelectionGroup = true,
		SelectionBehaviorUp = Enum.SelectionBehavior.Stop,
		SelectionBehaviorDown = Enum.SelectionBehavior.Stop,
		SelectionBehaviorLeft = Enum.SelectionBehavior.Stop,
		SelectionBehaviorRight = Enum.SelectionBehavior.Stop,
		SliceScale = 1,
	})
	local masthead = Kit.frame(window, { Name = "Masthead", Size = UDim2.new(1, 0, 0, 133) })
	local logo = Kit.image(masthead, "EI_Logo", {
		Name = "Logo",
		Position = UDim2.fromOffset(47, 15),
		Size = UDim2.fromOffset(218, 104),
	})
	local stripes = Kit.stripes(masthead, { C.stripeOrange, C.stripeRed, C.stripeOrange }, {
		Position = UDim2.fromOffset(286, 18),
		Size = UDim2.fromOffset(90, 100),
	})
	local crt = Kit.image(masthead, "EI_CRT", {
		Name = "CRT",
		Position = UDim2.new(1, -361, 0, 15),
		Size = UDim2.fromOffset(180, 103),
	})
	local heading = Kit.text(masthead, "BRANCH", 88, {
		Position = UDim2.fromScale(0.5, 0),
		AnchorPoint = Vector2.new(0.5, 0),
		Size = UDim2.fromOffset(320, 86),
		TextXAlignment = Enum.TextXAlignment.Center,
		FontFace = Kit.titleFont(),
	})
	local branchName = Kit.text(masthead, "Evil Inc. Office  ·  Company Statistics", 27, {
		Position = UDim2.new(0.5, 0, 0, 85),
		AnchorPoint = Vector2.new(0.5, 0),
		Size = UDim2.fromOffset(400, 34),
		TextXAlignment = Enum.TextXAlignment.Center,
		TextColor3 = C.creamDim,
	})
	local close = Kit.button(window, {
		name = "Close",
		text = "X",
		textSize = 29,
		color = C.red,
		sound = "silent",
		position = UDim2.new(1, -79, 0, 26),
		size = UDim2.fromOffset(55, 54),
	})
	local help = Kit.button(window, {
		name = "Help",
		text = "?",
		textSize = 29,
		color = C.tabIdle,
		position = UDim2.new(1, -145, 0, 26),
		size = UDim2.fromOffset(55, 54),
	})
	local sidebar = Kit.panel(window, "EI_PanelWood", { Name = "Sidebar", ImageColor3 = Color3.fromHex("D5B49C") })
	local emblem = Kit.image(sidebar, "EI_Emblem", {
		Name = "Emblem",
		Position = UDim2.new(0.5, 0, 1, -20),
		AnchorPoint = Vector2.new(0.5, 1),
		Size = UDim2.new(0.72, 0, 0, 135),
		ImageTransparency = 0.35,
		ImageColor3 = Color3.fromHex("AF7954"),
	})
	local contentRim =
		Kit.panel(window, "EI_PanelWood", { Name = "ContentFrame", ImageColor3 = Color3.fromHex("DBBBA2") })
	local nav = Kit.frame(window, { Name = "Navigation" })
	local navigation = Instance.new("UIGridLayout")
	navigation.SortOrder = Enum.SortOrder.LayoutOrder
	navigation.CellPadding = UDim2.fromOffset(5, 5)
	navigation.Parent = nav
	local date = Kit.text(window, "", 17, { Name = "Date", TextColor3 = C.creamDim, FontFace = Kit.titleFont() })
	local sub = Kit.frame(window, { Name = "Subtabs" })
	local pageHost = Kit.frame(window, { Name = "Pages" })
	local pages: { [string]: ScrollingFrame } = {}
	local layouts: { Columns } = {}
	local navButtons: { ImageButton } = {}
	local navSkins: { ImageLabel } = {}
	local navCaptions: { TextLabel } = {}
	local navIcons: { GuiObject } = {}
	local navMarkers: { Frame } = {}
	local subButtons: { { ImageButton } } = {}
	local subSkins: { { ImageLabel } } = {}
	local subRims: { { UIStroke } } = {}
	local overviewIcons: { TextLabel } = {}
	local overviewCaptions: { TextLabel } = {}
	local subRows: { Frame } = {}
	local selectedGroup, selectedSub = 1, 1
	local showingHelp = false
	local compact = false

	local function page(name: string): Frame
		local scroll = Instance.new("ScrollingFrame")
		scroll.Name = name
		scroll.BackgroundTransparency = 1
		scroll.BorderSizePixel = 0
		scroll.Size = UDim2.fromScale(1, 1)
		scroll.AutomaticCanvasSize = Enum.AutomaticSize.Y
		scroll.CanvasSize = UDim2.new()
		scroll.ScrollingDirection = Enum.ScrollingDirection.Y
		scroll.ScrollBarThickness = 5
		scroll.ScrollBarImageColor3 = C.brass
		scroll.Selectable = true
		scroll.Visible = false
		scroll.Parent = pageHost
		pages[name] = scroll
		local content = stack(scroll)
		content.Size = UDim2.new(1, -17, 0, 0)
		padding(content, 5, 5)
		return content
	end

	local function columns(parent: Instance, minimum: number, titles: { string }): { Frame }
		local group, list = stack(parent)
		local content: { Frame } = {}
		local items: { GuiObject } = {}
		for _, title in titles do
			local block = section(group, title)
			table.insert(content, block)
			table.insert(items, block.Parent :: GuiObject)
		end
		table.insert(layouts, { list = list, items = items, minimum = minimum })
		return content
	end

	local dashboard = BranchDashboard.mount(page("Summary"))
	local tiersButton = dashboard.tierGuide
	local reportPage = page("Reports")
	local reports = columns(reportPage, 535, { "LAST REPORT", "TODAY" })
	for _, name in { "Work done right", "Mistakes", "Events", "Rating change" } do
		pair(reports[1], name, "—")
	end
	local lastQuota = pair(reports[1], "Last quota result", "—", MINT)
	for _, name in { "Customers served", "Customers lost", "Profit" } do
		pair(reports[2], name, "—")
	end
	local todayQuota = pair(reports[2], "Quota progress", "—", MINT)
	local todaySections = columns(reportPage, 585, { "TODAY'S SCHEDULE", "WARNINGS & CONDITIONS" })
	local clock = pair(todaySections[1], "Office clock", "—", MINT)
	local timeline = {}
	for i, title in { "Morning meeting", "Opening hours vote", "Vote result", "Office opens", "Office closes" } do
		timeline[i] = pair(todaySections[1], title, "—")
	end
	local scheduleName = note(todaySections[1], "")
	local conditions = text(todaySections[2], "", 16)
	local eventText = note(todaySections[2], "")

	local projections = page("Projections")
	local forecast = columns(projections, 570, { "CURRENT SCHEDULE", "BRANCH FORECAST" })
	local forecastSchedule = pair(forecast[1], "Schedule", "—", MINT)
	local forecastHours = pair(forecast[1], "Opening hours", "—")
	local forecastPay = pair(forecast[1], "Task pay multiplier", "—", MINT)
	note(forecast[2], "Projections will be available when the branch records its results over time.")
	pair(forecast[2], "Estimated profit", "—")
	pair(forecast[2], "Expected customers", "—")

	local staffPage = page("Workforce")
	local staff = section(staffPage, "CURRENT WORKFORCE")
	local workforce = pair(staff, "Players online", "—", MINT)
	local staffCounts: { [string]: TextLabel } = {}
	for _, department in Ranks.departments() do
		staffCounts[department.id] = pair(staff, department.name, "0")
	end

	local ratingPage = page("Rating")
	local ratingDetails = section(ratingPage, "COMPANY RATING")
	pair(ratingDetails, "Company rating", "— / 100")
	pair(ratingDetails, "Current tier", "— / 5")
	pair(ratingDetails, "Rating change today", "—")
	note(ratingDetails, "The rating and tier history will appear here when branch rating is available.")

	local plan = page("Plan")
	local planCards = columns(plan, 650, { "OBJECTIVE", "PRICING", "OFFICE POLICY" })
	note(planCards[1], "Weekly objectives are coming soon.")
	note(planCards[2], "Pricing strategy is coming soon.")
	local policy = pair(planCards[3], "Opening hours", "—", MINT)
	local policyHours = note(planCards[3], "")
	local ballot = columns(plan, 580, { "WEEKLY BALLOT", "BOARD OF DIRECTORS" })
	for _, name in { "Objective", "Pricing", "Policy" } do
		pair(ballot[1], name, "Coming soon")
	end
	for _, name in { "Direction", "Risk", "Employee of the cycle" } do
		pair(ballot[2], name, "—")
	end
	unavailable(ballot[1], "EmergencyVote", "Emergency plan vote")
	unavailable(ballot[2], "EmergencyMeeting", "Emergency board meeting")

	local growth = page("NextTier")
	local stages = section(growth, "THE FIVE TIERS")
	local names = { "Startup Office", "Branch Office", "Regional Office", "Division HQ", "National HQ" }
	local stageCards = columns(stages, 680, names)
	for i, card in stageCards do
		text(card, string.rep("★", i), 16, C.brass)
	end
	meter(stages)
	local nextTier = columns(growth, 555, { "NEXT TIER", "HOW THE RATING MOVES" })
	pair(nextTier[1], "Rating requirement", "—")
	pair(nextTier[1], "Unlocks & benefits", "Coming soon")
	note(nextTier[2], "Rating breakdowns will appear here when branch ratings are available.")
	for _, item in { "Completed work", "Mistakes", "Unfinished quotas", "Branch events" } do
		pair(nextTier[2], item, "—")
	end

	local sites = page("Sites")
	local siteList = section(sites, "YOUR SITES")
	tableRow(siteList, { "Site", "Opened", "Income", "Lease", "Profit" }, 0.36, true)
	note(siteList, "Site records are coming soon.")
	local locations = columns(sites, 615, { "STORE", "PLANT", "WAREHOUSE" })
	for i, block in locations do
		pair(block, "Cost / capacity", "—")
		unavailable(block, "OpenSite" .. i, "Open site · Coming soon")
	end
	local inventory = columns(sites, 575, { "WAREHOUSE STOCK", "BUSINESS LINES" })
	for _, item in { "Parts", "Structure", "Lighting", "Terrain", "Surfaces", "Mechanics", "Gameplay", "Custom" } do
		pair(inventory[1], item, "—")
	end
	for _, item in { "Stores", "Subscriptions", "Production", "Warehousing" } do
		pair(inventory[2], item, "—")
	end

	local memberships = page("BuildersClub")
	local club = section(memberships, "BUILDERS CLUB")
	tableRow(club, { "Level", "Members", "Dues", "Nightly", "Status" }, 0.36, true)
	for _, name in { "Builders Club", "Turbo Builders Club", "Outrageous Builders Club" } do
		tableRow(club, { name, "—", "—", "—", "Pending" }, 0.36)
	end
	note(section(memberships, "MEMBERSHIP & DUES"), "Membership levels, dues and nightly activity will appear here.")

	local moneyPage = page("MoneyOverview")
	local accounts = columns(moneyPage, 520, { "BRANCH FUNDS", "TODAY SO FAR" })
	pair(accounts[1], "Company balance", "Coming soon")
	for _, name in { "Money in", "Money out", "Net" } do
		pair(accounts[2], name, "—")
	end
	local cashFlow = columns(moneyPage, 540, { "WHERE IT COMES FROM", "WHERE IT GOES" })
	for _, name in { "Tasks & orders", "Sites & stock", "Contracts & other" } do
		pair(cashFlow[1], name, "—")
	end
	for _, name in { "Bills & rent", "Supplies", "Upgrades & sites" } do
		pair(cashFlow[2], name, "—")
	end
	local weekMoney = section(moneyPage, "THIS WEEK")
	tableRow(weekMoney, { "", "Mon", "Tue", "Wed", "Thu", "Fri", "Sat", "Sun", "Total" }, 0.22, true)
	for _, name in { "Income", "Expenses", "Net" } do
		tableRow(weekMoney, { name, "—", "—", "—", "—", "—", "—", "—", "—" }, 0.22)
	end

	local bills = page("Bills")
	local rack = section(bills, "BILLS ON THE RACK")
	tableRow(rack, { "Bill", "Payee", "Amount", "Due" }, 0.4, true)
	note(rack, "Bills and due dates are coming soon.")
	local agreements = section(bills, "BRANCH AGREEMENTS")
	for _, name in { "Service plans", "Bank", "Contracts" } do
		pair(agreements, name, "Coming soon")
	end

	local upgrades = page("Upgrades")
	local balances = section(upgrades, "AVAILABLE FUNDS")
	pair(balances, "Company funds", "Coming soon")
	pair(balances, "Branch capital", "—")
	local wallet = pair(balances, "Your wallet", "—", MINT)
	local expansion = section(upgrades, "EXPANSION")
	pair(expansion, "Expansion permit", "Coming soon")
	local function buildUpgrades(title: string, entries: { string })
		local card = section(upgrades, title)
		for _, name in entries do
			local item = stack(card)
			padding(item, 5, 7)
			item.BackgroundColor3 = SLOT
			item.BackgroundTransparency = 0.35
			pair(item, name, "Coming soon")
			local options, list = stack(item)
			list.FillDirection = Enum.FillDirection.Horizontal
			unavailable(options, "Company", "Company", UDim2.new(0.5, -GAP / 2, 0, 37))
			unavailable(options, "Wallet", "Wallet", UDim2.new(0.5, -GAP / 2, 0, 37))
		end
	end
	buildUpgrades("FOR THE BRANCH", { "Espresso Machine", "Power Efficiency", "Faster Printer" })
	buildUpgrades(
		"RENOVATIONS",
		{ "Fresh Paint & Repairs", "New Lighting", "New Carpet", "Lounge Couches", "Wooden Panels" }
	)
	local donate = section(upgrades, "DONATIONS")
	note(donate, "Branch donations from your wallet are coming soon.")
	pair(donate, "Amount", "—")
	unavailable(donate, "Donate", "Donate to the branch")

	local helpPage = page("Help")
	local guide = section(helpPage, "BRANCH DIRECTORY")
	note(guide, "Overview contains the dashboard, today's reports and schedule projections.")
	note(guide, "Company lists opening hours. Take part in the morning meeting to vote on today's schedule.")
	note(
		guide,
		"Workforce shows the current players by department. Finances, Growth, Rating and Upgrades show branch management details."
	)

	local function selectPage(group: number, index: number, showHelp: boolean?)
		local key = if showHelp then "Help" else GROUPS[group].pages[index]
		local pageChanged = showingHelp ~= (showHelp == true) or selectedGroup ~= group or selectedSub ~= index
		selectedGroup, selectedSub, showingHelp = group, index, showHelp == true
		for name, scroll in pages do
			scroll.Visible = name == key
		end
		if pageChanged then
			pages[key].CanvasPosition = Vector2.zero
		end
		for i, skin in navSkins do
			local active = i == group and not showingHelp
			skin.ImageColor3 = if active then C.redBright else C.tabIdle
			navCaptions[i].TextColor3 = if active then Color3.fromHex("FFF0D5") else C.cream
			navMarkers[i].Visible = active and not compact
			subRows[i].Visible = active
		end
		sub.Visible = not showingHelp and #GROUPS[group].names > 0
		for i, skin in subSkins[group] do
			skin.ImageColor3 = if i == index then C.green else C.tabIdle
			subRims[group][i].Enabled = i == index
		end
		local firstSub = if sub.Visible then subButtons[group][index] else nil
		local activeNav = navButtons[group]
		local activePage = pages[key]
		window:SetAttribute("Page", key)
		close.NextSelectionDown = activeNav
		for i, b in navButtons do
			b.NextSelectionLeft = if compact then navButtons[i - 1] or b else b
			b.NextSelectionUp = (if compact then navButtons[i - 4] else navButtons[i - 1]) or close
			b.NextSelectionRight = if compact then navButtons[i + 1] or b else firstSub or activePage
			b.NextSelectionDown = if compact
				then navButtons[i + 4] or firstSub or activePage
				else navButtons[i + 1] or activePage
		end
		for _, b in subButtons[group] do
			b.NextSelectionUp = activeNav
			b.NextSelectionDown = activePage
		end
		activePage.NextSelectionUp = firstSub or activeNav
	end

	for i, group in GROUPS do
		local b, skin, caption = Kit.button(nav, {
			name = group.label,
			text = group.label,
			icon = group.icon,
			textSize = 24,
			color = C.tabIdle,
			size = UDim2.new(1, 0, 0, 54),
		})
		assert(caption)
		b.LayoutOrder = i
		caption.FontFace = Kit.titleFont()
		navButtons[i], navSkins[i], navCaptions[i] = b, skin, caption
		local glyph = skin:FindFirstChild("Icon") :: TextLabel
		local iconName: BranchDashboard.IconName? = if group.label == "Overview"
			then "Bars"
			elseif group.label == "Workforce" then "People"
			elseif group.label == "Finances" then "Coins"
			else nil
		if iconName then
			glyph.Visible = false
			local icon = BranchDashboard.icon(b, iconName, UDim2.new(0, 21, 0.5, -16))
			navIcons[i] = icon
		else
			navIcons[i] = glyph
		end
		navMarkers[i] = Kit.frame(b, {
			Name = "ActiveMarker",
			Position = UDim2.new(0, -4, 0.2, 0),
			Size = UDim2.new(0, 5, 0.6, 0),
			BackgroundColor3 = C.amber,
			BackgroundTransparency = 0,
		})
		b.Activated:Connect(function()
			selectPage(i, 1)
		end)
		local row = Kit.frame(sub, { Name = group.label, Size = UDim2.fromScale(1, 1), Visible = false })
		subRows[i], subButtons[i], subSkins[i], subRims[i] = row, {}, {}, {}
		local tabs = group.names
		for j, tab in tabs do
			local width = if #tabs == 2 and i == 4 then (if j == 1 then 0.36 else 0.64) else 1 / #tabs
			local start = if #tabs == 2 and i == 4 then (if j == 1 then 0 else 0.36) else (j - 1) / #tabs
			local item, backing, label = button(row, group.pages[j], tab, UDim2.new(width, -5, 1, 0))
			if label then
				label.FontFace = Kit.titleFont()
				label.TextScaled = true
				local constraint = Instance.new("UITextSizeConstraint")
				constraint.MaxTextSize = 29
				constraint.Parent = label
				if i == 1 then
					local icons = { "≡", "▤", "↗" }
					overviewIcons[j] = Kit.text(backing, icons[j], 29, {
						Name = "Icon",
						Position = UDim2.new(0.5, -77, 0, 0),
						Size = UDim2.new(0, 30, 1, 0),
						TextXAlignment = Enum.TextXAlignment.Center,
					})
					overviewCaptions[j] = label
				end
			end
			local corner = Instance.new("UICorner")
			corner.CornerRadius = UDim.new(0, 13)
			corner.Parent = item
			local rim = Instance.new("UIStroke")
			rim.Color = C.amber
			rim.Thickness = 2
			rim.Enabled = false
			rim.Parent = item
			item.Position = UDim2.fromScale(start, 0)
			subButtons[i][j], subSkins[i][j], subRims[i][j] = item, backing, rim
			item.Activated:Connect(function()
				selectPage(i, j)
			end)
		end
	end
	help.Activated:Connect(function()
		selectPage(selectedGroup, selectedSub, not showingHelp)
	end)
	tiersButton.Activated:Connect(function()
		selectPage(5, 1)
		if GuiService.SelectedObject == tiersButton then
			GuiService.SelectedObject = subButtons[5][1]
		end
	end)

	local mobile = false
	local windowWidth, windowHeight = 1, 1
	local sidebarWidth, shellTop = 1, 1
	local function placeContent()
		local x = if compact then 14 else sidebarWidth + (if mobile then 27 else 43)
		local top = shellTop + (if compact then 87 else 0) + 10
		local right = if mobile then 14 else 25
		local bottom = if mobile then 46 else 62
		local tabHeight = if mobile then 37 else 53
		local tabSpace = if sub.Visible then tabHeight + 11 else 0
		sub.Position = UDim2.fromOffset(x + 9, top)
		sub.Size = UDim2.new(1, -x - right - 18, 0, tabHeight)
		pageHost.Position = UDim2.fromOffset(x + 5, top + tabSpace)
		pageHost.Size = UDim2.new(1, -x - right - 10, 1, -top - tabSpace - bottom)
		contentRim.Position = UDim2.fromOffset(x, top - 10)
		contentRim.Size = UDim2.new(1, -x - right, 1, -top - bottom + 18)
		local contentWidth = math.max(1, windowWidth - x - right - 37)
		dashboard.resize(contentWidth, mobile)
		for _, group in layouts do
			local inline = contentWidth >= group.minimum
			group.list.FillDirection = if inline then Enum.FillDirection.Horizontal else Enum.FillDirection.Vertical
			local count = #group.items
			for _, item in group.items do
				item.Size =
					UDim2.new(if inline then 1 / count else 1, if inline then -GAP * (count - 1) / count else 0, 0, 0)
			end
		end
	end
	sub:GetPropertyChangedSignal("Visible"):Connect(placeContent)

	local lastScale = 1
	local resize: (number) -> ()
	local pageLayout = MobileMenu.mount(overlay, window, "BRANCH", function()
		resize(lastScale)
	end)
	resize = function(scale: number)
		lastScale = scale
		local bounds = pageLayout.bounds()
		mobile = pageLayout.isMobile()
		windowWidth = if mobile then bounds.X else math.max(1, math.min(bounds.X - 24, 1370 * scale))
		windowHeight = if mobile then bounds.Y else math.max(1, math.min(bounds.Y - 24, 905 * scale))
		compact = windowWidth < 510
		sidebarWidth = if mobile
			then math.clamp(windowWidth * 0.2, 107, 194)
			else math.clamp(windowWidth * 0.2, 141, 275)
		shellTop = if mobile then 8 elseif windowHeight < 590 then 90 else 138
		window.Size = UDim2.fromOffset(windowWidth, windowHeight)
		masthead.Visible, close.Visible = not mobile, not mobile
		logo.Visible, stripes.Visible, crt.Visible = windowWidth >= 1130, windowWidth >= 1130, windowWidth >= 1130
		heading.TextSize = if shellTop == 90 then 52 else 88
		heading.Size = UDim2.fromOffset(320, if shellTop == 90 then 54 else 86)
		branchName.Position = UDim2.new(0.5, 0, 0, if shellTop == 90 then 48 else 85)
		help.Position = if mobile then UDim2.new(1, -46, 1, -38) else UDim2.new(1, -145, 0, 26)
		help.Size = if mobile then UDim2.fromOffset(33, 29) else UDim2.fromOffset(55, 54)
		sidebar.Visible = not compact
		sidebar.Position = UDim2.fromOffset(if mobile then 10 else 23, shellTop)
		sidebar.Size = UDim2.new(0, sidebarWidth, 1, -shellTop - (if mobile then 43 else 60))
		local buttonHeight = if compact then 35 else math.clamp(math.floor((windowHeight - shellTop - 96) / 7), 24, 63)
		emblem.Visible = not mobile and windowHeight - shellTop - 7 * (buttonHeight + 5) >= 173
		navigation.FillDirectionMaxCells = if compact then 4 else 1
		navigation.CellSize =
			UDim2.fromOffset(if compact then math.floor((windowWidth - 43) / 4) else sidebarWidth - 18, buttonHeight)
		nav.Position =
			UDim2.fromOffset(if compact then 14 elseif mobile then 19 else 32, shellTop + (if compact then 0 else 14))
		nav.Size = UDim2.fromOffset(
			if compact then windowWidth - 28 else sidebarWidth - 16,
			if compact then 80 else 7 * (buttonHeight + 5)
		)
		for i, caption in navCaptions do
			local showIcon = not compact and not mobile and sidebarWidth >= 170
			navIcons[i].Visible = showIcon
			caption.Position = if showIcon then UDim2.fromOffset(66, 0) else UDim2.fromOffset(1, 0)
			caption.Size = UDim2.new(1, if showIcon then -72 else -2, 1, 0)
			caption.TextXAlignment = if showIcon then Enum.TextXAlignment.Left else Enum.TextXAlignment.Center
			caption.TextSize = if compact then 16 elseif mobile then 19 else 31
		end
		for index, icon in overviewIcons do
			local showIcon = not mobile and windowWidth >= 1120
			icon.Visible = showIcon
			overviewCaptions[index].Position = UDim2.fromOffset(if showIcon then 26 else 0, 0)
			overviewCaptions[index].Size = UDim2.new(1, if showIcon then -26 else 0, 1, 0)
		end
		date.Position = UDim2.new(0, if mobile then 25 else 42, 1, -42)
		date.Size = UDim2.new(1, -77, 0, 23)
		placeContent()
		selectPage(selectedGroup, selectedSub, showingHelp)
	end

	local function refresh()
		local day, minutes = OfficeDay.day(), OfficeDay.minutes()
		local schedule = OfficeDay.schedule()
		local phase, running = OfficeDay.phase(), OfficeDay.running()
		date.Text = `▦   DAY {day}   ·   {OfficeDay.weekday(day)}   ·   WEEK {math.ceil(day / 7)}`
		clock.Text = if running then OfficeDay.formatHour(minutes) else "Loading…"
		local meeting = day >= OfficeDay.FIRST_VOTE_DAY
		for i, deadline in { OfficeDay.CALL, OfficeDay.VOTE, OfficeDay.RESULT, OfficeDay.OPEN, schedule.closeAt } do
			local time = OfficeDay.formatHour(deadline)
			timeline[i].Text = if i <= 3 and not meeting
				then "Not scheduled"
				elseif deadline >= 1440 then time .. " next day"
				else time
			timeline[i].TextColor3 = if minutes >= deadline and (meeting or i > 3) then MINT else C.creamDim
		end
		scheduleName.Text = schedule.name .. "  ·  " .. OfficeDay.hours(schedule)
		policy.Text, policyHours.Text = schedule.name, OfficeDay.hours(schedule)
		forecastSchedule.Text, forecastHours.Text = schedule.name, OfficeDay.hours(schedule)
		forecastPay.Text = string.format("×%.2f", schedule.pay)
		local officeStatus = if not running
			then "Loading…"
			elseif phase == "open" then "Open"
			elseif phase == "closed" then "Closed"
			else "Morning meeting"
		local players = Players:GetPlayers()
		workforce.Text = tostring(#players)
		local staffByDepartment: { [string]: number } = {}
		for _, member in players do
			local department = member:GetAttribute("Department")
			if typeof(department) == "string" then
				staffByDepartment[department] = (staffByDepartment[department] or 0) + 1
			end
		end
		for department, count in staffCounts do
			count.Text = tostring(staffByDepartment[department] or 0)
		end
		local cash = player:GetAttribute(GameConfig.Attributes.currency)
		wallet.Text = if typeof(cash) == "number" then money(cash) else "—"

		local quota = ReplicatedStorage:FindFirstChild("DailyQuotas")
		local quotaDay = if quota then quota:GetAttribute("Day") else nil
		local done, target = 0, 0
		if quota and typeof(quotaDay) == "number" then
			for _, department in Ranks.departments() do
				local a = quota:GetAttribute(department.id .. "Done")
				local b = quota:GetAttribute(department.id .. "Target")
				if typeof(a) == "number" and typeof(b) == "number" then
					done += a
					target += b
				end
			end
		end
		todayQuota.Text = if quotaDay ~= day
			then "Not set"
			elseif target == 0 then "No active quotas"
			else `{done} / {target} jobs`
		dashboard.refresh(
			#players,
			officeStatus,
			if quotaDay == day then done else nil,
			if quotaDay == day then target else nil
		)
		lastQuota.Text = if typeof(quotaDay) == "number"
				and target > 0
				and (quotaDay < day or phase == "closed")
			then `Day {quotaDay} · {done} / {target} jobs`
			else "—"
		local title = workspace:GetAttribute("OfficeEventTitle")
		local description = workspace:GetAttribute("OfficeEventDescription")
		local hasEvent = typeof(title) == "string" and title:match("%S") ~= nil
		conditions.Text = if hasEvent
			then title :: string
			elseif
				quotaDay == day
				and phase == "closed"
				and target > done
			then `{target - done} quota jobs left at close.`
			else "No branch notices."
		eventText.Text = if hasEvent and typeof(description) == "string" then description else ""
		eventText.Visible = eventText.Text ~= ""
	end

	local elapsed = 0
	RunService.Heartbeat:Connect(function(delta)
		if not overlay.Visible then
			return
		end
		elapsed += delta
		if elapsed >= 0.5 then
			elapsed = 0
			refresh()
		end
	end)
	selectPage(1, 1)
	return {
		window = window,
		close = close,
		back = pageLayout.back,
		firstTab = navButtons[1],
		resize = resize,
		open = function()
			selectPage(1, 1)
			pages.Summary.CanvasPosition = Vector2.zero
			refresh()
		end,
	}
end

return BranchView
