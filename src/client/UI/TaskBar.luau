--!strict
-- Barre de tâche commune (mode focus, Clean the Floor) : centrée en bas,
-- icône | titre, consigne, progression | bouton « Quitter (Q) ».

local TweenService = game:GetService("TweenService")

local PANEL = Color3.fromHex("3F342C")
local CREAM = Color3.fromHex("F1E4CA")
local HINT = Color3.fromHex("D6C8AE")
local TRACK = Color3.fromHex("6A5D52")
local BRASS = Color3.fromHex("C9A25E")
local AMBER = Color3.fromHex("E2A94A")
local GREEN = Color3.fromHex("6FD39A")
local TEXT_LEFT = 88

export type TaskBar = {
	card: Frame,
	quit: TextButton,
	set: (title: string, icon: string, hint: string) -> (),
	hint: (text: string) -> (),
	progress: (value: number) -> (),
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
	text.Size = UDim2.new(1, -TEXT_LEFT - 124, 0, height)
	text.FontFace = font
	text.TextSize = size
	text.TextColor3 = color
	text.TextXAlignment = Enum.TextXAlignment.Left
	text.TextTruncate = Enum.TextTruncate.AtEnd
	text.Parent = parent
	return text
end

function TaskBar.build(parent: Instance): TaskBar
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
	gradient.Color = ColorSequence.new(Color3.new(1, 1, 1), Color3.fromRGB(205, 200, 195))
	gradient.Parent = card
	local edge = Instance.new("UIStroke")
	edge.Color = Color3.new(0, 0, 0)
	edge.Transparency = 0.55
	edge.Thickness = 1.5
	edge.Parent = card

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

	local title = label(card, "Title", 9, 24, 21, CREAM, Font.new(Font.fromEnum(Enum.Font.Bodoni).Family, Enum.FontWeight.Bold))
	local hint = label(card, "Hint", 33, 18, 15, HINT, Font.fromEnum(Enum.Font.BuilderSans))

	local bar = Instance.new("Frame")
	bar.Name = "Progress"
	bar.BackgroundColor3 = TRACK
	bar.BorderSizePixel = 0
	bar.Position = UDim2.new(0, TEXT_LEFT, 1, -17)
	bar.Size = UDim2.new(1, -TEXT_LEFT - 40, 0, 6)
	bar.Parent = card
	round(bar, UDim.new(1, 0))
	local fill = Instance.new("Frame")
	fill.Name = "Fill"
	fill.BackgroundColor3 = AMBER
	fill.BorderSizePixel = 0
	fill.Size = UDim2.fromScale(0, 1)
	fill.Parent = bar
	round(fill, UDim.new(1, 0))

	local quit = Instance.new("TextButton")
	quit.Name = "Quit"
	quit.AnchorPoint = Vector2.new(1, 0)
	quit.Position = UDim2.new(1, -12, 0, 14)
	quit.Size = UDim2.fromOffset(96, 28)
	quit.BackgroundColor3 = PANEL
	quit.BackgroundTransparency = 0.6
	quit.TextColor3 = CREAM
	quit.FontFace = Font.fromEnum(Enum.Font.BuilderSans)
	quit.TextSize = 15
	quit.Text = "Quitter (Q)"
	quit.Parent = card
	round(quit, UDim.new(1, 0))
	local quitStroke = Instance.new("UIStroke")
	quitStroke.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
	quitStroke.Color = BRASS
	quitStroke.Thickness = 1
	quitStroke.Parent = quit

	local self: TaskBar
	self = {
		card = card,
		quit = quit,
		set = function(titleText, image, hintText)
			title.Text = titleText
			icon.Image = image
			hint.Text = hintText
			fill.Size = UDim2.fromScale(0, 1)
			fill.BackgroundColor3 = AMBER
		end,
		hint = function(text)
			hint.Text = text
		end,
		progress = function(value)
			TweenService:Create(fill, TweenInfo.new(0.15), { Size = UDim2.fromScale(math.clamp(value, 0, 1), 1) }):Play()
		end,
		done = function(text)
			fill.Size = UDim2.fromScale(1, 1)
			fill.BackgroundColor3 = GREEN
			hint.Text = text or "Parfait !"
		end,
	}
	return self
end

return TaskBar
