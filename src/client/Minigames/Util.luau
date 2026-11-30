--!strict
-- Outils communs des mini-jeux (pas un geste : aucun TaskCatalog ne s'appelle « Util »).
-- Les objets créés ici sont locaux au joueur et détruits par le mini-jeu à l'arrêt.

local TweenService = game:GetService("TweenService")

local Util = {}

function Util.part(parent: Instance, name: string, size: Vector3, cf: CFrame, color: Color3, material: Enum.Material, extra: { [string]: any }?): Part
	local p = Instance.new("Part")
	p.Name = name
	p.Size = size
	p.CFrame = cf
	p.Color = color
	p.Material = material
	p.Anchored = true
	p.CanCollide = false
	p.CanQuery = false
	p.CanTouch = false
	p.CastShadow = false
	p.TopSurface = Enum.SurfaceType.Smooth
	p.BottomSurface = Enum.SurfaceType.Smooth
	if extra then
		for key, value in extra do
			(p :: any)[key] = value
		end
	end
	p.Parent = parent
	return p
end

-- Cylindre dont l'axe est le Y de `cf` (les cylindres Roblox sont alignés sur X).
function Util.cylinder(parent: Instance, name: string, height: number, diameter: number, cf: CFrame, color: Color3, material: Enum.Material, extra: { [string]: any }?): Part
	local p = Util.part(parent, name, Vector3.new(height, diameter, diameter), cf * CFrame.Angles(0, 0, math.rad(90)), color, material, extra)
	p.Shape = Enum.PartType.Cylinder
	return p
end

function Util.ball(parent: Instance, name: string, diameter: number, cf: CFrame, color: Color3, material: Enum.Material, extra: { [string]: any }?): Part
	local p = Util.part(parent, name, Vector3.new(diameter, diameter, diameter), cf, color, material, extra)
	p.Shape = Enum.PartType.Ball
	return p
end

-- Masque localement des pièces du monde ; retourne la fonction qui les réaffiche.
function Util.hide(parts: { BasePart }): () -> ()
	local saved: { [BasePart]: number } = {}
	for _, p in parts do
		saved[p] = p.LocalTransparencyModifier
		p.LocalTransparencyModifier = 1
	end
	return function()
		for p, value in saved do
			if p.Parent then
				p.LocalTransparencyModifier = value
			end
		end
	end
end

function Util.parts(root: Instance?): { BasePart }
	local list = {}
	if root then
		if root:IsA("BasePart") then
			table.insert(list, root)
		end
		for _, d in root:GetDescendants() do
			if d:IsA("BasePart") then
				table.insert(list, d)
			end
		end
	end
	return list
end

-- Position écran (mêmes coordonnées que les entrées du Pointer).
function Util.screen(camera: Camera, world: Vector3): (Vector2, boolean)
	local point, visible = camera:WorldToScreenPoint(world)
	return Vector2.new(point.X, point.Y), visible
end

function Util.tween(instance: Instance, time: number, props: { [string]: any }, style: Enum.EasingStyle?, direction: Enum.EasingDirection?): Tween
	local tween = TweenService:Create(instance, TweenInfo.new(time, style or Enum.EasingStyle.Quad, direction or Enum.EasingDirection.Out), props)
	tween:Play()
	return tween
end

-- Anime une valeur de 0 à 1 (fonction appelée à chaque image) ; retourne quand c'est fini.
function Util.animate(duration: number, step: (alpha: number) -> ())
	local start = os.clock()
	while true do
		local alpha = math.clamp((os.clock() - start) / duration, 0, 1)
		step(alpha)
		if alpha >= 1 then
			break
		end
		task.wait()
	end
end

function Util.ease(t: number): number
	return 1 - (1 - t) ^ 3
end

function Util.flat(v: Vector3): Vector3
	local f = Vector3.new(v.X, 0, v.Z)
	return if f.Magnitude > 1e-3 then f.Unit else Vector3.zAxis
end

-- Petit nuage de particules ponctuel.
function Util.burst(at: Vector3, color: Color3, count: number, speed: number?, size: number?)
	local holder = Util.part(workspace, "Burst", Vector3.new(0.1, 0.1, 0.1), CFrame.new(at), color, Enum.Material.SmoothPlastic, { Transparency = 1 })
	local emitter = Instance.new("ParticleEmitter")
	emitter.Texture = "rbxasset://textures/particles/smoke_main.dds"
	emitter.Color = ColorSequence.new(color)
	emitter.Size = NumberSequence.new(size or 0.5, (size or 0.5) * 2.5)
	emitter.Transparency = NumberSequence.new(0.3, 1)
	emitter.Lifetime = NumberRange.new(0.5, 1.1)
	emitter.Speed = NumberRange.new((speed or 3) * 0.5, speed or 3)
	emitter.SpreadAngle = Vector2.new(180, 180)
	emitter.Rate = 0
	emitter.Parent = holder
	emitter:Emit(count)
	task.delay(1.5, function()
		holder:Destroy()
	end)
end

-- Gerbe d'étincelles (réussite) : brillantes, légères, retombent doucement.
function Util.sparkle(at: Vector3, color: Color3, count: number?, spread: number?)
	local holder = Util.part(workspace, "Sparkle", Vector3.new(0.1, 0.1, 0.1), CFrame.new(at), color, Enum.Material.SmoothPlastic, { Transparency = 1 })
	local emitter = Instance.new("ParticleEmitter")
	emitter.Texture = "rbxasset://textures/particles/sparkles_main.dds"
	emitter.Color = ColorSequence.new(color, Color3.new(1, 1, 1))
	emitter.LightEmission = 1
	emitter.Size = NumberSequence.new({ NumberSequenceKeypoint.new(0, 0.5), NumberSequenceKeypoint.new(1, 0) })
	emitter.Transparency = NumberSequence.new(0, 1)
	emitter.Lifetime = NumberRange.new(0.6, 1.2)
	emitter.Speed = NumberRange.new(4, (spread or 1) * 9)
	emitter.SpreadAngle = Vector2.new(180, 180)
	emitter.Acceleration = Vector3.new(0, -9, 0)
	emitter.Drag = 2
	emitter.RotSpeed = NumberRange.new(-200, 200)
	emitter.Rate = 0
	emitter.Parent = holder
	emitter:Emit(count or 40)
	task.delay(1.8, function()
		holder:Destroy()
	end)
end

-- Barre d'outils des tâches 3D (boutons Kit à droite de l'écran, touches 1, 2, 3).
-- `tools` : { { id, label, color } } ; `onSelect(id)` à chaque changement.
-- Retourne (select(id), destroy()).
function Util.tools(ctx: any, tools: { { id: string, label: string, color: Color3 } }, onSelect: (string) -> ()): ((string) -> (), () -> ())
	local UserInputService = game:GetService("UserInputService")
	local Kit = require(script.Parent.Parent:WaitForChild("UI"):WaitForChild("Kit")) :: any
	local buttons: { [string]: { button: GuiObject, stroke: UIStroke } } = {}
	local current = ""
	local function select(id: string)
		if id == current then return end
		current = id
		for key, entry in buttons do
			entry.stroke.Transparency = if key == id then 0 else 1
		end
		onSelect(id)
	end
	for index, tool in tools do
		local button = Kit.button(ctx.gui, {
			name = "Tool_" .. tool.id, color = tool.color, text = `{index}  {tool.label}`, textSize = 20,
			size = UDim2.fromOffset(170, 58), anchor = Vector2.new(1, 0.5),
			position = UDim2.new(1, -16, 0.58, (index - 1) * 68 - (#tools - 1) * 34),
		})
		local stroke = Instance.new("UIStroke")
		stroke.Color = Color3.fromRGB(255, 220, 80)
		stroke.Thickness = 4
		stroke.Transparency = 1
		stroke.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
		local corner = Instance.new("UICorner")
		corner.CornerRadius = UDim.new(0, 12)
		corner.Parent = button
		stroke.Parent = button
		button.Activated:Connect(function() select(tool.id) end)
		buttons[tool.id] = { button = button, stroke = stroke }
	end
	local keys = { Enum.KeyCode.One, Enum.KeyCode.Two, Enum.KeyCode.Three, Enum.KeyCode.Four }
	local connection = UserInputService.InputBegan:Connect(function(input, processed)
		if processed then return end
		for index, key in keys do
			if input.KeyCode == key and tools[index] then
				select(tools[index].id)
			end
		end
	end)
	select(tools[1].id)
	return select, function()
		connection:Disconnect()
		for _, entry in buttons do
			entry.button:Destroy()
		end
	end
end

-- Étendue d'une pièce le long d'un axe du monde (largeur vue sous cet angle).
function Util.extent(part: BasePart, axis: Vector3): number
	local cf, size = part.CFrame, part.Size
	return math.abs(cf.RightVector:Dot(axis)) * size.X + math.abs(cf.UpVector:Dot(axis)) * size.Y
		+ math.abs(cf.LookVector:Dot(axis)) * size.Z
end

return Util
