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
local ProfileView = require(script.Parent.Parent.UI.ProfileView)
local BranchView = require(script.Parent.Parent.UI.BranchView)
local MissionRegister = require(script.Parent.Parent.UI.MissionRegister)
local MobileLauncher = require(script.Parent.Parent.UI.MobileLauncher)
local LauncherIcons = require(script.Parent.Parent.UI.LauncherIcons)
local TopBarMenus = require(script.Parent.Parent.UI.TopBarMenus)
local Kit = require(script.Parent.Parent.UI.Kit)
local CopperKit = require(script.Parent.Parent.UI.CopperKit)

local DRAWER_WIDTH = 232
local DRAWER_HEIGHT = 352
local DRAWER_DESTINATIONS = { "Branch", "Missions", "Profile", "Departments", "Skills" }

local function drawerScale(): number
	local viewport = workspace.CurrentCamera.ViewportSize
	return CopperKit.desktopScale(viewport) * ClientSettings.get().UiScale
end
local TRANSITION = TweenInfo.new(0.23, Enum.EasingStyle.Cubic, Enum.EasingDirection.Out)
local Module = {}

local function handleLayer(
	parent: Instance,
	name: string,
	x: number,
	y: number,
	width: number,
	height: number,
	top: string,
	bottom: string
)
	local frame = Kit.frame(parent, {
		Name = name,
		Position = UDim2.fromOffset(x, y),
		Size = UDim2.fromOffset(width, height),
		BackgroundTransparency = 0,
	})
	local corner = Instance.new("UICorner")
	corner.CornerRadius = UDim.new(0, math.floor(width / 2))
	corner.Parent = frame
	local gradient = Instance.new("UIGradient")
	gradient.Color = ColorSequence.new(Color3.fromHex(top), Color3.fromHex(bottom))
	gradient.Rotation = 100
	gradient.Parent = frame
end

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
		Name = "Drawer",
		AnchorPoint = Vector2.new(0, 0.5),
		Position = UDim2.new(0, -DRAWER_WIDTH * drawerScale(), 0.45, 0),
		Size = UDim2.fromOffset(DRAWER_WIDTH, DRAWER_HEIGHT),
		SliceScale = 0.8,
	})
	local drawerUIScale = Instance.new("UIScale")
	drawerUIScale.Scale = drawerScale()
	drawerUIScale.Parent = drawer
	Kit.image(drawer, "EI_Emblem", {
		Name = "Emblem",
		Position = UDim2.fromOffset(87, 287),
		Size = UDim2.fromOffset(66, 49),
		ImageColor3 = Color3.fromHex("AD7950"),
		ImageTransparency = 0.33,
	})
	Kit.stripes(drawer, table.create(3, Color3.fromHex("856955")), {
		Name = "DecorativeStripes",
		Position = UDim2.fromOffset(157, 307),
		Size = UDim2.fromOffset(57, 23),
	})
	local arrow, handle = Kit.button(drawer, {
		name = "Toggle",
		color = Kit.Colors.tabIdle,
		anchor = Vector2.new(0, 0.5),
		position = UDim2.fromScale(1, 0.5),
		size = UDim2.fromOffset(49, 84),
	})
	handle.ImageTransparency = 1
	handle.ClipsDescendants = true
	handleLayer(handle, "Shadow", -20, 2, 68, 82, "352D28", "14110E")
	handleLayer(handle, "CopperRim", -20, 0, 66, 80, "E3C1AA", "796252")
	handleLayer(handle, "InnerBevel", -20, 2, 63, 76, "948174", "251C18")
	handleLayer(handle, "Face", -20, 6, 58, 68, "554D45", "302824")
	local chevron = Kit.frame(handle, {
		Name = "Chevron",
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.fromOffset(20, 40),
		Size = UDim2.fromOffset(17, 25),
	})
	for index = 0, 1 do
		local up = index == 0
		local stroke = Kit.frame(chevron, {
			Name = if up then "Upper" else "Lower",
			Position = UDim2.fromOffset(0, if up then 6 else 14),
			Size = UDim2.fromOffset(17, 5),
			Rotation = if up then 39 else -39,
			BackgroundColor3 = Color3.fromHex("FFD177"),
			BackgroundTransparency = 0,
		})
		local corner = Instance.new("UICorner")
		corner.CornerRadius = UDim.new(1, 0)
		corner.Parent = stroke
	end
	local drawerButtons: { [string]: ImageButton } = {}
	local selectable: { ImageButton } = {}
	local selectedDestination = "Departments"
	local pointerDestination: string? = nil
	local focusedDestination: string? = nil
	local skins: { [string]: ImageLabel } = {}
	local markers: { [string]: Frame } = {}
	local function highlightDrawer()
		local active = pointerDestination or focusedDestination or selectedDestination
		for label, skin in skins do
			skin.ImageColor3 = if label == active then Kit.Colors.red else Kit.Colors.tabIdle
			markers[label].Visible = label == active
		end
	end
	for i, label in DRAWER_DESTINATIONS do
		local available = label ~= "Skills"
		local button, skin = Kit.button(drawer, {
			name = label,
			color = Kit.Colors.tabIdle,
			position = UDim2.fromOffset(15, 17 + (i - 1) * 54),
			size = UDim2.fromOffset(DRAWER_WIDTH - 30, 50),
		})
		button.Interactable, button.Selectable = available, false
		drawerButtons[label] = button
		LauncherIcons.draw(skin, label, UDim2.new(0, 23, 0.5, 0), Vector2.new(0, 0.5), false)
		Kit.text(skin, label, 24, {
			Name = "Label",
			Position = UDim2.fromOffset(69, 0),
			Size = UDim2.new(1, -74, 1, 0),
			TextColor3 = if available then Kit.Colors.cream else Kit.Colors.creamDim,
		})
		if available then
			skins[label] = skin
			markers[label] = Kit.frame(button, {
				Name = "ActiveMarker",
				Position = UDim2.new(0, -1, 0.19, 0),
				Size = UDim2.new(0, 4, 0.62, 0),
				BackgroundColor3 = Kit.Colors.amber,
				BackgroundTransparency = 0,
			})
			local previous = selectable[#selectable]
			if previous then
				previous.NextSelectionDown = button
				button.NextSelectionUp = previous
			end
			table.insert(selectable, button)
			button.NextSelectionRight = arrow
			button.MouseEnter:Connect(function()
				pointerDestination = label
				highlightDrawer()
			end)
			button.MouseLeave:Connect(function()
				if pointerDestination == label then
					pointerDestination = nil
				end
				highlightDrawer()
			end)
			button.SelectionGained:Connect(function()
				focusedDestination = label
				highlightDrawer()
			end)
			button.SelectionLost:Connect(function()
				if focusedDestination == label then
					focusedDestination = nil
				end
				highlightDrawer()
			end)
		end
	end
	highlightDrawer()

	local overlay = Kit.frame(gui, {
		Name = "Overlay",
		Size = UDim2.fromScale(1, 1),
		Visible = false,
	})
	local view = DepartmentsView.new(overlay, departments)
	local dim = Kit.menuBackdrop(overlay, view.window)
	local profileOverlay = Kit.frame(gui, {
		Name = "ProfileOverlay",
		Size = UDim2.fromScale(1, 1),
		Visible = false,
	})
	local profile = ProfileView.new(profileOverlay, player)
	local profileDim = Kit.menuBackdrop(profileOverlay, profile.window)
	local branchOverlay = Kit.frame(gui, {
		Name = "BranchOverlay",
		Size = UDim2.fromScale(1, 1),
		Visible = false,
	})
	local branch = BranchView.new(branchOverlay, player)
	local branchDim = Kit.menuBackdrop(branchOverlay, branch.window)
	local missionsOverlay = Kit.frame(gui, {
		Name = "MissionsOverlay",
		Size = UDim2.fromScale(1, 1),
		Visible = false,
	})
	local close: () -> ()
	local missions = MissionRegister.new(missionsOverlay, function()
		close()
	end)
	local missionsDim = Kit.menuBackdrop(missionsOverlay, missions.window)
	local playerGui = player:WaitForChild("PlayerGui")
	gui.Parent = playerGui
	local launcher = MobileLauncher.mount(playerGui)

	local drawerOpen = false
	local slide: Tween? = nil
	local activeOverlay: Frame? = nil
	local function placeDrawer()
		local s = drawerScale()
		local touch = CopperKit.touchLayout(workspace.CurrentCamera.ViewportSize)
		if slide then
			slide:Cancel()
		end
		drawerUIScale.Scale = s
		drawer.Position = UDim2.new(0, if drawerOpen then 0 else -DRAWER_WIDTH * s, 0.45, 0)
		drawer.Visible = not touch and not activeOverlay
		if not drawer.Visible then
			pointerDestination = nil
			highlightDrawer()
		end
		local settings = ClientSettings.get()
		launcher.layout(
			settings.UiScale,
			touch and not activeOverlay and not settings.HideHud and player:GetAttribute("HideHud") ~= true
		)
	end
	workspace.CurrentCamera:GetPropertyChangedSignal("ViewportSize"):Connect(function()
		task.defer(placeDrawer)
	end)
	launcher.gui:GetPropertyChangedSignal("AbsoluteSize"):Connect(placeDrawer)
	UserInputService:GetPropertyChangedSignal("PreferredInput"):Connect(placeDrawer)
	ClientSettings.Changed:Connect(placeDrawer)
	local function toggleDrawer()
		drawerOpen = not drawerOpen
		for _, button in selectable do
			button.Selectable = drawerOpen
		end
		arrow.NextSelectionLeft = if drawerOpen then drawerButtons[selectedDestination] else arrow
		if not drawerOpen then
			pointerDestination = nil
			highlightDrawer()
		end
		chevron.Rotation = if drawerOpen then 180 else 0
		if slide then
			slide:Cancel()
		end
		local scale = drawerScale()
		local position = UDim2.new(0, if drawerOpen then 0 else -DRAWER_WIDTH * scale, 0.45, 0)
		if GuiService.ReducedMotionEnabled then
			drawer.Position = position
		else
			local tween = TweenService:Create(drawer, TRANSITION, { Position = position })
			slide = tween
			tween:Play()
		end
	end
	arrow.Activated:Connect(toggleDrawer)
	placeDrawer()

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
		local access: DepartmentsView.Access = if not rank
			then "loading"
			elseif rank < department.firstRank then "locked"
			elseif player:GetAttribute("Department") == department.id then "current"
			elseif claiming then "claiming"
			else "open"
		view.updateAccess(access, department.firstRank, errorText)
		view.updateRank(rank)
	end

	local function refreshBoard(clear: boolean)
		requestVersion += 1
		local version = requestVersion
		local department = departments[selected]
		if clear then
			view.showBoard({}, "loading", nil)
		end
		task.spawn(function()
			local ok, rows, scope, personal = pcall(query.InvokeServer, query, department.id)
			if ok and scope == "busy" then
				task.wait(1.05)
				if version ~= requestVersion then
					return
				end
				ok, rows, scope, personal = pcall(query.InvokeServer, query, department.id)
			end
			if version ~= requestVersion or not overlay.Visible then
				return
			end
			if not ok or typeof(rows) ~= "table" then
				view.showBoard({}, "error", nil)
				return
			end
			view.showBoard(
				rows,
				if typeof(scope) == "string" then scope else "error",
				if typeof(personal) == "number" then personal else nil
			)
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
			if index ~= selected then
				selectDepartment(index)
			end
		end)
		tab.SelectionGained:Connect(function()
			view.revealTab(index)
		end)
	end

	view.claim.Activated:Connect(function()
		local department = departments[selected]
		local rank = getRank()
		if
			claiming
			or not rank
			or not Ranks.isUnlocked(rank, department.id)
			or player:GetAttribute("Department") == department.id
		then
			return
		end
		local requested = selected
		claiming = true
		errorText = nil
		updateAccess()
		local ok, accepted = pcall(changeDepartment.InvokeServer, changeDepartment, department.id)
		claiming = false
		if overlay.Visible then
			if
				selected == requested
				and (not ok or accepted ~= true)
				and player:GetAttribute("Department") ~= department.id
			then
				errorText = "Could not claim. Try again."
			end
			updateAccess()
		end
	end)

	close = function()
		local current = activeOverlay
		if not current then
			return
		end
		local focus = GuiService.SelectedObject
		current.Visible = false
		activeOverlay = nil
		placeDrawer()
		requestVersion += 1
		if focus and focus:IsDescendantOf(current) then
			local target = previousFocus
			GuiService.SelectedObject = if gui.Enabled
					and target
					and target.Parent
					and target.Selectable
				then target
				else nil
		end
		previousFocus = nil
	end

	local function show(panel: Frame, openView: () -> (), preferredFocus: GuiObject)
		if activeOverlay then
			return
		end
		previousFocus = GuiService.SelectedObject
		activeOverlay = panel
		placeDrawer()
		panel.Visible = true
		openView()
		if
			UserInputService.PreferredInput == Enum.PreferredInput.Gamepad
			or UserInputService.PreferredInput == Enum.PreferredInput.MicroGamepad
		then
			GuiService.SelectedObject = preferredFocus
		end
	end
	local function showDepartments()
		show(overlay, function()
			selectDepartment(selected)
		end, view.tabs[selected])
	end
	local function showProfile()
		show(profileOverlay, function()
			profile.resize(ClientSettings.get().UiScale)
			profile.selectTab(1)
		end, profile.firstTab)
	end
	local function showBranch()
		show(branchOverlay, function()
			branch.resize(ClientSettings.get().UiScale)
			branch.open()
		end, branch.firstTab)
	end
	local function showMissions()
		if not gui.Enabled or player:GetAttribute("HideHud") == true then
			return
		end
		show(missionsOverlay, function()
			missions.resize(ClientSettings.get().UiScale)
			missions.open()
		end, missions.firstTab)
	end
	local destinations: { [string]: () -> () } = {
		Branch = showBranch,
		Missions = showMissions,
		Profile = showProfile,
		Departments = showDepartments,
	}
	for name, activate in destinations do
		drawerButtons[name].Activated:Connect(function()
			selectedDestination = name
			arrow.NextSelectionLeft = drawerButtons[name]
			highlightDrawer()
			activate()
		end)
		launcher.buttons[name].Activated:Connect(activate)
	end
	for _, name in { "Invite", "Rewards", "Notes" } do
		launcher.buttons[name].Activated:Connect(function()
			launcher.close()
			TopBarMenus.shortcutRequested:Fire(name)
		end)
	end
	player:GetAttributeChangedSignal("HideHud"):Connect(function()
		if activeOverlay == missionsOverlay and player:GetAttribute("HideHud") == true then
			close()
		end
		placeDrawer()
	end)
	local function dismiss()
		if not activeOverlay then
			return
		end
		close()
		Kit.menuClick()
	end
	view.close.Activated:Connect(dismiss)
	view.back.Activated:Connect(dismiss)
	dim.Activated:Connect(dismiss)
	profile.close.Activated:Connect(dismiss)
	profile.back.Activated:Connect(dismiss)
	profileDim.Activated:Connect(dismiss)
	branch.close.Activated:Connect(dismiss)
	branch.back.Activated:Connect(dismiss)
	branchDim.Activated:Connect(dismiss)
	missions.close.Activated:Connect(dismiss)
	missions.back.Activated:Connect(dismiss)
	missionsDim.Activated:Connect(dismiss)
	UserInputService.InputBegan:Connect(function(input, processed)
		if not processed and (input.KeyCode == Enum.KeyCode.Escape or input.KeyCode == Enum.KeyCode.ButtonB) then
			dismiss()
		end
	end)

	local function applySettings()
		local settings = ClientSettings.get()
		view.setScale(settings.UiScale)
		profile.resize(settings.UiScale)
		branch.resize(settings.UiScale)
		missions.resize(settings.UiScale)
		if settings.HideHud then
			close()
		end
		gui.Enabled = not settings.HideHud
	end
	ClientSettings.Changed:Connect(applySettings)
	profileOverlay:GetPropertyChangedSignal("AbsoluteSize"):Connect(function()
		profile.resize(ClientSettings.get().UiScale)
	end)
	branchOverlay:GetPropertyChangedSignal("AbsoluteSize"):Connect(function()
		branch.resize(ClientSettings.get().UiScale)
	end)
	missionsOverlay:GetPropertyChangedSignal("AbsoluteSize"):Connect(function()
		missions.resize(ClientSettings.get().UiScale)
	end)
	applySettings()
	for _, attribute in { "CareerRank", "Department", "XP", "EvilBucks", "WorkJournal" } do
		player:GetAttributeChangedSignal(attribute):Connect(function()
			if profileOverlay.Visible then
				profile.refresh()
			end
		end)
	end
	for _, attribute in { "CareerRank", "Department" } do
		player:GetAttributeChangedSignal(attribute):Connect(function()
			if overlay.Visible then
				errorText = nil
				updateAccess()
			end
		end)
	end

	local function refreshIfVisible()
		if refreshScheduled or not overlay.Visible or departments[selected].id ~= "Facilities" then
			return
		end
		refreshScheduled = true
		task.delay(1.1, function()
			refreshScheduled = false
			if overlay.Visible and departments[selected].id == "Facilities" then
				refreshBoard(false)
			end
		end)
	end
	player:GetAttributeChangedSignal("FacilitiesJobsThisSession"):Connect(refreshIfVisible)
	player:GetAttributeChangedSignal("FacilitiesBoardVersion"):Connect(refreshIfVisible)
end

return Module
