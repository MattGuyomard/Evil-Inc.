--!strict
local Layers = require(script.Parent.Parent.UI.Theme).Layers
local CollectionService = game:GetService("CollectionService")
local ContextActionService = game:GetService("ContextActionService")
local GuiService = game:GetService("GuiService")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")

local Config = require(ReplicatedStorage.Shared.WorkstationConfig)
local GameConfig = require(ReplicatedStorage.Shared.GameConfig)
local Ranks = require(ReplicatedStorage.Shared.Ranks)
local Remotes = require(ReplicatedStorage.Shared.Remotes)
local Kit = require(script.Parent.Parent.UI.Kit)

local C = Kit.Colors
local EXIT_ACTION = "WorkstationLogOff"
local Workstation = {}

function Workstation.start()
	local player = Players.LocalPlayer
	local playerGui = player:WaitForChild("PlayerGui")
	local use = Remotes.event("UseWorkstation")
	local gui = Instance.new("ScreenGui")
	gui.Name = "WorkstationDesktop"
	gui.ResetOnSpawn = false
	gui.ScreenInsets = Enum.ScreenInsets.DeviceSafeInsets
	gui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
	gui.DisplayOrder = Layers.workstation
	gui.Enabled = false
	gui.Parent = playerGui

	local window = Kit.panel(gui, "EI_PanelWood", {
		Name = "Monitor", Position = UDim2.fromScale(0.5, 0.5), AnchorPoint = Vector2.new(0.5, 0.5),
		Size = UDim2.new(1, -16, 1, -16), SelectionGroup = true,
	})
	local dim = Kit.menuBackdrop(gui, window)
	local desktop = Kit.frame(window, {
		Name = "Desktop", Position = UDim2.fromOffset(12, 12), Size = UDim2.new(1, -24, 1, -24),
		BackgroundTransparency = 0, BackgroundColor3 = Color3.new(1, 1, 1), ClipsDescendants = true,
	})
	local field = Instance.new("UIGradient")
	field.Color = ColorSequence.new(Color3.fromHex("214E3B"), Color3.fromHex("0C1816"))
	field.Rotation = 105
	field.Parent = desktop
	local texture = Kit.frame(desktop, { Name = "Scanlines", Size = UDim2.fromScale(1, 1) })
	for index = 1, 48 do
		Kit.frame(texture, {
			Position = UDim2.fromScale(0, index / 49), Size = UDim2.new(1, 0, 0, 1),
			BackgroundTransparency = 0.88, BackgroundColor3 = C.ink,
		})
	end
	local emblem = Kit.image(desktop, "EI_Emblem", {
		Name = "EmblemWatermark", AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.41, 0.48),
		Size = UDim2.fromScale(0.93, 0.86), ImageTransparency = 0.91, ImageColor3 = Color3.fromHex("A9BC91"),
	})
	local logo = Kit.image(desktop, "EI_Logo", {
		Name = "Wallpaper", AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.37, 0.49),
		Size = UDim2.fromScale(0.56, 0.58), ImageColor3 = Color3.fromHex("FFF1C6"),
	})
	local card = Kit.panel(desktop, "EI_PanelDark", { Name = "DeskSummary" })
	local cardHeader = Kit.frame(card, {
		Name = "Header", Position = UDim2.fromOffset(8, 8), Size = UDim2.new(1, -16, 0, 34),
		BackgroundTransparency = 0, BackgroundColor3 = C.tealHeader, ClipsDescendants = true,
	})
	local stripe = Color3.fromHex("456A59")
	Kit.stripes(cardHeader, { stripe, stripe, stripe }, {
		Size = UDim2.fromOffset(67, 34), Position = UDim2.new(1, -71, 0, 0),
	})
	Kit.text(cardHeader, "Today at your desk", 20, {
		Position = UDim2.fromOffset(11, 0), Size = UDim2.new(1, -25, 1, 0), FontFace = Kit.titleFont(),
	})
	local greeting = Kit.text(card, "", 22, {
		Name = "Greeting", Position = UDim2.fromOffset(18, 49), Size = UDim2.new(1, -36, 0, 28),
		FontFace = Kit.titleFont(), TextTruncate = Enum.TextTruncate.AtEnd,
	})
	local department = Kit.text(card, "", 17, {
		Name = "Department", Position = UDim2.fromOffset(18, 77), Size = UDim2.new(1, -36, 0, 25), TextColor3 = C.creamDim,
	})
	local bar = Kit.panel(desktop, "EI_PanelDark", {
		Name = "Taskbar", AnchorPoint = Vector2.new(0, 1), Position = UDim2.fromScale(0, 1), Size = UDim2.new(1, 0, 0, 57),
	})
	local desk = Kit.text(bar, "", 18, {
		Name = "DeskNumber", Position = UDim2.fromOffset(14, 0), Size = UDim2.new(1, -131, 1, 0), TextColor3 = C.cream,
	})
	local logOff = Kit.button(bar, {
		name = "LogOff", text = "Log Off", textSize = 21, color = C.red, anchor = Vector2.new(1, 0.5),
		position = UDim2.new(1, -10, 0.5, 0), size = UDim2.fromOffset(106, 43),
	})

	-- applications de bureau (tâches Sales)
	require(script.Parent.Parent.UI.DeskApps).mount(desktop)

	local function layout()
		local size = gui.AbsoluteSize
		local portrait = size.X < size.Y * 1.1
		local compact = size.Y < 420 and not portrait
		logo.Position = if portrait then UDim2.fromScale(0.5, 0.38) else UDim2.fromScale(0.35, 0.47)
		logo.Size = if portrait then UDim2.fromScale(0.81, 0.42) else UDim2.fromScale(0.54, 0.67)
		emblem.Position = logo.Position
		card.AnchorPoint = if portrait then Vector2.new(0.5, 0) else Vector2.new(1, 0)
		card.Position = if portrait then UDim2.fromScale(0.5, 0.63) else UDim2.new(1, -18, 0, if compact then 16 else 28)
		card.Size = UDim2.fromOffset(math.clamp(math.floor(size.X * (if portrait then 0.79 else 0.31)), 160, 390), 119)
	end
	gui:GetPropertyChangedSignal("AbsoluteSize"):Connect(layout)
	layout()

	local screen: BasePart? = nil
	local prompt: ProximityPrompt? = nil
	local marker: BillboardGui? = nil
	local monitorConnection: RBXScriptConnection? = nil
	local previousSelection: GuiObject? = nil
	local function refreshMarker()
		if marker then
			marker.Enabled = not gui.Enabled and player:GetAttribute("HideHud") ~= true
		end
	end
	player:GetAttributeChangedSignal("HideHud"):Connect(refreshMarker)
	local function close()
		if not gui.Enabled then return end
		gui.Enabled = false
		ContextActionService:UnbindAction(EXIT_ACTION)
		if monitorConnection then
			monitorConnection:Disconnect()
			monitorConnection = nil
		end
		if prompt then prompt.Enabled = true end
		refreshMarker()
		if GuiService.SelectedObject == logOff then
			GuiService.SelectedObject = if previousSelection and previousSelection.Parent then previousSelection else nil
		end
		previousSelection = nil
	end
	logOff.Activated:Connect(close)
	dim.Activated:Connect(close)
	player.CharacterRemoving:Connect(close)
	Remotes.event("TaskPrompt").OnClientEvent:Connect(function(action, _key, _gesture, _taskId, payload)
		-- une tâche de bureau s'ouvre dans le terminal (fenêtre d'application)
		local desk = typeof(payload) == "table" and payload.desk == true
		if action == "open" and not desk then close() end
	end)

	local function refreshPrompt()
		local assigned = player:GetAttribute(Config.assignmentAttribute)
		local office = workspace:FindFirstChild("Office")
		local map = office and office:FindFirstChild("Map")
		local space = map and map:FindFirstChild("OpenSpace")
		local found: BasePart? = nil
		if typeof(assigned) == "string" and space then
			for _, computer in CollectionService:GetTagged(Config.computerTag) do
				local station = computer.Parent
				if station and station.Name == assigned and station:IsDescendantOf(space) then
					local candidate = computer:FindFirstChild("Screen")
					if candidate and candidate:IsA("BasePart") then found = candidate end
					break
				end
			end
		end
		if found == screen then return end
		close()
		if prompt then
			prompt:Destroy()
			prompt = nil
		end
		if marker then
			marker:Destroy()
			marker = nil
		end
		screen = found
		if not found then return end
		local button = Instance.new("ProximityPrompt")
		button.Name = "PersonalComputerPrompt"
		button.ObjectText = "Your computer"
		button.ActionText = "Use computer"
		button.MaxActivationDistance = Config.useDistance
		button.RequiresLineOfSight = false
		button.Exclusivity = Enum.ProximityPromptExclusivity.OnePerButton
		button.Parent = found
		button.Triggered:Connect(function()
			if not gui.Enabled then use:FireServer() end
		end)
		prompt = button

		local sign = Instance.new("BillboardGui")
		sign.Name = "PersonalDeskMarker"
		sign.Size = UDim2.fromOffset(102, 28)
		sign.StudsOffsetWorldSpace = Vector3.new(0, 2.35, 0)
		sign.MaxDistance = 180
		sign.AlwaysOnTop = true
		local badge = Kit.panel(sign, "EI_PanelDark", { Size = UDim2.fromScale(1, 1) })
		Kit.text(badge, "Your desk", 15, {
			Size = UDim2.fromScale(1, 1), TextXAlignment = Enum.TextXAlignment.Center,
			TextColor3 = C.cream,
		})
		sign.Parent = found
		marker = sign
		refreshMarker()
	end
	player:GetAttributeChangedSignal(Config.assignmentAttribute):Connect(refreshPrompt)
	CollectionService:GetInstanceAddedSignal(Config.computerTag):Connect(refreshPrompt)
	CollectionService:GetInstanceRemovedSignal(Config.computerTag):Connect(function() task.defer(refreshPrompt) end)
	workspace.DescendantAdded:Connect(function(instance)
		if instance.Name == "Screen" then refreshPrompt() end
	end)
	refreshPrompt()

	use.OnClientEvent:Connect(function(stationName: string)
		local focus = playerGui:FindFirstChild("Focus")
		if gui.Enabled or stationName ~= player:GetAttribute(Config.assignmentAttribute) or not screen
			or (focus and focus:IsA("ScreenGui") and focus.Enabled) then return end
		local id = tonumber(stationName:match("%d+$"))
		desk.Text = if id then ("Desk %02d  /  @%s"):format(id, player.Name) else "@" .. player.Name
		greeting.Text = "Welcome, " .. player.DisplayName
		local assignedDepartment = player:GetAttribute(GameConfig.Attributes.department)
		local info = if typeof(assignedDepartment) == "string" then Ranks.department(assignedDepartment) else nil
		department.Text = if info then info.name else "Open Space"
		gui.Enabled = true
		if prompt then prompt.Enabled = false end
		refreshMarker()
		Kit.menuClick()
		previousSelection = GuiService.SelectedObject
		if UserInputService.PreferredInput == Enum.PreferredInput.Gamepad then GuiService.SelectedObject = logOff end
		ContextActionService:BindAction(EXIT_ACTION, function(_, state)
			if state == Enum.UserInputState.Begin then close() end
			return Enum.ContextActionResult.Sink
		end, false, Enum.KeyCode.Q, Enum.KeyCode.ButtonB)
		monitorConnection = RunService.Heartbeat:Connect(function()
			local character = player.Character
			local root = character and character:FindFirstChild("HumanoidRootPart")
			if not screen or not screen:IsDescendantOf(workspace) or not root or not root:IsA("BasePart")
				or (root.Position - screen.Position).Magnitude > Config.useDistance + 2 then close() end
		end)
	end)
end

return Workstation
