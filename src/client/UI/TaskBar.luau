--!strict
-- Barre de tâche commune (mode focus, Clean the Floor) : centrée en bas,
-- icône | titre, consigne, progression | bouton « Quitter (Q) », chrono et erreurs.
-- En mode panneau (tâches 2D), une puce compacte en haut de l'écran garde le
-- chrono et les erreurs visibles sans couvrir le panneau.

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Assets = require(ReplicatedStorage.Shared.Assets)
local TaskPerformance = require(ReplicatedStorage.Shared.TaskPerformance)
local Motion = require(script.Parent.Motion)
local Theme = require(script.Parent.Theme)
local CopperKit = require(script.Parent.CopperKit)

local PANEL = Theme.Colors.wood
local CREAM = Theme.Colors.cream
local HINT = Theme.Colors.creamDim
local TRACK = Theme.Colors.woodDark
local BRASS = Theme.Colors.copper
local AMBER = Theme.Colors.warning
local GREEN = Theme.Colors.success
local RED = Theme.Colors.danger
local TEXT_LEFT = 88
local RIGHT_COLUMN = 124

export type TaskBar = {
	card: Frame,
	chip: Frame,
	quit: TextButton,
	set: (title: string, icon: string, hint: string) -> (),
	hint: (text: string) -> (),
	progress: (value: number) -> (),
	clock: (elapsed: number, par: number?) -> (),
	mistakes: (count: number) -> (),
	compact: (on: boolean) -> (),
	done: (text: string?) -> (),
}

local TaskBar = {}

local function round(parent: Instance, radius: UDim)
	local corner = Instance.new("UICorner")
	corner.CornerRadius = radius
	corner.Parent = parent
end

local function label(parent: Instance, name: string, y: number, height: number, size: number, color: Color3, font: Font): TextLabel
	local text = Instance.new("TextLabel")
	text.Name = name
	text.BackgroundTransparency = 1
	text.Position = UDim2.fromOffset(TEXT_LEFT, y)
	text.Size = UDim2.new(1, -TEXT_LEFT - RIGHT_COLUMN, 0, height)
	text.FontFace = font
	text.TextSize = size
	text.TextColor3 = color
	text.TextXAlignment = Enum.TextXAlignment.Left
	text.TextTruncate = Enum.TextTruncate.AtEnd
	text.Parent = parent
	return text
end

-- Statut du chrono : couleur + symbole (lisible sans distinguer les couleurs).
local function clockStatus(elapsed: number, par: number?): (Color3, string)
	if not par then
		return HINT, Theme.Glyphs.timer
	end
	if elapsed <= par then
		return GREEN, Theme.Glyphs.timer
	elseif elapsed <= par * 1.5 then
		return AMBER, Theme.Glyphs.warning
	end
	return RED, Theme.Glyphs.warning
end

function TaskBar.build(parent: Instance): TaskBar
	local bodyFont = Theme.Fonts.body
	local boldFont = Theme.Fonts.label

	local card = Instance.new("Frame")
	card.Name = "TaskBar"
	card.AnchorPoint = Vector2.new(0.5, 1)
	card.Position = UDim2.new(0.5, 0, 1, -56)
	card.Size = UDim2.new(0.92, 0, 0, 76)
	card.BackgroundColor3 = PANEL
	card.BackgroundTransparency = 0.04
	card.BorderSizePixel = 0
	card.Parent = parent
	round(card, UDim.new(0, 12))
	local limit = Instance.new("UISizeConstraint")
	limit.MaxSize = Vector2.new(600, 76)
	limit.Parent = card
	local gradient = Instance.new("UIGradient")
	gradient.Rotation = 90
	gradient.Color = ColorSequence.new(Color3.new(1, 1, 1), Color3.fromRGB(175, 160, 150))
	gradient.Parent = card
	local edge = Instance.new("UIStroke")
	edge.Color = Theme.Colors.copperDark
	edge.Transparency = 0
	edge.Thickness = 2
	edge.Parent = card
	local edgeColor = edge.Color
	local cardScale = Instance.new("UIScale")
	cardScale.Parent = card

	local icon = Instance.new("ImageLabel")
	icon.Name = "Icon"
	icon.BackgroundTransparency = 1
	icon.AnchorPoint = Vector2.new(0, 0.5)
	icon.Position = UDim2.new(0, 18, 0.5, 0)
	icon.Size = UDim2.fromOffset(40, 40)
	icon.ImageColor3 = CREAM
	icon.ScaleType = Enum.ScaleType.Fit
	icon.Parent = card
	local divider = Instance.new("Frame")
	divider.Name = "Divider"
	divider.AnchorPoint = Vector2.new(0, 0.5)
	divider.Position = UDim2.new(0, 72, 0.5, 0)
	divider.Size = UDim2.fromOffset(1, 44)
	divider.BackgroundColor3 = CREAM
	divider.BackgroundTransparency = 0.7
	divider.BorderSizePixel = 0
	divider.Parent = card

	local title = label(card, "Title", 7, 26, 22, CREAM, Theme.Fonts.title)
	local hint = label(card, "Hint", 33, 18, 16, HINT, bodyFont)

	local bar = Instance.new("Frame")
	bar.Name = "Progress"
	bar.BackgroundColor3 = TRACK
	bar.BorderSizePixel = 0
	bar.Position = UDim2.new(0, TEXT_LEFT, 1, -17)
	bar.Size = UDim2.new(1, -TEXT_LEFT - RIGHT_COLUMN, 0, 6)
	bar.Parent = card
	round(bar, UDim.new(1, 0))
	local fill = Instance.new("Frame")
	fill.Name = "Fill"
	fill.BackgroundColor3 = AMBER
	fill.BorderSizePixel = 0
	fill.Size = UDim2.fromScale(0, 1)
	fill.Parent = bar
	round(fill, UDim.new(1, 0))
	-- léger relief sur la jauge (sans animation permanente)
	local shine = Instance.new("UIGradient")
	shine.Rotation = 90
	shine.Color = ColorSequence.new(Color3.new(1, 1, 1), Color3.fromRGB(200, 190, 170))
	shine.Parent = fill
	-- repères des paliers 25 / 50 / 75 %
	for _, mark in { 0.25, 0.5, 0.75 } do
		local tick = Instance.new("Frame")
		tick.Name = "Milestone"
		tick.AnchorPoint = Vector2.new(0.5, 0.5)
		tick.Position = UDim2.fromScale(mark, 0.5)
		tick.Size = UDim2.fromOffset(2, 10)
		tick.BackgroundColor3 = CREAM
		tick.BackgroundTransparency = 0.6
		tick.BorderSizePixel = 0
		tick.ZIndex = 2
		tick.Parent = bar
	end
	local percent = Instance.new("TextLabel")
	percent.Name = "Percent"
	percent.BackgroundTransparency = 1
	percent.AnchorPoint = Vector2.new(0, 0.5)
	percent.Position = UDim2.new(1, 8, 0.5, 0)
	percent.Size = UDim2.fromOffset(40, 16)
	percent.FontFace = boldFont
	percent.TextSize = 13
	percent.TextColor3 = HINT
	percent.TextXAlignment = Enum.TextXAlignment.Left
	percent.Text = ""
	-- la longueur de la jauge suffit ; la colonne de droite porte chrono et erreurs
	percent.Visible = false
	percent.Parent = bar

	local quit = Instance.new("TextButton")
	quit.Name = "Quit"
	quit.AnchorPoint = Vector2.new(1, 0)
	quit.Position = UDim2.new(1, -12, 0, 10)
	quit.Size = UDim2.fromOffset(96, 28)
	quit.BackgroundColor3 = PANEL
	quit.BackgroundTransparency = 0.6
	quit.TextColor3 = CREAM
	quit.FontFace = bodyFont
	quit.TextSize = 15
	quit.Text = "Quit (Q)"
	quit.Parent = card
	round(quit, UDim.new(1, 0))
	local quitStroke = Instance.new("UIStroke")
	quitStroke.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
	quitStroke.Color = BRASS
	quitStroke.Thickness = 1
	quitStroke.Parent = quit

	-- chrono et erreurs sous le bouton Quitter
	local timer = Instance.new("TextLabel")
	timer.Name = "Timer"
	timer.BackgroundTransparency = 1
	timer.AnchorPoint = Vector2.new(1, 0)
	timer.Position = UDim2.new(1, -12, 0, 42)
	timer.Size = UDim2.fromOffset(RIGHT_COLUMN - 4, 16)
	timer.FontFace = boldFont
	timer.TextSize = 15
	timer.TextColor3 = HINT
	timer.TextXAlignment = Enum.TextXAlignment.Right
	timer.Text = ""
	timer.Parent = card
	local errors = timer:Clone()
	errors.Name = "Mistakes"
	errors.Position = UDim2.new(1, -12, 0, 57)
	errors.TextSize = 13
	errors.TextColor3 = RED
	errors.Parent = card

	-- puce compacte des panneaux 2D (haut de l'écran)
	local chip = Instance.new("Frame")
	chip.Name = "TaskChip"
	chip.AnchorPoint = Vector2.new(0.5, 0)
	chip.Position = UDim2.new(0.5, 0, 0, 8)
	chip.Size = UDim2.fromOffset(0, 34)
	chip.AutomaticSize = Enum.AutomaticSize.X
	chip.BackgroundColor3 = PANEL
	chip.BackgroundTransparency = 0.1
	chip.BorderSizePixel = 0
	chip.Visible = false
	chip.Parent = parent
	round(chip, UDim.new(1, 0))
	local chipStroke = Instance.new("UIStroke")
	chipStroke.Color = BRASS
	chipStroke.Thickness = 1.5
	chipStroke.Parent = chip
	local chipPad = Instance.new("UIPadding")
	chipPad.PaddingLeft = UDim.new(0, 14)
	chipPad.PaddingRight = UDim.new(0, 14)
	chipPad.Parent = chip
	local chipList = Instance.new("UIListLayout")
	chipList.FillDirection = Enum.FillDirection.Horizontal
	chipList.VerticalAlignment = Enum.VerticalAlignment.Center
	chipList.Padding = UDim.new(0, 12)
	chipList.SortOrder = Enum.SortOrder.LayoutOrder
	chipList.Parent = chip
	local function chipText(name: string, order: number, color: Color3, font: Font): TextLabel
		local t = Instance.new("TextLabel")
		t.Name = name
		t.LayoutOrder = order
		t.BackgroundTransparency = 1
		t.AutomaticSize = Enum.AutomaticSize.X
		t.Size = UDim2.fromOffset(0, 24)
		t.FontFace = font
		t.TextSize = 17
		t.TextColor3 = color
		t.Text = ""
		t.Parent = chip
		return t
	end
	local chipTitle = chipText("Title", 1, CREAM, boldFont)
	local chipTimer = chipText("Timer", 2, HINT, boldFont)
	local chipErrors = chipText("Mistakes", 3, RED, boldFont)

	local lastMilestone = 0
	local shownMistakes = 0
	local self: TaskBar
	self = {
		card = card,
		chip = chip,
		quit = quit,
		set = function(titleText, image, hintText)
			title.Text = titleText
			chipTitle.Text = titleText
			icon.Image = image
			hint.Text = hintText
			fill.Size = UDim2.fromScale(0, 1)
			fill.BackgroundColor3 = AMBER
			percent.Text = ""
			timer.Text = ""
			chipTimer.Text = ""
			errors.Text = ""
			chipErrors.Text = ""
			lastMilestone = 0
			shownMistakes = 0
			-- entrée : la carte rebondit depuis le bas
			cardScale.Scale = if Motion.reduced() then 1 else 0.85
			Motion.tween(cardScale, 0.3, { Scale = 1 }, Enum.EasingStyle.Back)
		end,
		hint = function(text)
			hint.Text = text
		end,
		progress = function(value)
			local v = math.clamp(value, 0, 1)
			Motion.tween(fill, Theme.Motion.fast, { Size = UDim2.fromScale(v, 1) })
			percent.Text = if v > 0 then `{math.floor(v * 100 + 0.5)}%` else ""
			-- palier franchi : note montante et éclat de la jauge
			local milestone = math.floor(v * 4)
			if milestone > lastMilestone and v < 1 then
				lastMilestone = milestone
				Assets.play("tick", nil, 0.3, 1 + milestone * 0.18)
				fill.BackgroundColor3 = Color3.fromRGB(255, 226, 150)
				Motion.tween(fill, 0.35, { BackgroundColor3 = AMBER })
			end
		end,
		clock = function(elapsed, par)
			local text = if par
				then `{TaskPerformance.formatTime(elapsed)} / {TaskPerformance.formatTime(par)}`
				else TaskPerformance.formatTime(elapsed)
			local color, glyph = clockStatus(elapsed, par)
			timer.Text = `{glyph} {text}`
			timer.TextColor3 = color
			chipTimer.Text = `{glyph} {text}`
			chipTimer.TextColor3 = color
		end,
		mistakes = function(count)
			local text = if count > 0 then `{Theme.Glyphs.danger} {count}` else ""
			errors.Text = text
			chipErrors.Text = text
			if count > shownMistakes then
				-- la carte tressaute en rouge
				edge.Color = RED
				Motion.tween(edge, 0.5, { Color = edgeColor })
				chipStroke.Color = RED
				Motion.tween(chipStroke, 0.5, { Color = BRASS })
			end
			shownMistakes = count
		end,
		compact = function(on)
			card.Visible = not on
			chip.Visible = on
			if on and parent:IsA("LayerCollector") then
				-- loin du bandeau de carrière : en bas sur ordinateur, en haut en tactile
				local touch = CopperKit.touchLayout((parent :: any).AbsoluteSize)
				chip.AnchorPoint = Vector2.new(0.5, if touch then 0 else 1)
				chip.Position = if touch then UDim2.new(0.5, 0, 0, 8) else UDim2.new(0.5, 0, 1, -12)
			end
		end,
		done = function(text)
			fill.Size = UDim2.fromScale(1, 1)
			fill.BackgroundColor3 = GREEN
			percent.Text = "100%"
			hint.Text = `{Theme.Glyphs.success} {text or "Task complete!"}`
			if not Motion.reduced() then
				cardScale.Scale = 1.06
			end
			Motion.tween(cardScale, 0.3, { Scale = 1 }, Enum.EasingStyle.Back)
		end,
	}
	return self
end

return TaskBar
