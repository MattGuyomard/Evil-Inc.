--!strict
-- Gabarit du registre, partagé entre les compositions paysage et portrait.
local GuiService = game:GetService("GuiService")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Ranks = require(ReplicatedStorage.Shared.Ranks)
local TaskCatalog = require(ReplicatedStorage.Shared.TaskCatalog)
local Kit = require(script.Parent.Kit)
local drawIcon = require(script.Parent.DepartmentIcons)

local C = Kit.Colors
local GREEN = Color3.fromHex("81ED8C")
local GOLD = Color3.fromHex("FFC35F")
local PALE = Color3.fromHex("F5E8D0")
local DARK = Color3.fromHex("13221B")
local BANNER = Color3.fromHex("174533")
local BORDER = Color3.fromHex("67A485")
local STRIPE = Color3.fromHex("3F7059")
local CLOSED = Color3.fromHex("77736B")
local BOARD_ROW_HEIGHT = 35

export type BoardRow = { userId: number, name: string, count: number }
export type Access = "open" | "locked" | "current" | "loading" | "claiming"

local function place(item: GuiObject, x: number, y: number, width: number, height: number)
	item.Position = UDim2.fromOffset(x, y)
	item.Size = UDim2.fromOffset(width, height)
end

local function trim(item: GuiObject, color: Color3, radius: number, thickness: number)
	local corner = Instance.new("UICorner")
	corner.CornerRadius = UDim.new(0, radius)
	corner.Parent = item
	local stroke = Instance.new("UIStroke")
	stroke.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
	stroke.Color = color
	stroke.Thickness = thickness
	stroke.Parent = item
end

local function gradient(item: GuiObject, light: Color3, dark: Color3)
	local fill = Instance.new("UIGradient")
	fill.Color = ColorSequence.new(light, dark)
	fill.Rotation = 90
	fill.Parent = item
end

local function panel(parent: Instance, name: string): ImageLabel
	return Kit.panel(parent, "EI_PanelDark", {
		Name = name,
		ImageColor3 = Color3.fromHex("C9D7BD"),
	})
end

local function greenBar(parent: GuiObject, name: string, position: UDim2, size: UDim2): Frame
	local bar = Kit.frame(parent, {
		Name = name,
		Position = position,
		Size = size,
		BackgroundColor3 = Color3.new(1, 1, 1),
		BackgroundTransparency = 0,
	})
	gradient(bar, BANNER, DARK)
	trim(bar, BORDER, 9, 1.5)
	Kit.stripes(bar, { STRIPE, STRIPE, STRIPE }, {
		AnchorPoint = Vector2.new(1, 0),
		Position = UDim2.new(1, -12, 0, 1),
		Size = UDim2.new(0, 76, 1, -2),
	})
	return bar
end

local function section(parent: GuiObject, title: string, icon: string)
	local bar = greenBar(parent, "SectionHeader", UDim2.fromOffset(10, 9), UDim2.new(1, -20, 0, 42))
	drawIcon(bar, icon, 30, UDim2.new(0, 12, 0.5, 0), PALE, BANNER)
	Kit.text(bar, title, 22, {
		Name = "Title",
		Position = UDim2.fromOffset(54, 0),
		Size = UDim2.new(1, -65, 1, 0),
		FontFace = Kit.titleFont(),
		TextColor3 = PALE,
		TextStrokeTransparency = 0.65,
	})
	return bar
end

local function scrollList(parent: GuiObject, name: string): ScrollingFrame
	local scroll = Instance.new("ScrollingFrame")
	scroll.Name = name
	scroll.BackgroundTransparency = 1
	scroll.BorderSizePixel = 0
	scroll.CanvasSize = UDim2.new()
	scroll.AutomaticCanvasSize = Enum.AutomaticSize.Y
	scroll.ScrollingDirection = Enum.ScrollingDirection.Y
	scroll.ScrollBarImageColor3 = Color3.fromHex("D0A176")
	scroll.ScrollBarThickness = 9
	scroll.VerticalScrollBarInset = Enum.ScrollBarInset.Always
	scroll.Active = true
	scroll.Selectable = true
	scroll.Parent = parent
	return scroll
end

local function numberText(value: number): string
	local withSeparators = tostring(value):reverse():gsub("(%d%d%d)", "%1,"):reverse():gsub("^,", "")
	return withSeparators
end

local function boardLine(parent: GuiObject, y: number, alternate: boolean, personal: boolean)
	local row = Kit.frame(parent, {
		Name = if personal then "You" else "Worker",
		Position = UDim2.fromOffset(12, y),
		Size = UDim2.new(1, -24, 0, BOARD_ROW_HEIGHT),
		BackgroundColor3 = if personal then BANNER elseif alternate then Color3.fromHex("292D23") else DARK,
		BackgroundTransparency = 0.15,
	})
	trim(row, if personal then BORDER else Color3.fromHex("3F4536"), 5, 1)
	local avatar = Kit.frame(row, {
		Name = "AvatarTile",
		Position = UDim2.fromOffset(5, 3),
		Size = UDim2.fromOffset(29, 29),
		BackgroundColor3 = Color3.fromHex("2E3A2E"),
		BackgroundTransparency = 0,
	})
	trim(avatar, if personal then GREEN else C.brass, 3, 1)
	local image = Instance.new("ImageLabel")
	image.Name = "Avatar"
	image.BackgroundTransparency = 1
	image.Size = UDim2.fromScale(1, 1)
	image.Parent = avatar
	local position = Kit.text(row, "", 16, {
		Name = "Place",
		Position = UDim2.fromOffset(38, 0),
		Size = UDim2.fromOffset(27, BOARD_ROW_HEIGHT),
		TextXAlignment = Enum.TextXAlignment.Center,
		TextColor3 = if personal then GREEN else PALE,
	})
	local name = Kit.text(row, "", 17, {
		Name = "Employee",
		Position = UDim2.fromOffset(71, 0),
		Size = UDim2.new(1, -144, 1, 0),
		TextColor3 = if personal then GREEN else PALE,
		TextTruncate = Enum.TextTruncate.AtEnd,
	})
	local count = Kit.text(row, "", 18, {
		Name = "Tasks",
		AnchorPoint = Vector2.new(1, 0),
		Position = UDim2.new(1, -8, 0, 0),
		Size = UDim2.fromOffset(67, BOARD_ROW_HEIGHT),
		TextXAlignment = Enum.TextXAlignment.Right,
		TextColor3 = PALE,
	})
	return { frame = row, avatar = image, position = position, name = name, count = count }
end

local View = {}
local MobileMenu = require(script.Parent.MobileMenu)

function View.new(overlay: Frame, departments: { Ranks.Department })
	local window = Kit.panel(overlay, "EI_PanelWood", {
		Name = "Registry",
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.fromScale(0.5, 0.5),
		SelectionGroup = true,
		SelectionBehaviorUp = Enum.SelectionBehavior.Stop,
		SelectionBehaviorDown = Enum.SelectionBehavior.Stop,
		SelectionBehaviorLeft = Enum.SelectionBehavior.Stop,
		SelectionBehaviorRight = Enum.SelectionBehavior.Stop,
	})
	local scale = Instance.new("UIScale")
	scale.Parent = window
	local logo = Kit.image(window, "EI_Logo", { Name = "Logo" })
	local stripes = Kit.stripes(window, { C.stripeOrange, C.stripeRed, C.stripeOrange }, { Name = "Stripes" })
	local title = Kit.text(window, "DEPARTMENTS", 63, {
		Name = "Title",
		FontFace = Kit.titleFont(),
		TextColor3 = PALE,
		TextXAlignment = Enum.TextXAlignment.Center,
		TextStrokeTransparency = 0.57,
	})
	local crt = Kit.image(window, "EI_CRT", { Name = "CRT" })
	local close = Kit.button(window, {
		name = "Close",
		text = "X",
		textSize = 36,
		color = C.red,
		size = UDim2.fromOffset(60, 61),
		sound = "silent",
	})

	local sidebar = Kit.panel(window, "EI_PanelWood", { Name = "Sidebar", ImageColor3 = Color3.fromHex("CAAB96") })
	local emblem = Kit.image(sidebar, "EI_Emblem", {
		Name = "Emblem",
		AnchorPoint = Vector2.new(0.5, 1),
		Position = UDim2.new(0.5, 0, 1, -23),
		Size = UDim2.fromOffset(140, 113),
		ImageColor3 = Color3.fromHex("BF754C"),
		ImageTransparency = 0.22,
	})
	local sidebarStripes = Kit.stripes(sidebar, { C.stripeOrange, C.stripeOrange, C.stripeOrange }, {
		Name = "Stripes",
		AnchorPoint = Vector2.new(1, 1),
		Position = UDim2.new(1, -20, 1, -16),
		Size = UDim2.fromOffset(66, 34),
	})
	local navigation = scrollList(sidebar, "DepartmentList")
	navigation.Selectable = false
	navigation.ScrollBarThickness = 0
	local tabs: { ImageButton } = {}
	local tabSkins: { ImageLabel } = {}
	local indicators: { Frame } = {}
	for index, department in departments do
		local tab, skin = Kit.button(
			navigation,
			{ name = department.id, color = C.tabIdle, size = UDim2.fromOffset(218, 61), tab = true }
		)
		local indicator = Kit.frame(tab, {
			Name = "Selected",
			Position = UDim2.fromOffset(-6, 6),
			Size = UDim2.new(0, 5, 1, -12),
			BackgroundColor3 = GOLD,
			BackgroundTransparency = 0,
			Visible = false,
		})
		local radius = Instance.new("UICorner")
		radius.CornerRadius = UDim.new(1, 0)
		radius.Parent = indicator
		drawIcon(skin, department.id, 33, UDim2.new(0, 18, 0.5, 0), PALE, Color3.fromHex("413B30"))
		Kit.text(skin, department.name, 23, {
			Name = "Label",
			Position = UDim2.fromOffset(65, 0),
			Size = UDim2.new(1, -72, 1, 0),
			TextColor3 = PALE,
			TextStrokeTransparency = 0.68,
			TextTruncate = Enum.TextTruncate.AtEnd,
		})
		tabs[index], tabSkins[index], indicators[index] = tab, skin, indicator
	end

	local content = panel(window, "Content")
	local hero = greenBar(content, "Department", UDim2.fromOffset(16, 16), UDim2.new(1, -32, 0, 122))
	local badge = Kit.panel(
		hero,
		"EI_PanelDark",
		{ Name = "Badge", Position = UDim2.fromOffset(23, 13), Size = UDim2.fromOffset(102, 96) }
	)
	local departmentIcons: { Frame } = {}
	for index, department in departments do
		departmentIcons[index] = drawIcon(badge, department.id, 69, UDim2.new(0.5, -34, 0.5, 0), GOLD, DARK)
	end
	local divider = Kit.frame(hero, {
		Name = "Divider",
		BackgroundColor3 = PALE,
		BackgroundTransparency = 0.2,
	})
	local departmentName = Kit.text(
		hero,
		"",
		36,
		{ Name = "Name", FontFace = Kit.titleFont(), TextColor3 = PALE, TextStrokeTransparency = 0.7 }
	)
	local subtitle =
		Kit.text(hero, "", 19, { Name = "Description", TextColor3 = PALE, TextTruncate = Enum.TextTruncate.AtEnd })
	local availability = Kit.frame(hero, { Name = "Availability" })
	local check = drawIcon(availability, "Check", 24, UDim2.new(0, 0, 0.5, 0), GREEN, DARK)
	local lock = drawIcon(availability, "Locked", 22, UDim2.new(0, 1, 0.5, 0), GOLD, DARK)
	local status = Kit.text(
		availability,
		"",
		20,
		{ Name = "Text", Position = UDim2.fromOffset(30, 0), Size = UDim2.new(1, -30, 1, 0) }
	)
	local claim, claimSkin, claimLabel = Kit.button(hero, {
		name = "ClaimDepartment",
		text = "Claim Department",
		color = C.amber,
		textColor = C.ink,
		textSize = 24,
		size = UDim2.fromOffset(248, 60),
	})
	assert(claimLabel)

	local tasks = panel(content, "Tasks")
	section(tasks, "Available tasks", "Tasks")
	local taskList = scrollList(tasks, "TaskList")
	taskList.Position = UDim2.fromOffset(10, 60)
	taskList.Size = UDim2.new(1, -20, 1, -70)
	local taskLayout = Instance.new("UIListLayout")
	taskLayout.SortOrder = Enum.SortOrder.LayoutOrder
	taskLayout.Padding = UDim.new(0, 1)
	taskLayout.Parent = taskList
	local taskRenderRows: { { rank: TextLabel, minimum: number } } = {}

	local workers = panel(content, "Leaderboard")
	local boardHeader = section(workers, "Top workers", "Workers")
	Kit.text(boardHeader, "(most tasks completed)", 15, {
		Name = "Caption",
		Position = UDim2.fromOffset(158, 0),
		Size = UDim2.new(1, -163, 1, 0),
		TextColor3 = PALE,
		TextTruncate = Enum.TextTruncate.AtEnd,
	})
	local columns = Kit.frame(workers, {
		Name = "Columns",
		Position = UDim2.fromOffset(12, 60),
		Size = UDim2.new(1, -24, 0, 29),
		BackgroundColor3 = Color3.fromHex("474438"),
		BackgroundTransparency = 0,
	})
	trim(columns, Color3.fromHex("A68B69"), 6, 1)
	Kit.text(columns, "#", 16, { Position = UDim2.fromOffset(43, 0), Size = UDim2.fromOffset(20, 29) })
	Kit.text(columns, "Employee", 16, { Position = UDim2.fromOffset(71, 0), Size = UDim2.new(1, -143, 1, 0) })
	Kit.text(columns, "Tasks", 16, {
		AnchorPoint = Vector2.new(1, 0),
		Position = UDim2.new(1, -10, 0, 0),
		Size = UDim2.fromOffset(65, 29),
		TextXAlignment = Enum.TextXAlignment.Right,
	})
	local boardList = scrollList(workers, "WorkerList")
	boardList.Position = UDim2.fromOffset(1, 94)
	boardList.Size = UDim2.new(1, -2, 1, -104)
	boardList.AutomaticCanvasSize = Enum.AutomaticSize.None
	boardList.VerticalScrollBarInset = Enum.ScrollBarInset.None
	local boardStatus = Kit.text(boardList, "", 16, {
		Name = "Scope",
		Position = UDim2.fromOffset(15, 0),
		Size = UDim2.new(1, -30, 0, 24),
		TextColor3 = C.creamDim,
	})
	local boardRows: { typeof(boardLine(boardList, 0, false, false)) } = {}
	for placeIndex = 1, 5 do
		boardRows[placeIndex] = boardLine(boardList, (placeIndex - 1) * 37, placeIndex % 2 == 1, false)
	end
	local you = boardLine(boardList, 0, false, true)
	you.position.Text = "–"
	you.name.Text = "You"

	local footer = greenBar(content, "Info", UDim2.new(), UDim2.new())
	local info = Kit.text(footer, "i", 24, {
		Name = "Icon",
		Position = UDim2.new(0, 16, 0.5, -14),
		Size = UDim2.fromOffset(28, 28),
		TextXAlignment = Enum.TextXAlignment.Center,
		TextColor3 = PALE,
	})
	trim(info, PALE, 14, 2)
	local help = Kit.text(footer, "", 16, {
		Name = "Help",
		Position = UDim2.fromOffset(59, 0),
		Size = UDim2.new(1, -127, 1, 0),
		TextColor3 = PALE,
		TextWrapped = true,
	})

	local narrow = false
	local userScale = 1
	local layout: () -> ()
	local pageLayout = MobileMenu.mount(overlay, window, "DEPARTMENTS", function()
		layout()
	end)
	layout = function()
		local viewport = pageLayout.bounds()
		if viewport.X <= 0 or viewport.Y <= 0 then
			return
		end
		local mobile = pageLayout.isMobile()
		narrow = viewport.X < viewport.Y * 1.12
		local short = not narrow and viewport.Y <= 540
		local fit = math.min(1, viewport.X / (if narrow then 560 else 1000), viewport.Y / 380)
		local width = if mobile then viewport.X / fit elseif narrow then 560 elseif short then 1000 else 1160
		local height = if mobile then viewport.Y / fit elseif narrow then 850 elseif short then 510 else 860
		local ideal = math.min(viewport.X * 0.93 / width, viewport.Y * 0.9 / height, 1.2) * userScale
		scale.Scale = if mobile then fit else math.min(ideal, viewport.X * 0.97 / width, viewport.Y * 0.96 / height)
		window.Size = UDim2.fromOffset(width, height)
		local headerY = if mobile then 8 elseif narrow then 103 elseif short then 86 else 146
		local navWidth = if narrow then width - 28 elseif short then 208 else 258
		local contentX = if narrow then 14 else navWidth + 32
		local contentY = if narrow then headerY + 64 else headerY
		local contentWidth = width - contentX - (if narrow then 14 else 22)
		local contentHeight = height - contentY - (if narrow or short then 14 else 28)
		local heroHeight = if short then 76 elseif narrow then 91 else 122
		local footerHeight = if short then 37 elseif narrow then 49 else 52
		local inset = if short then 11 else 16

		place(sidebar, if narrow then 14 else 22, headerY, navWidth, if narrow then 58 else contentHeight)
		place(content, contentX, contentY, contentWidth, contentHeight)
		place(
			logo,
			if narrow then 20 else 42,
			if short then 9 else 14,
			if narrow then 110 elseif short then 145 else 235,
			if narrow or short then 67 else 119
		)
		place(stripes, if short then 192 else 288, if short then 10 else 15, 90, if short then 66 else 121)
		logo.Visible, title.Visible, close.Visible = not mobile, not mobile, not mobile
		stripes.Visible = not mobile and not narrow
		place(
			title,
			if narrow then 130 elseif short then 290 else 392,
			12,
			if narrow then 330 elseif short then 405 else 437,
			if narrow or short then 67 else 119
		)
		title.TextSize = if narrow then 50 elseif short then 62 else 83
		place(
			crt,
			if short then width - 247 else width - 300,
			if short then 6 else 17,
			if short then 144 else 200,
			if short then 76 else 121
		)
		crt.Visible = not mobile and not narrow
		place(
			close,
			width - (if narrow or short then 70 else 83),
			if short then 12 else 22,
			if narrow or short then 49 else 60,
			if narrow or short then 49 else 61
		)
		emblem.Visible = not mobile and not narrow and not short
		sidebarStripes.Visible = emblem.Visible

		place(
			navigation,
			8,
			if narrow or short then 5 else 29,
			navWidth - 16,
			if narrow then 50 else contentHeight - 10
		)
		navigation.AutomaticCanvasSize = Enum.AutomaticSize.None
		navigation.ScrollingDirection = if narrow then Enum.ScrollingDirection.X else Enum.ScrollingDirection.Y
		navigation.CanvasSize = if narrow
			then UDim2.fromOffset(#tabs * 158 + 8, 0)
			elseif mobile then UDim2.fromOffset(0, #tabs * (if short then 50 else 68))
			else UDim2.new()
		if not narrow and not mobile then
			navigation.CanvasPosition = Vector2.zero
		end
		for index, tab in tabs do
			local tabHeight = if narrow then 47 elseif short then 43 else 61
			place(
				tab,
				if narrow then 6 + (index - 1) * 158 else 8,
				if narrow then 0 else (index - 1) * (tabHeight + 7),
				if narrow then 149 else navWidth - 32,
				tabHeight
			)
			local tabLabel = tabSkins[index]:FindFirstChild("Label") :: TextLabel
			tabLabel.TextSize = if narrow or short then 21 else 27
			tab.NextSelectionUp = if narrow then close else tabs[index - 1] or close
			tab.NextSelectionDown = if narrow then (if claim.Selectable then claim else taskList) else tabs[index + 1]
			tab.NextSelectionLeft = if narrow then tabs[index - 1] else nil
			tab.NextSelectionRight = if narrow then tabs[index + 1] else (if claim.Selectable then claim else taskList)
		end

		place(hero, inset, inset, contentWidth - inset * 2, heroHeight)
		local badgeSize = if short then 59 elseif narrow then 65 else 96
		place(badge, if short or narrow then 10 else 23, (heroHeight - badgeSize) / 2, badgeSize + 6, badgeSize)
		local badgeIcon = if short or narrow then 43 else 69
		for _, icon in departmentIcons do
			icon.Size = UDim2.fromOffset(badgeIcon, badgeIcon)
			icon.Position = UDim2.new(0.5, -badgeIcon / 2, 0.5, 0)
		end
		local nameX = if short or narrow then badgeSize + 32 else 163
		local claimWidth = if narrow then 153 elseif short then 192 else 248
		local nameWidth = contentWidth - inset * 2 - nameX - claimWidth - 27
		local nameHeight = if short then 27 elseif narrow then 29 else 43
		local descriptionHeight = if short then 18 elseif narrow then 20 else 27
		place(divider, nameX - 15, 10, 1, heroHeight - 20)
		place(departmentName, nameX, 4, nameWidth, nameHeight)
		departmentName.TextSize = if narrow or short then 28 else 43
		place(subtitle, nameX, 4 + nameHeight, nameWidth, descriptionHeight)
		subtitle.TextSize = if narrow or short then 17 else 22
		place(availability, nameX, 5 + nameHeight + descriptionHeight, nameWidth, if short then 21 else 29)
		status.TextSize = if narrow or short then 18 else 23
		place(
			claim,
			contentWidth - inset * 2 - claimWidth - 15,
			(heroHeight - (if short then 49 else 58)) / 2,
			claimWidth,
			if short then 49 else 58
		)
		claimLabel.TextSize = if narrow then 21 elseif short then 23 else 29

		local cardY = inset * 2 + heroHeight
		local footerY = contentHeight - inset - footerHeight
		local cardHeight = footerY - cardY - 13
		local cardWidth = contentWidth - inset * 2
		if narrow then
			local jobsHeight = math.floor(cardHeight * 0.46)
			place(tasks, inset, cardY, cardWidth, jobsHeight)
			place(workers, inset, cardY + jobsHeight + 9, cardWidth, cardHeight - jobsHeight - 9)
		else
			local left = math.floor(cardWidth * 0.49)
			place(tasks, inset, cardY, left, cardHeight)
			place(workers, inset + left + 10, cardY, cardWidth - left - 10, cardHeight)
		end
		place(footer, inset, footerY, cardWidth, footerHeight)
		taskList.NextSelectionRight = if narrow then nil else boardList
		taskList.NextSelectionDown = if narrow then boardList else nil
		taskList.NextSelectionUp = if claim.Selectable then claim else close
		boardList.NextSelectionLeft = if narrow then nil else taskList
		boardList.NextSelectionUp = if narrow then taskList else close
		help.Text = if narrow or short
			then "Claim a department to work its tasks and earn pay and XP."
			else "Claim a department to work its tasks, earn pay and gain XP. New departments open as your rank increases."
	end
	overlay:GetPropertyChangedSignal("AbsoluteSize"):Connect(layout)

	local function updateAccess(access: Access, requiredRank: number, errorText: string?)
		local open = access == "open"
		claim.Interactable = open
		claim.Selectable = open
		claimSkin.ImageColor3 = if open then C.amber else CLOSED
		claimLabel.TextColor3 = if open then Color3.fromHex("2E190B") else PALE
		claimLabel.TextStrokeTransparency = 1
		claimLabel.Text = if open
			then "Claim Department"
			elseif access == "current" then "Claimed"
			elseif access == "claiming" then "Claiming..."
			elseif access == "loading" then "Please wait"
			else "Closed"
		status.TextColor3 = if errorText or access == "locked" then GOLD elseif access == "loading" then PALE else GREEN
		status.Text = errorText
			or (
				if access == "locked"
					then "Rank " .. requiredRank .. " required"
					elseif access == "current" then "Current department"
					elseif access == "loading" then "Loading your rank..."
					else "Open to you"
			)
		check.Visible = access == "open" or access == "current" or access == "claiming"
		lock.Visible = access == "locked"
		if overlay.Visible and not open and GuiService.SelectedObject == claim then
			GuiService.SelectedObject = close
		end
		layout()
	end

	local function selectDepartment(index: number, department: Ranks.Department, definitions: { TaskCatalog.TaskDef })
		for i, skin in tabSkins do
			local selected = i == index
			skin.ImageColor3 = if selected then C.amber else C.tabIdle
			indicators[i].Visible = selected
			departmentIcons[i].Visible = selected
		end
		close.NextSelectionDown = tabs[index]
		claim.NextSelectionLeft = tabs[index]
		claim.NextSelectionUp = close
		claim.NextSelectionDown = taskList
		taskList.NextSelectionLeft = tabs[index]
		departmentName.Text = department.name
		subtitle.Text = if department.id == "Facilities"
			then "Upkeep, repairs and the machines"
			else department.subtitle
		taskList.CanvasPosition = Vector2.zero
		boardList.CanvasPosition = Vector2.zero
		for _, child in taskList:GetChildren() do
			if child:IsA("GuiObject") then
				child:Destroy()
			end
		end
		table.clear(taskRenderRows)
		for order, definition in definitions do
			local row = Kit.frame(taskList, {
				Name = definition.id,
				LayoutOrder = order,
				Size = UDim2.new(1, -3, 0, 26),
				BackgroundColor3 = if order % 2 == 1 then Color3.fromHex("34352A") else DARK,
				BackgroundTransparency = 0.22,
			})
			Kit.frame(row, {
				Name = "Divider",
				Position = UDim2.new(0, 0, 1, -1),
				Size = UDim2.new(1, 0, 0, 1),
				BackgroundColor3 = Color3.fromHex("76705B"),
				BackgroundTransparency = 0.5,
			})
			Kit.text(
				row,
				"•",
				19,
				{ Position = UDim2.fromOffset(7, 0), Size = UDim2.fromOffset(15, 26), TextColor3 = C.brass }
			)
			Kit.text(row, definition.name, 19, {
				Name = "TaskName",
				Position = UDim2.fromOffset(25, 0),
				Size = UDim2.new(1, -91, 1, 0),
				TextColor3 = PALE,
				TextTruncate = Enum.TextTruncate.AtEnd,
			})
			local required = Kit.text(row, "Rank " .. definition.minRank, 18, {
				Name = "RequiredRank",
				AnchorPoint = Vector2.new(1, 0),
				Position = UDim2.new(1, -5, 0, 0),
				Size = UDim2.fromOffset(59, 26),
				TextXAlignment = Enum.TextXAlignment.Right,
			})
			table.insert(taskRenderRows, { rank = required, minimum = definition.minRank })
		end
		if #definitions == 0 then
			Kit.text(taskList, "No tasks listed yet.", 17, {
				Name = "Empty",
				Size = UDim2.new(1, -8, 0, 32),
				TextColor3 = C.creamDim,
			})
		end
	end

	local function avatarFor(image: ImageLabel, userId: number)
		image.Image = if userId > 0 then ("rbxthumb://type=AvatarHeadShot&id=%d&w=48&h=48"):format(userId) else ""
	end

	local function showBoard(rows: { BoardRow }, scope: string, personal: number?)
		local displayed = math.min(#rows, #boardRows)
		for index, row in boardRows do
			local item = rows[index]
			row.frame.Visible = item ~= nil
			if item then
				local online = Players:GetPlayerByUserId(item.userId)
				row.name.Text = if online and online.DisplayName ~= item.name
					then online.DisplayName .. "  @" .. item.name
					else item.name
				row.position.Text = tostring(index)
				row.position.TextColor3 = if index == 1 then GOLD else PALE
				row.count.Text = numberText(item.count)
				avatarFor(row.avatar, item.userId)
				if item.userId == Players.LocalPlayer.UserId then
					personal = item.count
				end
			end
		end
		you.frame.Visible = personal ~= nil
		if personal then
			you.frame.Position = UDim2.fromOffset(12, if displayed == 0 then 27 else displayed * 37 + 4)
			you.count.Text = numberText(personal)
			avatarFor(you.avatar, Players.LocalPlayer.UserId)
		end
		boardStatus.Position =
			UDim2.fromOffset(15, if displayed == 0 then 0 else displayed * 37 + (if personal then 42 else 4))
		local bottom = if displayed == 0 and personal then 62 else boardStatus.Position.Y.Offset + 24
		boardList.CanvasSize = UDim2.fromOffset(0, bottom)
		boardStatus.Text = if scope == "global"
			then (if displayed > 0 then "All-time leaderboard" else "No ranked workers yet")
			elseif scope == "session" or scope == "fallback" then (if displayed > 0
				then "Session leaderboard"
				else "No scores this session")
			elseif scope == "delayed" then "All-time leaderboard · update pending"
			elseif scope == "empty" then "No leaderboard for this department"
			elseif scope == "loading" then "Loading leaderboard..."
			else "Leaderboard unavailable"
	end

	return {
		tabs = tabs,
		close = close,
		back = pageLayout.back,
		claim = claim,
		window = window,
		selectDepartment = selectDepartment,
		updateAccess = updateAccess,
		showBoard = showBoard,
		updateRank = function(rank: number?)
			for _, row in taskRenderRows do
				row.rank.TextColor3 = if rank and rank >= row.minimum then GREEN else GOLD
			end
		end,
		setScale = function(value: number)
			userScale = value
			layout()
		end,
		revealTab = function(index: number)
			if narrow then
				local button = tabs[index]
				local left = button.Position.X.Offset
				local visibleLeft = navigation.CanvasPosition.X
				local visibleWidth = navigation.AbsoluteWindowSize.X / scale.Scale
				local right = left + button.Size.X.Offset
				if left < visibleLeft then
					navigation.CanvasPosition = Vector2.new(left, 0)
				elseif right > visibleLeft + visibleWidth then
					navigation.CanvasPosition = Vector2.new(right - visibleWidth, 0)
				end
			end
		end,
	}
end

return View
