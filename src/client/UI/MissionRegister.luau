--!strict
-- Registre personnel. Les primes sont versées lors de la validation de la tâche.
local GuiService = game:GetService("GuiService")
local HttpService = game:GetService("HttpService")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local UserInputService = game:GetService("UserInputService")

local Kit = require(script.Parent.Kit)
local ClientSettings = require(script.Parent.ClientSettings)
local Journal = require(ReplicatedStorage.Shared.WorkJournal)
local player = Players.LocalPlayer
local colors = Kit.Colors

type Card = (title: string, hint: string, progress: number, target: number, reward: string) -> ()

local function card(parent: Instance, index: number): Card
	local panel = Kit.panel(parent, "EI_PanelDark", {
		Name = "Objective" .. index, Size = UDim2.new(1, -8, 0, 115), LayoutOrder = index,
	})
	local title = Kit.text(panel, "", 23, {
		Name = "Title", Position = UDim2.fromOffset(16, 8), Size = UDim2.new(1, -32, 0, 26), FontFace = Kit.titleFont(),
	})
	local hint = Kit.text(panel, "", 17, {
		Position = UDim2.fromOffset(16, 36), Size = UDim2.new(1, -32, 0, 27), TextWrapped = true,
	})
	local status = Kit.text(panel, "", 16, {
		Name = "Progress", Position = UDim2.fromOffset(16, 65), Size = UDim2.new(1, -32, 0, 23), TextColor3 = colors.brass,
	})
	local track = Kit.frame(panel, { Position = UDim2.fromOffset(16, 95), Size = UDim2.new(1, -32, 0, 6), BackgroundTransparency = 0, BackgroundColor3 = colors.track })
	local fill = Kit.frame(track, { BackgroundTransparency = 0, BackgroundColor3 = colors.amber })
	return function(name, description, current, target, reward)
		title.Text = name
		hint.Text = description
		status.Text = `{current}/{target}  ·  {reward}`
		fill.Size = UDim2.fromScale(current / target, 1)
	end
end

local MissionRegister = {}

function MissionRegister.mount(parent: GuiObject)
	local open = Kit.button(parent, {
		name = "Missions", text = "Missions", color = colors.tealHeader, textSize = 18,
		position = UDim2.new(0, 0, 1, 5), size = UDim2.fromOffset(120, 40),
	})
	local gui = Instance.new("ScreenGui")
	gui.Name = "MissionsMenu"
	gui.ResetOnSpawn = false
	gui.DisplayOrder = 20
	gui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
	gui.Enabled = false
	gui.Parent = player:WaitForChild("PlayerGui")
	local overlay = Kit.frame(gui, { Size = UDim2.fromScale(1, 1) })
	local window = Kit.panel(overlay, "EI_PanelWood", {
		Name = "Window", AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5),
		Size = UDim2.new(1, -24, 0.92, 0),
		SelectionGroup = true,
		SelectionBehaviorUp = Enum.SelectionBehavior.Stop, SelectionBehaviorDown = Enum.SelectionBehavior.Stop,
		SelectionBehaviorLeft = Enum.SelectionBehavior.Stop, SelectionBehaviorRight = Enum.SelectionBehavior.Stop,
	})
	local bounds = Instance.new("UISizeConstraint")
	bounds.Parent = window
	local function resize()
		local scale = ClientSettings.get().UiScale
		bounds.MaxSize = Vector2.new(610 * scale, 536 * scale)
	end
	ClientSettings.Changed:Connect(resize)
	resize()
	local dim = Kit.menuBackdrop(overlay, window)
	Kit.text(window, "Mission Register", 30, {
		Position = UDim2.fromOffset(20, 13), Size = UDim2.new(1, -80, 0, 42), FontFace = Kit.titleFont(),
	})
	local close = Kit.button(window, {
		name = "Close", text = "X", textSize = 21, color = colors.red,
		position = UDim2.new(1, -55, 0, 13), size = UDim2.fromOffset(42, 42),
	})
	local row = Kit.frame(window, { Position = UDim2.fromOffset(16, 64), Size = UDim2.new(1, -32, 0, 42) })
	local status = Kit.text(window, "", 16, {
		Name = "Period", Position = UDim2.fromOffset(18, 111), Size = UDim2.new(1, -36, 0, 28), TextColor3 = colors.creamDim,
	})
	local scroll = Instance.new("ScrollingFrame")
	scroll.Name = "Objectives"
	scroll.BackgroundTransparency = 1
	scroll.BorderSizePixel = 0
	scroll.ScrollBarThickness = 5
	scroll.ScrollBarImageColor3 = colors.brass
	scroll.AutomaticCanvasSize = Enum.AutomaticSize.Y
	scroll.CanvasSize = UDim2.new()
	scroll.ScrollingDirection = Enum.ScrollingDirection.Y
	scroll.Position = UDim2.fromOffset(16, 145)
	scroll.Size = UDim2.new(1, -32, 1, -162)
	scroll.Parent = window
	local list = Instance.new("UIListLayout")
	list.SortOrder = Enum.SortOrder.LayoutOrder
	list.Padding = UDim.new(0, 8)
	list.Parent = scroll

	local cards = {}
	for i = 1, 3 do cards[i] = card(scroll, i) end
	local tabs: {ImageButton} = {}
	local skins: {ImageLabel} = {}
	local selected = 1
	local nextRefresh = math.huge
	local function refresh()
		local raw = player:GetAttribute(Journal.attribute)
		local ok, snapshot = pcall(function()
			return if typeof(raw) == "string" then HttpService:JSONDecode(raw) else nil
		end)
		local loaded = ok and typeof(snapshot) == "table"
		scroll.Visible = loaded
		nextRefresh = math.huge
		if not loaded then
			status.Text = "Loading your employee record…"
			return
		end
		for _, child in scroll:GetChildren() do
			if child:IsA("ImageLabel") then child.Visible = selected == 3 or child.LayoutOrder == 1 end
		end
		if selected == 3 then
			local jobs = snapshot.jobs
			local rank = player:GetAttribute("CareerRank")
			status.Text = "Milestones across all your shifts"
			cards[1]("First Assignment", "Complete your first job.", math.min(jobs, 1), 1, if jobs >= 1 then "Recorded" else "In progress")
			cards[2]("Office Regular", "Complete twenty jobs.", math.min(jobs, 20), 20, if jobs >= 20 then "Recorded" else "In progress")
			if typeof(rank) ~= "number" then rank = snapshot.rank end
			cards[3]("Stockroom Clearance", "Reach rank 11 to unlock Supplies.", math.min(rank, 11), 11, if rank >= 11 then "Unlocked" else "In progress")
			return
		end
		local weekly = selected == 2
		local objective, key, boundary = Journal.current(weekly, workspace:GetServerTimeNow())
		nextRefresh = boundary
		local period = if weekly then snapshot.periods.weekly else snapshot.periods.daily
		local progress = Journal.progress(period, objective, key)
		status.Text = if weekly then "New assignment Monday at 00:00 UTC" else "New assignment each day at 00:00 UTC"
		cards[1](objective.title, objective.hint, progress, objective.target,
			if progress == objective.target then `E${objective.pay} paid` else `Reward  E${objective.pay}`)
	end

	for index, label in {"Daily", "Weekly", "Career"} do
		local button, skin = Kit.button(row, {
			name = label, text = label, color = colors.tabIdle, textSize = 20, tab = true,
			position = UDim2.fromScale((index - 1) / 3, 0), size = UDim2.new(1/3, -4, 0, 42),
		})
		tabs[index], skins[index] = button, skin
		button.Activated:Connect(function()
			selected = index
			for i, item in skins do item.ImageColor3 = if i == selected then colors.tealHeader else colors.tabIdle end
			scroll.CanvasPosition = Vector2.zero
			refresh()
		end)
	end
	skins[1].ImageColor3 = colors.tealHeader

	local opened = 0
	local function dismiss()
		if not gui.Enabled then return end
		gui.Enabled = false
		opened += 1
		local selection = GuiService.SelectedObject
		if selection and selection:IsDescendantOf(overlay) then
			GuiService.SelectedObject = if parent.Visible then open else nil
		end
	end
	open.Activated:Connect(function()
		gui.Enabled = true
		opened += 1
		local token = opened
		refresh()
		local input = UserInputService.PreferredInput
		if input == Enum.PreferredInput.Gamepad or input == Enum.PreferredInput.MicroGamepad then
			GuiService.SelectedObject = tabs[selected]
		end
		task.spawn(function()
			while token == opened do
				task.wait(1)
				if token == opened and workspace:GetServerTimeNow() >= nextRefresh then refresh() end
			end
		end)
	end)
	close.Activated:Connect(dismiss)
	dim.Activated:Connect(dismiss)
	parent:GetPropertyChangedSignal("Visible"):Connect(function()
		if not parent.Visible then dismiss() end
	end)
	UserInputService.InputBegan:Connect(function(input, processed)
		if not processed and (input.KeyCode == Enum.KeyCode.Escape or input.KeyCode == Enum.KeyCode.ButtonB) then dismiss() end
	end)
	for _, attribute in { Journal.attribute, "CareerRank" } do
		player:GetAttributeChangedSignal(attribute):Connect(function()
			if gui.Enabled then refresh() end
		end)
	end
end

return MissionRegister
