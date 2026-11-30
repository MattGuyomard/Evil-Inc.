--!strict
-- Les commandes Roblox sont conservées dans CoreGui. Nos boutons utilisent l'espace libre de la barre.
local Layers = require(script.Parent.Parent.UI.Theme).Layers
local GuiService = game:GetService("GuiService")
local Players = game:GetService("Players")
local SocialService = game:GetService("SocialService")
local StarterGui = game:GetService("StarterGui")
local UserInputService = game:GetService("UserInputService")

local UI = script.Parent.Parent.UI
local Kit = require(UI.Kit)
local TopBarMenus = require(UI.TopBarMenus)
local SettingsMenu = require(script.Parent.SettingsMenu)
local player = Players.LocalPlayer
local C = Kit.Colors
local SIZE, GAP = 44, 5
local IDLE = Color3.fromRGB(18, 18, 21)
local HOVER = Color3.fromRGB(48, 48, 54)
local GEAR = "rbxasset://textures/ui/Settings/MenuBarIcons/GameSettingsTab.png"

local Module = {}

local function setCore(kind: Enum.CoreGuiType, enabled: boolean)
	for _ = 1, 10 do
		if pcall(StarterGui.SetCoreGuiEnabled, StarterGui, kind, enabled) then
			return
		end
		task.wait(0.5)
	end
end

local function buttonGroup(gui: ScreenGui, name: string, atRight: boolean): Frame
	local group = Kit.frame(gui, {
		Name = name,
		Size = UDim2.new(1, -8, 1, 0),
		Position = UDim2.new(if atRight then 1 else 0, if atRight then -4 else 4, 0, 0),
		AnchorPoint = Vector2.new(if atRight then 1 else 0, 0),
	})
	local list = Instance.new("UIListLayout")
	list.SortOrder = Enum.SortOrder.LayoutOrder
	list.FillDirection = Enum.FillDirection.Horizontal
	list.HorizontalAlignment = if atRight then Enum.HorizontalAlignment.Right else Enum.HorizontalAlignment.Left
	list.VerticalAlignment = Enum.VerticalAlignment.Center
	list.Padding = UDim.new(0, GAP)
	list.Parent = group
	local padding = Instance.new("UIPadding")
	padding.PaddingTop = UDim.new(0, 10)
	padding.Parent = group
	return group
end

local function topButton(parent: Instance, name: string, icon: string, order: number): (TextButton, TextLabel)
	local button = Instance.new("TextButton")
	button.Name = name
	button.LayoutOrder = order
	button.Size = UDim2.fromOffset(SIZE, SIZE)
	button.AutoButtonColor = false
	button.BackgroundColor3 = IDLE
	button.BackgroundTransparency = 0.08
	button.BorderSizePixel = 0
	button.Text = ""
	button.Parent = parent
	local corner = Instance.new("UICorner")
	corner.CornerRadius = UDim.new(0, SIZE / 2)
	corner.Parent = button
	local caption = Kit.text(button, icon, 20, {
		Name = "Caption",
		Size = UDim2.fromScale(1, 1),
		TextXAlignment = Enum.TextXAlignment.Center,
		TextColor3 = Color3.new(1, 1, 1),
	})
	button.MouseEnter:Connect(function()
		button.BackgroundColor3 = HOVER
	end)
	button.MouseLeave:Connect(function()
		button.BackgroundColor3 = IDLE
	end)
	return button, caption
end

function Module.start()
	local playerGui = player:WaitForChild("PlayerGui")
	local gui = Instance.new("ScreenGui")
	gui.Name = "TopBar"
	gui.ResetOnSpawn = false
	gui.DisplayOrder = Layers.topBar
	gui.ScreenInsets = Enum.ScreenInsets.TopbarSafeInsets
	gui.Parent = playerGui

	local quickGui = Instance.new("ScreenGui")
	quickGui.Name = "TopBarQuickMenu"
	quickGui.ResetOnSpawn = false
	quickGui.DisplayOrder = Layers.quickMenu
	quickGui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
	quickGui.Parent = playerGui

	local menusGui = Instance.new("ScreenGui")
	menusGui.Name = "TopBarMenus"
	menusGui.ResetOnSpawn = false
	menusGui.DisplayOrder = Layers.topBarMenus
	menusGui.IgnoreGuiInset = true
	menusGui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
	menusGui.Parent = playerGui

	task.spawn(function()
		setCore(Enum.CoreGuiType.PlayerList, false)
		setCore(Enum.CoreGuiType.EmotesMenu, false)
		setCore(Enum.CoreGuiType.Health, false)
	end)

	local left = buttonGroup(gui, "Left", false)
	local right = buttonGroup(gui, "Right", true)
	local compact = Kit.panel(quickGui, "EI_PanelWood", {
		Name = "QuickMenu",
		Position = UDim2.new(1, -10, 0, 7),
		AnchorPoint = Vector2.new(1, 0),
		Size = UDim2.fromOffset(184, 158),
		Visible = false,
	})
	local compactList = Instance.new("UIListLayout")
	compactList.SortOrder = Enum.SortOrder.LayoutOrder
	compactList.Padding = UDim.new(0, 4)
	compactList.Parent = compact
	local pad = Instance.new("UIPadding")
	pad.PaddingTop, pad.PaddingLeft = UDim.new(0, 8), UDim.new(0, 8)
	pad.Parent = compact
	local shop, shopCaption = topButton(left, "Shop", "💵 Shop", 1)
	local toggle, arrow = topButton(left, "ToggleCustomize", "<", 2)
	local wardrobe, wardrobeCaption = topButton(left, "Customize", "👔 Customize", 3)
	local invite, inviteCaption = topButton(left, "InviteFriend", "👥", 4)
	local daily, dailyCaption = topButton(left, "DailyRewards", "📅", 5)
	local notes, notesCaption = topButton(right, "PatchNotes", "▤", 6)
	notesCaption.TextColor3 = Color3.fromHex("FFD178")
	local settings = topButton(right, "Settings", "", 7)
	local gear = Instance.new("ImageLabel")
	gear.Name = "Gear"
	gear.BackgroundTransparency = 1
	gear.AnchorPoint = Vector2.new(0.5, 0.5)
	gear.Position = UDim2.fromScale(0.5, 0.5)
	gear.Size = UDim2.fromScale(0.59, 0.59)
	gear.Image = GEAR
	gear.Parent = settings
	local unread = Kit.text(notes, "•", 18, {
		Name = "Unread",
		Size = UDim2.fromOffset(16, 16),
		Position = UDim2.new(1, -16, 0, 0),
		TextColor3 = Color3.fromHex("FF9D48"),
		TextXAlignment = Enum.TextXAlignment.Center,
	})
	local menus = TopBarMenus.mount(menusGui, function()
		unread.Visible = false
	end)

	local expanded: boolean? = nil
	local inline = false
	local function updateLayout()
		local space = gui.AbsoluteSize
		if space.X <= 0 then
			return
		end
		local vp = workspace.CurrentCamera.ViewportSize
		local minInset = GuiService.TopbarInset.Min.X
		local sideRoom = vp.X * 0.31 - minInset
		inline = space.X >= 430 and (vp.X < 1000 or sideRoom >= 295)
		local tiny = space.X < 164
		local short = if space.X < 235 then 36 else SIZE
		local show = if expanded == nil then inline else expanded
		local useLabels = inline and sideRoom >= 350
		local function place(
			b: TextButton,
			caption: TextLabel,
			root: Instance,
			regular: string,
			mobile: string,
			width: number
		)
			b.Parent = root
			local tiled = root == compact
			b.Size = if tiled then UDim2.new(1, -8, 0, 40) else UDim2.fromOffset(width, short)
			caption.Text = if tiled then mobile else regular
			caption.TextSize = if tiled then 17 else 20
		end
		place(
			shop,
			shopCaption,
			if tiny then compact else left,
			if useLabels then "💵 Shop" else "💵",
			"💵   Shop",
			if useLabels then 84 else short
		)
		place(
			wardrobe,
			wardrobeCaption,
			if inline then left else compact,
			if useLabels then "👔 Customize" else "👔",
			"👔   Customize",
			if useLabels then 124 else short
		)
		place(invite, inviteCaption, if inline then left else compact, "👥", "👥   Invite a friend", short)
		place(daily, dailyCaption, if inline then left else compact, "📅", "📅   Daily Rewards", short)
		place(notes, notesCaption, if tiny then compact else right, "▤", "▤   Patch Notes", short)
		toggle.Size = UDim2.fromOffset(short, short)
		settings.Size = UDim2.fromOffset(short, short)
		shop.Visible, notes.Visible = not tiny or show, not tiny or show
		wardrobe.Visible, invite.Visible, daily.Visible = show, show, show
		compact.Visible = not inline and show
		compact.Size = UDim2.fromOffset(184, if tiny then 228 else 140)
		arrow.Text = if show then "<" else ">"
	end
	gui:GetPropertyChangedSignal("AbsoluteSize"):Connect(updateLayout)
	GuiService:GetPropertyChangedSignal("TopbarInset"):Connect(updateLayout)
	UserInputService:GetPropertyChangedSignal("PreferredInput"):Connect(updateLayout)
	task.defer(updateLayout)

	local function dismissOverflow()
		if not inline and expanded then
			expanded = false
			updateLayout()
		end
	end

	toggle.Activated:Connect(function()
		Kit.menuClick()
		expanded = not (if expanded == nil then inline else expanded)
		updateLayout()
	end)
	shop.Activated:Connect(function()
		Kit.menuClick()
		dismissOverflow()
		menus.show("Shop", if shop.Visible then shop else toggle)
	end)
	wardrobe.Activated:Connect(function()
		Kit.menuClick()
		dismissOverflow()
		menus.show("Customize", if inline then wardrobe else toggle)
	end)
	local function showRewards()
		Kit.menuClick()
		dismissOverflow()
		menus.show("Rewards", if inline then daily else toggle)
	end
	local function showNotes()
		Kit.menuClick()
		dismissOverflow()
		menus.show("Notes", if notes.Visible then notes else toggle)
	end
	daily.Activated:Connect(showRewards)
	notes.Activated:Connect(showNotes)
	settings.Activated:Connect(function()
		dismissOverflow()
		menus.close()
		SettingsMenu.toggle()
	end)

	-- Le dialogue natif laisse au joueur le choix des destinataires et de l'envoi.
	local inviting = false
	local function inviteFriend()
		if inviting then
			return
		end
		inviting = true
		Kit.menuClick()
		dismissOverflow()
		local ok, allowed = pcall(SocialService.CanSendGameInviteAsync, SocialService, player)
		local opened = ok and allowed and pcall(SocialService.PromptGameInvite, SocialService, player)
		if not opened then
			pcall(StarterGui.SetCore, StarterGui, "SendNotification", {
				Title = "Invite a friend",
				Text = "Invites are unavailable on this account or device right now.",
				Duration = 4,
			})
		end
		inviting = false
	end
	invite.Activated:Connect(inviteFriend)
	TopBarMenus.shortcutRequested.Event:Connect(function(action)
		if action == "Invite" then
			inviteFriend()
		elseif action == "Rewards" then
			showRewards()
		elseif action == "Notes" then
			showNotes()
		end
	end)
end

return Module
