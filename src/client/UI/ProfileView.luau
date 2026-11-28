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

local C = Kit.Colors
local MINT = Color3.fromHex("9BD9B4")
local RIGHT = Enum.TextXAlignment.Right
local attributes = GameConfig.Attributes
local ProfileView = {}

local function money(value: number): string
	local formatted = tostring(math.floor(value)):reverse():gsub("(%d%d%d)", "%1,"):reverse():gsub("^,", "")
	return "E$" .. formatted
end

local function heading(parent: Instance, text: string)
	Kit.text(parent, text, 15, {
		LayoutOrder = #parent:GetChildren(),
		Size = UDim2.new(1, -6, 0, 26),
		TextColor3 = C.amber,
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
	local line = Kit.frame(parent, {
		LayoutOrder = #parent:GetChildren(),
		Size = UDim2.new(1, -6, 0, height or 38),
		BackgroundColor3 = C.track,
		BackgroundTransparency = 0.25,
	})
	Kit.text(line, title, 16, {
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
	page.Size = UDim2.new(1, -32, 1, -24)
	page.Position = UDim2.fromOffset(16, 12)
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
		Size = UDim2.new(1, -5, 0, 0),
		AutomaticSize = Enum.AutomaticSize.Y,
	})
	local list = Instance.new("UIListLayout")
	list.SortOrder = Enum.SortOrder.LayoutOrder
	list.Padding = UDim.new(0, 4)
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
	})
	local identity = Kit.panel(window, "EI_PanelDark", { Name = "Identity", Position = UDim2.fromOffset(15, 57) })
	local portrait = Kit.frame(
		identity,
		{ Name = "Portrait", BackgroundColor3 = Color3.fromHex("354239"), BackgroundTransparency = 0 }
	)
	local portraitStroke = Instance.new("UIStroke")
	portraitStroke.Color = C.brass
	portraitStroke.Thickness = 1
	portraitStroke.Parent = portrait
	local avatar = Instance.new("ImageLabel")
	avatar.Name = "Avatar"
	avatar.BackgroundTransparency = 1
	avatar.Size = UDim2.fromScale(1, 1)
	avatar.Parent = portrait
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
	local windowTitle = Kit.text(window, "EMPLOYEE PROFILE", 28, {
		Position = UDim2.fromOffset(20, 10),
		Size = UDim2.new(1, -78, 0, 40),
		FontFace = Kit.titleFont(),
	})
	local close = Kit.button(window, {
		name = "Close",
		text = "X",
		textSize = 21,
		color = C.red,
		sound = "silent",
		position = UDim2.new(1, -55, 0, 10),
		size = UDim2.fromOffset(40, 40),
	})
	local stripes = Kit.stripes(identity, { C.brass, C.stripeOrange, C.stripeRed }, {
		Position = UDim2.new(1, -119, 0, 2),
		Size = UDim2.fromOffset(88, 35),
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
	local rankLabel = Kit.text(details, "", 17, { Name = "Rank", TextColor3 = C.amber })
	local xpLabel = Kit.text(details, "", 15, { Name = "XP", TextXAlignment = RIGHT })
	local track = Kit.frame(details, { BackgroundColor3 = C.track, BackgroundTransparency = 0 })
	local fill = Kit.frame(track, { BackgroundColor3 = MINT, BackgroundTransparency = 0 })
	local tabs = Kit.frame(window, { Name = "Tabs" })
	local body = Kit.panel(window, "EI_PanelDark", { Name = "Pages" })

	local pages: { ScrollingFrame } = {}
	local tabButtons: { ImageButton } = {}
	local tabSkins: { ImageLabel } = {}
	local tabLabels: { TextLabel } = {}
	local selected = 1
	local tabStart = 0
	local tabWidths = { 0.18, 0.17, 0.29, 0.18, 0.18 }
	for i, name in { "Career", "Titles", "Achievements", "Ladder", "Retire" } do
		local width = tabWidths[i]
		local button, skin, label = Kit.button(tabs, {
			name = name,
			text = name,
			color = C.tabIdle,
			tab = true,
			size = UDim2.new(width, -4, 1, 0),
			position = UDim2.fromScale(tabStart, 0),
		})
		tabStart += width
		assert(label)
		tabButtons[i], tabSkins[i], tabLabels[i] = button, skin, label
		pages[i] = scrollPage(body, name)
		button.NextSelectionUp = close
		button.NextSelectionDown = pages[i]
		pages[i].NextSelectionUp = button
		if i > 1 then
			tabButtons[i - 1].NextSelectionRight = button
			button.NextSelectionLeft = tabButtons[i - 1]
		end
	end

	local career = stack(pages[1])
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
		button.NextSelectionUp = tabButtons[1]
		button.Activated:Connect(function()
			for index, scope in scopes do
				scope.Visible = index == i
				scopeSkins[index].ImageColor3 = if index == i then C.green else C.tabIdle
			end
			pages[1].CanvasPosition = Vector2.zero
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

	local titles = stack(pages[2])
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

	local achievements = stack(pages[3])
	local earned = row(achievements, "Milestones earned", "—", C.amber)
	local cards: { TextLabel } = {}
	for i, item in DailyMissions.milestones do
		local card = Kit.frame(achievements, {
			LayoutOrder = #achievements:GetChildren(),
			Size = UDim2.new(1, -6, 0, 65),
			BackgroundTransparency = 0.22,
			BackgroundColor3 = C.track,
		})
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

	local ladder = stack(pages[4])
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
	-- Les entrées de l'échelle sont construites à sa première ouverture.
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

	local retire = stack(pages[5])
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
		fill.Size = UDim2.fromScale(if target == math.huge then 1 else math.clamp(progress / target, 0, 1), 1)
		currentDepartment.Text = if department then department.name else "—"
		branchDepartment.Text = currentDepartment.Text
		departmentsOpen.Text = if rank
			then `{math.ceil(rank / Ranks.RANKS_PER_DEPARTMENT)} / {#Ranks.departments()}`
			else "—"
		wallet.Text = if typeof(cash) == "number" then money(cash) else "—"
		jobs.Text = if snapshot then tostring(snapshot.jobs) else "—"
		retireRank.Text = if rank then tostring(rank) else "—"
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
		for i, milestone in DailyMissions.milestones do
			local value = DailyMissions.milestoneProgress(milestone, if snapshot then snapshot.jobs else nil, rank)
			local passed = value == milestone.target
			cards[i].Text = if value == nil then "—" elseif passed then "Earned" else "In progress"
			cards[i].TextColor3 = if passed then MINT else C.creamDim
			if passed then
				completed += 1
			end
		end
		earned.Text = if snapshot and rank then `{completed} / {#cards}` else "—"
		achievementCount.Text = earned.Text
	end

	local function selectTab(index: number)
		selected = index
		if index == 4 then
			buildLadder()
		end
		for i, page in pages do
			page.Visible = i == index
			tabSkins[i].ImageColor3 = if i == index then C.green else C.tabIdle
			tabLabels[i].TextColor3 = if i == index then C.amber else C.cream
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
		local mobile = pageLayout.isMobile()
		local width = if mobile then bounds.X else math.max(1, math.min(bounds.X - 28, 890 * uiScale))
		local height = if mobile then bounds.Y else math.max(1, math.min(bounds.Y - 30, 710 * uiScale))
		local short = height < 440
		local wide = width >= 560
		local cardHeight = if short then 79 elseif wide then 137 else 110
		local photoSize = cardHeight - 20
		local tabY = (if mobile then 15 else 65) + cardHeight
		window.Size = UDim2.fromOffset(width, height)
		windowTitle.Visible, close.Visible = not mobile, not mobile
		identity.Position = UDim2.fromOffset(15, if mobile then 7 else 57)
		identity.Size = UDim2.new(1, -30, 0, cardHeight)
		portrait.Position = UDim2.fromOffset(13, 10)
		portrait.Size = UDim2.fromOffset(photoSize, photoSize)
		stripes.Visible = wide and not short
		details.Position = UDim2.fromOffset(photoSize + 26, if short then 8 else 12)
		details.Size = UDim2.new(1, -photoSize - 42, 1, -18)
		displayName.TextSize = if short or not wide then 22 else 30
		displayName.Size = UDim2.new(1, if wide and not short then -90 else 0, 0, if short then 22 else 32)
		handle.Visible = not short
		handle.Position = UDim2.fromOffset(0, if wide then 34 else 27)
		handle.Size = UDim2.new(1, 0, 0, 18)
		job.Position = UDim2.fromOffset(0, if short then 20 elseif wide then 54 else 44)
		job.Size = UDim2.new(1, 0, 0, 19)
		rankLabel.Position = UDim2.new(0, 0, 1, -22)
		rankLabel.Size = UDim2.new(0.45, 0, 0, 16)
		xpLabel.Position = UDim2.new(0.45, 0, 1, -22)
		xpLabel.Size = UDim2.new(0.55, 0, 0, 16)
		track.Position = UDim2.new(0, 0, 1, -3)
		track.Size = UDim2.new(1, 0, 0, 6)
		tabs.Position = UDim2.fromOffset(15, tabY)
		tabs.Size = UDim2.new(1, -26, 0, 42)
		for _, label in tabLabels do
			label.TextSize = if wide then 19 elseif width < 410 then 13 else 16
		end
		body.Position = UDim2.fromOffset(15, tabY + 49)
		body.Size = UDim2.new(1, -30, 1, -tabY - 62)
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
