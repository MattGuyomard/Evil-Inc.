--!strict
-- Menu « Paramètres » (style maquette Evil Inc.) : onglets Gameplay, Audio,
-- Interface, Commandes, et bouton Dev Tool pour les développeurs.
-- Les réglages s'appliquent en aperçu ; « Appliquer » sauvegarde, « Fermer »
-- annule ce qui n'a pas été appliqué, « Réinitialiser » remet les défauts.

local Layers = require(script.Parent.Parent.UI.Theme).Layers
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local TweenService = game:GetService("TweenService")

local GameConfig = require(ReplicatedStorage.Shared.GameConfig)
local Settings = require(ReplicatedStorage.Shared.Settings)

local player = Players.LocalPlayer
local DESIGN = Vector2.new(1000, 660)

local Module = {}

-- Ouvre/ferme le menu (utilisé par la barre du haut).
Module.toggle = function() end

function Module.start()
	local UI = script.Parent.Parent:WaitForChild("UI")
	local Kit = require(UI:WaitForChild("Kit")) :: any
	local MobileMenu = require(UI:WaitForChild("MobileMenu")) :: any
	local ClientSettings = require(UI:WaitForChild("ClientSettings")) :: any
	local DevPanel = require(UI:WaitForChild("DevPanel")) :: any
	local C = Kit.Colors

	ClientSettings.load()

	local gui = Instance.new("ScreenGui")
	gui.Name = "SettingsMenu"
	gui.ResetOnSpawn = false
	gui.DisplayOrder = Layers.settings
	gui.IgnoreGuiInset = true
	gui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
	gui.Enabled = false
	gui.Parent = player:WaitForChild("PlayerGui")

	-- Cadre principal : bois + bordure métal.
	local window = Kit.panel(gui, "EI_PanelWood", {
		Name = "Window",
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.fromScale(0.5, 0.5),
		Size = UDim2.fromOffset(DESIGN.X, DESIGN.Y),
	})
	local dim = Kit.menuBackdrop(gui, window)
	local scale = Instance.new("UIScale")
	scale.Parent = window

	-- En-tête : logo, bandes, titre, écran CRT, fermeture.
	local logo = Kit.image(
		window,
		"EI_Logo",
		{ Name = "Logo", Position = UDim2.fromOffset(30, 18), Size = UDim2.fromOffset(230, 115) }
	)
	local stripes = Kit.stripes(window, { C.stripeOrange, C.stripeRed, C.stripeOrange }, {
		Name = "Stripes",
		Position = UDim2.fromOffset(280, 18),
		Size = UDim2.fromOffset(80, 120),
	})
	local heading = Kit.text(window, "SETTINGS", 76, {
		Name = "Title",
		Position = UDim2.fromOffset(360, 18),
		Size = UDim2.fromOffset(380, 120),
		TextXAlignment = Enum.TextXAlignment.Center,
		FontFace = Kit.titleFont(),
		TextColor3 = Color3.fromHex("EBD9B8"),
		TextStrokeTransparency = 0.55,
	})
	local crt = Kit.image(
		window,
		"EI_CRT",
		{ Name = "CRT", Position = UDim2.fromOffset(755, 14), Size = UDim2.fromOffset(170, 120) }
	)
	local closeX = Kit.button(window, {
		name = "CloseX",
		color = C.red,
		text = "X",
		textSize = 38,
		sound = "silent",
		size = UDim2.fromOffset(62, 58),
		position = UDim2.fromOffset(926, 20),
	})

	-- Barre latérale.
	local sidebar = Kit.panel(window, "EI_PanelWood", {
		Name = "Sidebar",
		Position = UDim2.fromOffset(22, 152),
		Size = UDim2.fromOffset(300, 486),
		ImageColor3 = Color3.fromHex("B9AFA6"),
	})
	Kit.image(sidebar, "EI_Emblem", {
		Name = "Emblem",
		AnchorPoint = Vector2.new(0.5, 1),
		Position = UDim2.new(0.5, 0, 1, -18),
		Size = UDim2.fromOffset(130, 90),
		ImageTransparency = 0.35,
	})
	Kit.stripes(sidebar, { Color3.fromHex("6B5A4E"), Color3.fromHex("6B5A4E"), Color3.fromHex("6B5A4E") }, {
		AnchorPoint = Vector2.new(1, 1),
		Position = UDim2.new(1, -10, 1, -10),
		Size = UDim2.fromOffset(80, 40),
	})

	-- Contenu.
	local content = Kit.panel(window, "EI_PanelDark", {
		Name = "Content",
		Position = UDim2.fromOffset(340, 152),
		Size = UDim2.fromOffset(640, 486),
	})
	local headerBar = Instance.new("Frame")
	headerBar.Name = "SectionHeader"
	headerBar.BackgroundColor3 = C.tealHeader
	headerBar.Position = UDim2.fromOffset(18, 16)
	headerBar.Size = UDim2.new(1, -36, 0, 62)
	headerBar.Parent = content
	local headerCorner = Instance.new("UICorner")
	headerCorner.CornerRadius = UDim.new(0, 8)
	headerCorner.Parent = headerBar
	local headerStroke = Instance.new("UIStroke")
	headerStroke.Color = Color3.fromHex("5E7A72")
	headerStroke.Thickness = 2
	headerStroke.Parent = headerBar
	local headerIcon = Kit.image(headerBar, "EI_IconAudio", {
		Name = "Icon",
		AnchorPoint = Vector2.new(0, 0.5),
		Position = UDim2.new(0, 18, 0.5, 0),
		Size = UDim2.fromOffset(50, 40),
		ImageColor3 = Color3.fromHex("E8E2D4"),
	})
	local headerTitle = Kit.text(headerBar, "Audio", 36, {
		Name = "Title",
		Position = UDim2.fromOffset(84, 0),
		Size = UDim2.new(1, -200, 1, 0),
		FontFace = Kit.titleFont(),
	})
	Kit.stripes(headerBar, { Color3.fromHex("4E6A63"), Color3.fromHex("4E6A63"), Color3.fromHex("4E6A63") }, {
		AnchorPoint = Vector2.new(1, 0),
		Position = UDim2.new(1, -10, 0, 0),
		Size = UDim2.fromOffset(90, 62),
	})

	local body = Instance.new("ScrollingFrame")
	body.Name = "Rows"
	body.BackgroundColor3 = Color3.fromHex("1C201E")
	body.BackgroundTransparency = 0.2
	body.Position = UDim2.fromOffset(18, 92)
	body.Size = UDim2.new(1, -36, 0, 300)
	body.ScrollBarThickness = 0
	body.ScrollBarImageColor3 = C.brass
	body.ScrollingDirection = Enum.ScrollingDirection.Y
	body.CanvasSize = UDim2.new()
	body.ScrollingEnabled = false
	body.ClipsDescendants = false
	body.Parent = content
	local bodyCorner = Instance.new("UICorner")
	bodyCorner.CornerRadius = UDim.new(0, 8)
	bodyCorner.Parent = body
	local bodyStroke = Instance.new("UIStroke")
	bodyStroke.Color = Color3.fromHex("3E433F")
	bodyStroke.Thickness = 2
	bodyStroke.Parent = body

	-- Pied : Réinitialiser, Appliquer, Fermer.
	local resetButton = Kit.button(content, {
		name = "Reset",
		color = Color3.fromHex("9C7A45"),
		text = "Reset",
		textSize = 26,
		size = UDim2.fromOffset(180, 62),
		position = UDim2.new(0, 18, 1, -78),
	})
	local applyButton = Kit.button(content, {
		name = "Apply",
		color = C.green,
		icon = "✓",
		text = "Apply",
		textSize = 28,
		size = UDim2.fromOffset(210, 62),
		position = UDim2.new(0, 212, 1, -78),
	})
	local closeButton = Kit.button(content, {
		name = "Close",
		color = C.red,
		icon = "X",
		text = "Close",
		textSize = 28,
		sound = "silent",
		size = UDim2.fromOffset(190, 62),
		position = UDim2.new(0, 432, 1, -78),
	})

	----------------------------------------------------------------------
	-- Onglets
	----------------------------------------------------------------------
	local draft: Settings.Settings = table.clone(ClientSettings.get())
	local refreshers: { () -> () } = {}

	local function setDraft(key: string, value: any)
		(draft :: any)[key] = value
		ClientSettings.preview(draft)
	end

	local function clearBody()
		for _, child in body:GetChildren() do
			if not child:IsA("UICorner") and not child:IsA("UIStroke") then
				child:Destroy()
			end
		end
		table.clear(refreshers)
	end

	local function row(index: number, icon: string, label: string): Frame
		local r = Kit.frame(body, {
			Name = "Row" .. index,
			Position = UDim2.fromOffset(16, 12 + (index - 1) * 74),
			Size = UDim2.new(1, -32, 0, 66),
		})
		if index > 1 then
			local line = Instance.new("Frame")
			line.BorderSizePixel = 0
			line.BackgroundColor3 = Color3.fromHex("343833")
			line.Position = UDim2.fromOffset(0, -5)
			line.Size = UDim2.new(1, 0, 0, 2)
			line.Parent = r
		end
		Kit.iconTile(r, icon, { Position = UDim2.fromOffset(0, 3) })
		Kit.text(r, label, 26, {
			Name = "Label",
			Position = UDim2.fromOffset(84, 0),
			Size = UDim2.fromOffset(190, 66),
			TextWrapped = true,
		})
		return r
	end

	local function sliderRow(index: number, icon: string, label: string, key: string, min: number?, max: number?)
		local low, high = min or 0, max or 1
		local r = row(index, icon, label)
		local valueBox = Instance.new("TextLabel")
		valueBox.Name = "Value"
		valueBox.BackgroundColor3 = C.track
		valueBox.AnchorPoint = Vector2.new(1, 0.5)
		valueBox.Position = UDim2.new(1, 0, 0.5, -4)
		valueBox.Size = UDim2.fromOffset(86, 44)
		valueBox.FontFace = Kit.labelFont()
		valueBox.TextSize = 24
		valueBox.TextColor3 = C.cream
		valueBox.Parent = r
		local corner = Instance.new("UICorner")
		corner.CornerRadius = UDim.new(0, 6)
		corner.Parent = valueBox
		local stroke = Instance.new("UIStroke")
		stroke.Color = Color3.fromHex("4A4A44")
		stroke.Thickness = 2
		stroke.Parent = valueBox
		local function show(value: number)
			valueBox.Text = `{math.floor(value * 100 + 0.5)} %`
		end
		local initial = ((draft :: any)[key] - low) / (high - low)
		local slider = Kit.slider(
			r,
			{
				Name = "Slider",
				Position = UDim2.fromOffset(290, 6),
				Size = UDim2.new(1, -400, 1, 0),
			},
			initial,
			function(fraction)
				local value = low + fraction * (high - low)
				show(value)
				setDraft(key, value)
			end
		)
		show((draft :: any)[key])
		table.insert(refreshers, function()
			slider.set(((draft :: any)[key] - low) / (high - low))
			show((draft :: any)[key])
		end)
	end

	local function checkRow(index: number, icon: string, label: string, key: string)
		local r = row(index, icon, label)
		local box = Kit.checkbox(
			r,
			{
				AnchorPoint = Vector2.new(1, 0.5),
				Position = UDim2.new(1, -20, 0.5, 0),
			},
			(draft :: any)[key],
			function(value)
				setDraft(key, value)
			end
		)
		table.insert(refreshers, function()
			box.set((draft :: any)[key])
		end)
	end

	local function keyRow(index: number, key: string, description: string)
		local r = row(index, "EI_IconKeyboard", description)
		local label = r:FindFirstChild("Label") :: TextLabel
		label.Size = UDim2.new(1, -220, 1, 0)
		local badge = Instance.new("TextLabel")
		badge.BackgroundColor3 = C.track
		badge.AnchorPoint = Vector2.new(1, 0.5)
		badge.Position = UDim2.new(1, -10, 0.5, 0)
		badge.Size = UDim2.fromOffset(120, 44)
		badge.FontFace = Kit.titleFont()
		badge.TextSize = 22
		badge.TextColor3 = C.amber
		badge.Text = key
		badge.Parent = r
		local corner = Instance.new("UICorner")
		corner.CornerRadius = UDim.new(0, 6)
		corner.Parent = badge
	end

	type Tab = { id: string, label: string, icon: string, build: () -> () }
	local tabs: { Tab } = {
		{
			id = "gameplay",
			label = "Gameplay",
			icon = "EI_IconGamepad",
			build = function()
				checkRow(1, "EI_IconGamepad", "Task markers", "ShowTaskMarkers")
				checkRow(2, "EI_IconMonitor", "Player titles", "ShowPlayerTitles")
			end,
		},
		{
			id = "audio",
			label = "Audio",
			icon = "EI_IconAudio",
			build = function()
				sliderRow(1, "EI_IconMusic", "Music volume", "MusicVolume")
				sliderRow(2, "EI_IconAudio", "Sound effects volume", "SfxVolume")
				sliderRow(3, "EI_IconWave", "Ambience volume", "AmbienceVolume")
				checkRow(4, "🔇", "Mute", "Muted")
			end,
		},
		{
			id = "interface",
			label = "Interface",
			icon = "EI_IconMonitor",
			build = function()
				sliderRow(1, "EI_IconMonitor", "Interface size", "UiScale", 0.8, 1.2)
				checkRow(2, "EI_IconMonitor", "Hide HUD", "HideHud")
				checkRow(3, "🎞️", "Reduce motion", "ReduceMotion")
			end,
		},
		{
			id = "controls",
			label = "Controls",
			icon = "EI_IconKeyboard",
			build = function()
				keyRow(1, "E", "Interact / start a task")
				keyRow(2, "Q", "Leave a task")
				keyRow(3, "← →", "Rotate (frames)")
				keyRow(4, "Click / Space", "Use the object")
				keyRow(5, "Shift", "Sprint (hold)")
			end,
		},
	}

	local tabButtons: { [string]: ImageLabel } = {}
	local selected = "audio"
	local mobile = false
	local function select(id: string)
		selected = id
		clearBody()
		for _, tab in tabs do
			local skin = tabButtons[tab.id]
			if skin then
				skin.ImageColor3 = if tab.id == id then C.redBright else C.tabIdle
				local accent = skin:FindFirstChild("Accent") :: Frame?
				if accent then
					accent.Visible = tab.id == id
				end
			end
			if tab.id == id then
				headerTitle.Text = tab.label
				local icon = Kit.image(headerBar, tab.icon, {})
				headerIcon.Image = icon.Image
				headerIcon.ImageRectOffset = icon.ImageRectOffset
				headerIcon.ImageRectSize = icon.ImageRectSize
				icon:Destroy()
				body.Size = if mobile
					then UDim2.new(1, -36, 1, -174)
					else UDim2.new(1, -36, 0, if id == "audio" then 304 else 300)
				body.CanvasPosition = Vector2.zero
				tab.build()
			end
		end
	end

	for index, tab in tabs do
		local button, skin = Kit.button(sidebar, {
			name = tab.label,
			color = C.tabIdle,
			icon = tab.icon,
			text = tab.label,
			textSize = 28,
			tab = true,
			size = UDim2.fromOffset(270, 68),
			position = UDim2.fromOffset(15, 16 + (index - 1) * 78),
		})
		local accent = Instance.new("Frame")
		accent.Name = "Accent"
		accent.BorderSizePixel = 0
		accent.BackgroundColor3 = Color3.fromHex("F0B54A")
		accent.Position = UDim2.fromOffset(-3, 10)
		accent.Size = UDim2.new(0, 6, 1, -20)
		accent.Visible = false
		accent.Parent = skin
		tabButtons[tab.id] = skin
		button.Activated:Connect(function()
			select(tab.id)
		end)
	end

	-- Bouton Dev Tool (développeurs uniquement ; le serveur revérifie chaque action).
	local devButton = Kit.button(sidebar, {
		name = "DevTool",
		color = Color3.fromHex("6A4A8E"),
		icon = "⚙️",
		text = "Dev Tool",
		textSize = 24,
		tab = true,
		size = UDim2.fromOffset(220, 54),
		position = UDim2.fromOffset(40, 336),
	})
	local function updateDev()
		devButton.Visible = player:GetAttribute(GameConfig.Attributes.isDev) == true
	end
	player:GetAttributeChangedSignal(GameConfig.Attributes.isDev):Connect(updateDev)
	updateDev()

	----------------------------------------------------------------------
	-- Ouverture, fermeture, actions
	----------------------------------------------------------------------
	local resize: () -> ()
	local pageLayout = MobileMenu.mount(gui, window, "SETTINGS", function()
		resize()
	end)
	resize = function()
		local bounds = pageLayout.bounds()
		if bounds.X <= 0 or bounds.Y <= 0 then
			return
		end
		mobile = pageLayout.isMobile()
		for _, item in { logo, stripes, heading, crt, closeX, closeButton } do
			item.Visible = not mobile
		end
		resetButton.Size = if mobile then UDim2.new(0.5, -23, 0, 62) else UDim2.fromOffset(180, 62)
		applyButton.Position = if mobile then UDim2.new(0.5, 5, 1, -78) else UDim2.new(0, 212, 1, -78)
		applyButton.Size = if mobile then UDim2.new(0.5, -23, 0, 62) else UDim2.fromOffset(210, 62)
		if mobile then
			scale.Scale = math.min(bounds.X / DESIGN.X, bounds.Y / 515)
			local width, height = bounds.X / scale.Scale, bounds.Y / scale.Scale
			window.Size = UDim2.fromOffset(width, height)
			sidebar.Position, sidebar.Size = UDim2.fromOffset(12, 9), UDim2.fromOffset(300, height - 18)
			content.Position, content.Size = UDim2.fromOffset(325, 9), UDim2.fromOffset(width - 337, height - 18)
		else
			scale.Scale = math.min(bounds.X * 0.94 / DESIGN.X, bounds.Y * 0.9 / DESIGN.Y, 1.2)
			window.Size = UDim2.fromOffset(DESIGN.X, DESIGN.Y)
			sidebar.Position, sidebar.Size = UDim2.fromOffset(22, 152), UDim2.fromOffset(300, 486)
			content.Position, content.Size = UDim2.fromOffset(340, 152), UDim2.fromOffset(640, 486)
		end
		body.Size = if mobile
			then UDim2.new(1, -36, 1, -174)
			else UDim2.new(1, -36, 0, if selected == "audio" then 304 else 300)
		body.ScrollBarThickness = if mobile then 6 else 0
		body.ScrollingEnabled, body.ClipsDescendants = mobile, mobile
		body.AutomaticCanvasSize = if mobile then Enum.AutomaticSize.Y else Enum.AutomaticSize.None
	end
	local function open()
		Kit.menuClick()
		draft = table.clone(ClientSettings.get())
		gui.Enabled = true
		resize()
		select(selected)
		if mobile then
			return
		end
		window.Size = UDim2.fromOffset(DESIGN.X * 0.92, DESIGN.Y * 0.92)
		TweenService:Create(window, TweenInfo.new(0.18, Enum.EasingStyle.Back, Enum.EasingDirection.Out), {
			Size = UDim2.fromOffset(DESIGN.X, DESIGN.Y),
		}):Play()
	end
	local function close()
		ClientSettings.revert()
		gui.Enabled = false
	end
	local function dismiss()
		close()
		Kit.menuClick()
	end
	Module.toggle = function()
		if gui.Enabled then
			dismiss()
		else
			open()
		end
	end

	closeX.Activated:Connect(dismiss)
	pageLayout.back.Activated:Connect(dismiss)
	closeButton.Activated:Connect(dismiss)
	dim.Activated:Connect(dismiss)
	applyButton.Activated:Connect(function()
		ClientSettings.apply()
		draft = table.clone(ClientSettings.get())
	end)
	resetButton.Activated:Connect(function()
		draft = table.clone(Settings.DEFAULTS)
		ClientSettings.preview(draft)
		for _, refresh in refreshers do
			refresh()
		end
	end)
	devButton.Activated:Connect(function()
		close()
		DevPanel.open()
	end)

	----------------------------------------------------------------------
	-- Effets des réglages hors audio
	----------------------------------------------------------------------
	local function applyEffects(values: Settings.Settings)
		local playerGui = player:FindFirstChild("PlayerGui")
		if not playerGui then
			return
		end
		for _, name in { "Feedback", "Focus", "TopBar", "SettingsMenu", "DevPanel" } do
			local screen = playerGui:FindFirstChild(name)
			if screen then
				local scale = screen:FindFirstChild("UserScale") :: UIScale?
				if not scale and name ~= "SettingsMenu" and name ~= "DevPanel" then
					local newScale = Instance.new("UIScale")
					newScale.Name = "UserScale"
					newScale.Parent = screen
					scale = newScale
				end
				if scale then
					scale.Scale = values.UiScale
				end
			end
		end
		-- Attributs locaux (non répliqués) lus par Feedback et Markers.
		player:SetAttribute("HideHud", values.HideHud)
		player:SetAttribute("ShowTaskMarkers", values.ShowTaskMarkers)
		for _, other in Players:GetPlayers() do
			if other ~= player then
				local head = other.Character and other.Character:FindFirstChild("Head")
				local title = head and head:FindFirstChild("CareerTitle")
				if title and title:IsA("BillboardGui") then
					title.Enabled = values.ShowPlayerTitles
				end
			end
		end
	end
	ClientSettings.Changed:Connect(applyEffects)
	task.delay(2, function()
		applyEffects(ClientSettings.get())
	end)
	Players.PlayerAdded:Connect(function(other)
		other.CharacterAdded:Connect(function()
			task.wait(1)
			applyEffects(ClientSettings.get())
		end)
	end)
end

return Module
