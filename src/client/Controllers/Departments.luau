--!strict
-- Menu Departments : registre des départements, travaux et classement.
local Module = {}

function Module.start()
	local Players = game:GetService("Players")
	local ReplicatedStorage = game:GetService("ReplicatedStorage")
	local Remotes = require(ReplicatedStorage.Shared.Remotes)
	local TweenService = game:GetService("TweenService")

	local player = Players.LocalPlayer
	local playerGui = player:WaitForChild("PlayerGui")
	local query = Remotes.func("GetDepartmentBoard")

	local ink = Color3.fromHex("253834")
	local charcoal = Color3.fromHex("162823")
	local paper = Color3.fromHex("F3EBD9")
	local parchment = Color3.fromHex("E9DEC8")
	local muted = Color3.fromHex("526760")
	local brass = Color3.fromHex("D5AF71")
	local white = Color3.fromHex("FFF7E5")
	local transition = TweenInfo.new(0.23, Enum.EasingStyle.Cubic, Enum.EasingDirection.Out)

	local Ranks = require(ReplicatedStorage.Shared.Ranks)
	local departments = {}
	for _, department in Ranks.departments() do
		table.insert(departments, { id = department.id, name = department.name, color = department.color:ToHex(), code = department.code, firstRank = department.firstRank })
	end
	type Row = { userId: number, name: string, count: number }

	local function frame(parent: Instance, name: string, color: Color3): Frame
		local panel = Instance.new("Frame")
		panel.Name = name
		panel.BorderSizePixel = 0
		panel.BackgroundColor3 = color
		panel.Parent = parent
		return panel
	end

	local function label(parent: Instance, name: string, value: string, size: number, color: Color3, font: Enum.Font?): TextLabel
		local item = Instance.new("TextLabel")
		item.Name = name
		item.BackgroundTransparency = 1
		item.Text = value
		item.TextSize = size
		item.TextColor3 = color
		item.Font = font or Enum.Font.GothamMedium
		item.TextXAlignment = Enum.TextXAlignment.Left
		item.Parent = parent
		return item
	end

	local function button(parent: Instance, name: string, value: string): TextButton
		local item = Instance.new("TextButton")
		item.Name = name
		item.Text = value
		item.TextColor3 = white
		item.TextSize = 15
		item.Font = Enum.Font.GothamMedium
		item.BackgroundColor3 = ink
		item.BorderSizePixel = 0
		item.Parent = parent
		return item
	end

	local function scroller(parent: Instance, name: string): ScrollingFrame
		local scroll = Instance.new("ScrollingFrame")
		scroll.Name = name
		scroll.BackgroundTransparency = 1
		scroll.BorderSizePixel = 0
		scroll.ScrollBarThickness = 4
		scroll.ScrollBarImageColor3 = muted
		scroll.CanvasSize = UDim2.fromOffset(0, 0)
		scroll.Parent = parent
		return scroll
	end

	local gui = Instance.new("ScreenGui")
	gui.Name = "DepartmentsMenu"
	gui.ResetOnSpawn = false
	gui.DisplayOrder = 5
	gui.Parent = playerGui

	local drawer = frame(gui, "Drawer", charcoal)
	drawer.AnchorPoint = Vector2.new(0, 0.5)
	drawer.Size = UDim2.fromOffset(164, 74)
	drawer.Position = UDim2.new(0, -164, 0.45, 0)
	local open = button(drawer, "Departments", "Departments")
	open.Size = UDim2.new(1, -16, 1, -16)
	open.Position = UDim2.fromOffset(8, 8)
	local arrow = button(drawer, "Toggle", "›")
	arrow.Size = UDim2.fromOffset(40, 46)
	arrow.Position = UDim2.new(1, 0, 0.5, -23)
	arrow.TextSize = 25
	arrow.TextColor3 = brass

	local overlay = frame(gui, "Overlay", charcoal)
	overlay.Size = UDim2.fromScale(1, 1)
	overlay.BackgroundTransparency = 0.3
	overlay.Active = true
	overlay.Visible = false

	local window = frame(overlay, "Registry", paper)
	window.AnchorPoint = Vector2.new(0.5, 0.5)
	window.Position = UDim2.fromScale(0.5, 0.5)
	window.Size = UDim2.fromScale(0.9, 0.82)
	local limit = Instance.new("UISizeConstraint")
	limit.MaxSize = Vector2.new(890, 560)
	limit.Parent = window
	local header = frame(window, "Header", charcoal)
	header.Size = UDim2.new(1, 0, 0, 54)
	local heading = label(header, "Title", "Departments", 22, white, Enum.Font.GothamBold)
	heading.Position = UDim2.fromOffset(18, 0)
	heading.Size = UDim2.new(1, -72, 1, 0)
	local close = button(header, "Close", "×")
	close.AnchorPoint = Vector2.new(1, 0.5)
	close.Position = UDim2.new(1, -10, 0.5, 0)
	close.Size = UDim2.fromOffset(38, 38)
	close.TextSize = 23

	local navigation = scroller(window, "DepartmentList")
	navigation.AutomaticCanvasSize = Enum.AutomaticSize.Y
	local navLayout = Instance.new("UIListLayout")
	navLayout.Padding = UDim.new(0, 5)
	navLayout.SortOrder = Enum.SortOrder.LayoutOrder
	navLayout.Parent = navigation
	local tabs: { TextButton } = {}
	for index, department in departments do
		local tab = button(navigation, department.name, department.code .. "   " .. department.name)
		tab.LayoutOrder = index
		tab.TextXAlignment = Enum.TextXAlignment.Left
		tab.TextSize = 13
		tab.TextWrapped = true
		local inset = Instance.new("UIPadding")
		inset.PaddingLeft = UDim.new(0, 10)
		inset.PaddingRight = UDim.new(0, 7)
		inset.Parent = tab
		tabs[index] = tab
	end

	local content = scroller(window, "Details")
	content.AutomaticCanvasSize = Enum.AutomaticSize.Y
	local accent = frame(content, "Accent", brass)
	accent.Size = UDim2.new(1, -6, 0, 5)
	local name = label(content, "DepartmentName", "", 22, ink, Enum.Font.GothamBold)
	name.Position = UDim2.fromOffset(0, 13)
	name.Size = UDim2.new(1, -200, 0, 38)
	name.TextWrapped = true
	local assign = button(content, "Assign", "")
	assign.AnchorPoint = Vector2.new(1, 0)
	assign.Position = UDim2.new(1, -8, 0, 15)
	assign.Size = UDim2.fromOffset(180, 34)
	assign.TextSize = 13
	local TaskCatalog = require(ReplicatedStorage.Shared.TaskCatalog)
	local changeDepartment = Remotes.func("ChangeDepartment")
	local jobs = frame(content, "Jobs", parchment)
	local scores = frame(content, "Leaderboard", parchment)

	local function cardTitle(card: Frame, value: string)
		local text = label(card, "Title", value, 15, ink, Enum.Font.GothamBold)
		text.Position = UDim2.fromOffset(12, 4)
		text.Size = UDim2.new(1, -24, 0, 31)
	end

	cardTitle(jobs, "Travaux débloqués")
	cardTitle(scores, "Top 5")
	local taskRow = label(jobs, "AvailableWork", "", 14, ink)
	taskRow.Position = UDim2.fromOffset(12, 40)
	taskRow.Size = UDim2.new(1, -24, 1, -46)
	taskRow.TextYAlignment = Enum.TextYAlignment.Top
	taskRow.TextWrapped = true
	local scoreStatus = label(scores, "Scope", "", 12, muted)
	scoreStatus.Position = UDim2.fromOffset(12, 33)
	scoreStatus.Size = UDim2.new(1, -24, 0, 24)
	scoreStatus.TextWrapped = true
	local scoreRows: { TextLabel } = {}
	local scoreCounts: { TextLabel } = {}
	for place = 1, 5 do
		local row = frame(scores, "Place" .. place, if place % 2 == 0 then parchment else paper)
		row.Position = UDim2.new(0, 8, 0, 61 + (place - 1) * 29)
		row.Size = UDim2.new(1, -16, 0, 28)
		local who = label(row, "Employee", "", 13, ink)
		who.Position = UDim2.fromOffset(7, 0)
		who.Size = UDim2.new(1, -63, 1, 0)
		who.TextTruncate = Enum.TextTruncate.AtEnd
		local count = label(row, "Jobs", "", 13, ink, Enum.Font.GothamBold)
		count.Position = UDim2.new(1, -52, 0, 0)
		count.Size = UDim2.fromOffset(45, 28)
		count.TextXAlignment = Enum.TextXAlignment.Right
		scoreRows[place] = who
		scoreCounts[place] = count
	end

	local function layout()
		local narrow = window.AbsoluteSize.X < 630
		navigation.Position = UDim2.fromOffset(12, 66)
		navigation.Size = if narrow then UDim2.new(1, -24, 0, 49) else UDim2.new(0, 176, 1, -78)
		navigation.AutomaticCanvasSize = if narrow then Enum.AutomaticSize.X else Enum.AutomaticSize.Y
		navigation.ScrollingDirection = if narrow then Enum.ScrollingDirection.X else Enum.ScrollingDirection.Y
		navLayout.FillDirection = if narrow then Enum.FillDirection.Horizontal else Enum.FillDirection.Vertical
		for _, tab in tabs do
			tab.Size = if narrow then UDim2.fromOffset(137, 43) else UDim2.new(1, -6, 0, 43)
		end
		content.Position = if narrow then UDim2.fromOffset(12, 127) else UDim2.fromOffset(200, 66)
		content.Size = if narrow then UDim2.new(1, -24, 1, -139) else UDim2.new(1, -212, 1, -78)
		jobs.Position = UDim2.fromOffset(0, 56)
		jobs.Size = if narrow then UDim2.new(1, -6, 0, 100) else UDim2.new(0.43, -7, 0, 212)
		scores.Position = if narrow then UDim2.fromOffset(0, 166) else UDim2.new(0.43, 2, 0, 56)
		scores.Size = if narrow then UDim2.new(1, -6, 0, 212) else UDim2.new(0.57, -8, 0, 212)
	end
	window:GetPropertyChangedSignal("AbsoluteSize"):Connect(layout)
	layout()

	local drawerOpen = false
	local slide: Tween? = nil
	arrow.Activated:Connect(function()
		drawerOpen = not drawerOpen
		arrow.Text = if drawerOpen then "‹" else "›"
		if slide then slide:Cancel() end
		slide = TweenService:Create(drawer, transition, {
			Position = UDim2.new(0, if drawerOpen then 0 else -164, 0.45, 0),
		})
		slide:Play()
	end)

	local selected = 1
	local requestVersion = 0
	local refreshScheduled = false

	local function showRows(rows: { Row })
		for place, labelItem in scoreRows do
			local item = rows[place]
			labelItem.Text = if item then ("%02d   %s"):format(place, item.name) else ""
			scoreCounts[place].Text = if item then tostring(item.count) else ""
		end
	end

	local function refresh()
		requestVersion += 1
		local version = requestVersion
		local department = departments[selected]
		if department.name ~= "Facilities" then
			scoreStatus.Text = "Aucun travail terminé"
			showRows({})
			return
		end
		scoreStatus.Text = "Chargement…"
		task.spawn(function()
			local ok, rows, scope = pcall(query.InvokeServer, query, department.name)
			if ok and scope == "busy" then
				task.wait(1.05)
				if version ~= requestVersion then return end
				ok, rows, scope = pcall(query.InvokeServer, query, department.name)
			end
			if version ~= requestVersion or not overlay.Visible then return end
			if not ok or not rows then
				scoreStatus.Text = "Classement indisponible"
				return
			end
			showRows(rows)
			if scope == "session" or scope == "fallback" then
				scoreStatus.Text = if #rows == 0 then "Session · aucun score" else "Classement de la session"
			elseif scope == "delayed" then
				scoreStatus.Text = "Classement global · mise à jour en attente"
			else
				scoreStatus.Text = if #rows == 0 then "Global · aucun score" else "Classement global"
			end
		end)
	end

	local function selectDepartment(index: number)
		selected = index
		local department = departments[index]
		name.Text = department.name
		accent.BackgroundColor3 = Color3.fromHex(department.color)
		local rank = player:GetAttribute("CareerRank")
		rank = if typeof(rank) == "number" then rank else 1
		local lines = {}
		for _, definition in TaskCatalog.forDepartment(department.id) do
			local lock = if rank >= definition.minRank then "" else "  🔒"
			table.insert(lines, `• {definition.name} — rang {definition.minRank}{lock}`)
		end
		taskRow.Text = if #lines > 0 then table.concat(lines, "\n") else "Aucun travail pour l'instant."
		local current = player:GetAttribute("Department")
		if current == department.id then
			assign.Text = "Affectation actuelle"
			assign.BackgroundColor3 = muted
			assign.AutoButtonColor = false
		elseif rank >= department.firstRank then
			assign.Text = "Rejoindre ce département"
			assign.BackgroundColor3 = ink
			assign.AutoButtonColor = true
		else
			assign.Text = `🔒 Rang {department.firstRank} requis`
			assign.BackgroundColor3 = muted
			assign.AutoButtonColor = false
		end
		for i, tab in tabs do
			tab.BackgroundColor3 = if i == index then brass else ink
			tab.TextColor3 = if i == index then charcoal else white
		end
		showRows({})
		content.CanvasPosition = Vector2.zero
		refresh()
	end
	for index, tab in tabs do
		tab.Activated:Connect(function() selectDepartment(index) end)
	end
	local assigning = false
	assign.Activated:Connect(function()
		local department = departments[selected]
		local rank = player:GetAttribute("CareerRank")
		if assigning or typeof(rank) ~= "number" or rank < department.firstRank or player:GetAttribute("Department") == department.id then
			return
		end
		assigning = true
		pcall(changeDepartment.InvokeServer, changeDepartment, department.id)
		assigning = false
	end)
	local function reselect()
		if overlay.Visible then
			selectDepartment(selected)
		end
	end
	player:GetAttributeChangedSignal("CareerRank"):Connect(reselect)
	player:GetAttributeChangedSignal("Department"):Connect(reselect)

	open.Activated:Connect(function()
		overlay.Visible = true
		selectDepartment(selected)
	end)
	close.Activated:Connect(function()
		overlay.Visible = false
		requestVersion += 1
	end)

	local function refreshIfVisible()
		if refreshScheduled or not overlay.Visible or selected ~= 1 then return end
		refreshScheduled = true
		task.delay(1.1, function()
			refreshScheduled = false
			if overlay.Visible and selected == 1 then refresh() end
		end)
	end
	player:GetAttributeChangedSignal("FacilitiesJobsThisSession"):Connect(refreshIfVisible)
	player:GetAttributeChangedSignal("FacilitiesBoardVersion"):Connect(refreshIfVisible)
end

return Module
