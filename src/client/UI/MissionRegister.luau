--!strict
-- Fenêtre « Missions » (Daily, Weekly, Achievements), au style cuivre et bois de la
-- maquette : en-tête logo / bandes / titre / écran CRT / fermeture, onglets à
-- icône, bandeau de progression doré, cartes vertes avec pastille, titre en
-- capitales, récompense dorée en italique et barre de statut à droite.
-- Dessinée sur une taille de référence (DESIGN) mise à l'échelle par UIScale.
-- Les données viennent de DailyMissions / WorkJournal ; « Track » demande au
-- serveur (OfficeMail) une affectation correspondante.
local GuiService = game:GetService("GuiService")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")

local Kit = require(script.Parent.Kit)
local CopperKit = require(script.Parent.CopperKit)
local MobileMenu = require(script.Parent.MobileMenu)
local DailyMissions = require(script.Parent.DailyMissions)
local Shared = ReplicatedStorage.Shared
local Journal = require(Shared.WorkJournal)
local OfficeDay = require(Shared.OfficeDay)
local Remotes = require(Shared.Remotes)
local TaskCatalog = require(Shared.TaskCatalog)
local C = Kit.Colors
local K = CopperKit.Colors
local player = Players.LocalPlayer

local DESIGN = Vector2.new(960, 720)
local HEADER = 104 -- hauteur de l'en-tête (masqué sur mobile)
local CARD_H = 112
local MINT = Color3.fromRGB(126, 228, 176)
local GOLD = Color3.fromRGB(255, 200, 70)
local RED = Color3.fromHex("FFAD92")
local CREAM = Color3.fromRGB(240, 226, 192)
local TITLE = Kit.titleFont()
local LABEL = Kit.labelFont()
local ITALIC = Font.new(Font.fromEnum(Enum.Font.RobotoCondensed).Family, Enum.FontWeight.Bold, Enum.FontStyle.Italic)

type Entry = { objective: Journal.Objective, progress: number }
local MissionRegister = {}

local function timeLeft(seconds: number): string
	local left = math.max(0, math.ceil(seconds / 60))
	local days, hours, minutes = left // 1440, (left // 60) % 24, left % 60
	if days > 0 then
		return `{days}d {hours}h`
	end
	if hours > 0 then
		return `{hours}h {minutes}m`
	end
	return `{minutes}m`
end

local function setEnabled(button: GuiButton, enabled: boolean)
	button.Interactable = enabled
	button.Selectable = enabled
end

local function text(
	parent: Instance,
	value: string,
	size: number,
	position: Vector2,
	width: number,
	height: number,
	font: Font?,
	color: Color3?,
	align: Enum.TextXAlignment?
): TextLabel
	local label = CopperKit.label(parent, value, size, position, width, height, font or TITLE, 8, align)
	label.TextColor3 = color or CREAM
	return label
end

-- Barre arrondie dans un rail sombre ; renvoie (rail, remplissage).
local function bar(parent: Instance, position: Vector2, size: Vector2): (Frame, Frame)
	local rail = CopperKit.round(parent, "Rail", position, size, Color3.fromRGB(16, 26, 20), size.Y / 2, 6)
	CopperKit.stroke(rail, Color3.fromRGB(8, 12, 10), 1, 0.2)
	local fill = CopperKit.round(rail, "Fill", Vector2.zero, Vector2.new(0, size.Y), GOLD, size.Y / 2, 7)
	return rail, fill
end

local function calendarIcon(parent: Instance, position: Vector2, color: Color3)
	local icon = Kit.frame(parent, {
		Name = "CalendarIcon",
		Position = UDim2.fromOffset(position.X, position.Y),
		Size = UDim2.fromOffset(30, 28),
		ZIndex = 8,
	})
	local body = CopperKit.round(icon, "Body", Vector2.new(0, 4), Vector2.new(30, 24), color, 4, 8)
	CopperKit.round(body, "Paper", Vector2.new(3, 8), Vector2.new(24, 13), Color3.fromRGB(40, 44, 40), 2, 9)
	for _, x in { 7, 20 } do
		CopperKit.round(icon, "Ring", Vector2.new(x, 0), Vector2.new(3, 8), color, 1, 10)
	end
	for row = 0, 1 do
		for column = 0, 3 do
			CopperKit.plain(body, "Day", Vector2.new(5 + column * 5.5, 10 + row * 5), Vector2.new(3.5, 3), color, 10)
		end
	end
end

local function trophyIcon(parent: Instance, position: Vector2, color: Color3)
	local icon = Kit.frame(parent, {
		Name = "TrophyIcon",
		Position = UDim2.fromOffset(position.X, position.Y),
		Size = UDim2.fromOffset(34, 32),
		ZIndex = 8,
	})
	local cup = CopperKit.round(icon, "Cup", Vector2.new(7, 0), Vector2.new(20, 16), color, 8, 9)
	cup.Size = UDim2.fromOffset(20, 17)
	for _, x in { 0, 26 } do
		local handle = CopperKit.round(icon, "Handle", Vector2.new(x, 2), Vector2.new(8, 10), Color3.new(), 5, 8)
		handle.BackgroundTransparency = 1
		CopperKit.stroke(handle, color, 2.5)
	end
	CopperKit.plain(icon, "Stem", Vector2.new(15, 16), Vector2.new(4, 7), color, 9)
	CopperKit.round(icon, "Base", Vector2.new(9, 23), Vector2.new(16, 6), color, 2, 9)
end

-- Pastille de gauche : coche (terminé), anneau (en cours) ou étoile (succès).
local function badge(parent: Instance, position: Vector2): (Frame, UIStroke, TextLabel)
	local ring = CopperKit.round(parent, "Badge", position, Vector2.new(60, 60), Color3.fromRGB(20, 60, 44), 30, 7)
	local stroke = CopperKit.stroke(ring, MINT, 3)
	local mark = text(
		ring,
		"",
		34,
		Vector2.new(0, -1),
		60,
		60,
		Font.fromEnum(Enum.Font.GothamBold),
		MINT,
		Enum.TextXAlignment.Center
	)
	mark.Name = "Mark"
	return ring, stroke, mark
end

local function card(parent: Instance, index: number, width: number, trackMission: (number) -> ())
	local holder =
		Kit.frame(parent, { Name = "Entry" .. index, LayoutOrder = index, Size = UDim2.fromOffset(width, CARD_H + 6) })
	local inner = CopperKit.cell(holder, "Card", Vector2.new(0, 0), Vector2.new(width, CARD_H), K.white, 12)
	CopperKit.gradient(inner, K.greenTop, K.greenBottom)
	CopperKit.stripes(inner, Vector2.new(width - 400, 0), CARD_H - 6, 5)
	local ring, ringStroke, mark = badge(inner, Vector2.new(26, (CARD_H - 6) / 2 - 30))
	local divider = CopperKit.plain(inner, "Divider", Vector2.new(112, 16), Vector2.new(2, CARD_H - 38), K.cream, 6)
	divider.BackgroundTransparency = 0.6
	local title = text(inner, "", 30, Vector2.new(130, 6), width - 540, 36, TITLE, CREAM, Enum.TextXAlignment.Left)
	title.Name = "Title"
	title.TextTruncate = Enum.TextTruncate.AtEnd
	local hint = text(inner, "", 21, Vector2.new(131, 40), width - 540, 26, LABEL, CREAM, Enum.TextXAlignment.Left)
	hint.Name = "Hint"
	hint.TextTruncate = Enum.TextTruncate.AtEnd
	local reward = text(inner, "", 21, Vector2.new(131, 68), width - 540, 26, ITALIC, GOLD, Enum.TextXAlignment.Left)
	reward.Name = "Reward"
	local status = text(inner, "", 28, Vector2.new(width - 310, 8), 286, 32, TITLE, MINT, Enum.TextXAlignment.Right)
	status.Name = "Status"
	local rail, fill = bar(inner, Vector2.new(width - 276, 48), Vector2.new(252, 14))
	local action, actionSkin, actionText = Kit.button(inner, {
		name = "Track",
		text = "Track",
		color = C.tealHeader,
		textSize = 18,
		size = UDim2.fromOffset(110, 34),
		position = UDim2.fromOffset(width - 134, 66),
	})
	action.ZIndex = 9
	assert(actionText)
	action.Activated:Connect(function()
		trackMission(index)
	end)
	local _ = rail

	local function update(name: string, description: string, value: number, goal: number, pay: number?, busy: boolean)
		local isMilestone = pay == nil
		local complete = value >= goal
		title.Text = string.upper(name)
		hint.Text = description
		reward.Text = if pay then (if complete then `E${pay} paid automatically` else `Reward · E${pay}`) else ""
		reward.Visible = not isMilestone
		status.Text = if complete then (if isMilestone then "Earned" else "Paid") else `{value} / {goal}`
		status.TextColor3 = if complete then MINT else CREAM
		mark.Text = if isMilestone then "★" elseif complete then "✓" else ""
		mark.TextColor3 = if isMilestone and not complete
			then Color3.fromRGB(170, 150, 100)
			elseif isMilestone then GOLD
			else MINT
		ringStroke.Color = if complete then (if isMilestone then GOLD else MINT) else Color3.fromRGB(120, 150, 130)
		ring.BackgroundColor3 = if complete then Color3.fromRGB(20, 70, 50) else Color3.fromRGB(16, 40, 30)
		fill.Size = UDim2.new(math.clamp(value / goal, 0, 1), 0, 1, 0)
		fill.BackgroundColor3 = if complete then MINT else GOLD
		local showAction = not isMilestone and not complete
		action.Visible = showAction
		actionSkin.ImageColor3 = if busy then C.tabIdle else C.tealHeader
		actionText.Text = if busy then "Checking…" else "Track"
		setEnabled(action, showAction and not busy)
	end
	return { panel = holder, action = action, update = update }
end

function MissionRegister.new(overlay: Frame, onTracked: () -> ())
	local window = Kit.frame(overlay, {
		Name = "MissionsWindow",
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.fromScale(0.5, 0.5),
		Size = UDim2.fromOffset(DESIGN.X, DESIGN.Y),
		SelectionGroup = true,
		SelectionBehaviorUp = Enum.SelectionBehavior.Stop,
		SelectionBehaviorDown = Enum.SelectionBehavior.Stop,
		SelectionBehaviorLeft = Enum.SelectionBehavior.Stop,
		SelectionBehaviorRight = Enum.SelectionBehavior.Stop,
	})
	local scale = Instance.new("UIScale")
	scale.Parent = window
	-- (Kit.menuBackdrop ajoute le bouclier d'entrée de la fenêtre, ZIndex 0)
	local frameHolder = Kit.frame(window, { Name = "Board", Size = UDim2.fromScale(1, 1), ZIndex = 1 })

	-- En-tête : logo, bandes, titre, bandes discrètes, écran CRT, fermeture.
	local header = Kit.frame(window, { Name = "Header", Size = UDim2.fromOffset(DESIGN.X, HEADER), ZIndex = 5 })
	Kit.image(
		header,
		"EI_Logo",
		{ Name = "Logo", Position = UDim2.fromOffset(36, 14), Size = UDim2.fromOffset(178, 84), ZIndex = 6 }
	)
	Kit.stripes(header, { C.stripeOrange, C.stripeRed, C.stripeOrange }, {
		Name = "Stripes",
		Position = UDim2.fromOffset(222, 22),
		Size = UDim2.fromOffset(74, 66),
		ZIndex = 6,
	})
	local bar1 = CopperKit.plain(header, "Divider", Vector2.new(310, 30), Vector2.new(3, 48), K.cream, 6)
	bar1.BackgroundTransparency = 0.3
	local heading = text(
		header,
		"MISSIONS",
		62,
		Vector2.new(328, 14),
		330,
		80,
		TITLE,
		Color3.fromHex("EBD9B8"),
		Enum.TextXAlignment.Left
	)
	heading.Name = "Title"
	Kit.stripes(header, { Color3.fromHex("6B5A4E"), Color3.fromHex("6B5A4E"), Color3.fromHex("6B5A4E") }, {
		Name = "Deco",
		Position = UDim2.fromOffset(660, 34),
		Size = UDim2.fromOffset(70, 44),
		ZIndex = 6,
	})
	Kit.image(
		header,
		"EI_CRT",
		{ Name = "CRT", Position = UDim2.fromOffset(726, 14), Size = UDim2.fromOffset(122, 84), ZIndex = 6 }
	)
	local close = Kit.button(header, {
		name = "Close",
		text = "X",
		textSize = 34,
		color = C.red,
		sound = "silent",
		position = UDim2.fromOffset(866, 26),
		size = UDim2.fromOffset(60, 58),
	})
	close.ZIndex = 7

	-- Corps : panneau intérieur, onglets, bandeau, liste.
	local body = Kit.frame(window, {
		Name = "Body",
		Position = UDim2.fromOffset(0, HEADER),
		Size = UDim2.fromOffset(DESIGN.X, DESIGN.Y - HEADER),
		ZIndex = 2,
	})
	local innerSize = Vector2.new(DESIGN.X - 60, DESIGN.Y - HEADER - 34)
	local innerRim = CopperKit.octagon(
		body,
		"InnerRim",
		Vector2.new(30, 4),
		innerSize,
		14,
		K.copper,
		3,
		{ K.copperLight, K.copperDark }
	)
	innerRim.ZIndex = 1 -- sous les onglets, le bandeau et la liste (ZIndex 3+)
	CopperKit.octagon(
		innerRim,
		"InnerWood",
		Vector2.new(4, 4),
		innerSize - Vector2.new(8, 8),
		12,
		K.wood,
		4,
		{ Color3.fromRGB(60, 24, 16), K.woodDark }
	)
	Kit.stripes(body, { Color3.fromHex("6B5A4E"), Color3.fromHex("6B5A4E"), Color3.fromHex("6B5A4E") }, {
		Name = "CornerDeco",
		AnchorPoint = Vector2.new(1, 1),
		Position = UDim2.new(0, DESIGN.X - 48, 0, innerSize.Y - 6),
		Size = UDim2.fromOffset(80, 40),
		ZIndex = 5,
	})

	-- Onglets
	local TAB_Y, TAB_H = 24, 58
	local tabW = (innerSize.X - 40 - 2 * 14) / 3
	type Tab = { button: TextButton, fill: Frame, outer: Frame, caption: TextLabel, stripes: Frame }
	local tabs: { Tab } = {}
	local buttons: { TextButton } = {}
	for i, label in { "Daily", "Weekly", "Achievements" } do
		local x = 50 + (i - 1) * (tabW + 14)
		local fill = CopperKit.cell(body, "Tab_" .. label, Vector2.new(x, TAB_Y), Vector2.new(tabW, TAB_H), K.white, 14)
		local outer = fill.Parent :: Frame
		local stripes = Kit.frame(fill, { Name = "TabStripes", Size = UDim2.fromScale(1, 1) })
		CopperKit.stripes(stripes, Vector2.new(tabW - 86, 0), TAB_H - 6, 6)
		local iconColor = CREAM
		if i == 3 then
			trophyIcon(fill, Vector2.new(tabW / 2 - 130, (TAB_H - 6) / 2 - 16), iconColor)
		else
			calendarIcon(fill, Vector2.new(tabW / 2 - (if i == 1 then 76 else 84), (TAB_H - 6) / 2 - 14), iconColor)
		end
		local caption = text(
			fill,
			label,
			32,
			Vector2.new(if i == 3 then tabW / 2 - 86 else tabW / 2 - 36, 0),
			if i == 3 then 220 else 140,
			TAB_H - 6,
			TITLE,
			CREAM,
			Enum.TextXAlignment.Left
		)
		local button = Instance.new("TextButton")
		button.Name = label
		button.Text = ""
		button.BackgroundTransparency = 1
		button.AutoButtonColor = false
		button.Size = UDim2.fromScale(1, 1)
		button.ZIndex = 12
		button.Parent = outer
		tabs[i] = { button = button, fill = fill, outer = outer, caption = caption, stripes = stripes }
		buttons[i] = button
	end

	-- Bandeau : progression du jour / de la semaine / des succès
	local SUM_Y, SUM_H = TAB_Y + TAB_H + 14, 86
	local summary =
		CopperKit.cell(body, "Summary", Vector2.new(50, SUM_Y), Vector2.new(innerSize.X - 40, SUM_H), K.white, 14)
	CopperKit.gradient(summary, Color3.fromRGB(28, 62, 46), Color3.fromRGB(16, 40, 30))
	local sumW = innerSize.X - 46
	local count = text(summary, "", 30, Vector2.new(22, 6), sumW / 2, 38, TITLE, CREAM, Enum.TextXAlignment.Left)
	count.Name = "Completion"
	local reset =
		text(summary, "", 28, Vector2.new(sumW / 2, 6), sumW / 2 - 22, 38, TITLE, CREAM, Enum.TextXAlignment.Right)
	reset.Name = "Reset"
	local _, totalFill = bar(summary, Vector2.new(22, 50), Vector2.new(sumW - 44, 18))
	totalFill.BackgroundColor3 = Color3.new(1, 1, 1) -- teinte portée par le dégradé
	local shine = Instance.new("UIGradient")
	shine.Rotation = 90
	shine.Color = ColorSequence.new(Color3.fromRGB(255, 220, 110), Color3.fromRGB(230, 150, 30))
	shine.Parent = totalFill

	local LIST_Y = SUM_Y + SUM_H + 12
	local notice =
		text(body, "", 20, Vector2.new(56, LIST_Y - 4), innerSize.X - 52, 26, LABEL, RED, Enum.TextXAlignment.Left)
	notice.Name = "TrackingStatus"
	notice.TextWrapped = true
	notice.Visible = false

	local listW = innerSize.X - 40
	local scroll = Instance.new("ScrollingFrame")
	scroll.Name = "Objectives"
	scroll.BackgroundTransparency = 1
	scroll.BorderSizePixel = 0
	scroll.ScrollBarThickness = 6
	scroll.ScrollBarImageColor3 = K.copper
	scroll.AutomaticCanvasSize = Enum.AutomaticSize.Y
	scroll.CanvasSize = UDim2.new()
	scroll.ScrollingDirection = Enum.ScrollingDirection.Y
	scroll.Selectable = true
	scroll.ZIndex = 5
	scroll.Parent = body
	local list = Instance.new("UIListLayout")
	list.SortOrder = Enum.SortOrder.LayoutOrder
	list.Padding = UDim.new(0, 8)
	list.Parent = scroll

	local cards = {}
	local selected, version = 1, 0
	local boundary = math.huge
	local rows: { Entry } = {}
	local period: Journal.Period? = nil
	local busy: number? = nil
	local refresh: () -> ()
	local mobileLayout = false

	local function showNotice(message: string)
		notice.Text = message
		notice.Visible = message ~= ""
		local y = if notice.Visible then LIST_Y + 26 else LIST_Y
		local bottom = innerSize.Y - 14
		scroll.Position = UDim2.fromOffset(50, y)
		scroll.Size = UDim2.fromOffset(listW + 8, bottom - y)
	end

	local function track(index: number)
		local row = rows[index]
		if busy or not row or row.progress >= row.objective.target then
			return
		end
		if not OfficeDay.isOpen() then
			showNotice("Assignments reopen when the office opens.")
			return
		end
		local token, expiry = version, boundary
		local objective = row.objective
		busy = index
		showNotice("")
		refresh()
		task.spawn(function()
			local remote = Remotes.func("OfficeMail")
			local ok, available = pcall(remote.InvokeServer, remote)
			local function current(): boolean
				local currentRow = rows[index]
				return overlay.Visible
					and version == token
					and workspace:GetServerTimeNow() < expiry
					and currentRow ~= nil
					and currentRow.objective == objective
					and currentRow.progress < objective.target
			end
			local candidate: string? = nil
			if ok and typeof(available) == "table" then
				for _, id in available do
					local work = if typeof(id) == "string" then TaskCatalog.get(id) else nil
					if work then
						local matches = if objective.taskIds
							then table.find(objective.taskIds, id) ~= nil
							elseif objective.kind == "types" then not (
								period
								and period.types
								and period.types[id] == true
							)
							else true
						if matches and (not candidate or id < candidate) then
							candidate = id
						end
					end
				end
			end
			local sent = false
			local reason: unknown = nil
			if candidate and current() then
				task.wait(0.3) -- Le serveur espace les deux appels OfficeMail.
				if current() then
					ok, available, reason = pcall(remote.InvokeServer, remote, candidate)
					sent = ok and available == true
				end
			end
			if version ~= token then
				return
			end
			busy = nil
			refresh()
			if GuiService.SelectedObject == nil and overlay.Visible then
				local input = UserInputService.PreferredInput
				if input == Enum.PreferredInput.Gamepad or input == Enum.PreferredInput.MicroGamepad then
					GuiService.SelectedObject = buttons[selected]
				end
			end
			if not current() then
				return
			end
			if sent then
				onTracked()
			elseif typeof(reason) == "string" then
				showNotice(reason)
			elseif not ok or available == nil then
				showNotice("The guide is unavailable. Try again.")
			else
				showNotice("No matching assignment is available right now.")
			end
		end)
	end

	for i = 1, math.max(3, #DailyMissions.milestones) do
		cards[i] = card(scroll, i, listW, track)
	end
	local extra = text(
		scroll,
		"More achievements, including secret ones, are coming soon.",
		20,
		Vector2.zero,
		listW,
		34,
		ITALIC,
		Color3.fromRGB(190, 170, 140),
		Enum.TextXAlignment.Center
	)
	extra.Name = "MoreAchievements"
	extra.LayoutOrder = #cards + 1
	extra.Visible = false

	local function updateClock(now: number)
		reset.Text = if boundary < math.huge then `Resets in {timeLeft(boundary - now)}` else ""
	end

	refresh = function()
		local snapshot = DailyMissions.snapshot(player)
		rows, period, boundary = {}, nil, math.huge
		local achievementTab = selected == 3
		local completed, total = 0, 0
		if snapshot then
			if achievementTab then
				local rank = player:GetAttribute("CareerRank")
				if typeof(rank) ~= "number" then
					rank = snapshot.rank
				end
				total = #DailyMissions.milestones
				for i, definition in DailyMissions.milestones do
					local value = DailyMissions.milestoneProgress(definition, snapshot.jobs, rank) or 0
					cards[i].update(definition.title, definition.hint, value, definition.target, nil, false)
					if value >= definition.target then
						completed += 1
					end
				end
			else
				rows, boundary, period = DailyMissions.rows(snapshot, selected == 2)
				total = #rows
				for i, row in rows do
					local d = row.objective
					cards[i].update(d.title, d.hint, row.progress, d.target, d.pay, busy ~= nil)
					if row.progress >= d.target then
						completed += 1
					end
				end
			end
		end
		local firstAction: GuiButton? = nil
		local previousAction: GuiButton? = nil
		for i, item in cards do
			item.panel.Visible = i <= total
			if item.panel.Visible and item.action.Visible and item.action.Interactable then
				item.action.NextSelectionUp = previousAction or buttons[selected]
				if previousAction then
					previousAction.NextSelectionDown = item.action
				end
				item.action.NextSelectionDown = nil :: any
				item.action.NextSelectionLeft = nil :: any
				previousAction = item.action
				firstAction = firstAction or item.action
			end
		end
		buttons[selected].NextSelectionDown = firstAction or scroll
		scroll.NextSelectionUp = buttons[selected]
		extra.Visible = selected ~= 1 and snapshot ~= nil
		extra.Text = if achievementTab
			then "More achievements, including secret ones, are coming soon."
			else "A new weekly mission arrives every Monday."
		count.Text = if not snapshot
			then "Loading missions…"
			elseif achievementTab then `{completed} / {total} earned`
			else `{completed} / {total} complete`
		totalFill.Size = UDim2.fromScale(if total > 0 then completed / total else 0, 1)
		totalFill.Visible = completed > 0
		updateClock(workspace:GetServerTimeNow())
	end

	local function paintTabs()
		for i, tab in tabs do
			local active = i == selected
			local rimGradient = tab.outer:FindFirstChildOfClass("UIGradient")
			if rimGradient then
				rimGradient.Color = if active
					then ColorSequence.new(K.goldRim, Color3.fromRGB(150, 90, 20))
					else ColorSequence.new(K.copperLight, K.copperDark)
			end
			local fillGradient = tab.fill:FindFirstChildOfClass("UIGradient")
			if not fillGradient then
				CopperKit.gradient(tab.fill, K.greenTop, K.greenBottom)
				fillGradient = tab.fill:FindFirstChildOfClass("UIGradient")
			end
			if fillGradient then
				fillGradient.Color = if active
					then ColorSequence.new(Color3.fromRGB(46, 120, 84), Color3.fromRGB(22, 70, 48))
					else ColorSequence.new(Color3.fromRGB(70, 66, 62), Color3.fromRGB(40, 38, 36))
			end
			tab.stripes.Visible = active
			tab.caption.TextColor3 = if active then CREAM else Color3.fromRGB(225, 212, 186)
		end
	end

	local function selectTab(index: number)
		selected = index
		version += 1
		busy = nil
		showNotice("")
		paintTabs()
		close.NextSelectionDown = buttons[selected]
		scroll.CanvasPosition = Vector2.zero
		refresh()
	end

	for i, button in buttons do
		button.NextSelectionUp = close
		if i > 1 then
			buttons[i - 1].NextSelectionRight = button
			button.NextSelectionLeft = buttons[i - 1]
		end
		button.Activated:Connect(function()
			Kit.menuClick()
			selectTab(i)
		end)
	end

	local elapsed = 0
	RunService.Heartbeat:Connect(function(dt)
		if not overlay.Visible then
			return
		end
		elapsed += dt
		if elapsed < 1 then
			return
		end
		elapsed = 0
		local now = workspace:GetServerTimeNow()
		if now >= boundary then
			selectTab(selected)
		else
			updateClock(now)
		end
	end)
	for _, attribute in { Journal.attribute, "CareerRank" } do
		player:GetAttributeChangedSignal(attribute):Connect(function()
			if overlay.Visible then
				refresh()
			end
		end)
	end
	overlay:GetPropertyChangedSignal("Visible"):Connect(function()
		if not overlay.Visible then
			version += 1
			busy = nil
		end
	end)

	-- Cadre cuivre : redessiné à la bonne hauteur (en-tête masqué sur mobile)
	local function drawBoard(height: number)
		frameHolder:ClearAllChildren()
		CopperKit.board(frameHolder, Vector2.new(DESIGN.X, height), 24)
	end

	local lastScale = 1
	local resize: (number) -> ()
	local pageLayout = MobileMenu.mount(overlay, window, "MISSIONS", function()
		resize(lastScale)
	end)
	resize = function(uiScale: number)
		lastScale = uiScale
		local available = pageLayout.bounds()
		local mobile = pageLayout.isMobile()
		local height = if mobile then DESIGN.Y - HEADER + 10 else DESIGN.Y
		if mobile ~= mobileLayout or #frameHolder:GetChildren() == 0 then
			mobileLayout = mobile
			drawBoard(height)
		end
		header.Visible = not mobile
		body.Position = UDim2.fromOffset(0, if mobile then 6 else HEADER)
		window.Size = UDim2.fromOffset(DESIGN.X, height)
		local margin = if mobile then 8 else 26
		local fit = math.min((available.X - margin) / DESIGN.X, (available.Y - margin) / height)
		scale.Scale =
			math.max(0.2, if mobile then fit else math.min(fit, CopperKit.desktopScale(available) * 1.05 * uiScale))
		showNotice(notice.Text)
	end
	selectTab(1)
	return {
		window = window,
		close = close,
		back = pageLayout.back,
		firstTab = buttons[1],
		resize = resize,
		open = function()
			selectTab(1)
		end,
	}
end

return MissionRegister
