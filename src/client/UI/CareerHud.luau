--!strict
-- Bandeau du haut : jour, heure, note du jour, état du bureau, rang et XP.
-- Dessiné en Frames d'après la maquette (cadre cuivre octogonal sur bois, cases
-- cerclées de cuivre, pastilles dorées) avec les primitives de CopperKit.
local GuiService = game:GetService("GuiService")
local RunService = game:GetService("RunService")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local TweenService = game:GetService("TweenService")
local UserInputService = game:GetService("UserInputService")

local GameConfig = require(ReplicatedStorage.Shared.GameConfig)
local OfficeDay = require(ReplicatedStorage.Shared.OfficeDay)
local Ranks = require(ReplicatedStorage.Shared.Ranks)
local ClientSettings = require(script.Parent.ClientSettings)
local Kit = require(script.Parent.Kit)
local CopperKit = require(script.Parent.CopperKit)

local K = CopperKit.Colors
local plain = CopperKit.plain
local octagon = CopperKit.octagon
local round = CopperKit.round
local label = CopperKit.label
local attributes = GameConfig.Attributes

local WIDTH, HEIGHT = 770, 133
-- Variante tactile (bas de l'écran, entre le stick et le saut) : heure, étoiles,
-- état du bureau, puis rang et XP. Le calendrier et le titre sont masqués.
local COMPACT_W, COMPACT_H = 507, 129
local GOLD_TEXT = Color3.fromRGB(255, 196, 64)
local STAR_ON = Color3.fromRGB(255, 196, 40)
local STAR_OFF = Color3.fromRGB(96, 92, 70)
local OPEN_TEXT = Color3.fromRGB(200, 255, 215)
local CLOSED_TEXT = Color3.fromRGB(255, 205, 195)

-- Valeurs initiales de la maquette ; jour, heure et état du bureau suivent ensuite
-- Shared.OfficeDay. Les étoiles restent fixes en attendant leur système.
local preview = { day = "MONDAY", number = "DAY 1", hour = "9:00 AM", stars = 2, progress = 0.4, open = true }
local CareerHud = {}

local function divider(parent: Instance, x: number, y: number, height: number)
	local line = plain(parent, "Divider", Vector2.new(x, y), Vector2.new(2, height), K.cream, 6)
	line.BackgroundTransparency = 0.25
end

local function calendarIcon(parent: Instance, position: Vector2)
	local icon = Instance.new("Frame")
	icon.Name = "CalendarIcon"
	icon.BackgroundTransparency = 1
	icon.Position = UDim2.fromOffset(position.X, position.Y)
	icon.Size = UDim2.fromOffset(26, 24)
	icon.ZIndex = 6
	icon.Parent = parent
	local body = round(icon, "Body", Vector2.new(0, 3), Vector2.new(26, 21), K.cream, 4, 6)
	round(body, "Paper", Vector2.new(2, 7), Vector2.new(22, 12), K.greenBottom, 2, 7)
	for _, x in { 6, 18 } do
		round(icon, "Ring", Vector2.new(x, 0), Vector2.new(3, 7), K.cream, 1, 8)
	end
	for row = 0, 1 do
		for column = 0, 2 do
			plain(body, "Day", Vector2.new(5 + column * 6, 9 + row * 5), Vector2.new(4, 3), K.cream, 8)
		end
	end
end

local function clockIcon(parent: Instance, position: Vector2, size: number)
	local face = round(parent, "ClockIcon", position, Vector2.new(size, size), Color3.new(0, 0, 0), size, 6)
	face.BackgroundTransparency = 1
	CopperKit.stroke(face, GOLD_TEXT, 2.5)
	local half = size / 2
	plain(face, "Hour", Vector2.new(half - 1, 5), Vector2.new(2.5, half - 4), GOLD_TEXT, 7)
	plain(face, "Minute", Vector2.new(half - 1, half - 1), Vector2.new(half - 5, 2.5), GOLD_TEXT, 7)
end

-- Barre de progression arrondie dans un rail sombre ; renvoie le remplissage.
local function bar(parent: Instance, position: Vector2, size: Vector2, color: Color3): Frame
	local rail = round(parent, "Rail", position, size, Color3.fromRGB(150, 120, 90), size.Y / 2, 6)
	local track = round(rail, "Track", Vector2.new(1, 1), size - Vector2.new(2, 2), Color3.fromRGB(16, 22, 18), size.Y / 2, 7)
	local fill = round(track, "Fill", Vector2.new(1, 1), Vector2.new(0, size.Y - 4), color, size.Y / 2, 8)
	local shine = Instance.new("UIGradient")
	shine.Rotation = 90
	shine.Color = ColorSequence.new(Color3.new(1, 1, 1), Color3.fromRGB(190, 190, 190))
	shine.Parent = fill
	return fill
end

function CareerHud.mount(gui: ScreenGui): (Frame, Frame)
	local player = Players.LocalPlayer
	local root = Kit.frame(gui, {
		Name = "Career", Visible = false, AnchorPoint = Vector2.new(0.5, 0), Position = UDim2.new(0.5, 0, 0, 8),
		Size = UDim2.fromOffset(WIDTH, HEIGHT),
	})
	local scale = Instance.new("UIScale")
	scale.Parent = root
	local missions = Kit.frame(gui, { Name = "MissionAccess", Size = UDim2.fromOffset(120, 0), Visible = false })
	local missionsScale = Instance.new("UIScale")
	missionsScale.Parent = missions
	local title = Kit.titleFont()
	local labelFont = Kit.labelFont()

	local function boardHolder(name: string, size: Vector2): Frame
		local holder = Instance.new("Frame")
		holder.Name = name
		holder.BackgroundTransparency = 1
		holder.Size = UDim2.fromOffset(size.X, size.Y)
		holder.Parent = root
		CopperKit.board(holder, size, 16)
		return holder
	end
	local fullBoard = boardHolder("FullBoard", Vector2.new(WIDTH, HEIGHT))
	local compactBoard = boardHolder("CompactBoard", Vector2.new(COMPACT_W, COMPACT_H))

	-- Calendrier
	local calendar = CopperKit.cell(root, "Calendar", Vector2.new(19, 18), Vector2.new(246, 47), K.white, 10)
	CopperKit.gradient(calendar, K.greenTop, K.greenBottom)
	calendarIcon(calendar, Vector2.new(18, 8))
	divider(calendar, 59, 7, 27)
	local day = label(calendar, preview.day, 26, Vector2.new(71, -1), 120, 25, title, 6)
	day.Name = "Weekday"
	local dayNumber = label(calendar, preview.number, 19, Vector2.new(71, 21), 120, 19, title, 6)
	dayNumber.Name = "DayNumber"
	CopperKit.stripes(calendar, Vector2.new(178, 0), 41, 5)

	-- Heure (case dorée)
	local clock = CopperKit.cell(root, "Clock", Vector2.new(277, 18), Vector2.new(148, 47), K.white, 10,
		{ K.goldRim, Color3.fromRGB(150, 90, 20) })
	CopperKit.gradient(clock, Color3.fromRGB(70, 56, 22), Color3.fromRGB(38, 30, 12))
	CopperKit.stroke(clock.Parent :: GuiObject, Color3.fromRGB(255, 190, 80), 1.5, 0.5)
	clockIcon(clock, Vector2.new(12, 8), 25)
	local hour = label(clock, preview.hour, 32, Vector2.new(47, 0), 94, 41, title, 6)
	hour.Name = "Time"
	hour.TextColor3 = GOLD_TEXT

	-- Note du jour : étoiles + progression vers la suivante
	local rating = CopperKit.cell(root, "Rating", Vector2.new(437, 18), Vector2.new(184, 47), Color3.fromRGB(34, 34, 24), 10)
	local starRow = Instance.new("Frame")
	starRow.Name = "Stars"
	starRow.BackgroundTransparency = 1
	starRow.Position = UDim2.fromOffset(0, 1)
	starRow.Size = UDim2.fromOffset(178, 26)
	starRow.ZIndex = 6
	starRow.Parent = rating
	local layoutStars = Instance.new("UIListLayout")
	layoutStars.FillDirection = Enum.FillDirection.Horizontal
	layoutStars.HorizontalAlignment = Enum.HorizontalAlignment.Center
	layoutStars.VerticalAlignment = Enum.VerticalAlignment.Center
	layoutStars.Padding = UDim.new(0, 5)
	layoutStars.SortOrder = Enum.SortOrder.LayoutOrder
	layoutStars.Parent = starRow
	for index = 1, 5 do
		local star = label(starRow, "★", 26, Vector2.zero, 26, 26, Font.fromEnum(Enum.Font.GothamBold), 6,
			Enum.TextXAlignment.Center)
		star.Name = "Star" .. index
		star.LayoutOrder = index
		star.TextColor3 = if index <= preview.stars then STAR_ON else STAR_OFF
	end
	local starFill = bar(rating, Vector2.new(12, 29), Vector2.new(154, 8), Color3.fromRGB(255, 190, 50))
	starFill.Size = UDim2.fromOffset(math.floor((154 - 4) * preview.progress), 4)

	-- État du bureau (vert lumineux)
	local status = CopperKit.cell(root, "Status", Vector2.new(633, 18), Vector2.new(117, 47), K.white, 10,
		if preview.open then { Color3.fromRGB(170, 255, 190), Color3.fromRGB(30, 140, 70) }
		else { Color3.fromRGB(255, 180, 160), Color3.fromRGB(140, 40, 30) })
	CopperKit.gradient(status, if preview.open then Color3.fromRGB(40, 170, 90) else Color3.fromRGB(170, 50, 40),
		if preview.open then Color3.fromRGB(18, 105, 52) else Color3.fromRGB(105, 24, 18))
	CopperKit.stroke(status.Parent :: GuiObject, if preview.open then Color3.fromRGB(120, 255, 150) else Color3.fromRGB(255, 120, 100), 2, 0.45)
	local state = label(status, if preview.open then "OPEN" else "CLOSED", 34, Vector2.new(0, 0), 111, 41, title, 6,
		Enum.TextXAlignment.Center)
	state.Name = "OpenState"
	state.TextColor3 = if preview.open then OPEN_TEXT else CLOSED_TEXT

	-- Rang, titre et XP
	local career = CopperKit.cell(root, "RankProgress", Vector2.new(19, 75), Vector2.new(732, 40), K.white, 10)
	CopperKit.gradient(career, Color3.fromRGB(30, 66, 50), Color3.fromRGB(18, 42, 32))
	local pill = octagon(career, "RankPill", Vector2.new(9, 3), Vector2.new(78, 28), 6, K.goldRim, 6, { K.goldRim, Color3.fromRGB(170, 100, 20) })
	octagon(pill, "Face", Vector2.new(2, 2), Vector2.new(74, 24), 5, K.gold, 7, { Color3.fromRGB(110, 70, 20), Color3.fromRGB(70, 42, 10) })
	local rankLabel = label(pill, "", 22, Vector2.new(0, 1), 78, 26, title, 8, Enum.TextXAlignment.Center)
	rankLabel.Name = "Rank"
	rankLabel.TextColor3 = GOLD_TEXT
	divider(career, 97, 6, 22)
	local titleLabel = label(career, "", 27, Vector2.new(108, 0), 166, 34, title, 6)
	titleLabel.Name = "Title"
	titleLabel.TextTruncate = Enum.TextTruncate.AtEnd
	local xpFill = bar(career, Vector2.new(278, 8), Vector2.new(340, 18), K.mint)
	divider(career, 629, 6, 22)
	local xpLabel = label(career, "", 23, Vector2.new(632, 0), 90, 34, title, 6, Enum.TextXAlignment.Right)
	xpLabel.Name = "XP"
	local _ = labelFont

	-- Ligne rang + XP de la variante tactile (sans titre)
	local compactCareer = CopperKit.cell(root, "CompactRank", Vector2.new(19, 75), Vector2.new(COMPACT_W - 38, 36), K.white, 10)
	CopperKit.gradient(compactCareer, Color3.fromRGB(30, 66, 50), Color3.fromRGB(18, 42, 32))
	local pill2 = octagon(compactCareer, "RankPill", Vector2.new(8, 1), Vector2.new(78, 28), 6, K.goldRim, 6, { K.goldRim, Color3.fromRGB(170, 100, 20) })
	octagon(pill2, "Face", Vector2.new(2, 2), Vector2.new(74, 24), 5, K.gold, 7, { Color3.fromRGB(110, 70, 20), Color3.fromRGB(70, 42, 10) })
	local rankLabel2 = label(pill2, "", 22, Vector2.new(0, 1), 78, 26, title, 8, Enum.TextXAlignment.Center)
	rankLabel2.TextColor3 = GOLD_TEXT
	local compactInner = COMPACT_W - 38 - 6
	local compactTrack = compactInner - 96 - 100
	local xpFill2 = bar(compactCareer, Vector2.new(96, 7), Vector2.new(compactTrack, 16), K.mint)
	local xpLabel2 = label(compactCareer, "", 21, Vector2.new(compactInner - 94, 0), 88, 30, title, 6, Enum.TextXAlignment.Right)

	-- Jour, heure et état du bureau en direct
	local statusRim = (status.Parent :: Frame):FindFirstChildOfClass("UIGradient")
	local statusFill = status:FindFirstChildOfClass("UIGradient")
	local statusStroke = (status.Parent :: Frame):FindFirstChildOfClass("UIStroke")
	local shownOpen: boolean? = nil
	local function setOpen(open: boolean)
		if shownOpen == open then return end
		shownOpen = open
		if statusRim then
			statusRim.Color = if open then ColorSequence.new(Color3.fromRGB(170, 255, 190), Color3.fromRGB(30, 140, 70))
				else ColorSequence.new(Color3.fromRGB(255, 180, 160), Color3.fromRGB(140, 40, 30))
		end
		if statusFill then
			statusFill.Color = if open then ColorSequence.new(Color3.fromRGB(40, 170, 90), Color3.fromRGB(18, 105, 52))
				else ColorSequence.new(Color3.fromRGB(170, 50, 40), Color3.fromRGB(105, 24, 18))
		end
		if statusStroke then
			statusStroke.Color = if open then Color3.fromRGB(120, 255, 150) else Color3.fromRGB(255, 120, 100)
		end
		state.Text = if open then "OPEN" else "CLOSED"
		state.TextColor3 = if open then OPEN_TEXT else CLOSED_TEXT
	end
	local nextClock = 0
	RunService.Heartbeat:Connect(function()
		local now = os.clock()
		if now < nextClock or not OfficeDay.running() then return end
		nextClock = now + 0.25
		local number = OfficeDay.day()
		day.Text = OfficeDay.weekday(number)
		dayNumber.Text = `DAY {number}`
		hour.Text = OfficeDay.formatHour(OfficeDay.minutes())
		setOpen(OfficeDay.isOpen())
	end)

	local clockOuter = clock.Parent :: Frame
	local ratingOuter = rating.Parent :: Frame
	local statusOuter = status.Parent :: Frame
	local calendarOuter = calendar.Parent :: Frame
	local careerOuter = career.Parent :: Frame
	local compactOuter = compactCareer.Parent :: Frame

	local function layout()
		local viewport = gui.AbsoluteSize
		local settings = ClientSettings.get()
		local touch = CopperKit.touchLayout(viewport)
		fullBoard.Visible = not touch
		compactBoard.Visible = touch
		calendarOuter.Visible = not touch
		careerOuter.Visible = not touch
		compactOuter.Visible = touch
		if touch then
			-- bas de l'écran, entre le stick (gauche) et le bouton de saut (droite)
			clockOuter.Position = UDim2.fromOffset(19, 18)
			ratingOuter.Position = UDim2.fromOffset(177, 18)
			statusOuter.Position = UDim2.fromOffset(371, 18)
			root.Size = UDim2.fromOffset(COMPACT_W, COMPACT_H)
			local factor = CopperKit.touchFactor(viewport)
			local portrait = viewport.Y > viewport.X
			-- paysage : entre le stick et le saut ; portrait : au-dessus d'eux,
			-- sur toute la largeur
			local gutter = if portrait then 10 else math.max(140, viewport.X * 0.2)
			scale.Scale = math.min(0.62 * factor * settings.UiScale, math.max(0.3, (viewport.X - 2 * gutter) / COMPACT_W))
			root.AnchorPoint = Vector2.new(0.5, 1)
			root.Position = UDim2.new(0.5, 0, 1, if portrait then -math.ceil(150 * factor) else -6)
			-- Missions sous le portefeuille (haut gauche)
			local walletHeight = CopperKit.WalletSize.Y * CopperKit.TouchWalletScale * factor * settings.UiScale
			missions.Position = UDim2.fromOffset(12, 8 + math.ceil(walletHeight) + 6)
			missionsScale.Scale = factor * settings.UiScale
			return
		end
		clockOuter.Position = UDim2.fromOffset(277, 18)
		ratingOuter.Position = UDim2.fromOffset(437, 18)
		statusOuter.Position = UDim2.fromOffset(633, 18)
		root.Size = UDim2.fromOffset(WIDTH, HEIGHT)
		-- même maquette sur tous les écrans, réduite pour tenir en largeur
		-- proportions de la maquette validée en 1920 × 1080
		local desktop = CopperKit.desktopScale(viewport)
		scale.Scale = math.min(desktop * settings.UiScale, math.max(0.35, (viewport.X - 20) / WIDTH))
		missionsScale.Scale = desktop * settings.UiScale
		local height = HEIGHT * scale.Scale
		local sideSpace = (viewport.X - WIDTH * scale.Scale) / 2
		-- Sur un écran assez large, le bandeau remonte au niveau des boutons
		-- Roblox (Paramètres) sans les chevaucher.
		local inset = GuiService:GetGuiInset().Y
		local raised = inset > 0 and sideSpace >= 290
		root.AnchorPoint = Vector2.new(0.5, 0)
		root.Position = UDim2.new(0.5, 0, 0, if raised then -inset + 10 else 8)
		local bottom = (if raised then -inset + 10 else 8) + math.ceil(height)
		local missionInset = if viewport.Y < 460 and viewport.X >= 490 then 38 else 12
		missions.Position = if sideSpace >= 146 then UDim2.fromOffset(12, 8)
			else UDim2.fromOffset(math.max(missionInset, sideSpace), bottom)
	end

	local tween: Tween? = nil
	local trackWidth = 340 - 4
	local function refresh()
		local rank = player:GetAttribute(attributes.rank)
		local visible = not ClientSettings.get().HideHud and player:GetAttribute("HideHud") ~= true and typeof(rank) == "number"
		root.Visible = visible
		missions.Visible = visible
		if typeof(rank) ~= "number" then return end
		local dept = player:GetAttribute(attributes.department)
		local assigned = if typeof(dept) == "string" then Ranks.department(dept) else nil
		local shown = Ranks.get(if assigned and rank >= assigned.firstRank then math.min(rank, assigned.lastRank) else rank)
		local xp = player:GetAttribute(attributes.xp)
		local current = if typeof(xp) == "number" then xp else 0
		local need = Ranks.xpToNext(rank)
		rankLabel.Text = `RANK {rank}`
		rankLabel2.Text = rankLabel.Text
		titleLabel.Text = shown.title
		xpLabel.Text = if need == math.huge then "MAX RANK" else `{current}/{need} XP`
		xpLabel2.Text = xpLabel.Text
		local ratio = if need == math.huge then 1 else math.clamp(current / need, 0, 1)
		xpFill.Visible = ratio > 0
		xpFill2.Visible = ratio > 0
		xpFill2.Size = UDim2.fromOffset(math.floor((compactTrack - 4) * ratio), 12)
		local size = UDim2.fromOffset(math.floor(trackWidth * ratio), 14)
		if tween then tween:Cancel() end
		if GuiService.ReducedMotionEnabled or not visible then
			xpFill.Size = size
		else
			tween = TweenService:Create(xpFill, TweenInfo.new(0.25), { Size = size })
			tween:Play()
		end
	end

	for _, name in { attributes.rank, attributes.xp, attributes.department, "HideHud" } do
		player:GetAttributeChangedSignal(name):Connect(refresh)
	end
	gui:GetPropertyChangedSignal("AbsoluteSize"):Connect(layout)
	UserInputService:GetPropertyChangedSignal("PreferredInput"):Connect(layout)
	ClientSettings.Changed:Connect(function()
		layout()
		refresh()
	end)
	layout()
	refresh()
	return root, missions
end

return CareerHud
