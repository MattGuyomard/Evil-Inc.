--!strict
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
local Ranks = require(Shared.Ranks)
local TaskCatalog = require(Shared.TaskCatalog)
local Remotes = require(Shared.Remotes)
local OfficeDay = require(Shared.OfficeDay)
local Journal = require(Shared.WorkJournal)

local player = Players.LocalPlayer
local C = Kit.Colors
local K = CopperKit.Colors
local W = 406
local TOUCH_TAB_WIDTH = 80
local TOUCH_TAB_HEIGHT = 46
local TAB_GAP = 5
local LIGHT = Color3.fromHex("C4D7BF")
local RED = Color3.fromHex("FF9B85")
local Module = {}

local function decode(value: unknown): any
	if typeof(value) ~= "string" then
		return {}
	end
	local ok, data = pcall(HttpService.JSONDecode, HttpService, value)
	return if ok and typeof(data) == "table" then data else {}
end

function Module.start()
	local gui = Instance.new("ScreenGui")
	gui.Name = "OfficeHub"
	gui.ResetOnSpawn = false
	gui.DisplayOrder = 12
	gui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
	gui.Parent = player:WaitForChild("PlayerGui")
	local root = Kit.frame(gui, { Name = "Hub", AnchorPoint = Vector2.new(1, 0), Size = UDim2.fromOffset(W, 38) })
	local scale = Instance.new("UIScale")
	scale.Parent = root
	local tabBar = Kit.frame(root, {
		Name = "Tabs",
		Size = UDim2.fromOffset(256, 38),
		Position = UDim2.fromScale(1, 0),
		AnchorPoint = Vector2.new(1, 0),
		Visible = false,
	})
	local toggle, _, toggleLabel = Kit.button(root, {
		name = "Toggle",
		text = "<",
		textSize = 24,
		color = C.tealHeader,
		size = UDim2.fromOffset(50, 40),
		position = UDim2.fromScale(1, 0),
		anchor = Vector2.new(1, 0),
	})
	toggle.Visible = false
	local panel = Kit.panel(root, "EI_PanelWood", {
		Name = "Window",
		Position = UDim2.fromOffset(0, 43),
		Size = UDim2.fromOffset(W, 366),
		Visible = false,
	})
	local header = Kit.panel(panel, "EI_PanelDark", {
		Position = UDim2.fromOffset(9, 8),
		Size = UDim2.new(1, -18, 0, 42),
		ImageColor3 = LIGHT,
	})
	local title = Kit.text(header, "", 22, {
		Name = "Title",
		Position = UDim2.fromOffset(12, 0),
		Size = UDim2.new(1, -60, 1, 0),
		FontFace = Kit.titleFont(),
	})
	local close = Kit.button(header, {
		name = "Close",
		text = "X",
		textSize = 17,
		color = C.red,
		position = UDim2.new(1, -39, 0.5, 0),
		anchor = Vector2.new(0, 0.5),
		size = UDim2.fromOffset(34, 34),
	})
	local subBar = Kit.frame(panel, {
		Name = "StaffTabs",
		Position = UDim2.fromOffset(12, 54),
		Size = UDim2.new(1, -24, 0, 34),
	})
	local scroll = Instance.new("ScrollingFrame")
	scroll.Name = "Entries"
	scroll.BackgroundTransparency = 1
	scroll.BorderSizePixel = 0
	scroll.ScrollBarThickness = 5
	scroll.ScrollBarImageColor3 = C.brass
	scroll.CanvasSize = UDim2.new()
	scroll.AutomaticCanvasSize = Enum.AutomaticSize.Y
	scroll.ScrollingDirection = Enum.ScrollingDirection.Y
	scroll.Parent = panel
	local layout = Instance.new("UIListLayout")
	layout.SortOrder = Enum.SortOrder.LayoutOrder
	layout.Padding = UDim.new(0, 6)
	layout.Parent = scroll
	local outer: { [string]: ImageLabel } = {}
	local inner: { [string]: ImageLabel } = {}
	local rows: { GuiObject } = {}
	local quotaFolder: Instance? = nil
	local current = ""
	local staffTab = "Staff"
	local mail: { string }? = nil
	local mailKey = ""
	local invoking = false
	local tracking = false
	local nextReset = math.huge
	local touch = false
	local panelMaxHeight = 366
	local refresh: () -> ()
	local requestMail: () -> ()

	local function row(name: string, height: number): ImageLabel
		local item = Kit.panel(scroll, "EI_PanelDark", {
			Name = name,
			Size = UDim2.new(1, -8, 0, height),
			LayoutOrder = #rows + 1,
			ImageColor3 = LIGHT,
		})
		table.insert(rows, item)
		return item
	end

	local function line(
		parent: Instance,
		value: string,
		y: number,
		height: number,
		color: Color3,
		right: number?
	): TextLabel
		return Kit.text(parent, value, 16, {
			Position = UDim2.fromOffset(12, y),
			Size = UDim2.new(1, -(right or 24), 0, height),
			TextColor3 = color,
			TextWrapped = true,
		})
	end

	local function message(value: string)
		line(row("Message", 48), value, 4, 40, C.creamDim)
	end

	local function meter(parent: Instance, y: number, ratio: number, color: Color3)
		local track = Kit.frame(parent, {
			Position = UDim2.fromOffset(12, y),
			Size = UDim2.new(1, -24, 0, 7),
			BackgroundTransparency = 0,
			BackgroundColor3 = C.track,
		})
		Kit.frame(track, {
			Size = UDim2.fromScale(math.clamp(ratio, 0, 1), 1),
			BackgroundTransparency = 0,
			BackgroundColor3 = color,
		})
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
			else UDim2.fromOffset(count * 120, 38)
		for index, menu in { "Quota", "Staff", "Event" } do
			local button = outer[menu].Parent :: ImageButton
			button.Position = if touch
				then UDim2.fromOffset(0, (index - 1) * (TOUCH_TAB_HEIGHT + TAB_GAP))
				else UDim2.fromOffset((index - 1) * 120, 0)
			button.Size = if touch
				then UDim2.fromOffset(TOUCH_TAB_WIDTH, TOUCH_TAB_HEIGHT)
				else UDim2.fromOffset(116, 38)
		end
	end

	local function selectMenu(menu: string)
		current = menu
		scroll.CanvasPosition = Vector2.zero
		refresh()
		if current == "Quota" or (current == "Staff" and staffTab == "Mail") then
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
				local item = row("TrackingStatus", 44)
				item.LayoutOrder = 0
				line(
					item,
					if typeof(reason) == "string" then reason else "The guide is unavailable. Try again.",
					4,
					36,
					RED
				)
				scroll.CanvasPosition = Vector2.zero
				task.delay(3, function()
					if item.Parent then
						item:Destroy()
					end
				end)
			end
		end)
	end

	local function taskRow(id: string, group: string)
		local taskDef = TaskCatalog.get(id)
		if not taskDef then
			return
		end
		local item = row("Assignment", 57)
		line(item, taskDef.name, 5, 26, C.cream, 106)
		line(item, group, 30, 18, C.creamDim, 106)
		local track = Kit.button(item, {
			name = "Track",
			text = "Track",
			textSize = 16,
			color = C.tealHeader,
			size = UDim2.fromOffset(71, 35),
			position = UDim2.new(1, -81, 0, 11),
		})
		track.Activated:Connect(function()
			chooseTask(id)
		end)
		local hit = Instance.new("TextButton")
		hit.Name = "OpenAssignment"
		hit.Text = ""
		hit.BackgroundTransparency = 1
		hit.Size = UDim2.new(1, -84, 1, 0)
		hit.Selectable = false
		hit.Parent = item
		hit.Activated:Connect(function()
			chooseTask(id)
		end)
	end

	local function renderQuota()
		local quota = quotaFolder
		local found = false
		if quota then
			for _, department in Ranks.departments() do
				local target = quota:GetAttribute(department.id .. "Target")
				if typeof(target) ~= "number" or target <= 0 then
					continue
				end
				if not found then
					local day = quota:GetAttribute("Day") or OfficeDay.day()
					local reward = quota:GetAttribute("Reward")
					if typeof(reward) == "number" then
						line(
							row("Reward", 37),
							`DAY {day}  ·  E${reward} per contributor when the quota is met`,
							3,
							31,
							K.goldText
						)
					end
				end
				found = true
				local value = quota:GetAttribute(department.id .. "Done")
				local done = if typeof(value) == "number" then value else 0
				local item = row("Quota_" .. department.id, 64)
				line(item, department.name, 4, 24, department.color)
				local count = line(item, `{done}/{target} jobs`, 4, 24, if done >= target then K.mint else C.cream)
				count.TextXAlignment = Enum.TextXAlignment.Right
				meter(item, 42, done / target, if done >= target then K.mint else K.goldText)
				local counts = decode(quota:GetAttribute(department.id .. "Tasks"))
				for _, taskDef in TaskCatalog.forDepartment(department.id) do
					local total = counts[taskDef.id]
					if typeof(total) == "number" and total > 0 then
						line(row("Contribution", 34), `{taskDef.name}  ·  {total} counted`, 3, 28, C.creamDim)
					end
				end
				if done < target and OfficeDay.isOpen() then
					for _, id in mail or {} do
						local taskDef = TaskCatalog.get(id)
						if taskDef and taskDef.department == department.id then
							taskRow(id, "Available for this quota")
						end
					end
				end
			end
		end
		if not found then
			message("Department quotas are posted when the office opens.")
		end
	end

	local function renderStaff()
		local groups: { [string]: { Player } } = {}
		for _, other in Players:GetPlayers() do
			local id = other:GetAttribute("Department")
			if typeof(id) ~= "string" or not Ranks.department(id) then
				continue
			end
			groups[id] = groups[id] or {}
			table.insert(groups[id], other)
		end
		for _, department in Ranks.departments() do
			local members = groups[department.id]
			if not members then
				continue
			end
			table.sort(members, function(a, b)
				return a.Name:lower() < b.Name:lower()
			end)
			local heading = row(department.id, if touch then 30 else 40)
			DepartmentIcon(heading, department.id, 24, UDim2.new(0, 11, 0.5, 0), K.copperLight, K.row)
			Kit.text(heading, `{string.upper(department.name)}  ·  {#members}`, 18, {
				Position = UDim2.fromOffset(44, 0),
				Size = UDim2.new(1, -55, 1, 0),
				TextColor3 = department.color,
			})
			for _, member in members do
				local height = if touch then 24 else 35
				line(
					row("Employee", height),
					`@{member.Name}`,
					2,
					height - 4,
					if member == player then K.mint else C.cream
				)
			end
		end
		if #rows == 0 then
			message("No employees are listed yet.")
		end
	end

	local function renderActivity()
		local activity = if quotaFolder then decode(quotaFolder:GetAttribute("Activity")) else {}
		for _, entry in activity do
			local item = row("Activity", 55)
			line(item, entry.text, 4, 47, if entry.positive then K.mint else RED, 97)
			Kit.text(item, entry.time, 14, {
				Position = UDim2.new(1, -79, 0, 0),
				Size = UDim2.fromOffset(67, 55),
				TextXAlignment = Enum.TextXAlignment.Right,
				TextColor3 = C.creamDim,
			})
		end
		if #rows == 0 then
			message("No quota activity recorded today.")
		end
	end

	local function renderMail()
		local item = row("JoinGroup", 56)
		line(item, "Join our group", 6, 44, K.goldText, 147)
		local join = Kit.button(item, {
			name = "Join",
			text = "Join · Soon",
			textSize = 15,
			color = C.tabIdle,
			position = UDim2.new(1, -132, 0, 10),
			size = UDim2.fromOffset(120, 36),
		})
		join.Interactable, join.Selectable = false, false
		if not OfficeDay.isOpen() then
			message("Assignments reopen when the office opens.")
		elseif not mail then
			message("Checking available assignments…")
		elseif #mail == 0 then
			message("No assignments are available right now.")
		else
			for _, id in mail do
				local definition = TaskCatalog.get(id)
				if definition then
					taskRow(id, definition.department)
				end
			end
		end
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
			local item = row("DailyMission", 74)
			line(item, objective.title, 3, 23, C.cream, 97)
			line(item, objective.hint, 25, 28, C.creamDim, 97)
			local count = line(item, `{mission.progress}/{objective.target}`, 6, 19, K.goldText)
			count.TextXAlignment = Enum.TextXAlignment.Right
			meter(item, 57, mission.progress / objective.target, K.mint)
		end
	end

	refresh = function()
		local event = eventTitle()
		if current == "Event" and not event then
			current, staffTab = "Staff", "Staff"
		end
		local eventButton = outer.Event.Parent :: ImageButton
		eventButton.Visible = event ~= nil
		layoutTabs(event)
		for _, menu in { "Quota", "Staff", "Event" } do
			outer[menu].ImageColor3 = if current == menu then C.tealHeader else C.tabIdle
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
		subBar.Visible = staff
		title.Text = if staff then staffTab elseif current == "Quota" then "Today's Quotas" else event or "Event"
		title.TextTruncate = Enum.TextTruncate.AtEnd
		local top = if touch then (if staff then 75 else 45) else (if staff then 94 else 56)
		scroll.Position = UDim2.fromOffset(12, top)
		scroll.Size = UDim2.new(1, -24, 1, -top - 10)
		for tab, skin in inner do
			skin.ImageColor3 = if staffTab == tab then C.tealHeader else C.tabIdle
		end
		if current == "Quota" then
			renderQuota()
		elseif current == "Event" then
			local detail = workspace:GetAttribute("OfficeEventDescription")
			local label = line(
				row("EventDetails", 122),
				if typeof(detail) == "string" then detail else event or "",
				8,
				106,
				C.cream
			)
			label.TextYAlignment = Enum.TextYAlignment.Top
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
			local contentHeight = 0
			for _, item in rows do
				contentHeight += item.Size.Y.Offset
			end
			contentHeight += math.max(0, #rows - 1) * layout.Padding.Offset
			panel.Size = UDim2.fromOffset(panel.Size.X.Offset, math.min(panelMaxHeight, top + contentHeight + 12))
		end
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
			if current == "Quota" or (current == "Staff" and staffTab == "Mail") then
				refresh()
			end
		end)
	end

	for _, menu in { "Quota", "Staff", "Event" } do
		local button, skin = Kit.button(tabBar, {
			name = menu,
			text = menu,
			size = UDim2.fromOffset(116, 38),
			textSize = 19,
			tab = true,
			color = C.tabIdle,
		})
		outer[menu] = skin
		button.Activated:Connect(function()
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
	for index, tab in { "Staff", "Activity", "Mail", "Missions" } do
		local button, skin = Kit.button(subBar, {
			name = tab,
			text = tab,
			textSize = 16,
			tab = true,
			color = C.tabIdle,
			position = UDim2.fromScale((index - 1) / 4, 0),
			size = UDim2.new(1 / 4, -3, 1, 0),
		})
		inner[tab] = skin
		button.Activated:Connect(function()
			staffTab = tab
			scroll.CanvasPosition = Vector2.zero
			refresh()
			if tab == "Mail" then
				requestMail()
			end
		end)
	end
	toggle.Activated:Connect(toggleMenu)
	close.Activated:Connect(function()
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
		local desired = (if touch then 0.9 * CopperKit.touchFactor(viewport) else math.max(0.7, desktop))
			* settings.UiScale
		local touchHeight = viewport.Y * 0.4
		scale.Scale = math.min(
			desired,
			if touch
				then math.min((viewport.X - 20) / (280 + TOUCH_TAB_WIDTH + TAB_GAP), touchHeight / 145)
				else (viewport.X - 20) / W
		)
		root.Position = UDim2.new(1, -10, 0, inset)
		local width = if touch then math.clamp(viewport.X * 0.42 / scale.Scale, 280, 380) else W
		-- Les commandes de course et de saut restent disponibles sous le volet.
		panelMaxHeight = if touch
			then math.min(touchHeight / scale.Scale, 345)
			else math.clamp((viewport.Y - inset - 10) / scale.Scale - 43, 125, 366)
		panel.AnchorPoint = Vector2.new(if touch then 1 else 0, 0)
		panel.Position = if touch then UDim2.new(1, -TOUCH_TAB_WIDTH - TAB_GAP, 0, 0) else UDim2.fromOffset(0, 43)
		panel.Size = UDim2.fromOffset(width, panelMaxHeight)
		header.Size = UDim2.new(1, -18, 0, if touch then 32 else 42)
		close.Size = if touch then UDim2.fromOffset(34, 30) else UDim2.fromOffset(34, 34)
		subBar.Position = UDim2.fromOffset(12, if touch then 43 else 54)
		subBar.Size = UDim2.new(1, -24, 0, if touch then 29 else 34)
		-- Fiche de guidage : sous les onglets sur PC ; à gauche de la colonne
		-- d'onglets sur tactile (Quota et Staff y sont empilés).
		player:SetAttribute("OfficeGuideTop", inset + if touch then 0 else math.ceil(43 * scale.Scale))
		player:SetAttribute(
			"OfficeGuideRight",
			if touch then 10 + math.ceil((TOUCH_TAB_WIDTH + TAB_GAP) * scale.Scale) else 14
		)
		gui.Enabled = not settings.HideHud and player:GetAttribute("HideHud") ~= true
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
	local members: { [Player]: RBXScriptConnection } = {}
	local function bind(other: Player)
		members[other] = other:GetAttributeChangedSignal("Department"):Connect(softRefresh)
		softRefresh()
	end
	for _, other in Players:GetPlayers() do
		bind(other)
	end
	Players.PlayerAdded:Connect(bind)
	Players.PlayerRemoving:Connect(function(other)
		if members[other] then
			members[other]:Disconnect()
			members[other] = nil
		end
		task.defer(softRefresh)
	end)
	workspace:GetAttributeChangedSignal("OfficeEventTitle"):Connect(refresh)
	workspace:GetAttributeChangedSignal("OfficeEventDescription"):Connect(softRefresh)
	workspace:GetAttributeChangedSignal(OfficeDay.Attributes.phase):Connect(softRefresh)
	player:GetAttributeChangedSignal(Journal.attribute):Connect(softRefresh)
	player:GetAttributeChangedSignal("HideHud"):Connect(resize)
	ClientSettings.Changed:Connect(resize)
	gui:GetPropertyChangedSignal("AbsoluteSize"):Connect(resize)
	UserInputService:GetPropertyChangedSignal("PreferredInput"):Connect(resize)
	task.spawn(function()
		quotaFolder = ReplicatedStorage:WaitForChild("DailyQuotas")
		quotaFolder.AttributeChanged:Connect(function()
			if current == "Quota" or (current == "Staff" and staffTab == "Activity") then
				task.defer(softRefresh)
			end
		end)
		softRefresh()
	end)
	task.spawn(function()
		while gui.Parent do
			task.wait(3)
			if current == "Quota" or (current == "Staff" and staffTab == "Mail") then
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
