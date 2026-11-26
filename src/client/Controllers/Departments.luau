--!strict
-- Registre Departments : navigation, affectation et classement répliqué.
local GuiService = game:GetService("GuiService")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local TweenService = game:GetService("TweenService")
local UserInputService = game:GetService("UserInputService")

local Ranks = require(ReplicatedStorage.Shared.Ranks)
local Remotes = require(ReplicatedStorage.Shared.Remotes)
local TaskCatalog = require(ReplicatedStorage.Shared.TaskCatalog)
local ClientSettings = require(script.Parent.Parent.UI.ClientSettings)
local DepartmentsView = require(script.Parent.Parent.UI.DepartmentsView)
local Kit = require(script.Parent.Parent.UI.Kit)
local CopperKit = require(script.Parent.Parent.UI.CopperKit)

-- Hauteur de l'onglet Departments (gui sans inset : y depuis le haut de l'écran).
-- En tactile, juste sous le bouton Missions, lui-même sous le portefeuille
-- (haut gauche) ; au moins à 60 % de la hauteur pour rester au-dessus du stick.
local function drawerY(): (number, number)
	local touch = CopperKit.touchLayout(workspace.CurrentCamera.ViewportSize)
	if not touch then
		return 0.45, 0
	end
	local inset = GuiService:GetGuiInset().Y
	-- bas réel du bouton Missions (gui Feedback, avec inset)
	local bottom = 0
	local playerGui = Players.LocalPlayer:FindFirstChildOfClass("PlayerGui")
	local feedback = playerGui and playerGui:FindFirstChild("Feedback")
	local access = feedback and feedback:FindFirstChild("MissionAccess")
	if access then
		for _, item in access:GetDescendants() do
			if item:IsA("GuiObject") and item.Visible then
				bottom = math.max(bottom, item.AbsolutePosition.Y + item.AbsoluteSize.Y)
			end
		end
	end
	if bottom <= 0 then
		local uiScale = ClientSettings.get().UiScale
		bottom = 8 + 152 * 0.55 * uiScale + 6 + 46 * uiScale
	end
	local belowMissions = inset + bottom + 8 + 34
	local viewport = workspace.CurrentCamera.ViewportSize.Y
	return 0, math.ceil(math.max(viewport * 0.6, belowMissions))
end

local DRAWER_WIDTH = 168

-- Même échelle que les autres HUD : 1920 × 1080 en référence sur PC, facteur
-- tactile sur mobile/tablette.
local function drawerScale(): number
	local viewport = workspace.CurrentCamera.ViewportSize
	local base = if CopperKit.touchLayout(viewport) then CopperKit.touchFactor(viewport) else CopperKit.desktopScale(viewport)
	return base * ClientSettings.get().UiScale
end
local TRANSITION = TweenInfo.new(0.23, Enum.EasingStyle.Cubic, Enum.EasingDirection.Out)
local Module = {}

function Module.start()
	local player = Players.LocalPlayer
	local query = Remotes.func("GetDepartmentBoard")
	local changeDepartment = Remotes.func("ChangeDepartment")
	local departments = Ranks.departments()

	local gui = Instance.new("ScreenGui")
	gui.Name = "DepartmentsMenu"
	gui.ResetOnSpawn = false
	gui.DisplayOrder = 19
	gui.IgnoreGuiInset = true
	gui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling

	local drawer = Kit.panel(gui, "EI_PanelWood", {
		Name = "Drawer", AnchorPoint = Vector2.new(0, 0.5),
		Position = UDim2.new(0, -DRAWER_WIDTH * drawerScale(), drawerY()), Size = UDim2.fromOffset(DRAWER_WIDTH, 68),
	})
	local drawerUIScale = Instance.new("UIScale")
	drawerUIScale.Scale = drawerScale()
	drawerUIScale.Parent = drawer
	-- recalé quand l'écran ou le mode d'entrée change (et une fois les HUD posés)
	local function placeDrawer()
		local s = drawerScale()
		drawerUIScale.Scale = s
		drawer.Position = UDim2.new(0, if drawer.Position.X.Offset < 0 then -DRAWER_WIDTH * s else 0, drawerY())
	end
	task.delay(1, placeDrawer)
	workspace.CurrentCamera:GetPropertyChangedSignal("ViewportSize"):Connect(function()
		task.defer(placeDrawer)
	end)
	UserInputService:GetPropertyChangedSignal("PreferredInput"):Connect(placeDrawer)
	ClientSettings.Changed:Connect(placeDrawer)
	local open = Kit.button(drawer, {
		name = "Departments", text = "Departments", color = Kit.Colors.tabIdle, textSize = 20,
		position = UDim2.fromOffset(7, 6), size = UDim2.fromOffset(154, 55),
	})
	local arrow, _, arrowLabel = Kit.button(drawer, {
		name = "Toggle", text = ">", color = Kit.Colors.tabIdle, textColor = Kit.Colors.amber, textSize = 22,
		anchor = Vector2.new(0, 0.5), position = UDim2.fromScale(1, 0.5), size = UDim2.fromOffset(38, 47),
	})
	assert(arrowLabel)
	open.Selectable = false
	open.NextSelectionRight = arrow

	local overlay = Kit.frame(gui, {
		Name = "Overlay", Size = UDim2.fromScale(1, 1), Visible = false,
	})
	local view = DepartmentsView.new(overlay, departments)
	local dim = Kit.menuBackdrop(overlay, view.window)
	gui.Parent = player:WaitForChild("PlayerGui")

	local drawerOpen = false
	local slide: Tween? = nil
	arrow.Activated:Connect(function()
		drawerOpen = not drawerOpen
		open.Selectable = drawerOpen
		arrow.NextSelectionLeft = if drawerOpen then open else nil
		arrowLabel.Text = if drawerOpen then "<" else ">"
		if slide then slide:Cancel() end
		local position = UDim2.new(0, if drawerOpen then 0 else -DRAWER_WIDTH * drawerScale(), drawerY())
		if GuiService.ReducedMotionEnabled then
			drawer.Position = position
		else
			slide = TweenService:Create(drawer, TRANSITION, { Position = position })
			slide:Play()
		end
	end)

	local selected = 1
	local requestVersion = 0
	local refreshScheduled = false
	local claiming = false
	local errorText: string? = nil
	local previousFocus: GuiObject? = nil

	local function getRank(): number?
		local rank = player:GetAttribute("CareerRank")
		return if typeof(rank) == "number" then rank else nil
	end

	local function updateAccess()
		local department = departments[selected]
		local rank = getRank()
		local access: DepartmentsView.Access = if not rank then "loading"
			elseif rank < department.firstRank then "locked"
			elseif player:GetAttribute("Department") == department.id then "current"
			elseif claiming then "claiming" else "open"
		view.updateAccess(access, department.firstRank, errorText)
		view.updateRank(rank)
	end

	local function refreshBoard(clear: boolean)
		requestVersion += 1
		local version = requestVersion
		local department = departments[selected]
		if clear then view.showBoard({}, "loading", nil) end
		task.spawn(function()
			local ok, rows, scope, personal = pcall(query.InvokeServer, query, department.id)
			if ok and scope == "busy" then
				task.wait(1.05)
				if version ~= requestVersion then return end
				ok, rows, scope, personal = pcall(query.InvokeServer, query, department.id)
			end
			if version ~= requestVersion or not overlay.Visible then return end
			if not ok or typeof(rows) ~= "table" then
				view.showBoard({}, "error", nil)
				return
			end
			view.showBoard(rows, if typeof(scope) == "string" then scope else "error", if typeof(personal) == "number" then personal else nil)
		end)
	end

	local function selectDepartment(index: number)
		selected = index
		errorText = nil
		local department = departments[index]
		local tasks = TaskCatalog.forDepartment(department.id)
		table.sort(tasks, function(a, b)
			return a.minRank < b.minRank or (a.minRank == b.minRank and a.name < b.name)
		end)
		view.selectDepartment(index, department, tasks)
		view.revealTab(index)
		updateAccess()
		refreshBoard(true)
	end
	for index, tab in view.tabs do
		tab.Activated:Connect(function()
			if index ~= selected then selectDepartment(index) end
		end)
		tab.SelectionGained:Connect(function() view.revealTab(index) end)
	end

	view.claim.Activated:Connect(function()
		local department = departments[selected]
		local rank = getRank()
		if claiming or not rank or not Ranks.isUnlocked(rank, department.id) or player:GetAttribute("Department") == department.id then
			return
		end
		local requested = selected
		claiming = true
		errorText = nil
		updateAccess()
		local ok, accepted = pcall(changeDepartment.InvokeServer, changeDepartment, department.id)
		claiming = false
		if overlay.Visible then
			if selected == requested and (not ok or accepted ~= true) and player:GetAttribute("Department") ~= department.id then
				errorText = "Could not claim. Try again."
			end
			updateAccess()
		end
	end)

	local function close()
		if not overlay.Visible then return end
		local focus = GuiService.SelectedObject
		overlay.Visible = false
		drawer.Visible = true
		requestVersion += 1
		if focus and focus:IsDescendantOf(overlay) then
			local target = previousFocus
			GuiService.SelectedObject = if gui.Enabled and target and target.Parent and target.Selectable then target else nil
		end
		previousFocus = nil
	end

	open.Activated:Connect(function()
		if overlay.Visible then return end
		previousFocus = GuiService.SelectedObject
		drawer.Visible = false
		overlay.Visible = true
		selectDepartment(selected)
		if UserInputService.PreferredInput == Enum.PreferredInput.Gamepad
			or UserInputService.PreferredInput == Enum.PreferredInput.MicroGamepad then
			GuiService.SelectedObject = view.tabs[selected]
		end
	end)
	local function dismiss()
		if not overlay.Visible then return end
		close()
		Kit.menuClick()
	end
	view.close.Activated:Connect(dismiss)
	dim.Activated:Connect(dismiss)
	UserInputService.InputBegan:Connect(function(input, processed)
		if overlay.Visible and not processed and (input.KeyCode == Enum.KeyCode.Escape or input.KeyCode == Enum.KeyCode.ButtonB) then
			dismiss()
		end
	end)

	local function applySettings()
		local settings = ClientSettings.get()
		view.setScale(settings.UiScale)
		if settings.HideHud then close() end
		gui.Enabled = not settings.HideHud
	end
	ClientSettings.Changed:Connect(applySettings)
	applySettings()
	for _, attribute in { "CareerRank", "Department" } do
		player:GetAttributeChangedSignal(attribute):Connect(function()
			if overlay.Visible then
				errorText = nil
				updateAccess()
			end
		end)
	end

	local function refreshIfVisible()
		if refreshScheduled or not overlay.Visible or departments[selected].id ~= "Facilities" then return end
		refreshScheduled = true
		task.delay(1.1, function()
			refreshScheduled = false
			if overlay.Visible and departments[selected].id == "Facilities" then refreshBoard(false) end
		end)
	end
	player:GetAttributeChangedSignal("FacilitiesJobsThisSession"):Connect(refreshIfVisible)
	player:GetAttributeChangedSignal("FacilitiesBoardVersion"):Connect(refreshIfVisible)
end

return Module
