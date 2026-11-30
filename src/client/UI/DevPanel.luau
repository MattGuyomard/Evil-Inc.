--!strict
-- Dev Tool (même style que les Paramètres), réservé aux comptes développeurs.
-- Onglets : Sons (écouter Sounds_Folder et Music_Folder), Tâches (lancer une
-- tâche : apparition, téléportation, ouverture du geste), Joueurs (argent,
-- vitesse de marche). Toute action passe par DevAction, revérifiée par le serveur.

local Layers = require(script.Parent.Theme).Layers
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local SoundService = game:GetService("SoundService")

local Assets = require(ReplicatedStorage.Shared.Assets)
local Remotes = require(ReplicatedStorage.Shared.Remotes)

local player = Players.LocalPlayer
local DESIGN = Vector2.new(1000, 660)

local DevPanel = {}

local built = false
local gui: ScreenGui
local openFn: () -> ()

local function build()
	built = true
	local Kit = require(script.Parent:WaitForChild("Kit")) :: any
	local C = Kit.Colors
	local devAction = Remotes.func("DevAction")
	local function call(action: string, ...: any): any
		local ok, result = pcall(devAction.InvokeServer, devAction, action, ...)
		return if ok then result else nil
	end

	gui = Instance.new("ScreenGui")
	gui.Name = "DevPanel"
	gui.ResetOnSpawn = false
	gui.DisplayOrder = Layers.devPanel
	gui.IgnoreGuiInset = true
	gui.Enabled = false
	gui.Parent = player:WaitForChild("PlayerGui")

	local window = Kit.panel(gui, "EI_PanelWood", {
		Name = "Window",
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.fromScale(0.5, 0.5),
		Size = UDim2.fromOffset(DESIGN.X, DESIGN.Y),
	})
	Kit.fitScale(window, DESIGN, gui)
	Kit.image(window, "EI_Logo", { Position = UDim2.fromOffset(30, 18), Size = UDim2.fromOffset(230, 115) })
	Kit.stripes(window, { C.stripeOrange, C.stripeRed, C.stripeOrange }, {
		Position = UDim2.fromOffset(280, 18), Size = UDim2.fromOffset(80, 120),
	})
	Kit.text(window, "DEV TOOL", 76, {
		Position = UDim2.fromOffset(360, 18), Size = UDim2.fromOffset(380, 120),
		TextXAlignment = Enum.TextXAlignment.Center, FontFace = Kit.titleFont(), TextColor3 = Color3.fromHex("EBD9B8"),
		TextStrokeTransparency = 0.55,
	})
	Kit.image(window, "EI_CRT", { Position = UDim2.fromOffset(755, 14), Size = UDim2.fromOffset(170, 120) })
	local closeX = Kit.button(window, {
		name = "CloseX", color = C.red, text = "X", textSize = 38,
		size = UDim2.fromOffset(62, 58), position = UDim2.fromOffset(926, 20),
	})
	closeX.Activated:Connect(function()
		gui.Enabled = false
	end)

	local sidebar = Kit.panel(window, "EI_PanelWood", {
		Position = UDim2.fromOffset(22, 152), Size = UDim2.fromOffset(300, 486), ImageColor3 = Color3.fromHex("B9AFA6"),
	})
	Kit.image(sidebar, "EI_Emblem", {
		AnchorPoint = Vector2.new(0.5, 1), Position = UDim2.new(0.5, 0, 1, -18), Size = UDim2.fromOffset(170, 120), ImageTransparency = 0.35,
	})
	local content = Kit.panel(window, "EI_PanelDark", {
		Name = "Content", Position = UDim2.fromOffset(340, 152), Size = UDim2.fromOffset(640, 486),
	})
	local header = Instance.new("Frame")
	header.BackgroundColor3 = C.tealHeader
	header.Position = UDim2.fromOffset(18, 16)
	header.Size = UDim2.new(1, -36, 0, 62)
	header.Parent = content
	Instance.new("UICorner").Parent = header
	local headerTitle = Kit.text(header, "", 36, {
		Position = UDim2.fromOffset(24, 0), Size = UDim2.new(1, -48, 1, 0), FontFace = Kit.titleFont(),
	})
	local body = Instance.new("Frame")
	body.Name = "Body"
	body.BackgroundColor3 = Color3.fromHex("1C201E")
	body.BackgroundTransparency = 0.2
	body.Position = UDim2.fromOffset(18, 92)
	body.Size = UDim2.new(1, -36, 1, -110)
	body.Parent = content
	Instance.new("UICorner").Parent = body

	local function clear()
		for _, child in body:GetChildren() do
			if not child:IsA("UICorner") then
				child:Destroy()
			end
		end
	end

	local function scroller(position: UDim2, size: UDim2): ScrollingFrame
		local list = Instance.new("ScrollingFrame")
		list.BackgroundTransparency = 1
		list.BorderSizePixel = 0
		list.Position = position
		list.Size = size
		list.ScrollBarThickness = 6
		list.ScrollBarImageColor3 = C.brass
		list.AutomaticCanvasSize = Enum.AutomaticSize.Y
		list.CanvasSize = UDim2.new()
		list.Parent = body
		local layout = Instance.new("UIListLayout")
		layout.Padding = UDim.new(0, 6)
		layout.SortOrder = Enum.SortOrder.LayoutOrder
		layout.Parent = list
		return list
	end

	local function textBox(parent: Instance, placeholder: string, position: UDim2, size: UDim2): TextBox
		local box = Instance.new("TextBox")
		box.BackgroundColor3 = C.track
		box.Position = position
		box.Size = size
		box.FontFace = Kit.labelFont()
		box.TextSize = 22
		box.TextColor3 = C.cream
		box.PlaceholderText = placeholder
		box.PlaceholderColor3 = Color3.fromHex("6E6A62")
		box.Text = ""
		box.ClearTextOnFocus = false
		box.Parent = parent
		local corner = Instance.new("UICorner")
		corner.CornerRadius = UDim.new(0, 6)
		corner.Parent = box
		local stroke = Instance.new("UIStroke")
		stroke.Color = Color3.fromHex("4A4A44")
		stroke.Thickness = 2
		stroke.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
		stroke.Parent = box
		return box
	end

	----------------------------------------------------------------------
	-- Sons
	----------------------------------------------------------------------
	local preview: Sound? = nil
	local function stopPreview()
		if preview then
			preview:Destroy()
			preview = nil
		end
	end
	local function buildSounds()
		local search = textBox(body, "Search sounds…", UDim2.fromOffset(14, 12), UDim2.new(1, -170, 0, 44))
		local stop = Kit.button(body, {
			name = "StopAll", color = C.red, text = "■ Stop", textSize = 22,
			size = UDim2.fromOffset(130, 46), position = UDim2.new(1, -144, 0, 11),
		})
		stop.Activated:Connect(stopPreview)
		local list = scroller(UDim2.fromOffset(14, 68), UDim2.new(1, -28, 1, -80))
		local sounds: { Sound } = {}
		for _, folderName in { "Music_Folder", "Sounds_Folder" } do
			local folder = ReplicatedStorage:FindFirstChild(folderName)
			if folder then
				for _, child in folder:GetChildren() do
					if child:IsA("Sound") then
						table.insert(sounds, child)
					end
				end
			end
		end
		table.sort(sounds, function(a, b) return a.Name < b.Name end)
		local rows: { [Sound]: Frame } = {}
		for index, sound in sounds do
			local rowFrame = Instance.new("Frame")
			rowFrame.BackgroundColor3 = if index % 2 == 0 then Color3.fromHex("232825") else Color3.fromHex("1E2220")
			rowFrame.Size = UDim2.new(1, -10, 0, 46)
			rowFrame.LayoutOrder = index
			rowFrame.Parent = list
			Instance.new("UICorner").Parent = rowFrame
			local folderTag = if sound.Parent and sound.Parent.Name == "Music_Folder" then "♪ " else ""
			Kit.text(rowFrame, folderTag .. sound.Name, 22, { Position = UDim2.fromOffset(14, 0), Size = UDim2.new(1, -200, 1, 0) })
			Kit.text(rowFrame, string.format("%.1f s", sound.TimeLength), 18, {
				AnchorPoint = Vector2.new(1, 0), Position = UDim2.new(1, -86, 0, 0), Size = UDim2.fromOffset(80, 46),
				TextColor3 = C.creamDim, TextXAlignment = Enum.TextXAlignment.Right,
			})
			local play = Kit.button(rowFrame, {
				name = "Play", color = C.green, text = "▶", textSize = 22,
				size = UDim2.fromOffset(64, 38), position = UDim2.new(1, -70, 0, 4),
			})
			play.Activated:Connect(function()
				stopPreview()
				local clone = sound:Clone()
				clone.Looped = false
				clone.Parent = SoundService
				clone:Play()
				preview = clone
			end)
			rows[sound] = rowFrame
		end
		search:GetPropertyChangedSignal("Text"):Connect(function()
			local query = search.Text:lower()
			for sound, rowFrame in rows do
				rowFrame.Visible = query == "" or sound.Name:lower():find(query, 1, true) ~= nil
			end
		end)
	end

	----------------------------------------------------------------------
	-- Tâches
	----------------------------------------------------------------------
	local function buildTasks()
		-- saute à l'étape suivante de la journée (réunion, vote, ouverture, fermeture)
		local skip = Kit.button(body, {
			name = "SkipDay", color = Color3.fromHex("9C7A45"), text = "Next day step", textSize = 22,
			size = UDim2.fromOffset(220, 46), position = UDim2.fromOffset(14, 10),
		})
		skip.Activated:Connect(function()
			call("skipDay")
		end)
		local list = scroller(UDim2.fromOffset(14, 66), UDim2.new(1, -28, 1, -78))
		local tasks = call("tasks") or {}
		for index, definition in tasks do
			local rowFrame = Instance.new("Frame")
			rowFrame.BackgroundColor3 = if index % 2 == 0 then Color3.fromHex("232825") else Color3.fromHex("1E2220")
			rowFrame.Size = UDim2.new(1, -10, 0, 62)
			rowFrame.LayoutOrder = index
			rowFrame.Parent = list
			Instance.new("UICorner").Parent = rowFrame
			local icon = Instance.new("ImageLabel")
			icon.BackgroundTransparency = 1
			icon.Position = UDim2.fromOffset(10, 9)
			icon.Size = UDim2.fromOffset(44, 44)
			icon.Image = Assets.image(Assets.Icons[definition.icon] or "")
			icon.Parent = rowFrame
			Kit.text(rowFrame, definition.name, 22, { Position = UDim2.fromOffset(66, 4), Size = UDim2.new(1, -230, 0, 30) })
			Kit.text(rowFrame, `{definition.department} · rank {definition.minRank} · {definition.id}`, 16, {
				Position = UDim2.fromOffset(66, 32), Size = UDim2.new(1, -230, 0, 24), TextColor3 = C.creamDim,
			})
			local launch = Kit.button(rowFrame, {
				name = "Launch", color = C.green, text = "Launch", textSize = 22,
				size = UDim2.fromOffset(130, 46), position = UDim2.new(1, -140, 0, 8),
			})
			launch.Activated:Connect(function()
				gui.Enabled = false
				call("startTask", definition.id)
			end)
		end
	end

	----------------------------------------------------------------------
	-- Joueurs
	----------------------------------------------------------------------
	local function buildPlayers()
		local list = scroller(UDim2.fromOffset(14, 12), UDim2.new(0, 220, 1, -24))
		local panel = Kit.frame(body, { Position = UDim2.fromOffset(250, 12), Size = UDim2.new(1, -264, 1, -24) })
		local selectedId: number? = nil
		local info = Kit.text(panel, "Select a player.", 22, { Size = UDim2.new(1, 0, 0, 70), TextWrapped = true, TextYAlignment = Enum.TextYAlignment.Top })
		Kit.text(panel, "EvilBucks", 20, { Position = UDim2.fromOffset(0, 80), Size = UDim2.new(1, 0, 0, 26), TextColor3 = C.creamDim })
		local amount = textBox(panel, "Amount", UDim2.fromOffset(0, 110), UDim2.new(1, 0, 0, 44))
		local add = Kit.button(panel, { name = "Add", color = C.green, text = "+ Add", textSize = 22, size = UDim2.new(0.5, -6, 0, 50), position = UDim2.fromOffset(0, 162) })
		local remove = Kit.button(panel, { name = "Remove", color = C.red, text = "− Remove", textSize = 22, size = UDim2.new(0.5, -6, 0, 50), position = UDim2.new(0.5, 6, 0, 162) })
		Kit.text(panel, "Walk speed", 20, { Position = UDim2.fromOffset(0, 228), Size = UDim2.new(1, 0, 0, 26), TextColor3 = C.creamDim })
		local speed = textBox(panel, "16", UDim2.fromOffset(0, 258), UDim2.new(1, -160, 0, 44))
		local applySpeed = Kit.button(panel, { name = "ApplySpeed", color = Color3.fromHex("9C7A45"), text = "Apply", textSize = 22, size = UDim2.fromOffset(150, 50), position = UDim2.new(1, -150, 0, 255) })

		local refresh: () -> ()
		local function showSelected(entries: { any })
			for _, entry in entries do
				if entry.userId == selectedId then
					info.Text = `{entry.displayName} (@{entry.name})\nE${entry.money} · vitesse {math.floor(entry.walkSpeed)}`
				end
			end
		end
		refresh = function()
			for _, child in list:GetChildren() do
				if child:IsA("GuiObject") then
					child:Destroy()
				end
			end
			local entries = call("players") or {}
			for index, entry in entries do
				local button = Kit.button(list, {
					name = entry.name, color = if entry.userId == selectedId then C.redBright else C.tabIdle,
					text = entry.displayName, textSize = 20, tab = true, size = UDim2.new(1, -10, 0, 50),
				})
				button.LayoutOrder = index
				button.Activated:Connect(function()
					selectedId = entry.userId
					refresh()
				end)
			end
			showSelected(entries)
		end
		local function money(sign: number)
			local value = tonumber(amount.Text)
			if selectedId and value and value > 0 then
				call("money", selectedId, sign * math.floor(value))
				task.wait(0.2)
				refresh()
			end
		end
		add.Activated:Connect(function() money(1) end)
		remove.Activated:Connect(function() money(-1) end)
		applySpeed.Activated:Connect(function()
			local value = tonumber(speed.Text)
			if selectedId and value then
				call("walkSpeed", selectedId, value)
				task.wait(0.2)
				refresh()
			end
		end)
		refresh()
	end

	----------------------------------------------------------------------
	-- Onglets
	----------------------------------------------------------------------
	type Tab = { id: string, label: string, icon: string, build: () -> () }
	local tabs: { Tab } = {
		{ id = "sounds", label = "Sounds", icon = "EI_IconAudio", build = buildSounds },
		{ id = "tasks", label = "Tasks", icon = "EI_IconGamepad", build = buildTasks },
		{ id = "players", label = "Players", icon = "EI_IconMonitor", build = buildPlayers },
	}
	local skins: { [string]: ImageLabel } = {}
	local current = "sounds"
	local function select(id: string)
		current = id
		clear()
		for _, tab in tabs do
			skins[tab.id].ImageColor3 = if tab.id == id then C.redBright else C.tabIdle
			if tab.id == id then
				headerTitle.Text = tab.label
				tab.build()
			end
		end
	end
	for index, tab in tabs do
		local button, skin = Kit.button(sidebar, {
			name = tab.label, color = C.tabIdle, icon = tab.icon, text = tab.label, textSize = 28, tab = true,
			size = UDim2.fromOffset(270, 74), position = UDim2.fromOffset(15, 16 + (index - 1) * 86),
		})
		skins[tab.id] = skin
		button.Activated:Connect(function()
			select(tab.id)
		end)
	end

	openFn = function()
		gui.Enabled = true
		select(current)
	end
end

function DevPanel.open()
	if not built then
		build()
	end
	openFn()
end

return DevPanel
