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
	local panel = Kit.panel(parent, "EI_PanelDark", {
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
	local track = Kit.frame(
		parent,
		{
			Name = "ProgressTrack",
			LayoutOrder = order(parent),
			Size = UDim2.new(1, 0, 0, 7),
			BackgroundColor3 = C.track,
			BackgroundTransparency = 0,
		}
	)
	return Kit.frame(
		track,
		{ Name = "Fill", Size = UDim2.fromScale(0, 1), BackgroundColor3 = MINT, BackgroundTransparency = 0 }
	)
end

local function money(value: number): string
	local digits = tostring(math.floor(value)):reverse():gsub("(%d%d%d)", "%1,"):reverse():gsub("^,", "")
	return "E$" .. digits
end

type Group = { names: { string }, pages: { string } }
local GROUPS: { Group } = {
	{ names = { "Summary", "Today" }, pages = { "Summary", "Today" } },
	{ names = {}, pages = { "Plan" } },
	{ names = { "Next Tier", "Sites", "Builders Club" }, pages = { "NextTier", "Sites", "BuildersClub" } },
	{ names = { "Overview", "Bills & agreements" }, pages = { "MoneyOverview", "Bills" } },
	{ names = {}, pages = { "Upgrades" } },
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
	})
	local heading = Kit.text(window, "BRANCH", 30, {
		Position = UDim2.fromOffset(20, 8),
		Size = UDim2.new(1, -139, 0, 36),
		FontFace = Kit.titleFont(),
	})
	local branchName = Kit.text(window, "Evil Inc. Office", 17, {
		Position = UDim2.fromOffset(20, 42),
		Size = UDim2.new(1, -137, 0, 20),
		TextColor3 = C.creamDim,
	})
	local close = Kit.button(window, {
		name = "Close",
		text = "X",
		textSize = 20,
		color = C.red,
		sound = "silent",
		position = UDim2.new(1, -55, 0, 16),
		size = UDim2.fromOffset(40, 40),
	})
	local help = Kit.button(window, {
		name = "Help",
		text = "?",
		textSize = 20,
		color = C.tabIdle,
		position = UDim2.new(1, -103, 0, 16),
		size = UDim2.fromOffset(40, 40),
	})
	local nav = Kit.frame(window, { Name = "Navigation" })
	local navigation = Instance.new("UIListLayout")
	navigation.SortOrder = Enum.SortOrder.LayoutOrder
	navigation.Padding = UDim.new(0, 5)
	navigation.Parent = nav
	local date = Kit.text(window, "", 15, { Name = "Date", TextColor3 = C.creamDim })
	local sub = Kit.frame(window, { Name = "Subtabs" })
	local pageHost = Kit.frame(window, { Name = "Pages" })
	local pages: { [string]: ScrollingFrame } = {}
	local layouts: { Columns } = {}
	local navButtons: { ImageButton } = {}
	local navSkins: { ImageLabel } = {}
	local navCaptions: { TextLabel } = {}
	local subButtons: { { ImageButton } } = {}
	local subSkins: { { ImageLabel } } = {}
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
		content.Size = UDim2.new(1, -10, 0, 0)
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

	local summary = page("Summary")
	local tier = section(summary, "COMPANY TIER")
	local stars = Kit.frame(tier, { LayoutOrder = order(tier), Size = UDim2.fromOffset(190, 26) })
	for i = 1, 5 do
		Kit.text(stars, "★", 25, {
			TextColor3 = C.creamDim,
			TextTransparency = 0.45,
			Position = UDim2.fromOffset((i - 1) * 34, 0),
			Size = UDim2.fromOffset(32, 26),
		})
	end
	meter(tier)
	note(tier, "Branch rating and tier progress are coming soon.")
	local tiersButton = button(tier, "TierGuide", "What tiers give", UDim2.fromOffset(168, 36))
	local reports = columns(summary, 535, { "LAST REPORT", "TODAY" })
	for _, name in { "Work done right", "Mistakes", "Events", "Rating change" } do
		pair(reports[1], name, "—")
	end
	local lastQuota = pair(reports[1], "Last quota result", "—", MINT)
	for _, name in { "Customers served", "Customers lost", "Profit" } do
		pair(reports[2], name, "—")
	end
	local todayQuota = pair(reports[2], "Quota progress", "—", MINT)
	local branch = section(summary, "BRANCH")
	pair(branch, "Company funds", "Coming soon")
	local workforce = pair(branch, "Workforce online", "—", MINT)
	local officeStatus = pair(branch, "Office status", "—", MINT)

	local today = page("Today")
	local todaySections = columns(today, 585, { "TODAY'S SCHEDULE", "WARNINGS & CONDITIONS" })
	local clock = pair(todaySections[1], "Office clock", "—", MINT)
	local timeline = {}
	for i, title in { "Morning meeting", "Opening hours vote", "Vote result", "Office opens", "Office closes" } do
		timeline[i] = pair(todaySections[1], title, "—")
	end
	local scheduleName = note(todaySections[1], "")
	local conditions = text(todaySections[2], "", 16)
	local eventText = note(todaySections[2], "")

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
	note(guide, "Overview shows the office clock, the daily schedule and quota progress.")
	note(guide, "Plan lists opening hours. Take part in the morning meeting to vote on today's schedule.")
	note(guide, "Growth, Money and Upgrades show where company systems will appear as they become available.")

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
			skin.ImageColor3 = if active then C.green else C.tabIdle
			navCaptions[i].TextColor3 = if active then C.amber else C.cream
			subRows[i].Visible = active
		end
		sub.Visible = not showingHelp and #GROUPS[group].names > 0
		for i, skin in subSkins[group] do
			skin.ImageColor3 = if i == index then C.green else C.tabIdle
		end
		local firstSub = if sub.Visible then subButtons[group][index] else nil
		local activeNav = navButtons[group]
		local activePage = pages[key]
		window:SetAttribute("Page", key)
		close.NextSelectionDown = activeNav
		for i, b in navButtons do
			b.NextSelectionLeft = if compact then navButtons[i - 1] else nil
			b.NextSelectionUp = (if compact then nil else navButtons[i - 1]) or close
			b.NextSelectionRight = if compact then navButtons[i + 1] else firstSub or activePage
			b.NextSelectionDown = if compact then firstSub or activePage else navButtons[i + 1]
		end
		for _, b in subButtons[group] do
			b.NextSelectionUp = activeNav
			b.NextSelectionDown = activePage
		end
		activePage.NextSelectionUp = firstSub or activeNav
	end

	for i, label in { "Overview", "Plan", "Growth", "Money", "Upgrades" } do
		local b, skin, caption = button(nav, label, label, UDim2.new(1, 0, 0, 43))
		assert(caption)
		navButtons[i], navSkins[i], navCaptions[i] = b, skin, caption
		b.Activated:Connect(function()
			selectPage(i, 1)
		end)
		local row = Kit.frame(sub, { Name = label, Size = UDim2.fromScale(1, 1), Visible = false })
		subRows[i], subButtons[i], subSkins[i] = row, {}, {}
		local tabs = GROUPS[i].names
		for j, tab in tabs do
			local width = if #tabs == 2 and i == 4 then (if j == 1 then 0.36 else 0.64) else 1 / #tabs
			local start = if #tabs == 2 and i == 4 then (if j == 1 then 0 else 0.36) else (j - 1) / #tabs
			local item, backing = button(row, GROUPS[i].pages[j], tab, UDim2.new(width, -5, 1, 0))
			item.Position = UDim2.fromScale(start, 0)
			subButtons[i][j], subSkins[i][j] = item, backing
			item.Activated:Connect(function()
				selectPage(i, j)
			end)
		end
	end
	help.Activated:Connect(function()
		selectPage(selectedGroup, selectedSub, not showingHelp)
	end)
	tiersButton.Activated:Connect(function()
		selectPage(3, 1)
		if GuiService.SelectedObject == tiersButton then
			GuiService.SelectedObject = subButtons[3][1]
		end
	end)

	local mobile = false
	local function placeContent()
		local x = if compact then 13 elseif mobile then 152 else 178
		local y = (if mobile then (if compact then 54 else 8) elseif compact then 113 else 72)
			+ (if sub.Visible then 46 else 0)
		sub.Position = UDim2.fromOffset(x, y - 46)
		sub.Size = UDim2.new(1, -x - 12, 0, 39)
		pageHost.Position = UDim2.fromOffset(x, y)
		pageHost.Size = UDim2.new(1, -x - 12, 1, -y - 31)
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
		local width = if mobile then bounds.X else math.max(1, math.min(bounds.X - 24, 1150 * scale))
		local height = if mobile then bounds.Y else math.max(1, math.min(bounds.Y - 24, 770 * scale))
		compact = if mobile then width < 540 else width < 660 or height < 480
		window.Size = UDim2.fromOffset(width, height)
		heading.Visible, close.Visible = not mobile, not mobile
		branchName.Visible = not mobile and height >= 410
		help.Position = if mobile then UDim2.new(1, -43, 1, -31) else UDim2.new(1, -103, 0, 16)
		help.Size = if mobile then UDim2.fromOffset(33, 29) else UDim2.fromOffset(40, 40)
		navigation.FillDirection = if compact then Enum.FillDirection.Horizontal else Enum.FillDirection.Vertical
		nav.Position = UDim2.fromOffset(13, if mobile then 8 elseif compact then 65 else 72)
		nav.Size = if compact then UDim2.new(1, -26, 0, 43) else UDim2.fromOffset(if mobile then 128 else 153, 250)
		for i, b in navButtons do
			b.Size = if compact then UDim2.new(0.2, -4, 0, 41) else UDim2.new(1, 0, 0, 43)
			navCaptions[i].TextSize = if width < 440 then 13 else 17
		end
		date.Position = UDim2.new(0, 17, 1, -27)
		date.Size = UDim2.new(1, -34, 0, 18)
		for _, group in layouts do
			local x = width - (if compact then 35 elseif mobile then 175 else 201)
			local inline = x >= group.minimum
			group.list.FillDirection = if inline then Enum.FillDirection.Horizontal else Enum.FillDirection.Vertical
			local count = #group.items
			for _, item in group.items do
				item.Size =
					UDim2.new(if inline then 1 / count else 1, if inline then -GAP * (count - 1) / count else 0, 0, 0)
			end
		end
		placeContent()
		selectPage(selectedGroup, selectedSub, showingHelp)
	end

	local function refresh()
		local day, minutes = OfficeDay.day(), OfficeDay.minutes()
		local schedule = OfficeDay.schedule()
		local phase, running = OfficeDay.phase(), OfficeDay.running()
		date.Text = `DAY {day}   ·   {OfficeDay.weekday(day)}   ·   WEEK {math.ceil(day / 7)}`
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
		officeStatus.Text = if not running
			then "Loading…"
			elseif phase == "open" then "Open"
			elseif phase == "closed" then "Closed"
			else "Morning meeting"
		workforce.Text = tostring(#Players:GetPlayers())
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
