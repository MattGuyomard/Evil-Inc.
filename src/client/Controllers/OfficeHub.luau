--!strict
-- Office hub (top right): Quota, Staff and Event tabs opening a copper-and-wood
-- window. Staff has four sub-tabs: Staff (roster with avatars and ranks),
-- Activity (timestamped office log), Mail (group invite) and Missions (dailies).
-- Quota shows today's department quotas with the matching assignments to track.
local Layers = require(script.Parent.Parent.UI.Theme).Layers
local HttpService = game:GetService("HttpService")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local UserInputService = game:GetService("UserInputService")

local UI = script.Parent.Parent.UI
local Kit = require(UI.Kit)
local CopperKit = require(UI.CopperKit)
local ClientSettings = require(UI.ClientSettings)
local DailyMissions = require(UI.DailyMissions)
local DepartmentIcon = require(UI.DepartmentIcons)
local Shared = ReplicatedStorage.Shared
local GameConfig = require(Shared.GameConfig)
local Ranks = require(Shared.Ranks)
local TaskCatalog = require(Shared.TaskCatalog)
local Remotes = require(Shared.Remotes)
local OfficeDay = require(Shared.OfficeDay)
local Journal = require(Shared.WorkJournal)

local player = Players.LocalPlayer
local K = CopperKit.Colors
local W = 480 -- desktop window width (design units, scaled by UIScale)
local DESKTOP_HEIGHT = 580
local TAB_W, TAB_H = 132, 44 -- desktop menu tabs
local TOUCH_TAB_WIDTH = 80
local TOUCH_TAB_HEIGHT = 46
local TAB_GAP = 5
local MINT = K.mint
local GOLD = K.goldText
local RED = Color3.fromHex("FF9B85")
local CREAM = K.cream
local DIM = Color3.fromRGB(190, 176, 150)
local BLUE = Color3.fromRGB(120, 200, 255)
local ROW = Color3.fromRGB(26, 32, 28)
local TITLE = Kit.titleFont()
local LABEL = Kit.labelFont()
local ITALIC = Font.new(Font.fromEnum(Enum.Font.RobotoCondensed).Family, Enum.FontWeight.Bold, Enum.FontStyle.Italic)
local Module = {}

local function decode(value: unknown): any
	if typeof(value) ~= "string" then
		return {}
	end
	local ok, data = pcall(HttpService.JSONDecode, HttpService, value)
	return if ok and typeof(data) == "table" then data else {}
end

-- Rounded box with a coloured outline; sizes are set by the caller.
local function box(parent: Instance, name: string, color: Color3, outline: Color3?, radius: number?, z: number?): Frame
	local frame = Instance.new("Frame")
	frame.Name = name
	frame.BorderSizePixel = 0
	frame.BackgroundColor3 = color
	frame.ZIndex = z or 3
	frame.Parent = parent
	local corner = Instance.new("UICorner")
	corner.CornerRadius = UDim.new(0, radius or 10)
	corner.Parent = frame
	if outline then
		local stroke = Instance.new("UIStroke")
		stroke.Color = outline
		stroke.Thickness = 2
		stroke.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
		stroke.Parent = frame
	end
	return frame
end

local function text(
	parent: Instance,
	value: string,
	size: number,
	color: Color3,
	font: Font?,
	align: Enum.TextXAlignment?
): TextLabel
	local label = Instance.new("TextLabel")
	label.BackgroundTransparency = 1
	label.Text = value
	label.TextSize = size
	label.TextColor3 = color
	label.FontFace = font or LABEL
	label.TextXAlignment = align or Enum.TextXAlignment.Left
	label.TextTruncate = Enum.TextTruncate.AtEnd
	label.ZIndex = 6
	label.Parent = parent
	local shadow = Instance.new("UIStroke")
	shadow.Color = Color3.fromRGB(12, 10, 8)
	shadow.Transparency = 0.5
	shadow.Parent = label
	return label
end

local function place(item: GuiObject, x: number, y: number, w: number, h: number, scaleW: number?)
	item.Position = UDim2.fromOffset(x, y)
	item.Size = UDim2.new(scaleW or 0, w, 0, h)
end

-- Small line-art pictograms (drawn from frames, coloured with `color`).
local function icon(parent: Instance, kind: string, size: number, color: Color3): Frame
	local holder = Instance.new("Frame")
	holder.Name = "Icon"
	holder.BackgroundTransparency = 1
	holder.Size = UDim2.fromOffset(size, size)
	holder.ZIndex = 7
	holder.Parent = parent
	local u = size / 24
	local function piece(x: number, y: number, w: number, h: number, radius: number?): Frame
		local frame = box(holder, "Piece", color, nil, (radius or 0) * u, 7)
		place(frame, x * u, y * u, w * u, h * u)
		return frame
	end
	local function ring(x: number, y: number, d: number, thickness: number): Frame
		local frame = piece(x, y, d, d, d / 2)
		frame.BackgroundTransparency = 1
		local stroke = Instance.new("UIStroke")
		stroke.Color = color
		stroke.Thickness = thickness * u
		stroke.Parent = frame
		return frame
	end
	if kind == "people" then
		piece(8, 3, 8, 8, 4)
		piece(5, 13, 14, 9, 5)
		piece(1, 6, 6, 6, 3)
		piece(0, 14, 6, 7, 3)
		piece(17, 6, 6, 6, 3)
		piece(18, 14, 6, 7, 3)
	elseif kind == "bars" then
		piece(3, 14, 4, 8, 1)
		piece(10, 9, 4, 13, 1)
		piece(17, 3, 4, 19, 1)
	elseif kind == "mail" then
		local body = ring(1, 5, 22, 2)
		body.Size = UDim2.fromOffset(22 * u, 15 * u)
		local corner = body:FindFirstChildOfClass("UICorner")
		if corner then
			corner.CornerRadius = UDim.new(0, 2 * u)
		end
		for _, angle in { 32, -32 } do
			local bar = piece(0, 0, 13, 2)
			bar.AnchorPoint = Vector2.new(0.5, 0.5)
			bar.Position = UDim2.fromOffset((if angle > 0 then 7 else 17) * u, 9 * u)
			bar.Rotation = angle
		end
	elseif kind == "target" then
		ring(1, 1, 22, 2)
		ring(6, 6, 12, 2)
		piece(10, 10, 4, 4, 2)
	else
		local star = text(holder, "★", size, color, Font.fromEnum(Enum.Font.GothamBold), Enum.TextXAlignment.Center)
		star.Size = UDim2.fromScale(1, 1)
	end
	return holder
end

-- Rank pictograms for the roster badge: crown (department head) or two chevrons.
local function rankMark(parent: Instance, kind: "crown" | "up" | "down", color: Color3): Frame
	local holder = Instance.new("Frame")
	holder.Name = "RankMark"
	holder.BackgroundTransparency = 1
	holder.Size = UDim2.fromOffset(20, 18)
	holder.ZIndex = 7
	holder.Parent = parent
	if kind == "crown" then
		local base = box(holder, "Base", color, nil, 1, 7)
		place(base, 2, 12, 16, 4)
		for _, x in { 3, 9, 15 } do
			local spike = box(holder, "Spike", color, nil, 1, 7)
			spike.AnchorPoint = Vector2.new(0.5, 0.5)
			spike.Rotation = 45
			place(spike, x + 1, 9, 6, 6)
		end
	else
		for index = 0, 1 do
			local y = (if kind == "up" then 5 else 3) + index * 6
			for _, side in { -1, 1 } do
				local bar = box(holder, "Chevron", color, nil, 1, 7)
				bar.AnchorPoint = Vector2.new(0.5, 0.5)
				bar.Rotation = (if kind == "up" then -40 else 40) * side
				place(bar, 10 + side * 4, y + 2, 10, 3)
			end
		end
	end
	return holder
end

local thumbnails: { [number]: string } = {}
local function avatar(image: ImageLabel, userId: number)
	if thumbnails[userId] then
		image.Image = thumbnails[userId]
		return
	end
	task.spawn(function()
		local ok, content = pcall(
			Players.GetUserThumbnailAsync,
			Players,
			userId,
			Enum.ThumbnailType.HeadShot,
			Enum.ThumbnailSize.Size100x100
		)
		if ok and typeof(content) == "string" then
			thumbnails[userId] = content
			if image.Parent then
				image.Image = content
			end
		end
	end)
end

type Tab = { button: TextButton, fill: Frame, stroke: UIStroke, icon: Frame?, label: TextLabel }

-- Pill tab with optional pictogram; `paint` switches between active and idle.
local function makeTab(parent: Instance, name: string, iconKind: string?): Tab
	local button = Instance.new("TextButton")
	button.Name = name
	button.Text = ""
	button.AutoButtonColor = false
	button.BackgroundColor3 = Color3.new(1, 1, 1)
	button.ZIndex = 4
	button.Parent = parent
	local corner = Instance.new("UICorner")
	corner.CornerRadius = UDim.new(0, 12)
	corner.Parent = button
	local stroke = Instance.new("UIStroke")
	stroke.Thickness = 2
	stroke.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
	stroke.Parent = button
	local gradient = Instance.new("UIGradient")
	gradient.Rotation = 90
	gradient.Parent = button
	local tabIcon = if iconKind then icon(button, iconKind, 20, CREAM) else nil
	local label = text(button, name, 18, CREAM, TITLE, Enum.TextXAlignment.Center)
	label.Size = UDim2.fromScale(1, 1)
	return { button = button, fill = button :: any, stroke = stroke, icon = tabIcon, label = label }
end

local function paintTab(tab: Tab, active: boolean)
	local gradient = tab.button:FindFirstChildOfClass("UIGradient")
	if gradient then
		gradient.Color = if active
			then ColorSequence.new(Color3.fromRGB(48, 124, 86), Color3.fromRGB(22, 72, 48))
			else ColorSequence.new(Color3.fromRGB(72, 68, 64), Color3.fromRGB(40, 38, 36))
	end
	tab.stroke.Color = if active then Color3.fromRGB(190, 210, 120) else Color3.fromRGB(110, 70, 46)
	tab.label.TextColor3 = if active then CREAM else Color3.fromRGB(225, 212, 186)
end

-- Places the icon and label of a tab for its current width (icon hidden when tight).
local function layoutTab(tab: Tab, width: number, textSize: number)
	tab.label.TextSize = textSize
	local showIcon = tab.icon ~= nil and width >= 96
	if tab.icon then
		tab.icon.Visible = showIcon
	end
	if showIcon and tab.icon then
		local textWidth = math.min(width - 40, #tab.label.Text * textSize * 0.48)
		local start = (width - (20 + 8 + textWidth)) / 2
		tab.icon.Position = UDim2.new(0, start, 0.5, -10)
		tab.label.Position = UDim2.fromOffset(start + 28, 0)
		tab.label.Size = UDim2.new(0, textWidth, 1, 0)
		tab.label.TextXAlignment = Enum.TextXAlignment.Left
	else
		tab.label.Position = UDim2.fromOffset(0, 0)
		tab.label.Size = UDim2.fromScale(1, 1)
		tab.label.TextXAlignment = Enum.TextXAlignment.Center
	end
end

function Module.start()
	local gui = Instance.new("ScreenGui")
	gui.Name = "OfficeHub"
	gui.ResetOnSpawn = false
	gui.DisplayOrder = Layers.hub
	gui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
	gui.Parent = player:WaitForChild("PlayerGui")
	local root = Kit.frame(gui, { Name = "Hub", AnchorPoint = Vector2.new(1, 0), Size = UDim2.fromOffset(W, TAB_H) })
	local scale = Instance.new("UIScale")
	scale.Parent = root
	local tabBar = Kit.frame(root, {
		Name = "Tabs",
		Size = UDim2.fromOffset(2 * TAB_W, TAB_H),
		Position = UDim2.fromScale(1, 0),
		AnchorPoint = Vector2.new(1, 0),
		Visible = false,
	})
	local toggle, _, toggleLabel = Kit.button(root, {
		name = "Toggle",
		text = "<",
		textSize = 24,
		color = Kit.Colors.tealHeader,
		size = UDim2.fromOffset(50, 40),
		position = UDim2.fromScale(1, 0),
		anchor = Vector2.new(1, 0),
	})
	toggle.Visible = false

	-- Window: copper board, header (icon, title, CRT, close), sub-tabs, content, footer.
	local panel = Kit.frame(root, { Name = "Window", Visible = false, Size = UDim2.fromOffset(W, DESKTOP_HEIGHT) })
	local board = Kit.frame(panel, { Name = "Board", Size = UDim2.fromScale(1, 1), ZIndex = 1 })
	local header = box(panel, "Header", Color3.new(1, 1, 1), Color3.fromRGB(150, 100, 60), 12, 3)
	CopperKit.gradient(header, Color3.fromRGB(70, 34, 22), Color3.fromRGB(44, 20, 14))
	local headerIcons: { [string]: Frame } = {}
	local headerKinds: { string } = { "people", "target", "star" }
	for _, kind in headerKinds do
		local glyph = icon(header, kind, 28, Color3.fromRGB(240, 200, 120))
		glyph.Position = UDim2.new(0, 14, 0.5, -14)
		headerIcons[kind] = glyph
	end
	local title = text(header, "", 30, CREAM, TITLE)
	title.Name = "Title"
	local crt = Kit.image(panel, "EI_CRT", { Name = "CRT", ZIndex = 4 })
	local close = Instance.new("TextButton")
	close.Name = "Close"
	close.Text = ""
	close.AutoButtonColor = false
	close.ZIndex = 6
	close.Parent = panel
	local closeCorner = Instance.new("UICorner")
	closeCorner.CornerRadius = UDim.new(1, 0)
	closeCorner.Parent = close
	CopperKit.gradient(close, Color3.fromRGB(226, 70, 60), Color3.fromRGB(150, 24, 24))
	CopperKit.stroke(close, Color3.fromRGB(70, 12, 12), 2)
	local closeMark = text(close, "X", 24, Color3.new(1, 1, 1), TITLE, Enum.TextXAlignment.Center)
	closeMark.Size = UDim2.fromScale(1, 1)

	local subBar = Kit.frame(panel, { Name = "StaffTabs", ZIndex = 3 })
	local content = box(panel, "Content", Color3.new(1, 1, 1), Color3.fromRGB(200, 170, 90), 12, 3)
	CopperKit.gradient(content, Color3.fromRGB(26, 40, 32), Color3.fromRGB(16, 26, 20))
	local scroll = Instance.new("ScrollingFrame")
	scroll.Name = "Entries"
	scroll.BackgroundTransparency = 1
	scroll.BorderSizePixel = 0
	scroll.ScrollBarThickness = 5
	scroll.ScrollBarImageColor3 = K.copperLight
	scroll.CanvasSize = UDim2.new()
	scroll.AutomaticCanvasSize = Enum.AutomaticSize.Y
	scroll.ScrollingDirection = Enum.ScrollingDirection.Y
	scroll.ZIndex = 4
	scroll.Position = UDim2.fromOffset(8, 8)
	scroll.Size = UDim2.new(1, -12, 1, -16)
	scroll.Parent = content
	local layout = Instance.new("UIListLayout")
	layout.SortOrder = Enum.SortOrder.LayoutOrder
	layout.Padding = UDim.new(0, 6)
	layout.Parent = scroll
	local scrollPadding = Instance.new("UIPadding")
	scrollPadding.PaddingTop = UDim.new(0, 2)
	scrollPadding.PaddingLeft = UDim.new(0, 2)
	scrollPadding.PaddingBottom = UDim.new(0, 2)
	scrollPadding.Parent = scroll

	local footer = box(panel, "Footer", Color3.new(1, 1, 1), Color3.fromRGB(150, 100, 60), 12, 3)
	CopperKit.gradient(footer, Color3.fromRGB(60, 30, 20), Color3.fromRGB(40, 18, 12))
	local footerIcon = icon(footer, "people", 22, Color3.fromRGB(230, 220, 200))
	footerIcon.Position = UDim2.new(0, 12, 0.5, -11)
	local footerText = text(footer, "", 18, CREAM, TITLE)
	footerText.Name = "Summary"
	local search = Instance.new("TextBox")
	search.Name = "Search"
	search.Text = ""
	search.PlaceholderText = "Search a player..."
	search.PlaceholderColor3 = Color3.fromRGB(150, 140, 120)
	search.ClearTextOnFocus = false
	search.TextColor3 = CREAM
	search.TextSize = 15
	search.FontFace = LABEL
	search.TextXAlignment = Enum.TextXAlignment.Left
	search.BackgroundColor3 = Color3.fromRGB(24, 20, 16)
	search.ZIndex = 6
	search.Parent = footer
	local searchCorner = Instance.new("UICorner")
	searchCorner.CornerRadius = UDim.new(1, 0)
	searchCorner.Parent = search
	local searchStroke = Instance.new("UIStroke")
	searchStroke.Color = Color3.fromRGB(120, 90, 60)
	searchStroke.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
	searchStroke.Parent = search
	local searchPadding = Instance.new("UIPadding")
	searchPadding.PaddingLeft = UDim.new(0, 12)
	searchPadding.Parent = search

	local menuTabs: { [string]: Tab } = {}
	local subTabs: { [string]: Tab } = {}
	local rows: { GuiObject } = {}
	local collapsed: { [string]: boolean } = {}
	local quotaFolder: Instance? = nil
	local current = ""
	local staffTab = "Staff"
	local mail: { string }? = nil
	local mailKey = ""
	local invoking = false
	local tracking = false
	local nextReset = math.huge
	local touch = false
	local panelMaxHeight = DESKTOP_HEIGHT
	local panelWidth = W
	local refresh: () -> ()
	local requestMail: () -> ()

	-- Rows ------------------------------------------------------------------

	local function row(name: string, height: number, color: Color3?, outline: Color3?): Frame
		local item = box(scroll, name, color or ROW, outline or Color3.fromRGB(70, 74, 64), 10, 4)
		item.Size = UDim2.new(1, -8, 0, height)
		item.LayoutOrder = #rows + 1
		table.insert(rows, item)
		return item
	end

	local function message(value: string)
		local item = row("Message", 46)
		local label = text(item, value, 16, DIM, LABEL)
		label.TextWrapped = true
		label.TextTruncate = Enum.TextTruncate.None
		place(label, 14, 0, -28, 46, 1)
	end

	local function meter(parent: Instance, x: number, y: number, w: number, h: number, ratio: number, color: Color3)
		local rail = box(parent, "Rail", Color3.fromRGB(12, 16, 14), Color3.fromRGB(6, 8, 6), h / 2, 6)
		place(rail, x, y, w, h, if w < 0 then 1 else 0)
		local fill = box(rail, "Fill", color, nil, h / 2, 7)
		fill.Size = UDim2.fromScale(math.clamp(ratio, 0, 1), 1)
		fill.Visible = ratio > 0
	end

	local function eventTitle(): string?
		local value = workspace:GetAttribute("OfficeEventTitle")
		return if typeof(value) == "string" and value:match("%S") then value else nil
	end

	local function layoutTabs(event: string?)
		local count = if event then 3 else 2
		local toggleSpace = if toggle.Visible then 55 else 0
		tabBar.Position = UDim2.new(1, -toggleSpace, 0, 0)
		tabBar.Size = if touch
			then UDim2.fromOffset(TOUCH_TAB_WIDTH, count * (TOUCH_TAB_HEIGHT + TAB_GAP) - TAB_GAP)
			else UDim2.fromOffset(count * (TAB_W + TAB_GAP) - TAB_GAP, TAB_H)
		for index, menu in { "Quota", "Staff", "Event" } do
			local tab = menuTabs[menu]
			tab.button.Position = if touch
				then UDim2.fromOffset(0, (index - 1) * (TOUCH_TAB_HEIGHT + TAB_GAP))
				else UDim2.fromOffset((index - 1) * (TAB_W + TAB_GAP), 0)
			tab.button.Size = if touch
				then UDim2.fromOffset(TOUCH_TAB_WIDTH, TOUCH_TAB_HEIGHT)
				else UDim2.fromOffset(TAB_W, TAB_H)
			layoutTab(tab, if touch then TOUCH_TAB_WIDTH else TAB_W, if touch then 17 else 21)
		end
	end

	local function selectMenu(menu: string)
		current = menu
		scroll.CanvasPosition = Vector2.zero
		refresh()
		if current == "Quota" then
			requestMail()
		end
	end

	local function toggleMenu()
		if not gui.Enabled then
			return
		end
		if current == "" then
			staffTab = "Staff"
			selectMenu("Staff")
		else
			selectMenu("")
		end
	end

	local function chooseTask(id: string)
		if tracking or invoking then
			return
		end
		tracking = true
		task.spawn(function()
			local ok, started, reason = pcall(function()
				return Remotes.func("OfficeMail"):InvokeServer(id)
			end)
			tracking = false
			if ok and started == true then
				current = ""
				refresh()
			elseif current ~= "" then
				local item = row("TrackingStatus", 44, Color3.fromRGB(60, 24, 20), Color3.fromRGB(150, 60, 50))
				item.LayoutOrder = 0
				local label = text(
					item,
					if typeof(reason) == "string" then reason else "The guide is unavailable. Try again.",
					15,
					RED
				)
				label.TextWrapped = true
				place(label, 12, 0, -24, 44, 1)
				scroll.CanvasPosition = Vector2.zero
				task.delay(3, function()
					if item.Parent then
						item:Destroy()
					end
				end)
			end
		end)
	end

	-- Assignment row with a Track button (Quota menu).
	local function taskRow(id: string)
		local taskDef = TaskCatalog.get(id)
		if not taskDef then
			return
		end
		local item = row("Assignment", 44)
		local dot = box(item, "Dot", GOLD, nil, 4, 6)
		place(dot, 14, 18, 8, 8)
		local name = text(item, taskDef.name, 16, CREAM, LABEL)
		place(name, 30, 0, -120, 44, 1)
		local track = Instance.new("TextButton")
		track.Name = "Track"
		track.Text = ""
		track.AutoButtonColor = false
		track.ZIndex = 6
		track.Parent = item
		track.AnchorPoint = Vector2.new(1, 0.5)
		track.Position = UDim2.new(1, -8, 0.5, 0)
		track.Size = UDim2.fromOffset(78, 30)
		local trackCorner = Instance.new("UICorner")
		trackCorner.CornerRadius = UDim.new(1, 0)
		trackCorner.Parent = track
		CopperKit.gradient(track, Color3.fromRGB(48, 124, 86), Color3.fromRGB(22, 72, 48))
		CopperKit.stroke(track, Color3.fromRGB(190, 210, 120), 1.5)
		local label = text(track, "Track", 16, CREAM, TITLE, Enum.TextXAlignment.Center)
		label.Size = UDim2.fromScale(1, 1)
		track.Activated:Connect(function()
			chooseTask(id)
		end)
	end

	-- Menus -----------------------------------------------------------------

	local function renderQuota()
		local quota = quotaFolder
		local found = false
		if quota then
			local reward = quota:GetAttribute("Reward")
			for _, department in Ranks.departments() do
				local target = quota:GetAttribute(department.id .. "Target")
				if typeof(target) ~= "number" or target <= 0 then
					continue
				end
				found = true
				local value = quota:GetAttribute(department.id .. "Done")
				local done = if typeof(value) == "number" then value else 0
				local met = done >= target
				-- Department card: name, reward, total progress.
				local card = row(
					"Quota_" .. department.id,
					92,
					Color3.fromRGB(30, 62, 44),
					if met then MINT else Color3.fromRGB(200, 170, 90)
				)
				DepartmentIcon(
					card,
					department.id,
					26,
					UDim2.new(0, 14, 0, 22),
					K.copperLight,
					Color3.fromRGB(30, 62, 44)
				)
				local name = text(card, `{string.upper(department.name)} QUOTA`, 22, BLUE, TITLE)
				place(name, 48, 6, -140, 30, 1)
				local count = text(
					card,
					`{done} / {target} tasks`,
					18,
					if met then MINT else CREAM,
					TITLE,
					Enum.TextXAlignment.Right
				)
				place(count, -130, 6, 116, 30)
				count.Position = UDim2.new(1, -130, 0, 6)
				if typeof(reward) == "number" then
					local rewardLabel = text(card, `Reward: E${reward} per contributor`, 15, GOLD, ITALIC)
					place(rewardLabel, 48, 36, -60, 20, 1)
				end
				meter(card, 14, 64, -28, 12, done / target, if met then MINT else GOLD)
				-- Jobs counted so far.
				local counts = decode(quota:GetAttribute(department.id .. "Tasks"))
				for _, taskDef in TaskCatalog.forDepartment(department.id) do
					local total = counts[taskDef.id]
					if typeof(total) == "number" and total > 0 then
						local item = row("Contribution", 34)
						local check =
							text(item, "✓", 18, MINT, Font.fromEnum(Enum.Font.GothamBold), Enum.TextXAlignment.Center)
						place(check, 8, 0, 22, 34)
						local label = text(item, taskDef.name, 15, MINT, LABEL)
						place(label, 34, 0, -110, 34, 1)
						local amount = text(item, `{total} done`, 15, CREAM, TITLE, Enum.TextXAlignment.Right)
						amount.Position = UDim2.new(1, -86, 0, 0)
						amount.Size = UDim2.fromOffset(74, 34)
					end
				end
				-- Assignments still available for this department.
				local available = mail
				if not met and OfficeDay.isOpen() and available then
					for _, id in available do
						local taskDef = TaskCatalog.get(id)
						if taskDef and taskDef.department == department.id then
							taskRow(id)
						end
					end
				end
			end
		end
		if not found then
			message("Department quotas are posted when the office opens.")
		end
		local staffCount = 0
		for _, other in Players:GetPlayers() do
			if typeof(other:GetAttribute("Department")) == "string" then
				staffCount += 1
			end
		end
		footerText.Text = `Employees on shift: {staffCount} of {#Players:GetPlayers()}`
	end

	local function renderStaff()
		local filter = string.lower(search.Text)
		local groups: { [string]: { Player } } = {}
		local total = 0
		for _, other in Players:GetPlayers() do
			local id = other:GetAttribute("Department")
			if typeof(id) ~= "string" or not Ranks.department(id) then
				continue
			end
			if
				filter ~= ""
				and not string.find(string.lower(other.Name), filter, 1, true)
				and not string.find(string.lower(other.DisplayName), filter, 1, true)
			then
				continue
			end
			groups[id] = groups[id] or {}
			table.insert(groups[id], other)
			total += 1
		end
		local shown: { string } = {}
		for _, department in Ranks.departments() do
			local members = groups[department.id]
			if not members then
				continue
			end
			table.insert(shown, department.name)
			local function rankOf(member: Player): number
				local value = member:GetAttribute(GameConfig.Attributes.rank)
				return if typeof(value) == "number" then value else 0
			end
			table.sort(members, function(a, b)
				local ra, rb = rankOf(a), rankOf(b)
				if ra ~= rb then
					return ra > rb
				end
				return a.Name:lower() < b.Name:lower()
			end)
			-- Department heading (click to fold).
			local heading =
				row(department.id, if touch then 38 else 48, Color3.fromRGB(22, 30, 26), Color3.fromRGB(200, 170, 90))
			DepartmentIcon(
				heading,
				department.id,
				26,
				UDim2.new(0, 14, 0.5, 0),
				K.copperLight,
				Color3.fromRGB(22, 30, 26)
			)
			local name =
				text(heading, `{string.upper(department.name)}  ·  {#members}`, if touch then 20 else 24, BLUE, TITLE)
			place(name, 50, 0, -90, if touch then 38 else 48, 1)
			local fold = collapsed[department.id] == true
			local chevron = Kit.frame(heading, {
				Name = "Chevron",
				AnchorPoint = Vector2.new(0.5, 0.5),
				Position = UDim2.new(1, -24, 0.5, 0),
				Size = UDim2.fromOffset(18, 12),
				Rotation = if fold then -90 else 0,
				ZIndex = 7,
			})
			for _, side in { -1, 1 } do
				local bar = box(chevron, "Bar", CREAM, nil, 1, 7)
				bar.AnchorPoint = Vector2.new(0.5, 0.5)
				bar.Rotation = -40 * side
				place(bar, 9 + side * 4, 6, 12, 3)
			end
			local hit = Instance.new("TextButton")
			hit.Name = "Fold"
			hit.Text = ""
			hit.BackgroundTransparency = 1
			hit.Size = UDim2.fromScale(1, 1)
			hit.ZIndex = 8
			hit.Parent = heading
			hit.Activated:Connect(function()
				collapsed[department.id] = not fold
				refresh()
			end)
			if fold then
				continue
			end
			for _, member in members do
				local isMe = member == player
				local height = if touch then 52 else 62
				local item = row(
					"Employee",
					height,
					if isMe then Color3.fromRGB(30, 74, 52) else ROW,
					if isMe then Color3.fromRGB(110, 190, 130) else Color3.fromRGB(70, 74, 64)
				)
				local size = height - 12
				local frame = box(item, "Avatar", Color3.fromRGB(40, 36, 30), Color3.fromRGB(230, 180, 60), 8, 6)
				place(frame, 8, 6, size, size)
				local picture = Instance.new("ImageLabel")
				picture.Name = "Picture"
				picture.BackgroundTransparency = 1
				picture.Size = UDim2.fromScale(1, 1)
				picture.ZIndex = 7
				picture.Parent = frame
				local pictureCorner = Instance.new("UICorner")
				pictureCorner.CornerRadius = UDim.new(0, 8)
				pictureCorner.Parent = picture
				avatar(picture, member.UserId)
				local x = 8 + size + 10
				local display = text(item, member.DisplayName, if touch then 18 else 23, CREAM, TITLE)
				place(display, x, 4, 150, height / 2)
				local handle = text(item, `@{member.Name}`, if touch then 14 else 17, if isMe then MINT else DIM, TITLE)
				place(handle, x, height / 2, 150, height / 2 - 6)
				-- Rank badge: title of the current rank, crown for the department head.
				local rawRank = member:GetAttribute(GameConfig.Attributes.rank)
				local value = if typeof(rawRank) == "number" then rawRank else 1
				-- Same rule as the career HUD: the title is capped at the assigned department's head.
				local rank =
					Ranks.get(if value >= department.firstRank then math.min(value, department.lastRank) else value)
				local offset = rank.rank - rank.department.firstRank
				local mark: "crown" | "up" | "down" = if rank.rank >= rank.department.lastRank
					then "crown"
					elseif offset >= 6 then "down"
					else "up"
				local badge = box(item, "Rank", Color3.fromRGB(34, 26, 18), Color3.fromRGB(220, 170, 70), 12, 6)
				local badgeText =
					text(badge, rank.title, if touch then 14 else 17, Color3.fromRGB(250, 220, 140), TITLE)
				local badgeWidth = math.min(if touch then 140 else 200, 36 + #rank.title * (if touch then 7 else 8.5))
				badge.AnchorPoint = Vector2.new(1, 0.5)
				badge.Position = UDim2.new(1, -10, 0.5, 0)
				badge.Size = UDim2.fromOffset(badgeWidth, if touch then 26 else 30)
				local markIcon = rankMark(badge, mark, Color3.fromRGB(250, 200, 70))
				markIcon.Position = UDim2.new(0, 7, 0.5, -9)
				place(badgeText, 30, 0, badgeWidth - 36, if touch then 26 else 30)
			end
		end
		if #rows == 0 then
			message(if filter ~= "" then "No employee matches this search." else "No employees are listed yet.")
		end
		footerText.Text = if #shown == 1
			then `{total} {if total == 1 then "member" else "members"} in {shown[1]}`
			else `{total} {if total == 1 then "member" else "members"} on shift`
	end

	local function renderActivity()
		local headingRow = row("Columns", 30, Color3.fromRGB(22, 30, 26), Color3.fromRGB(120, 100, 60))
		local what = text(headingRow, "What happened", 16, GOLD, TITLE)
		place(what, 14, 0, -100, 30, 1)
		local when = text(headingRow, "Time", 16, GOLD, TITLE, Enum.TextXAlignment.Right)
		when.Position = UDim2.new(1, -80, 0, 0)
		when.Size = UDim2.fromOffset(66, 30)
		local activity = if quotaFolder then decode(quotaFolder:GetAttribute("Activity")) else {}
		local count = 0
		for _, entry in activity do
			if typeof(entry) ~= "table" or typeof(entry.text) ~= "string" then
				continue
			end
			count += 1
			local kind = entry.kind
			local loss = kind == "loss" or (kind == nil and entry.positive == false)
			local color = if kind == "join" or kind == "leave"
				then BLUE
				elseif loss then RED
				else MINT
			-- symbole par type d'entrée : la couleur n'est pas le seul repère
			local glyph = if kind == "join" then "👋" elseif kind == "leave" then "🚪" elseif loss then "📉" else "✅"
			local item = row("Activity", 44)
			local mark = text(item, glyph, 14, color, LABEL, Enum.TextXAlignment.Center)
			place(mark, 4, 0, 22, 44)
			local label = text(item, entry.text, 15, color, LABEL)
			label.TextWrapped = true
			label.TextTruncate = Enum.TextTruncate.AtEnd
			place(label, 28, 0, -112, 44, 1)
			local time = text(
				item,
				if typeof(entry.time) == "string" then entry.time else "",
				15,
				DIM,
				TITLE,
				Enum.TextXAlignment.Right
			)
			time.Position = UDim2.new(1, -84, 0, 0)
			time.Size = UDim2.fromOffset(72, 44)
		end
		if count == 0 then
			message("Nothing has happened in the office yet today.")
		end
	end

	local function renderMail()
		local card = row("JoinGroup", 96, Color3.fromRGB(30, 62, 44), Color3.fromRGB(200, 170, 90))
		local glyph = icon(card, "people", 34, Color3.fromRGB(240, 200, 120))
		glyph.Position = UDim2.fromOffset(16, 16)
		local heading = text(card, "Join our group", 22, CREAM, TITLE)
		place(heading, 62, 10, -76, 28, 1)
		local detail = text(card, "Follow Evil Inc. for updates and perks.", 15, DIM, LABEL)
		place(detail, 62, 38, -76, 20, 1)
		local join = Instance.new("TextButton")
		join.Name = "Join"
		join.Text = ""
		join.AutoButtonColor = false
		join.Interactable = false
		join.Selectable = false
		join.ZIndex = 6
		join.Parent = card
		join.Position = UDim2.fromOffset(62, 62)
		join.Size = UDim2.fromOffset(140, 26)
		local joinCorner = Instance.new("UICorner")
		joinCorner.CornerRadius = UDim.new(1, 0)
		joinCorner.Parent = join
		CopperKit.gradient(join, Color3.fromRGB(80, 76, 70), Color3.fromRGB(50, 48, 44))
		CopperKit.stroke(join, Color3.fromRGB(130, 110, 80), 1.5)
		local joinLabel =
			text(join, "Join · Soon", 15, Color3.fromRGB(220, 210, 190), TITLE, Enum.TextXAlignment.Center)
		joinLabel.Size = UDim2.fromScale(1, 1)
		message("More mail will arrive here soon.")
	end

	local function renderMissions()
		local snapshot = DailyMissions.snapshot(player)
		if not snapshot then
			message("Loading your daily missions…")
			return
		end
		local daily, boundary = DailyMissions.rows(snapshot, false)
		nextReset = boundary
		for _, mission in daily do
			local objective = mission.objective
			local complete = mission.progress >= objective.target
			local item = row("DailyMission", 78, Color3.fromRGB(30, 62, 44), Color3.fromRGB(200, 150, 90))
			local ring = box(
				item,
				"Badge",
				Color3.fromRGB(16, 40, 30),
				if complete then MINT else Color3.fromRGB(120, 150, 130),
				18,
				6
			)
			place(ring, 12, 21, 36, 36)
			local stroke = ring:FindFirstChildOfClass("UIStroke")
			if stroke then
				stroke.Thickness = 2.5
			end
			local mark = text(
				ring,
				if complete then "✓" else "",
				20,
				MINT,
				Font.fromEnum(Enum.Font.GothamBold),
				Enum.TextXAlignment.Center
			)
			mark.Size = UDim2.fromScale(1, 1)
			local name = text(item, string.upper(objective.title), 18, CREAM, TITLE)
			place(name, 58, 4, -150, 24, 1)
			local hint = text(item, objective.hint, 14, CREAM, LABEL)
			place(hint, 58, 27, -70, 20, 1)
			local pay = text(
				item,
				if complete then `E${objective.pay} paid automatically` else `Reward · E${objective.pay}`,
				14,
				GOLD,
				ITALIC
			)
			place(pay, 58, 49, -170, 20, 1)
			local status = text(
				item,
				if complete then "Paid" else `{mission.progress} / {objective.target}`,
				17,
				if complete then MINT else CREAM,
				TITLE,
				Enum.TextXAlignment.Right
			)
			status.Position = UDim2.new(1, -92, 0, 4)
			status.Size = UDim2.fromOffset(80, 24)
			meter(item, 0, 54, 100, 10, mission.progress / objective.target, if complete then MINT else GOLD)
			local rail = item:FindFirstChild("Rail") :: Frame?
			if rail then
				rail.Position = UDim2.new(1, -112, 0, 54)
			end
		end
	end

	-- Layout ----------------------------------------------------------------

	local function drawBoard(width: number, height: number)
		board:ClearAllChildren()
		CopperKit.board(board, Vector2.new(width, height), 18)
	end

	-- Places the window parts for the current menu; returns the content top.
	local function layoutWindow(width: number, height: number, showTabs: boolean, showFooter: boolean): number
		local m = if touch then 8 else 12
		local headerH = if touch then 38 else 52
		local tabH = if touch then 30 else 38
		local footerH = if touch then 34 else 42
		local closeSize = headerH - 6
		local crtW = if touch then 0 else math.floor(headerH * 1.45)
		crt.Visible = crtW > 0
		close.Size = UDim2.fromOffset(closeSize, closeSize)
		close.Position = UDim2.fromOffset(width - m - closeSize, m + 3)
		crt.Position = UDim2.fromOffset(width - m - closeSize - 8 - crtW, m - 2)
		crt.Size = UDim2.fromOffset(crtW, headerH + 4)
		local headerW = width - 2 * m - closeSize - 8 - (if crtW > 0 then crtW + 8 else 0)
		place(header, m, m, headerW, headerH)
		for _, glyph in headerIcons do
			glyph.Size = UDim2.fromOffset(if touch then 22 else 28, if touch then 22 else 28)
			glyph.Position = UDim2.new(0, 12, 0.5, if touch then -11 else -14)
		end
		title.TextSize = if touch then 22 else 30
		place(title, if touch then 42 else 52, 0, headerW - 60, headerH)
		local y = m + headerH + 8
		subBar.Visible = showTabs
		if showTabs then
			place(subBar, m, y, width - 2 * m, tabH)
			local tabW = (width - 2 * m - 3 * 6) / 4
			for index, name in { "Staff", "Activity", "Mail", "Missions" } do
				local tab = subTabs[name]
				tab.button.Position = UDim2.fromOffset((index - 1) * (tabW + 6), 0)
				tab.button.Size = UDim2.fromOffset(tabW, tabH)
				layoutTab(tab, tabW, if touch then 14 else 17)
			end
			y += tabH + 8
		end
		footer.Visible = showFooter
		local bottom = height - m
		if showFooter then
			place(footer, m, height - m - footerH, width - 2 * m, footerH)
			bottom -= footerH + 8
			footerText.TextSize = if touch then 14 else 18
			local searchW = if touch then 0 else math.floor((width - 2 * m) * 0.42)
			search.Visible = searchW > 0 and current == "Staff" and staffTab == "Staff"
			place(footerText, 42, 0, width - 2 * m - 54 - (if search.Visible then searchW + 10 else 0), footerH)
			search.Position = UDim2.fromOffset(width - 2 * m - searchW - 8, 6)
			search.Size = UDim2.fromOffset(searchW, footerH - 12)
		end
		place(content, m, y, width - 2 * m, math.max(40, bottom - y))
		return y
	end

	refresh = function()
		local event = eventTitle()
		if current == "Event" and not event then
			current, staffTab = "Staff", "Staff"
		end
		menuTabs.Event.button.Visible = event ~= nil
		layoutTabs(event)
		for menu, tab in menuTabs do
			paintTab(tab, current == menu)
		end
		panel.Visible = current ~= ""
		tabBar.Visible = panel.Visible or touch
		if toggleLabel then
			toggleLabel.Text = if panel.Visible then ">" else "<"
		end
		if current == "" then
			return
		end
		for _, item in rows do
			item:Destroy()
		end
		table.clear(rows)
		nextReset = math.huge
		local staff = current == "Staff"
		for name, tab in subTabs do
			paintTab(tab, staffTab == name)
		end
		for kind, glyph in headerIcons do
			glyph.Visible = (kind == "people" and staff)
				or (kind == "target" and current == "Quota")
				or (kind == "star" and current == "Event")
		end
		title.Text = if staff then staffTab elseif current == "Quota" then "Today's Quota" else event or "Event"
		local showFooter = current == "Quota" or (staff and staffTab == "Staff")
		local height = panelMaxHeight
		layoutWindow(panelWidth, height, staff, showFooter)
		if current == "Quota" then
			renderQuota()
		elseif current == "Event" then
			local detail = workspace:GetAttribute("OfficeEventDescription")
			local item = row("EventDetails", 140)
			local label = text(item, if typeof(detail) == "string" then detail else event or "", 16, CREAM, LABEL)
			label.TextWrapped = true
			label.TextTruncate = Enum.TextTruncate.None
			label.TextYAlignment = Enum.TextYAlignment.Top
			place(label, 14, 10, -28, 120, 1)
		elseif staffTab == "Staff" then
			renderStaff()
		elseif staffTab == "Activity" then
			renderActivity()
		elseif staffTab == "Mail" then
			renderMail()
		else
			renderMissions()
		end
		if touch then
			-- Shrink the touch window to its content.
			local contentHeight = 0
			for _, item in rows do
				contentHeight += item.Size.Y.Offset
			end
			contentHeight += math.max(0, #rows - 1) * layout.Padding.Offset + 20
			local probe = layoutWindow(panelWidth, panelMaxHeight, staff, showFooter)
			local chrome = probe + (if showFooter then 34 + 8 else 0) + 8
			height = math.min(panelMaxHeight, chrome + contentHeight)
			layoutWindow(panelWidth, height, staff, showFooter)
		end
		panel.Size = UDim2.fromOffset(panelWidth, height)
		drawBoard(panelWidth, height)
	end

	requestMail = function()
		if invoking or tracking then
			return
		end
		invoking = true
		task.spawn(function()
			local ok, result = pcall(function()
				return Remotes.func("OfficeMail"):InvokeServer()
			end)
			invoking = false
			if not ok or typeof(result) ~= "table" then
				return
			end
			table.sort(result)
			local key = table.concat(result, "|")
			if mail and mailKey == key then
				return
			end
			mail, mailKey = result, key
			if current == "Quota" then
				refresh()
			end
		end)
	end

	for _, menu in { "Quota", "Staff", "Event" } do
		local tab =
			makeTab(tabBar, menu, if menu == "Quota" then "target" elseif menu == "Staff" then "people" else "star")
		menuTabs[menu] = tab
		tab.button.Activated:Connect(function()
			Kit.menuClick()
			if touch and current == menu then
				selectMenu("")
				return
			end
			if current == "" and menu == "Staff" then
				staffTab = "Staff"
			end
			selectMenu(menu)
		end)
	end
	for _, name in { "Staff", "Activity", "Mail", "Missions" } do
		local tab = makeTab(
			subBar,
			name,
			if name == "Staff"
				then "people"
				elseif name == "Activity" then "bars"
				elseif name == "Mail" then "mail"
				else "target"
		)
		subTabs[name] = tab
		tab.button.Activated:Connect(function()
			Kit.menuClick()
			staffTab = name
			scroll.CanvasPosition = Vector2.zero
			refresh()
		end)
	end
	search:GetPropertyChangedSignal("Text"):Connect(function()
		if current == "Staff" and staffTab == "Staff" then
			refresh()
		end
	end)
	toggle.Activated:Connect(toggleMenu)
	close.Activated:Connect(function()
		Kit.menuClick()
		selectMenu("")
	end)
	UserInputService.InputBegan:Connect(function(input, handled)
		if handled or UserInputService:GetFocusedTextBox() then
			return
		end
		if input.KeyCode == Enum.KeyCode.Tab then
			toggleMenu()
		elseif current ~= "" and (input.KeyCode == Enum.KeyCode.Escape or input.KeyCode == Enum.KeyCode.ButtonB) then
			selectMenu("")
		end
	end)

	local function resize()
		local viewport = gui.AbsoluteSize
		if viewport.X < 50 or viewport.Y < 50 then
			return
		end
		local settings = ClientSettings.get()
		touch = CopperKit.touchLayout(viewport)
		local input = UserInputService.PreferredInput
		toggle.Visible = not touch
			and (input == Enum.PreferredInput.Gamepad or input == Enum.PreferredInput.MicroGamepad)
		local desktop = CopperKit.desktopScale(viewport)
		local inset = if touch or viewport.X >= 1300 then 8 else math.ceil(133 * desktop + 12)
		local desired = (if touch then 0.75 * CopperKit.touchFactor(viewport) else math.max(0.7, desktop))
			* settings.UiScale
		-- The touch window may use the full height: it is a menu the player closes to move again.
		local touchHeight = viewport.Y - inset - 12
		scale.Scale = math.min(
			desired,
			if touch
				then math.min((viewport.X - 20) / (300 + TOUCH_TAB_WIDTH + TAB_GAP), touchHeight / 300)
				else (viewport.X - 20) / W
		)
		-- The guide card sits under the settings button and pushes the tabs down while visible.
		local cardHeight = player:GetAttribute("GuideCardHeight")
		local shift = if typeof(cardHeight) == "number" and cardHeight > 0 then cardHeight + 6 else 0
		root.Position = UDim2.new(1, -10, 0, inset + shift)
		panelWidth = if touch then math.clamp(viewport.X * 0.46 / scale.Scale, 300, 400) else W
		panelMaxHeight = if touch
			then math.min((touchHeight - shift) / scale.Scale, 520)
			else math.clamp((viewport.Y - inset - shift - 10) / scale.Scale - (TAB_H + 6), 200, DESKTOP_HEIGHT)
		panelMaxHeight = math.max(panelMaxHeight, 150)
		panel.AnchorPoint = Vector2.new(if touch then 1 else 1, 0)
		panel.Position = if touch then UDim2.new(1, -TOUCH_TAB_WIDTH - TAB_GAP, 0, 0) else UDim2.new(1, 0, 0, TAB_H + 6)
		-- Guide card anchor: top right, aligned with the tabs it pushes down.
		player:SetAttribute("OfficeGuideTop", inset)
		player:SetAttribute("OfficeGuideRight", 10)
		gui.Enabled = not settings.HideHud and player:GetAttribute("HideHud") ~= true
			and player:GetAttribute("TutorialHideHub") ~= true
		if not gui.Enabled and current ~= "" then
			selectMenu("")
		else
			refresh()
		end
	end

	local function softRefresh()
		if current ~= "" then
			refresh()
		end
	end
	local members: { [Player]: { RBXScriptConnection } } = {}
	local function bind(other: Player)
		members[other] = {
			other:GetAttributeChangedSignal("Department"):Connect(softRefresh),
			other:GetAttributeChangedSignal(GameConfig.Attributes.rank):Connect(function()
				if current == "Staff" and staffTab == "Staff" then
					softRefresh()
				end
			end),
		}
		softRefresh()
	end
	for _, other in Players:GetPlayers() do
		bind(other)
	end
	Players.PlayerAdded:Connect(bind)
	Players.PlayerRemoving:Connect(function(other)
		local connections = members[other]
		if connections then
			for _, connection in connections do
				connection:Disconnect()
			end
		end
		members[other] = nil
		task.defer(softRefresh)
	end)
	workspace:GetAttributeChangedSignal("OfficeEventTitle"):Connect(refresh)
	workspace:GetAttributeChangedSignal("OfficeEventDescription"):Connect(softRefresh)
	workspace:GetAttributeChangedSignal(OfficeDay.Attributes.phase):Connect(softRefresh)
	player:GetAttributeChangedSignal(Journal.attribute):Connect(softRefresh)
	player:GetAttributeChangedSignal("HideHud"):Connect(resize)
	player:GetAttributeChangedSignal("TutorialHideHub"):Connect(resize)
	player:GetAttributeChangedSignal("GuideCardHeight"):Connect(resize)
	ClientSettings.Changed:Connect(resize)
	gui:GetPropertyChangedSignal("AbsoluteSize"):Connect(resize)
	UserInputService:GetPropertyChangedSignal("PreferredInput"):Connect(resize)
	task.spawn(function()
		local folder = ReplicatedStorage:WaitForChild("DailyQuotas")
		quotaFolder = folder
		folder.AttributeChanged:Connect(function()
			if current == "Quota" or (current == "Staff" and staffTab == "Activity") then
				task.defer(softRefresh)
			end
		end)
		softRefresh()
	end)
	task.spawn(function()
		while gui.Parent do
			task.wait(3)
			if current == "Quota" then
				requestMail()
			elseif workspace:GetServerTimeNow() >= nextReset then
				softRefresh()
			end
		end
	end)
	resize()
	refresh()
end

return Module
