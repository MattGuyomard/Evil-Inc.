--!strict
-- Panneaux de tâches 2D façon Among Us : fond assombri, cadre métal épais vissé,
-- écran sombre avec reflets, bouton « X » rond en haut à gauche, légende du lieu
-- sous le panneau et tampon « TERMINÉ » animé. Les dessins utilisent des aplats
-- cernés de noir (UIStroke) pour le style cartoon.

local Layers = require(script.Parent.Theme).Layers
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local TweenService = game:GetService("TweenService")
local Workspace = game:GetService("Workspace")

local Assets = require(ReplicatedStorage.Shared.Assets)
local Motion = require(script.Parent.Motion)

local player = Players.LocalPlayer

local TaskPanel = {}

TaskPanel.OUTLINE = Color3.fromRGB(18, 17, 22)
TaskPanel.FONT = Font.fromEnum(Enum.Font.FredokaOne)

export type Panel = {
	gui: ScreenGui,
	holder: Frame,
	content: CanvasGroup,
	width: number,
	height: number,
	toLocal: (screen: Vector2) -> Vector2,
	toScreen: (point: Vector2) -> Vector2,
	stamp: (text: string, color: Color3?, sound: string?) -> (),
	flash: (color: Color3?) -> (),
	shake: (strength: number?) -> (),
	onClose: (callback: () -> ()) -> (),
	close: () -> (),
}

local function stroke(parent: GuiObject, thickness: number, color: Color3?): UIStroke
	local s = Instance.new("UIStroke")
	s.Thickness = thickness
	s.Color = color or TaskPanel.OUTLINE
	s.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
	s.LineJoinMode = Enum.LineJoinMode.Round
	s.Parent = parent
	return s
end
TaskPanel.stroke = stroke

local function corner(parent: GuiObject, radius: UDim)
	local c = Instance.new("UICorner")
	c.CornerRadius = radius
	c.Parent = parent
end

export type BoxProps = {
	pos: Vector2,
	size: Vector2,
	color: Color3,
	stroke: number?,
	radius: number?, -- pixels ; -1 = arrondi complet
	rotation: number?,
	z: number?,
	anchor: Vector2?,
	transparency: number?,
	name: string?,
}

-- Rectangle cerné (position du point d'ancrage, en pixels du contenu).
function TaskPanel.box(parent: GuiObject, props: BoxProps): Frame
	local f = Instance.new("Frame")
	f.Name = props.name or "Box"
	f.AnchorPoint = props.anchor or Vector2.new(0.5, 0.5)
	f.Position = UDim2.fromOffset(props.pos.X, props.pos.Y)
	f.Size = UDim2.fromOffset(props.size.X, props.size.Y)
	f.BackgroundColor3 = props.color
	f.BackgroundTransparency = props.transparency or 0
	f.BorderSizePixel = 0
	f.Rotation = props.rotation or 0
	f.ZIndex = props.z or 2
	if props.radius then
		corner(f, if props.radius < 0 then UDim.new(1, 0) else UDim.new(0, props.radius))
	end
	if props.stroke and props.stroke > 0 then
		stroke(f, props.stroke)
	end
	f.Parent = parent
	return f
end

function TaskPanel.circle(parent: GuiObject, center: Vector2, diameter: number, color: Color3, outline: number?, z: number?): Frame
	return TaskPanel.box(parent, { pos = center, size = Vector2.new(diameter, diameter), color = color, stroke = outline or 3, radius = -1, z = z })
end

-- Trait épais arrondi entre deux points.
function TaskPanel.setLine(frame: Frame, a: Vector2, b: Vector2, thickness: number?)
	local delta = b - a
	local length = delta.Magnitude
	frame.Position = UDim2.fromOffset((a.X + b.X) / 2, (a.Y + b.Y) / 2)
	frame.Size = UDim2.fromOffset(length + (thickness or frame.Size.Y.Offset), thickness or frame.Size.Y.Offset)
	frame.Rotation = math.deg(math.atan2(delta.Y, delta.X))
end
function TaskPanel.line(parent: GuiObject, a: Vector2, b: Vector2, thickness: number, color: Color3, outline: number?, z: number?): Frame
	local f = TaskPanel.box(parent, { pos = a, size = Vector2.new(1, thickness), color = color, stroke = outline or 0, radius = -1, z = z })
	TaskPanel.setLine(f, a, b, thickness)
	return f
end

function TaskPanel.text(parent: GuiObject, text: string, pos: Vector2, size: Vector2, textSize: number, color: Color3?, z: number?): TextLabel
	local t = Instance.new("TextLabel")
	t.BackgroundTransparency = 1
	t.AnchorPoint = Vector2.new(0.5, 0.5)
	t.Position = UDim2.fromOffset(pos.X, pos.Y)
	t.Size = UDim2.fromOffset(size.X, size.Y)
	t.FontFace = TaskPanel.FONT
	t.TextSize = textSize
	t.TextColor3 = color or Color3.new(1, 1, 1)
	t.TextStrokeColor3 = TaskPanel.OUTLINE
	t.TextStrokeTransparency = 0
	t.Text = text
	t.ZIndex = z or 5
	t.Parent = parent
	return t
end

function TaskPanel.gradient(frame: GuiObject, top: Color3, bottom: Color3, rotation: number?)
	local g = Instance.new("UIGradient")
	g.Color = ColorSequence.new(top, bottom)
	g.Rotation = rotation or 90
	g.Parent = frame
end

-- Petit texte qui monte et s'efface (« +1 », symboles), en pixels du contenu.
function TaskPanel.float(parent: GuiObject, text: string, pos: Vector2, color: Color3?, size: number?)
	local label = TaskPanel.text(parent, text, pos, Vector2.new(220, 44), size or 28, color or Color3.fromRGB(140, 255, 160), 95)
	if Motion.reduced() then
		Motion.tween(label, 0.6, { TextTransparency = 1, TextStrokeTransparency = 1 })
		task.delay(0.8, function()
			label:Destroy()
		end)
		return
	end
	local s = Instance.new("UIScale")
	s.Scale = 0.5
	s.Parent = label
	TweenService:Create(s, TweenInfo.new(0.2, Enum.EasingStyle.Back, Enum.EasingDirection.Out), { Scale = 1 }):Play()
	TweenService:Create(label, TweenInfo.new(0.75, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {
		Position = UDim2.fromOffset(pos.X, pos.Y - 52),
		TextTransparency = 1,
		TextStrokeTransparency = 1,
	}):Play()
	task.delay(0.8, function()
		label:Destroy()
	end)
end

-- Rebond d'un élément (appui, dépôt réussi). Ne pas l'utiliser sur un objet
-- qui porte déjà son propre UIScale.
function TaskPanel.pop(object: GuiObject, amount: number?)
	Motion.pop(object, amount)
end

-- Tampon de fin : cadre encré qui s'écrase sur l'écran, rayons tournants,
-- onde de choc et confettis. Commun au panneau plein écran et à la fenêtre du terminal.
-- En mouvement réduit, seul le tampon apparaît (fondu court).
local function stampOn(content: GuiObject, W: number, H: number, text: string, color: Color3?, sound: string?, textSize: number)
	local ink = color or Color3.fromRGB(110, 236, 120)
	local center = Vector2.new(W / 2, H / 2)
	local reduced = Motion.reduced()
	if not reduced then
	-- rayons
	local rays: { Frame } = {}
	for i = 0, 7 do
		local ray = TaskPanel.box(content, { name = "StampRay", pos = center, size = Vector2.new(math.max(W, H) * 1.5, 30),
			color = ink, transparency = 1, rotation = i * 22.5, z = 84 })
		ray.Active = false
		table.insert(rays, ray)
		TweenService:Create(ray, TweenInfo.new(0.25), { BackgroundTransparency = 0.86 }):Play()
		TweenService:Create(ray, TweenInfo.new(1.6, Enum.EasingStyle.Linear), { Rotation = ray.Rotation + 50 }):Play()
	end
	task.delay(0.9, function()
		for _, ray in rays do
			if ray.Parent then
				TweenService:Create(ray, TweenInfo.new(0.6), { BackgroundTransparency = 1 }):Play()
			end
		end
	end)
	-- onde de choc
	local ring = TaskPanel.box(content, { name = "StampRing", pos = center, size = Vector2.new(60, 60), color = Color3.new(1, 1, 1),
		transparency = 0.55, stroke = 0, radius = -1, z = 86 })
	ring.Active = false
	local ringStroke = stroke(ring, 6, ink)
	TweenService:Create(ring, TweenInfo.new(0.55, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {
		Size = UDim2.fromOffset(W * 1.3, W * 1.3),
		BackgroundTransparency = 1,
	}):Play()
	TweenService:Create(ringStroke, TweenInfo.new(0.55), { Transparency = 1 }):Play()
	-- confettis
	local palette = { ink, Color3.fromRGB(255, 220, 90), Color3.fromRGB(255, 255, 255), Color3.fromRGB(120, 200, 255) }
	for i = 1, 18 do
		local angle = math.rad(i * 20 + math.random(-8, 8))
		local distance = math.random(140, 300)
		local bit = TaskPanel.box(content, { name = "Confetti", pos = center, size = Vector2.new(math.random(8, 14), math.random(14, 22)),
			color = palette[(i - 1) % #palette + 1], stroke = 2, radius = 3, rotation = math.random(0, 180), z = 87 })
		bit.Active = false
		local goal = center + Vector2.new(math.cos(angle), math.sin(angle)) * distance + Vector2.new(0, 60)
		TweenService:Create(bit, TweenInfo.new(0.9, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {
			Position = UDim2.fromOffset(goal.X, goal.Y),
			Rotation = bit.Rotation + math.random(-360, 360),
			BackgroundTransparency = 1,
		}):Play()
		task.delay(0.95, function()
			bit:Destroy()
		end)
	end
	end
	-- tampon encré
	local label = TaskPanel.text(content, text, center, Vector2.new(0, 100), textSize, ink, 90)
	label.Name = "Stamp"
	label.AutomaticSize = Enum.AutomaticSize.X
	label.Rotation = -8
	label.BackgroundColor3 = Color3.fromRGB(20, 22, 26)
	label.BackgroundTransparency = 1
	local padding = Instance.new("UIPadding")
	padding.PaddingLeft = UDim.new(0, 28)
	padding.PaddingRight = UDim.new(0, 28)
	padding.Parent = label
	corner(label, UDim.new(0, 16))
	local border = stroke(label, 7, ink)
	border.Transparency = 1
	local s = Instance.new("UIScale")
	s.Scale = if reduced then 1 else 2.6
	s.Parent = label
	label.TextTransparency = 1
	label.TextStrokeTransparency = 1
	Motion.tween(s, 0.28, { Scale = 1 }, Enum.EasingStyle.Back)
	Motion.tween(label, 0.14, { TextTransparency = 0, TextStrokeTransparency = 0, BackgroundTransparency = 0.35 })
	Motion.tween(border, 0.14, { Transparency = 0 })
	Assets.play(sound or "taskDone", nil, 0.6)
	task.delay(0.2, function()
		Assets.play("stageDone", nil, 0.35, 1.15)
	end)
end

-- Nom de la pièce sous un objet (sol de zone de Workspace.Office), pour la légende.
local ZONE_NAMES = {
	OpenSpace = "Open Space", Accueil = "Reception", Technique = "Facilities", ["Créatures"] = "Creature Care",
	Direction = "Branch Management", ["Réunion"] = "Meeting", Laboratoire = "Laboratory", Pause = "Break Room",
	RH = "People Office", Printing = "Printing", Stockage = "Supplies", Hall = "Hall",
}
function TaskPanel.zoneName(target: Instance?): string?
	local office = Workspace:FindFirstChild("Office")
	if not office or not target then
		return nil
	end
	local position = if target:IsA("BasePart") then target.Position elseif target:IsA("Model") then target:GetPivot().Position else nil
	if not position then
		return nil
	end
	local floors = {}
	for _, zone in office:GetChildren() do
		if zone:IsA("Folder") then
			local floor = zone:FindFirstChildWhichIsA("BasePart")
			if floor then
				table.insert(floors, floor)
			end
		end
	end
	local params = RaycastParams.new()
	params.FilterType = Enum.RaycastFilterType.Include
	params.FilterDescendantsInstances = floors
	local hit = Workspace:Raycast(position + Vector3.new(0, 1, 0), Vector3.new(0, -30, 0), params)
	local zone = hit and hit.Instance.Parent
	return if zone then ZONE_NAMES[zone.Name] or zone.Name else nil
end

export type OpenProps = { width: number, height: number, caption: string?, screen: Color3?, window: boolean? }

-- Fenêtre d'application dans le terminal de bureau (Workstation) : le panneau
-- s'ouvre DANS l'écran du PC, avec une barre de titre et une petite croix.
local function openWindow(props: OpenProps, desktop: GuiObject): Panel
	local W, H = props.width, props.height
	local BAR = 36
	local holder = Instance.new("Frame")
	holder.Name = "AppWindow"
	holder.AnchorPoint = Vector2.new(0.5, 0.5)
	holder.Position = UDim2.fromScale(0.55, 0.47)
	holder.Size = UDim2.fromOffset(W + 8, H + BAR + 8)
	holder.BackgroundColor3 = Color3.fromRGB(26, 34, 30)
	holder.BorderSizePixel = 0
	holder.ZIndex = 50
	holder.Parent = desktop
	corner(holder, UDim.new(0, 8))
	stroke(holder, 3, Color3.fromRGB(150, 200, 160))
	local scale = Instance.new("UIScale")
	scale.Parent = holder
	local function fit(): number
		local area = desktop.AbsoluteSize
		return math.clamp(math.min((area.X - 150) / (W + 8), (area.Y - 70) / (H + BAR + 8)), 0.3, 1.2)
	end

	-- barre de titre
	local bar = TaskPanel.box(holder, { name = "TitleBar", pos = Vector2.new((W + 8) / 2, BAR / 2 + 2), size = Vector2.new(W + 4, BAR),
		color = Color3.fromRGB(40, 110, 70), radius = 6, z = 51 })
	TaskPanel.gradient(bar, Color3.fromRGB(60, 140, 90), Color3.fromRGB(30, 90, 56))
	local title = TaskPanel.text(bar, props.caption or "Application", Vector2.new((W + 4) / 2, BAR / 2), Vector2.new(W - 80, BAR - 6), 20, nil, 52)
	title.TextXAlignment = Enum.TextXAlignment.Left
	title.Position = UDim2.fromOffset(14 + (W - 80) / 2, BAR / 2)
	local close = Instance.new("TextButton")
	close.Name = "Close"
	close.Text = "×"
	close.FontFace = TaskPanel.FONT
	close.TextSize = 28
	close.TextColor3 = Color3.new(1, 1, 1)
	close.AutoButtonColor = true
	close.AnchorPoint = Vector2.new(0.5, 0.5)
	close.Position = UDim2.fromOffset(W - 14, BAR / 2)
	close.Size = UDim2.fromOffset(30, 26)
	close.BackgroundColor3 = Color3.fromRGB(200, 50, 40)
	close.ZIndex = 53
	close.Parent = bar
	corner(close, UDim.new(0, 6))
	stroke(close, 2)

	local content = Instance.new("CanvasGroup")
	content.Name = "Screen"
	content.Position = UDim2.fromOffset(4, BAR + 4)
	content.Size = UDim2.fromOffset(W, H)
	content.BackgroundColor3 = props.screen or Color3.fromRGB(34, 36, 44)
	content.BorderSizePixel = 0
	content.ZIndex = 51
	content.Parent = holder
	corner(content, UDim.new(0, 6))

	local target = fit()
	scale.Scale = if Motion.reduced() then target else target * 0.7
	Motion.tween(scale, 0.22, { Scale = target }, Enum.EasingStyle.Back)
	Assets.play("toggle", nil, 0.4, 1.2)
	local resize = desktop:GetPropertyChangedSignal("AbsoluteSize"):Connect(function()
		scale.Scale = fit()
	end)

	local closeCallbacks: { () -> () } = {}
	close.Activated:Connect(function()
		Assets.play("snap", nil, 0.5)
		for _, callback in closeCallbacks do
			task.spawn(callback)
		end
	end)
	local closing = false
	local base = holder.Position
	return {
		gui = (holder:FindFirstAncestorOfClass("ScreenGui") :: ScreenGui),
		holder = holder,
		content = content,
		width = W,
		height = H,
		toLocal = function(point)
			local factor = content.AbsoluteSize.X / W
			if factor <= 0 then return Vector2.zero end
			return (point - content.AbsolutePosition) / factor
		end,
		toScreen = function(point)
			return content.AbsolutePosition + point * (content.AbsoluteSize.X / W)
		end,
		stamp = function(text, color, sound)
			stampOn(content, W, H, text, color, sound, 56)
		end,
		flash = function(color)
			local f = TaskPanel.box(content, { pos = Vector2.new(W / 2, H / 2), size = Vector2.new(W, H), color = color or Color3.new(1, 1, 1), transparency = 0.3, z = 70 })
			TweenService:Create(f, TweenInfo.new(0.35), { BackgroundTransparency = 1 }):Play()
			task.delay(0.4, function() f:Destroy() end)
		end,
		shake = function(strength)
			if Motion.reduced() then
				return
			end
			local amount = strength or 6
			task.spawn(function()
				for _ = 1, 6 do
					holder.Position = base + UDim2.fromOffset(math.random(-amount, amount), math.random(-amount, amount))
					task.wait(0.03)
				end
				holder.Position = base
			end)
		end,
		onClose = function(callback)
			table.insert(closeCallbacks, callback)
		end,
		close = function()
			if closing then return end
			closing = true
			resize:Disconnect()
			Assets.play("panelClose", nil, 0.3)
			TweenService:Create(scale, TweenInfo.new(0.15, Enum.EasingStyle.Quad, Enum.EasingDirection.In), { Scale = 0.6 }):Play()
			task.delay(0.16, function() holder:Destroy() end)
		end,
	}
end

function TaskPanel.open(props: OpenProps): Panel
	if props.window then
		local desk = player:WaitForChild("PlayerGui"):FindFirstChild("WorkstationDesktop")
		local monitor = desk and desk:FindFirstChild("Monitor")
		local desktop = monitor and monitor:FindFirstChild("Desktop")
		if desk and desk:IsA("ScreenGui") and desk.Enabled and desktop and desktop:IsA("GuiObject") then
			return openWindow(props, desktop)
		end
	end
	local W, H = props.width, props.height
	local gui = Instance.new("ScreenGui")
	gui.Name = "TaskPanel"
	gui.ResetOnSpawn = false
	gui.DisplayOrder = Layers.taskPanel
	gui.IgnoreGuiInset = false
	gui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
	gui.Parent = player:WaitForChild("PlayerGui")

	local dim = Instance.new("Frame")
	dim.Name = "Dim"
	dim.Position = UDim2.fromOffset(0, -80)
	dim.Size = UDim2.new(1, 0, 1, 160)
	dim.BackgroundColor3 = Color3.new(0, 0, 0)
	dim.BackgroundTransparency = 1
	dim.BorderSizePixel = 0
	dim.Parent = gui
	TweenService:Create(dim, TweenInfo.new(0.2), { BackgroundTransparency = 0.45 }):Play()

	local pad = 22
	local holder = Instance.new("Frame")
	holder.Name = "Holder"
	holder.AnchorPoint = Vector2.new(0.5, 0.5)
	holder.Position = UDim2.new(0.5, 0, 0.47, 0)
	holder.Size = UDim2.fromOffset(W + pad * 2, H + pad * 2)
	holder.BackgroundTransparency = 1
	holder.Parent = gui
	local scale = Instance.new("UIScale")
	scale.Parent = holder
	local function fit(): number
		local viewport = (Workspace.CurrentCamera :: Camera).ViewportSize
		return math.min(1.15, (viewport.Y - 190) / (H + pad * 2 + 50), (viewport.X - 60) / (W + pad * 2))
	end

	-- Cadre métal
	local bezel = TaskPanel.box(holder, { name = "Bezel", pos = Vector2.new((W + pad * 2) / 2, (H + pad * 2) / 2), size = Vector2.new(W + pad * 2, H + pad * 2),
		color = Color3.fromRGB(156, 160, 168), stroke = 5, radius = 24, z = 1 })
	TaskPanel.gradient(bezel, Color3.fromRGB(196, 200, 206), Color3.fromRGB(112, 116, 124))
	local inner = TaskPanel.box(holder, { name = "BezelInner", pos = Vector2.new((W + pad * 2) / 2, (H + pad * 2) / 2), size = Vector2.new(W + pad * 2 - 14, H + pad * 2 - 14),
		color = Color3.fromRGB(132, 136, 144), stroke = 0, radius = 20, z = 1 })
	TaskPanel.gradient(inner, Color3.fromRGB(150, 154, 162), Color3.fromRGB(120, 124, 132), 270)
	for _, c in { Vector2.new(13, 13), Vector2.new(W + pad * 2 - 13, 13), Vector2.new(13, H + pad * 2 - 13), Vector2.new(W + pad * 2 - 13, H + pad * 2 - 13) } do
		local screw = TaskPanel.circle(holder, c, 13, Color3.fromRGB(96, 100, 108), 2, 3)
		TaskPanel.line(screw, Vector2.new(3, 6.5), Vector2.new(10, 6.5), 2, TaskPanel.OUTLINE, 0, 4)
	end

	-- CanvasGroup : découpe aussi les éléments tournés (ClipsDescendants ne le fait pas).
	local content = Instance.new("CanvasGroup")
	content.Name = "Screen"
	content.Position = UDim2.fromOffset(pad, pad)
	content.Size = UDim2.fromOffset(W, H)
	content.BackgroundColor3 = props.screen or Color3.fromRGB(34, 36, 44)
	content.BorderSizePixel = 0
	content.ZIndex = 2
	content.Parent = holder
	corner(content, UDim.new(0, 12))
	local screenFrame = TaskPanel.box(holder, { name = "ScreenOutline", pos = Vector2.new(pad, pad), anchor = Vector2.zero, size = Vector2.new(W, H),
		color = Color3.new(), transparency = 1, stroke = 4, radius = 12, z = 3 })
	screenFrame.Active = false
	-- reflets diagonaux
	for i, offset in { 0.18, 0.3 } do
		local glare = TaskPanel.box(content, { name = "Glare", pos = Vector2.new(W * offset, H * 0.25), size = Vector2.new(if i == 1 then 40 else 18, H * 1.6),
			color = Color3.new(1, 1, 1), transparency = 0.92, rotation = 35, z = 60 })
		glare.Active = false
	end

	-- Bouton fermer
	local close = Instance.new("TextButton")
	close.Name = "Close"
	close.Text = ""
	close.AutoButtonColor = false
	close.AnchorPoint = Vector2.new(0.5, 0.5)
	close.Position = UDim2.fromOffset(8, 8)
	close.Size = UDim2.fromOffset(62, 62)
	close.BackgroundColor3 = Color3.fromRGB(240, 240, 244)
	close.ZIndex = 80
	close.Parent = holder
	corner(close, UDim.new(1, 0))
	stroke(close, 5)
	for _, angle in { 45, -45 } do
		local bar = TaskPanel.box(close, { pos = Vector2.new(31, 31), size = Vector2.new(34, 8), color = TaskPanel.OUTLINE, radius = -1, rotation = angle, z = 81 })
		bar.Active = false
	end
	local closeScale = Instance.new("UIScale")
	closeScale.Parent = close
	close.MouseEnter:Connect(function() TweenService:Create(closeScale, TweenInfo.new(0.1), { Scale = 1.1 }):Play() end)
	close.MouseLeave:Connect(function() TweenService:Create(closeScale, TweenInfo.new(0.1), { Scale = 1 }):Play() end)

	if props.caption then
		local caption = TaskPanel.text(holder, props.caption, Vector2.new((W + pad * 2) / 2, H + pad * 2 + 34), Vector2.new(W, 46), 38, nil, 5)
		caption.Name = "Caption"
	end

	-- Ouverture : rebond
	local target = fit()
	scale.Scale = if Motion.reduced() then target else target * 0.55
	Motion.tween(scale, 0.32, { Scale = target }, Enum.EasingStyle.Back)
	Assets.play("panelOpen", nil, 0.45)
	local resize = (Workspace.CurrentCamera :: Camera):GetPropertyChangedSignal("ViewportSize"):Connect(function()
		scale.Scale = fit()
	end)

	local closeCallbacks: { () -> () } = {}
	close.Activated:Connect(function()
		Assets.play("snap", nil, 0.5)
		for _, callback in closeCallbacks do
			task.spawn(callback)
		end
	end)

	local closing = false
	local panel: Panel
	panel = {
		gui = gui,
		holder = holder,
		content = content,
		width = W,
		height = H,
		toLocal = function(screen)
			local factor = content.AbsoluteSize.X / W
			if factor <= 0 then
				return Vector2.zero
			end
			return (screen - content.AbsolutePosition) / factor
		end,
		toScreen = function(point)
			local factor = content.AbsoluteSize.X / W
			return content.AbsolutePosition + point * factor
		end,
		stamp = function(text, color, sound)
			stampOn(content, W, H, text, color, sound, 62)
		end,
		flash = function(color)
			local f = TaskPanel.box(content, { pos = Vector2.new(W / 2, H / 2), size = Vector2.new(W, H), color = color or Color3.new(1, 1, 1), transparency = 0.3, z = 70 })
			TweenService:Create(f, TweenInfo.new(0.35), { BackgroundTransparency = 1 }):Play()
			task.delay(0.4, function() f:Destroy() end)
		end,
		shake = function(strength)
			if Motion.reduced() then
				return
			end
			local s = strength or 6
			task.spawn(function()
				for _ = 1, 6 do
					holder.Position = UDim2.new(0.5, math.random(-s, s), 0.47, math.random(-s, s))
					task.wait(0.03)
				end
				holder.Position = UDim2.new(0.5, 0, 0.47, 0)
			end)
		end,
		onClose = function(callback)
			table.insert(closeCallbacks, callback)
		end,
		close = function()
			if closing then
				return
			end
			closing = true
			resize:Disconnect()
			Assets.play("panelClose", nil, 0.35)
			TweenService:Create(holder, TweenInfo.new(0.22, Enum.EasingStyle.Quad, Enum.EasingDirection.In), { Position = UDim2.new(0.5, 0, 1.4, 0) }):Play()
			TweenService:Create(dim, TweenInfo.new(0.22), { BackgroundTransparency = 1 }):Play()
			task.delay(0.25, function()
				gui:Destroy()
			end)
		end,
	}
	return panel
end

return TaskPanel
