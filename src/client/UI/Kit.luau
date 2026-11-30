--!strict
-- Kit UI Evil Inc. : composants au style de la maquette (bois, métal, laiton,
-- panneaux sombres). Les images EI_ (UI_Folder) sont recadrées par Shared.UIImages ;
-- EI_Btn et EI_Tab sont gris pour être teintés (ImageColor3).

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local TweenService = game:GetService("TweenService")
local UserInputService = game:GetService("UserInputService")

local Assets = require(ReplicatedStorage.Shared.Assets)
local UIImages = require(ReplicatedStorage.Shared.UIImages)

local Kit = {}

Kit.Colors = table.freeze({
	cream = Color3.fromHex("EADBC0"),
	creamDim = Color3.fromHex("BFAF94"),
	brass = Color3.fromHex("C9984E"),
	amber = Color3.fromHex("E8A93B"),
	red = Color3.fromHex("B3302B"),
	redBright = Color3.fromHex("C7372F"),
	green = Color3.fromHex("2F8F6B"),
	tealHeader = Color3.fromHex("2C4A44"),
	tabIdle = Color3.fromHex("5C5752"),
	tile = Color3.fromHex("4A4D48"),
	track = Color3.fromHex("161917"),
	ink = Color3.fromHex("1A1614"),
	stripeOrange = Color3.fromHex("C8692E"),
	stripeRed = Color3.fromHex("A3302A"),
})

local OSWALD = Font.fromEnum(Enum.Font.Oswald).Family
local CONDENSED = Font.fromEnum(Enum.Font.RobotoCondensed).Family

function Kit.titleFont(): Font
	return Font.new(OSWALD, Enum.FontWeight.Bold)
end

function Kit.labelFont(): Font
	return Font.new(CONDENSED, Enum.FontWeight.Bold)
end

type Props = { [string]: any }

local function apply(instance: Instance, props: Props?)
	if props then
		for key, value in props do
			(instance :: any)[key] = value
		end
	end
end

function Kit.frame(parent: Instance, props: Props?): Frame
	local frame = Instance.new("Frame")
	frame.BackgroundTransparency = 1
	frame.BorderSizePixel = 0
	apply(frame, props)
	frame.Parent = parent
	return frame
end

function Kit.menuBackdrop(parent: Instance, window: GuiObject): TextButton
	local backdrop = Instance.new("TextButton")
	backdrop.Name = "Dim"
	backdrop.Text = ""
	backdrop.BorderSizePixel = 0
	backdrop.BackgroundColor3 = Color3.new(0, 0, 0)
	backdrop.BackgroundTransparency = 0.45
	backdrop.Size = UDim2.fromScale(1, 1)
	backdrop.AutoButtonColor = false
	backdrop.Selectable = false
	backdrop.Parent = parent

	-- Capture les clics sur le bois et les espaces vides, sous les contrôles.
	window.ZIndex = backdrop.ZIndex + 1
	local shield = Instance.new("TextButton")
	shield.Name = "WindowInputShield"
	shield.Text = ""
	shield.BackgroundTransparency = 1
	shield.Size = UDim2.fromScale(1, 1)
	shield.AutoButtonColor = false
	shield.Selectable = false
	shield.ZIndex = 0
	shield.Parent = window
	return backdrop
end

function Kit.text(parent: Instance, text: string, size: number, props: Props?): TextLabel
	local label = Instance.new("TextLabel")
	label.BackgroundTransparency = 1
	label.Text = text
	label.TextSize = size
	label.FontFace = Kit.labelFont()
	label.TextColor3 = Kit.Colors.cream
	label.TextXAlignment = Enum.TextXAlignment.Left
	apply(label, props)
	label.Parent = parent
	return label
end

-- Image EI_ recadrée (et étirable en 9-slice si elle a une marge).
function Kit.image(parent: Instance, name: string, props: Props?): ImageLabel
	local label = Instance.new("ImageLabel")
	label.BackgroundTransparency = 1
	local data = UIImages.get(name)
	if data then
		label.Image = data.image
		label.ImageRectOffset = data.rectOffset
		label.ImageRectSize = data.rectSize
		if data.slice then
			label.ScaleType = Enum.ScaleType.Slice
			label.SliceCenter = data.slice
			label.SliceScale = 0.5
		else
			label.ScaleType = Enum.ScaleType.Fit
		end
	end
	apply(label, props)
	label.Parent = parent
	return label
end

function Kit.panel(parent: Instance, name: string, props: Props?): ImageLabel
	return Kit.image(parent, name, props)
end

-- Bandes diagonales (orange/rouge) comme dans l'en-tête de la maquette.
function Kit.stripes(parent: Instance, colors: { Color3 }, props: Props?): Frame
	local holder = Kit.frame(parent, props)
	holder.ClipsDescendants = true
	for index, color in colors do
		local stripe = Instance.new("Frame")
		stripe.BorderSizePixel = 0
		stripe.BackgroundColor3 = color
		stripe.AnchorPoint = Vector2.new(0.5, 0.5)
		stripe.Size = UDim2.new(0, 14, 2, 0)
		stripe.Position = UDim2.new(0, 10 + (index - 1) * 22, 0.5, 0)
		stripe.Rotation = 24
		stripe.Parent = holder
	end
	return holder
end

local lastMenuClick: Sound? = nil

function Kit.menuClick()
	if lastMenuClick and lastMenuClick.Parent then
		lastMenuClick:Destroy()
	end
	lastMenuClick = Assets.play("menuClick", nil, 0.28)
end

local function pressFeedback(button: GuiButton, scaleTarget: GuiObject, sound: ("menu" | "gameplay" | "silent")?)
	local scale = Instance.new("UIScale")
	scale.Parent = scaleTarget
	local tween = TweenInfo.new(0.08)
	button.MouseEnter:Connect(function()
		TweenService:Create(scale, tween, { Scale = 1.03 }):Play()
	end)
	button.MouseLeave:Connect(function()
		TweenService:Create(scale, tween, { Scale = 1 }):Play()
	end)
	button.MouseButton1Down:Connect(function()
		TweenService:Create(scale, tween, { Scale = 0.96 }):Play()
	end)
	button.MouseButton1Up:Connect(function()
		TweenService:Create(scale, tween, { Scale = 1.03 }):Play()
	end)
	-- manette : le bouton sélectionné grossit comme au survol
	button.SelectionGained:Connect(function()
		TweenService:Create(scale, tween, { Scale = 1.05 }):Play()
	end)
	button.SelectionLost:Connect(function()
		TweenService:Create(scale, tween, { Scale = 1 }):Play()
	end)
	button.Activated:Connect(function()
		if sound == "gameplay" then
			Assets.play("click", nil, 0.35)
		elseif sound ~= "silent" then
			Kit.menuClick()
		end
	end)
end

export type ButtonOptions = {
	text: string?,
	color: Color3,
	icon: string?, -- nom d'image EI_ ou glyphe texte
	textSize: number?,
	textColor: Color3?,
	size: UDim2,
	position: UDim2?,
	anchor: Vector2?,
	name: string?,
	tab: boolean?, -- utilise EI_Tab au lieu de EI_Btn
	sound: ("menu" | "gameplay" | "silent")?,
}

-- Bouton teinté : fond EI_Btn/EI_Tab, icône (image ou glyphe) et texte.
function Kit.button(parent: Instance, options: ButtonOptions): (ImageButton, ImageLabel, TextLabel?)
	local button = Instance.new("ImageButton")
	button.Name = options.name or "Button"
	button.BackgroundTransparency = 1
	button.Size = options.size
	button.Position = options.position or UDim2.new()
	button.AnchorPoint = options.anchor or Vector2.zero
	button.AutoButtonColor = false
	button.ImageTransparency = 1
	button.Parent = parent
	local skin = Kit.image(button, if options.tab then "EI_Tab" else "EI_Btn", {
		Name = "Skin",
		Size = UDim2.fromScale(1, 1),
		ImageColor3 = options.color,
	})
	local contentLeft = 14
	if options.icon then
		local iconSize = math.floor(button.Size.Y.Offset * 0.5)
		if options.icon:sub(1, 3) == "EI_" then
			Kit.image(skin, options.icon, {
				Name = "Icon",
				AnchorPoint = Vector2.new(0, 0.5),
				Position = UDim2.new(0, 16, 0.5, 0),
				Size = UDim2.fromOffset(iconSize + 8, iconSize),
				ImageColor3 = options.textColor or Kit.Colors.cream,
			})
		else
			Kit.text(skin, options.icon, iconSize, {
				Name = "Icon",
				AnchorPoint = Vector2.new(0, 0.5),
				Position = UDim2.new(0, 16, 0.5, 0),
				Size = UDim2.fromOffset(iconSize + 8, iconSize),
				TextColor3 = options.textColor or Kit.Colors.cream,
				TextXAlignment = Enum.TextXAlignment.Center,
				FontFace = Kit.titleFont(),
			})
		end
		contentLeft = 16 + iconSize + 20
	end
	local label: TextLabel? = nil
	if options.text then
		label = Kit.text(skin, options.text, options.textSize or 22, {
			Name = "Label",
			Position = UDim2.new(0, if options.icon then contentLeft else 0, 0, 0),
			Size = UDim2.new(1, if options.icon then -contentLeft - 10 else 0, 1, 0),
			TextColor3 = options.textColor or Kit.Colors.cream,
			TextXAlignment = if options.icon then Enum.TextXAlignment.Left else Enum.TextXAlignment.Center,
			TextStrokeTransparency = 0.7,
		})
	end
	pressFeedback(button, skin, options.sound)
	return button, skin, label
end

-- Curseur 0..1 : piste sombre graduée, remplissage ambre, poignée métal.
export type Slider = { set: (value: number) -> (), get: () -> number }
function Kit.slider(parent: Instance, props: Props, value: number, onChange: (number) -> ()): Slider
	local holder = Kit.frame(parent, props)
	local track = Instance.new("Frame")
	track.Name = "Track"
	track.BackgroundColor3 = Kit.Colors.track
	track.BorderSizePixel = 0
	track.Size = UDim2.new(1, 0, 0, 22)
	track.Position = UDim2.new(0, 0, 0.5, -16)
	track.Parent = holder
	local corner = Instance.new("UICorner")
	corner.CornerRadius = UDim.new(0, 6)
	corner.Parent = track
	local stroke = Instance.new("UIStroke")
	stroke.Color = Color3.fromHex("3A3A36")
	stroke.Thickness = 2
	stroke.Parent = track
	local fill = Instance.new("Frame")
	fill.Name = "Fill"
	fill.BorderSizePixel = 0
	fill.BackgroundColor3 = Color3.new(1, 1, 1)
	fill.Size = UDim2.fromScale(value, 1)
	fill.Parent = track
	local fillCorner = corner:Clone()
	fillCorner.Parent = fill
	local gradient = Instance.new("UIGradient")
	gradient.Color = ColorSequence.new(Color3.fromHex("F0B54A"), Color3.fromHex("D9892B"))
	gradient.Rotation = 90
	gradient.Parent = fill
	for i = 0, 6 do
		local tick = Instance.new("Frame")
		tick.BorderSizePixel = 0
		tick.BackgroundColor3 = Color3.fromHex("6E6A62")
		tick.Size = UDim2.fromOffset(2, 8)
		tick.AnchorPoint = Vector2.new(0.5, 0)
		tick.Position = UDim2.new(i / 6, 0, 0.5, 12)
		tick.Parent = holder
	end
	local knob = Kit.image(holder, "EI_Btn", {
		Name = "Knob",
		AnchorPoint = Vector2.new(0.5, 0.5),
		Size = UDim2.fromOffset(28, 38),
		Position = UDim2.new(value, 0, 0.5, -5),
		ImageColor3 = Color3.fromHex("D8D0BE"),
		ZIndex = 3,
	})

	local current = value
	local function set(newValue: number)
		current = math.clamp(newValue, 0, 1)
		fill.Size = UDim2.fromScale(current, 1)
		knob.Position = UDim2.new(current, 0, 0.5, -5)
	end
	local dragging = false
	local function fromInput(input: InputObject)
		local x = (input.Position.X - track.AbsolutePosition.X) / math.max(track.AbsoluteSize.X, 1)
		set(x)
		onChange(current)
	end
	local hit = Instance.new("TextButton")
	hit.Name = "Hit"
	hit.Text = ""
	hit.BackgroundTransparency = 1
	hit.Size = UDim2.new(1, 20, 1, 0)
	hit.Position = UDim2.fromOffset(-10, 0)
	hit.ZIndex = 4
	hit.Parent = holder
	hit.InputBegan:Connect(function(input)
		if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
			dragging = true
			fromInput(input)
		end
	end)
	UserInputService.InputChanged:Connect(function(input)
		if dragging and (input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch) then
			fromInput(input)
		end
	end)
	UserInputService.InputEnded:Connect(function(input)
		if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
			dragging = false
		end
	end)
	return { set = set, get = function() return current end }
end

-- Case à cocher métal ; coche laiton.
export type Checkbox = { set: (value: boolean) -> (), get: () -> boolean }
function Kit.checkbox(parent: Instance, props: Props, value: boolean, onChange: (boolean) -> ()): Checkbox
	local box = Instance.new("TextButton")
	box.Name = "Checkbox"
	box.Text = ""
	box.AutoButtonColor = false
	box.BackgroundColor3 = Kit.Colors.track
	box.Size = UDim2.fromOffset(46, 46)
	apply(box, props)
	box.Parent = parent
	local corner = Instance.new("UICorner")
	corner.CornerRadius = UDim.new(0, 8)
	corner.Parent = box
	local stroke = Instance.new("UIStroke")
	stroke.Color = Color3.fromHex("B4AC9C")
	stroke.Thickness = 3
	stroke.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
	stroke.Parent = box
	local check = Kit.text(box, "✓", 34, {
		Size = UDim2.fromScale(1, 1),
		TextXAlignment = Enum.TextXAlignment.Center,
		TextColor3 = Kit.Colors.amber,
		FontFace = Kit.titleFont(),
	})
	local current = value
	local function set(newValue: boolean)
		current = newValue
		check.Visible = current
	end
	set(value)
	box.Activated:Connect(function()
		set(not current)
		Kit.menuClick()
		onChange(current)
	end)
	return { set = set, get = function() return current end }
end

-- Petite tuile carrée sombre avec une icône (début de ligne de réglage).
function Kit.iconTile(parent: Instance, icon: string, props: Props?): ImageLabel
	local tile = Kit.image(parent, "EI_Btn", {
		Name = "IconTile",
		Size = UDim2.fromOffset(64, 60),
		ImageColor3 = Kit.Colors.tile,
	})
	apply(tile, props)
	if icon:sub(1, 3) == "EI_" then
		Kit.image(tile, icon, {
			Name = "Icon",
			AnchorPoint = Vector2.new(0.5, 0.5),
			Position = UDim2.fromScale(0.5, 0.5),
			Size = UDim2.fromScale(0.62, 0.62),
			ImageColor3 = Color3.fromHex("E2DCCF"),
		})
	else
		Kit.text(tile, icon, 30, {
			Size = UDim2.fromScale(1, 1),
			TextXAlignment = Enum.TextXAlignment.Center,
			TextColor3 = Color3.fromHex("E2DCCF"),
			FontFace = Kit.titleFont(),
		})
	end
	return tile
end

-- Ajuste un contenu conçu pour `design` pixels à la taille de l'écran.
function Kit.fitScale(window: GuiObject, design: Vector2, gui: LayerCollector)
	local scale = Instance.new("UIScale")
	scale.Parent = window
	local function update()
		local size = gui.AbsoluteSize
		scale.Scale = math.min(size.X * 0.94 / design.X, size.Y * 0.9 / design.Y, 1.2)
	end
	gui:GetPropertyChangedSignal("AbsoluteSize"):Connect(update)
	update()
	return scale
end

return Kit
