--!strict
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Shared = ReplicatedStorage.Shared
local Ranks = require(Shared.Ranks)
local GameConfig = require(Shared.GameConfig)
local TaskCatalog = require(Shared.TaskCatalog)
local Kit = require(script.Parent.Kit)
local MobileMenu = require(script.Parent.MobileMenu)
local DailyMissions = require(script.Parent.DailyMissions)
local ProfileOverview = require(script.Parent.ProfileOverview)

local C = Kit.Colors
local MINT = Color3.fromHex("9BD9B4")
local RIGHT = Enum.TextXAlignment.Right
local attributes = GameConfig.Attributes
local ProfileView = {}
local TABS = { "Overview", "Statistics", "Achievements", "Titles", "Ladder & Rank", "Career" }
local TAB_NAMES = { "Overview", "Statistics", "Achievements", "Titles", "Ladder", "Career" }
local TAB_ICONS = { "●", "▥", "★", "◆", "≡", "▣" }

local function money(value: number): string
	local formatted = tostring(math.floor(value)):reverse():gsub("(%d%d%d)", "%1,"):reverse():gsub("^,", "")
	return "E$" .. formatted
end

local function heading(parent: Instance, text: string)
	Kit.text(parent, text, 22, {
		LayoutOrder = #parent:GetChildren(),
		Size = UDim2.new(1, -6, 0, 32),
		TextColor3 = C.amber,
		FontFace = Kit.titleFont(),
	})
end

local function note(parent: Instance, text: string)
	Kit.text(parent, text, 15, {
		LayoutOrder = #parent:GetChildren(),
		Size = UDim2.new(1, -14, 0, 22),
		AutomaticSize = Enum.AutomaticSize.Y,
		TextWrapped = true,
		TextColor3 = C.creamDim,
	})
end

local function row(parent: Instance, title: string, value: string, tint: Color3?, height: number?): TextLabel
	local line = ProfileOverview.surface(parent, {
		LayoutOrder = #parent:GetChildren(),
		Size = UDim2.new(1, -6, 0, height or 38),
	}, Color3.fromHex("3C5546"))
	Kit.text(line, title, 17, {
		Position = UDim2.fromOffset(10, 0),
		Size = UDim2.new(0.63, -12, 1, 0),
		TextWrapped = true,
	})
	return Kit.text(line, value, 16, {
		Position = UDim2.fromScale(0.63, 0),
		Size = UDim2.new(0.37, -10, 1, 0),
		TextXAlignment = RIGHT,
		TextTruncate = Enum.TextTruncate.AtEnd,
		TextColor3 = tint or C.creamDim,
	})
end

local function scrollPage(parent: Instance, name: string): ScrollingFrame
	local page = Instance.new("ScrollingFrame")
	page.Name = name .. "Page"
	page.BackgroundTransparency = 1
	page.BorderSizePixel = 0
	page.Size = UDim2.fromScale(1, 1)
	page.CanvasSize = UDim2.new()
	page.AutomaticCanvasSize = Enum.AutomaticSize.Y
	page.ScrollingDirection = Enum.ScrollingDirection.Y
	page.ScrollBarThickness = 6
	page.ScrollBarImageColor3 = C.brass
	page.Selectable = true
	page.Visible = false
	page.Parent = parent
	return page
end

local function stack(parent: Instance): Frame
	local content = Kit.frame(parent, {
		LayoutOrder = #parent:GetChildren(),
		Size = UDim2.new(1, -6, 0, 0),
		AutomaticSize = Enum.AutomaticSize.Y,
	})
	local list = Instance.new("UIListLayout")
	list.SortOrder = Enum.SortOrder.LayoutOrder
	list.Padding = UDim.new(0, 8)
	list.Parent = content
	return content
end

function ProfileView.new(overlay: Frame, player: Player)
	local window = Kit.panel(overlay, "EI_PanelWood", {
		Name = "ProfileWindow",
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.fromScale(0.5, 0.5),
		SelectionGroup = true,
		SelectionBehaviorUp = Enum.SelectionBehavior.Stop,
		SelectionBehaviorDown = Enum.SelectionBehavior.Stop,
		SelectionBehaviorLeft = Enum.SelectionBehavior.Stop,
		SelectionBehaviorRight = Enum.SelectionBehavior.Stop,
		SliceScale = 1,
	})
	local identity = Kit.panel(window, "EI_PanelDark", { Name = "Identity", LayoutOrder = -1 })
	local portrait = Kit.frame(
		identity,
		{ Name = "Portrait", BackgroundColor3 = Color3.fromHex("354239"), BackgroundTransparency = 0 }
	)
	local portraitStroke = Instance.new("UIStroke")
	portraitStroke.Color = C.brass
	portraitStroke.Thickness = 3
	portraitStroke.Parent = portrait
	local portraitCorner = Instance.new("UICorner")
	portraitCorner.CornerRadius = UDim.new(0, 10)
	portraitCorner.Parent = portrait
	local avatar = Instance.new("ImageLabel")
	avatar.Name = "Avatar"
	avatar.BackgroundTransparency = 1
	avatar.Size = UDim2.fromScale(1, 1)
	avatar.Parent = portrait
	portraitCorner:Clone().Parent = avatar
	local avatarMark = Kit.image(portrait, "EI_Emblem", {
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.fromScale(0.5, 0.5),
		Size = UDim2.fromScale(0.67, 0.67),
	})
	task.defer(function()
		local ok, image, ready = pcall(
			Players.GetUserThumbnailAsync,
			Players,
			player.UserId,
			Enum.ThumbnailType.AvatarBust,
			Enum.ThumbnailSize.Size180x180
		)
		if ok and ready then
			avatar.Image = image
			avatarMark.Visible = false
		end
	end)
	local masthead = Kit.frame(window, { Name = "Masthead", Size = UDim2.new(1, 0, 0, 138) })
	local logo = Kit.image(masthead, "EI_Logo", {
		Name = "Logo",
		Position = UDim2.fromOffset(37, 17),
		Size = UDim2.fromOffset(221, 111),
	})
	local mastStripes = Kit.stripes(masthead, { C.stripeOrange, C.stripeRed, C.stripeOrange }, {
		Position = UDim2.fromOffset(269, 19),
		Size = UDim2.fromOffset(90, 104),
	})
	local crt = Kit.image(masthead, "EI_CRT", {
		Name = "CRT",
		Position = UDim2.new(1, -294, 0, 17),
		Size = UDim2.fromOffset(197, 111),
	})
	local windowTitle = Kit.text(masthead, "EMPLOYEE PROFILE", 75, {
		Position = UDim2.new(0.51, 0, 0, 4),
		AnchorPoint = Vector2.new(0.5, 0),
		Size = UDim2.fromOffset(526, 100),
		FontFace = Kit.titleFont(),
		TextXAlignment = Enum.TextXAlignment.Center,
	})
	local subtitle = Kit.text(masthead, "•  PLAYER STATISTICS  •", 24, {
		Position = UDim2.new(0.51, 0, 0, 96),
		AnchorPoint = Vector2.new(0.5, 0),
		Size = UDim2.fromOffset(388, 30),
		TextXAlignment = Enum.TextXAlignment.Center,
		TextColor3 = C.brass,
	})
	local close = Kit.button(window, {
		name = "Close",
		text = "X",
		textSize = 32,
		color = C.red,
		sound = "silent",
		position = UDim2.new(1, -80, 0, 24),
		size = UDim2.fromOffset(56, 58),
	})
	local stripes = Kit.stripes(identity, { C.brass, C.stripeOrange, C.stripeRed }, {
		Position = UDim2.new(1, -115, 0, 14),
		Size = UDim2.fromOffset(91, 62),
	})
	local details = Kit.frame(identity, { Name = "Details" })
	local displayName = Kit.text(details, player.DisplayName, 28, {
		Name = "DisplayName",
		FontFace = Kit.titleFont(),
		TextTruncate = Enum.TextTruncate.AtEnd,
	})
	local handle =
		Kit.text(details, "@" .. player.Name, 15, { TextColor3 = C.creamDim, TextTruncate = Enum.TextTruncate.AtEnd })
	local job =
		Kit.text(details, "", 17, { Name = "JobTitle", TextTruncate = Enum.TextTruncate.AtEnd, TextColor3 = MINT })
	local badge = Kit.panel(details, "EI_PanelWood", { Name = "RankBadge", ImageColor3 = Color3.fromHex("D5A777") })
	local rankLabel = Kit.text(badge, "", 30, {
		Name = "Rank",
		TextColor3 = Color3.fromHex("FFC675"),
		FontFace = Kit.titleFont(),
		Size = UDim2.fromScale(1, 1),
		TextXAlignment = Enum.TextXAlignment.Center,
	})
	local rewardStar = Kit.text(badge, "★", 27, {
		Name = "Star",
		TextColor3 = C.amber,
		Position = UDim2.new(0.5, -25, 1, -23),
		Size = UDim2.fromOffset(50, 31),
		TextXAlignment = Enum.TextXAlignment.Center,
	})
	local laurels = Kit.frame(badge, { Name = "Laurels", Size = UDim2.fromScale(1, 1) })
	for _, side in { -1, 1 } do
		for index = 0, 5 do
			local leaf = Kit.frame(laurels, {
				Name = "Leaf",
				Position = UDim2.new(0.5 + side * 0.37, side * (index - 2) ^ 2, 0, 14 + index * 7),
				Size = UDim2.fromOffset(7, 12),
				Rotation = side * (48 - index * 17),
				BackgroundTransparency = 0,
				BackgroundColor3 = Color3.fromHex("E5B159"),
			})
			local corner = Instance.new("UICorner")
			corner.CornerRadius = UDim.new(1, 0)
			corner.Parent = leaf
		end
	end
	local xpRail = ProfileOverview.surface(details, { Name = "Experience" }, Color3.fromHex("748077"))
	local xpCaption = Kit.text(xpRail, "XP", 17, { Position = UDim2.fromOffset(10, 0), Size = UDim2.new(0, 32, 1, 0) })
	local xpLabel = Kit.text(xpRail, "", 17, { Name = "XP", TextXAlignment = RIGHT })
	local track, fill = ProfileOverview.progress(xpRail, { Name = "Progress" }, true)
	local sidebar = Kit.panel(window, "EI_PanelWood", { Name = "Sidebar", ImageColor3 = Color3.fromHex("D7B8A0") })
	local emblem = Kit.image(sidebar, "EI_Emblem", {
		Name = "Emblem",
		Position = UDim2.new(0.5, 0, 1, -24),
		AnchorPoint = Vector2.new(0.5, 1),
		Size = UDim2.new(0.76, 0, 0, 137),
		ImageColor3 = Color3.fromHex("B5844E"),
		ImageTransparency = 0.32,
	})
	local tabs = Kit.frame(window, { Name = "Tabs" })
	local navLayout = Instance.new("UIGridLayout")
	navLayout.SortOrder = Enum.SortOrder.LayoutOrder
	navLayout.CellPadding = UDim2.fromOffset(6, 7)
	navLayout.Parent = tabs
	local body = Kit.frame(window, { Name = "Pages" })

	local pages: { ScrollingFrame } = {}
	local contents: { Frame } = {}
	local tabButtons: { ImageButton } = {}
	local tabSkins: { ImageLabel } = {}
	local tabLabels: { TextLabel } = {}
	local tabMarkers: { Frame } = {}
	local tabIcons: { TextLabel } = {}
	local selected = 1
	local mobile, compact = false, false
	for i, name in TABS do
		local button, skin, label = Kit.button(tabs, {
			name = TAB_NAMES[i],
			text = name,
			icon = TAB_ICONS[i],
			color = C.tabIdle,
			size = UDim2.new(1, 0, 0, 60),
		})
		assert(label)
		label.FontFace = Kit.titleFont()
		button.LayoutOrder = i
		tabButtons[i], tabSkins[i], tabLabels[i] = button, skin, label
		tabIcons[i] = skin:FindFirstChild("Icon") :: TextLabel
		tabMarkers[i] = Kit.frame(button, {
			Name = "ActiveMarker",
			Position = UDim2.new(0, -4, 0.15, 0),
			Size = UDim2.new(0, 5, 0.7, 0),
			BackgroundColor3 = C.amber,
			BackgroundTransparency = 0,
		})
		pages[i] = scrollPage(body, TAB_NAMES[i])
		contents[i] = stack(pages[i])
		pages[i].NextSelectionUp = button
	end

	local memberSince = if player.AccountAge > 0
		then "≈ " .. DateTime.fromUnixTimestamp(DateTime.now().UnixTimestamp - player.AccountAge * 86400)
			:FormatUniversalTime("ll", "en-us")
		else "—"
	local dashboard = ProfileOverview.new(contents[1], memberSince)
	local career = contents[2]
	local scopeBar = Kit.frame(career, { Size = UDim2.new(1, -6, 0, 44), LayoutOrder = 1 })
	local scopeSkins: { ImageLabel } = {}
	local scopes = { stack(career), stack(career) }
	for i, name in { "All time", "This branch" } do
		local button, skin = Kit.button(scopeBar, {
			name = if i == 1 then "AllTime" else "ThisBranch",
			text = name,
			textSize = 17,
			tab = true,
			color = C.tabIdle,
			position = UDim2.fromScale((i - 1) / 2, 0),
			size = UDim2.new(0.5, -4, 1, 0),
		})
		scopeSkins[i] = skin
		button.NextSelectionUp = tabButtons[2]
		button.Activated:Connect(function()
			for index, scope in scopes do
				scope.Visible = index == i
				scopeSkins[index].ImageColor3 = if index == i then C.green else C.tabIdle
			end
			pages[2].CanvasPosition = Vector2.zero
		end)
	end
	scopes[2].Visible = false
	scopeSkins[1].ImageColor3 = C.green
	local allTime, branch = scopes[1], scopes[2]
	heading(allTime, "EVERY VISIT, ALL TIME")
	local jobs = row(allTime, "Tasks completed", "—", C.amber)
	row(allTime, "Wages earned", "—")
	row(allTime, "Paydays collected", "—")
	row(allTime, "Highest rank reached", "—")
	row(allTime, "Times retired", "—")
	local achievementCount = row(allTime, "Achievements", "—", C.amber)
	row(allTime, "Trophies collected", "—")
	row(allTime, "On your shelf", "—")
	heading(allTime, "DEPARTMENTS")
	local currentDepartment = row(allTime, "On duty now", "—", MINT)
	local departmentsOpen = row(allTime, "Departments open", "—", MINT)
	row(allTime, "Skill tree nodes", "—")
	heading(allTime, "ON THE JOB")
	for _, label in { "Visitors helped", "Phone orders taken", "Tasks after 5 PM", "Coffees enjoyed", "Fires put out" } do
		row(allTime, label, "—")
	end
	heading(branch, "THIS BRANCH")
	for _, label in { "Tasks done here", "Wages earned here", "Revenue brought in", "Branch upgrades purchased" } do
		row(branch, label, "—")
	end
	heading(branch, "TODAY")
	row(branch, "Tasks today", "—")
	row(branch, "Earned today", "—")
	local wallet = row(branch, "Wallet", "—", MINT)
	heading(branch, "DEPARTMENT")
	local branchDepartment = row(branch, "On duty now", "—", MINT)

	local titles = contents[4]
	row(titles, "Equipped title", "—")
	heading(titles, "RETIREMENT")
	for _, title in { "Mentor", "Board Member", "Trustee", "Vice Chair" } do
		row(titles, title, "Coming soon")
	end
	heading(titles, "SEASONAL EVENTS")
	note(titles, "Seasonal titles will appear here.")
	heading(titles, "ACHIEVEMENTS")
	row(titles, "Workaholic", "Coming soon")
	row(titles, "MVP", "Coming soon")

	local achievements = contents[3]
	local earned = row(achievements, "Milestones earned", "—", C.amber)
	local cards: { TextLabel } = {}
	for i, item in DailyMissions.milestones do
		local card = ProfileOverview.surface(achievements, {
			LayoutOrder = #achievements:GetChildren(),
			Size = UDim2.new(1, -6, 0, 65),
		}, Color3.fromHex("657D64"))
		Kit.image(
			card,
			"EI_Emblem",
			{ Position = UDim2.fromOffset(9, 18), Size = UDim2.fromOffset(28, 28), ImageColor3 = C.brass }
		)
		Kit.text(card, item.title, 18, {
			Position = UDim2.fromOffset(45, 5),
			Size = UDim2.new(0.73, -45, 0, 24),
			TextTruncate = Enum.TextTruncate.AtEnd,
		})
		Kit.text(card, item.hint, 15, {
			Position = UDim2.fromOffset(45, 28),
			Size = UDim2.new(1, -55, 0, 33),
			TextColor3 = C.creamDim,
			TextWrapped = true,
		})
		cards[i] = Kit.text(card, "—", 15, {
			Position = UDim2.new(0.73, 0, 0, 5),
			Size = UDim2.new(0.27, -10, 0, 24),
			TextXAlignment = RIGHT,
		})
	end
	heading(achievements, "MORE ACHIEVEMENTS")
	note(achievements, "Additional achievements will appear here when available.")

	local ladder = contents[5]
	local ladderRank = row(ladder, "Your rank", "—", MINT)
	local workByRank: { [number]: { string } } = {}
	for _, work in TaskCatalog.all() do
		local group = workByRank[work.minRank]
		if not group then
			group = {}
			workByRank[work.minRank] = group
		end
		table.insert(group, `{work.name} ({money(work.reward)})`)
	end
	local rankRows: { [number]: TextLabel } = {}
	-- Build ladder rows on first use.
	local function buildLadder()
		if next(rankRows) then
			return
		end
		for rank = Ranks.MIN_RANK, Ranks.MAX_RANK do
			local definition = Ranks.get(rank)
			local entry = stack(ladder)
			rankRows[rank] = row(entry, `Rank {rank} · {definition.title}`, "Locked", nil, 46)
			local department = Ranks.departmentStartingAt(rank)
			if department then
				heading(entry, `{department.name} opens`)
			end
			local work = workByRank[rank]
			if work then
				note(entry, table.concat(work, "  ·  "))
			end
		end
	end

	local retire = contents[6]
	heading(retire, "CAREER")
	local careerAssignment = row(retire, "Current department", "—", MINT)
	local careerLevel = row(retire, "Current rank", "—", C.amber)
	heading(retire, "RETIREMENT REQUIREMENTS")
	local retireRank = row(retire, "Career rank", "—")
	row(retire, "Paydays since last retirement", "—")
	row(retire, "Tasks since last retirement", "—")
	local retireButton = Kit.button(retire, {
		name = "RetireUnavailable",
		text = "Retire · Coming soon",
		textSize = 18,
		color = C.tabIdle,
		textColor = C.creamDim,
		sound = "silent",
		size = UDim2.new(1, -6, 0, 42),
	})
	retireButton.Interactable = false
	retireButton.Selectable = false
	retireButton.LayoutOrder = #retire:GetChildren()
	heading(retire, "STARTS OVER")
	note(retire, "Career rank and XP, assignment, raises and personal upgrades.")
	heading(retire, "YOU KEEP")
	note(retire, "Wallet, wardrobe, desk decorations, trophies and achievements.")

	local function refresh()
		local rankValue = player:GetAttribute(attributes.rank)
		local rank = if typeof(rankValue) == "number" then rankValue else nil
		local departmentValue = player:GetAttribute(attributes.department)
		local department = if typeof(departmentValue) == "string" then Ranks.department(departmentValue) else nil
		local xpValue = player:GetAttribute(attributes.xp)
		local cash = player:GetAttribute(attributes.currency)
		local snapshot = DailyMissions.snapshot(player)
		local shown = if rank
				and department
				and rank >= department.firstRank
			then math.min(rank, department.lastRank)
			else rank
		local progress = if typeof(xpValue) == "number" then xpValue else 0
		local target = if rank then Ranks.xpToNext(rank) else 1
		job.Text = if shown then Ranks.get(shown).title else "Loading career…"
		rankLabel.Text = if rank then `RANK {rank}` else "RANK —"
		xpLabel.Text = if not rank
			then "— XP"
			elseif target == math.huge then "MAX RANK"
			else `{progress} / {target} XP`
		local xpRatio = if target == math.huge then 1 else math.clamp(progress / target, 0, 1)
		fill.Size = UDim2.fromScale(xpRatio, 1)
		fill.Visible = xpRatio > 0
		currentDepartment.Text = if department then department.name else "—"
		branchDepartment.Text = currentDepartment.Text
		careerAssignment.Text = currentDepartment.Text
		departmentsOpen.Text = if rank
			then `{math.ceil(rank / Ranks.RANKS_PER_DEPARTMENT)} / {#Ranks.departments()}`
			else "—"
		wallet.Text = if typeof(cash) == "number" then money(cash) else "—"
		jobs.Text = if snapshot then tostring(snapshot.jobs) else "—"
		retireRank.Text = if rank then tostring(rank) else "—"
		careerLevel.Text = retireRank.Text
		ladderRank.Text = if rank then tostring(rank) else "—"
		for level, label in rankRows do
			label.Text = if not rank
				then "—"
				elseif rank == level then "Current"
				elseif rank > level then "Unlocked"
				else "Locked"
			label.TextColor3 = if rank == level then C.amber elseif rank and rank > level then MINT else C.creamDim
		end
		local completed = 0
		local highlightTitle: string? = nil
		local highlightHint: string? = nil
		for i, milestone in DailyMissions.milestones do
			local value = DailyMissions.milestoneProgress(milestone, if snapshot then snapshot.jobs else nil, rank)
			local passed = value == milestone.target
			cards[i].Text = if value == nil then "—" elseif passed then "Earned" else "In progress"
			cards[i].TextColor3 = if passed then MINT else C.creamDim
			if passed then
				completed += 1
				highlightTitle, highlightHint = milestone.title, milestone.hint
			end
		end
		earned.Text = if snapshot and rank then `{completed} / {#cards}` else "—"
		achievementCount.Text = earned.Text
		local careerRatio = if rank then (rank - Ranks.MIN_RANK + xpRatio) / (Ranks.MAX_RANK - Ranks.MIN_RANK) else nil
		local completedCount = if snapshot and rank then completed else nil
		dashboard.refresh(
			if snapshot then snapshot.jobs else nil,
			rank,
			careerRatio,
			completedCount,
			#cards,
			highlightTitle,
			highlightHint
		)
	end

	local function selectTab(index: number)
		local changed = selected ~= index
		selected = index
		if index == 5 then
			buildLadder()
		end
		identity.Parent = if mobile then contents[selected] else window
		if changed then
			pages[selected].CanvasPosition = Vector2.zero
		end
		for i, page in pages do
			page.Visible = i == index
			tabSkins[i].ImageColor3 = if i == index then C.redBright else C.tabIdle
			tabLabels[i].TextColor3 = if i == index then Color3.fromHex("FFF0D5") else C.cream
			tabMarkers[i].Visible = i == index and not compact
		end
		close.NextSelectionDown = tabButtons[selected]
		refresh()
	end
	for i, button in tabButtons do
		button.Activated:Connect(function()
			selectTab(i)
		end)
	end

	local lastScale = 1
	local resize: (number) -> ()
	local pageLayout = MobileMenu.mount(overlay, window, "EMPLOYEE PROFILE", function()
		resize(lastScale)
	end)
	resize = function(uiScale: number)
		lastScale = uiScale
		local bounds = pageLayout.bounds()
		mobile = pageLayout.isMobile()
		local width = if mobile then bounds.X else math.max(1, math.min(bounds.X - 28, 1370 * uiScale))
		local height = if mobile then bounds.Y else math.max(1, math.min(bounds.Y - 30, 908 * uiScale))
		compact = width < 520
		local cardHeight = if mobile then 118 elseif height < 610 then 132 else 181
		local shellTop = if mobile then 9 elseif height < 610 then 91 else 148
		local photoSize = cardHeight - (if mobile then 24 else 36)
		local sidebarWidth = if mobile then math.clamp(width * 0.19, 105, 176) else math.clamp(width * 0.195, 139, 267)
		local panelX = if compact then 14 else sidebarWidth + (if mobile then 23 else 38)
		local right = if mobile then 16 else 27
		local pageY = shellTop + (if compact then 82 else 0)
		local shortCard = mobile or cardHeight < 150
		local showMastheadArt = not mobile and width >= 1130 and shellTop >= 148
		window.Size = UDim2.fromOffset(width, height)
		masthead.Visible, close.Visible = not mobile, not mobile
		logo.Visible, mastStripes.Visible, crt.Visible = showMastheadArt, showMastheadArt, showMastheadArt
		windowTitle.TextSize = if shellTop < 148 then 49 else 75
		windowTitle.Size = UDim2.fromOffset(math.min(width - 80, 540), if shellTop < 148 then 61 else 96)
		subtitle.Position = UDim2.new(0.51, 0, 0, if shellTop < 148 then 55 else 94)
		windowTitle.TextTruncate = Enum.TextTruncate.AtEnd
		subtitle.Visible = width >= 485
		identity.Parent = if mobile then contents[selected] else window
		identity.Position = UDim2.fromOffset(if mobile then 0 else panelX, if mobile then 0 else pageY)
		identity.Size = UDim2.new(1, if mobile then -5 else -panelX - right, 0, cardHeight)
		portrait.Position = UDim2.fromOffset(if mobile then 12 else 23, if mobile then 12 else 18)
		portrait.Size = UDim2.fromOffset(photoSize, photoSize)
		local showStripes = not shortCard and width >= 1100
		stripes.Visible = showStripes
		local detailX = photoSize + (if mobile then 23 else 42)
		details.Position = UDim2.fromOffset(detailX, if shortCard then 8 else 16)
		details.Size = UDim2.new(1, -detailX - (if mobile then 13 else 24), 1, if mobile then -18 else -33)
		local badgeWidth = if compact then 68 elseif shortCard then 104 else 231
		local badgeOffset = if showStripes then 116 else 0
		local identityText = -badgeWidth - badgeOffset - 6
		displayName.TextSize = if shortCard then 29 else 51
		displayName.Size = UDim2.new(1, identityText, 0, if shortCard then 29 else 52)
		handle.Position = UDim2.fromOffset(0, if shortCard then 29 else 51)
		handle.Size = UDim2.new(1, identityText, 0, if shortCard then 20 else 26)
		handle.TextSize = if shortCard then 16 else 25
		job.Position = UDim2.fromOffset(0, if shortCard then 50 else 81)
		job.Size = UDim2.new(1, identityText, 0, if shortCard then 21 else 34)
		job.TextSize = if shortCard then 19 else 30
		badge.Position = UDim2.new(1, -badgeWidth - badgeOffset, 0, if shortCard then 8 else 16)
		badge.Size = UDim2.fromOffset(badgeWidth, if shortCard then 41 else 77)
		rankLabel.TextSize = if compact then 17 elseif shortCard then 23 else 41
		rewardStar.Visible, laurels.Visible = not shortCard, not shortCard
		xpRail.Position = UDim2.new(0, 0, 1, if shortCard then -24 else -34)
		xpRail.Size = UDim2.new(1, 0, 0, if shortCard then 24 else 34)
		xpCaption.TextSize = if shortCard then 14 else 20
		xpLabel.TextSize = if shortCard then 14 else 19
		xpLabel.Position = UDim2.new(1, -111, 0, 0)
		xpLabel.Size = UDim2.new(0, 104, 1, 0)
		track.Position = UDim2.new(0, 37, 0, if shortCard then 5 else 6)
		track.Size = UDim2.new(1, -153, 1, if shortCard then -10 else -12)

		sidebar.Visible = not compact
		sidebar.Position = UDim2.fromOffset(if mobile then 8 else 24, shellTop)
		sidebar.Size = UDim2.new(0, sidebarWidth, 1, -shellTop - 23)
		emblem.Visible = not mobile and height - shellTop >= 625
		local rowHeight = if compact then 32 else math.clamp(math.floor((height - shellTop - 68) / #TABS), 27, 74)
		navLayout.FillDirectionMaxCells = if compact then 3 else 1
		navLayout.CellSize =
			UDim2.fromOffset(if compact then math.floor((width - 42) / 3) else sidebarWidth - 20, rowHeight)
		tabs.Position =
			UDim2.fromOffset(if compact then 14 elseif mobile then 18 else 34, shellTop + (if compact then 0 else 17))
		tabs.Size = UDim2.fromOffset(
			if compact then width - 28 else sidebarWidth - 18,
			if compact then 74 else #TABS * (rowHeight + 7)
		)
		for i, label in tabLabels do
			local showIcon = not mobile and not compact and sidebarWidth >= 175
			tabIcons[i].Visible = showIcon
			label.Position = UDim2.fromOffset(if showIcon then 62 else 0, 0)
			label.Size = UDim2.new(1, if showIcon then -68 else 0, 1, 0)
			label.TextXAlignment = if showIcon then Enum.TextXAlignment.Left else Enum.TextXAlignment.Center
			label.TextSize = if compact then 17 elseif mobile then 19 else 30
			tabMarkers[i].Visible = i == selected and not compact
			local button = tabButtons[i]
			button.NextSelectionUp = (if compact then tabButtons[i - 3] else tabButtons[i - 1]) or close
			button.NextSelectionDown = (if compact then tabButtons[i + 3] else tabButtons[i + 1]) or pages[i]
			button.NextSelectionRight = if compact then tabButtons[i + 1] or pages[i] else pages[i]
			button.NextSelectionLeft = if compact then tabButtons[i - 1] or button else button
		end
		local contentTop = if mobile then pageY + 5 else pageY + cardHeight + 13
		body.Position = UDim2.fromOffset(panelX, contentTop)
		body.Size = UDim2.new(1, -panelX - right, 1, -contentTop - (if mobile then 12 else 26))
		dashboard.resize(width - panelX - right - 6)
	end
	selectTab(1)
	return {
		window = window,
		close = close,
		back = pageLayout.back,
		firstTab = tabButtons[1],
		refresh = refresh,
		resize = resize,
		selectTab = selectTab,
	}
end

return ProfileView
