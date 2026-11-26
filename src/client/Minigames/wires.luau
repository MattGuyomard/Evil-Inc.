--!strict
-- Mini-jeu « réacteur » :
-- 1. La porte de l'armoire s'ouvre.
-- 2. Tirer chaque fil de couleur (à gauche) jusqu'à la borne de même couleur
--    (à droite). Un mauvais branchement fait des étincelles et le fil revient.
-- 3. Abaisser le grand levier pour relancer le réacteur.

local TweenService = game:GetService("TweenService")

local Pointer = require(script.Parent.Pointer)

local WIRE_COLORS = { "Red", "Blue", "Yellow", "Green" }
local PALETTE = {
	Red = Color3.fromRGB(217, 52, 43),
	Blue = Color3.fromRGB(47, 111, 214),
	Yellow = Color3.fromRGB(232, 194, 48),
	Green = Color3.fromRGB(59, 165, 82),
}

local Module = {}

local function wirePart(color: Color3): Part
	local p = Instance.new("Part")
	p.Name = "LiveWire"
	p.Shape = Enum.PartType.Cylinder
	p.Color = color
	p.Material = Enum.Material.SmoothPlastic
	p.Anchored = true
	p.CanCollide = false
	p.CanQuery = false
	p.CanTouch = false
	p.CastShadow = false
	return p
end

local function stretch(wire: BasePart, from: Vector3, to: Vector3)
	local length = math.max((to - from).Magnitude, 0.05)
	wire.Size = Vector3.new(length, 0.18, 0.18)
	wire.CFrame = CFrame.lookAt((from + to) / 2, to) * CFrame.Angles(0, math.rad(90), 0)
end

local function sparks(at: BasePart, color: Color3)
	local emitter = Instance.new("ParticleEmitter")
	emitter.Texture = "rbxasset://textures/particles/sparkles_main.dds"
	emitter.Color = ColorSequence.new(color)
	emitter.LightEmission = 1
	emitter.Size = NumberSequence.new(0.25, 0)
	emitter.Lifetime = NumberRange.new(0.2, 0.45)
	emitter.Speed = NumberRange.new(4, 9)
	emitter.SpreadAngle = Vector2.new(180, 180)
	emitter.Rate = 0
	emitter.Parent = at
	emitter:Emit(18)
	task.delay(1, function()
		emitter:Destroy()
	end)
end

function Module.start(ctx: any)
	local model: Model = ctx.model
	local base = model:GetPivot()
	local wiresFolder = model:FindFirstChild("Wires")
	local door = model:FindFirstChild("Door") :: Model?
	local lever = model:FindFirstChild("Lever") :: Model?
	assert(wiresFolder and door and lever, "Armoire du réacteur incomplète")
	local sockets: { string } = ctx.payload.sockets
	local planeOrigin = base.Position + base.LookVector * 0.45

	-- Lampe de travail locale : l'armoire reste lisible même pendant la panne.
	local workLight = Instance.new("Part")
	workLight.Name = "WorkLight"
	workLight.Anchored = true
	workLight.CanCollide = false
	workLight.CanQuery = false
	workLight.Transparency = 1
	workLight.Size = Vector3.one * 0.2
	workLight.CFrame = base * CFrame.new(0, 3.2, -1.6)
	local lamp = Instance.new("SpotLight")
	lamp.Face = Enum.NormalId.Bottom
	lamp.Angle = 100
	lamp.Range = 9
	lamp.Brightness = 2.2
	lamp.Color = Color3.fromRGB(255, 214, 160)
	lamp.Parent = workLight
	workLight.Parent = model

	-- 1. Ouverture de la porte (locale).
	local doorRest = door:GetPivot()
	local doorAngle = Instance.new("NumberValue")
	local doorLink = doorAngle.Changed:Connect(function(value)
		door:PivotTo(doorRest * CFrame.Angles(0, math.rad(value), 0))
	end)
	TweenService:Create(doorAngle, TweenInfo.new(0.6, Enum.EasingStyle.Back, Enum.EasingDirection.Out), { Value = -105 }):Play()
	ctx.sound("door", 0.5)

	local stubs: { BasePart } = {}
	local socketParts: { BasePart } = {}
	for i = 1, 4 do
		stubs[i] = wiresFolder:FindFirstChild("Stub" .. i) :: BasePart
		socketParts[i] = wiresFolder:FindFirstChild("Socket" .. i) :: BasePart
	end

	local connections: { [number]: number } = {}
	local liveWires: { BasePart } = {}
	local dragging: number? = nil
	local dragWire: BasePart? = nil
	local leverDragging = false
	local leverStartY = 0
	local leverAngle = 0
	local leverRest = lever:GetPivot()
	local submitted = false

	local function connectedCount(): number
		local count = 0
		for _ in connections do
			count += 1
		end
		return count
	end

	local function updateHint()
		local count = connectedCount()
		if count < 4 then
			ctx.hint(`Relie chaque fil à la borne de sa couleur ({count}/4).`)
			ctx.progress(count / 5)
		else
			ctx.hint("Tous les fils sont branchés : abaisse le levier rouge !")
			ctx.progress(0.8 + leverAngle / 85 * 0.2)
		end
	end

	local function tip(stub: BasePart): Vector3
		return stub.Position + base.LookVector * 0.45
	end

	local stopListening = Pointer.listen({
		down = function(position)
			local targets: { Instance } = {}
			for i, stub in stubs do
				if not connections[i] then
					table.insert(targets, stub)
				end
			end
			if connectedCount() == 4 then
				table.insert(targets, lever)
			end
			local hit = Pointer.hit(ctx.camera, position, targets)
			if not hit then
				return
			end
			if hit:IsDescendantOf(lever) then
				leverDragging = true
				leverStartY = position.Y
				return
			end
			for i, stub in stubs do
				if hit == stub then
					dragging = i
					local color = PALETTE[WIRE_COLORS[i]]
					local wire = wirePart(color)
					wire.Parent = model
					dragWire = wire
					stretch(wire, tip(stub), tip(stub))
					ctx.sound("wireGrab", 0.4)
				end
			end
		end,
		move = function(position)
			if leverDragging then
				leverAngle = math.clamp((position.Y - leverStartY) / 3, 0, 85)
				lever:PivotTo(leverRest * CFrame.Angles(-math.rad(leverAngle), 0, 0))
				updateHint()
				return
			end
			local index, wire = dragging, dragWire
			if index and wire then
				local point = Pointer.onPlane(ctx.camera, position, planeOrigin, base.LookVector)
				if point then
					stretch(wire, tip(stubs[index]), point)
				end
			end
		end,
		up = function(position)
			if leverDragging then
				leverDragging = false
				if leverAngle >= 75 and not submitted then
					submitted = true
					ctx.sound("lever", 0.7)
					ctx.submit({ connections = connections, lever = true })
				else
					leverAngle = 0
					lever:PivotTo(leverRest)
					updateHint()
				end
				return
			end
			local index, wire = dragging, dragWire
			dragging, dragWire = nil, nil
			if not index or not wire then
				return
			end
			local point = Pointer.onPlane(ctx.camera, position, planeOrigin, base.LookVector)
			local target: number? = nil
			if point then
				for socketIndex, socket in socketParts do
					local free = true
					for _, used in connections do
						if used == socketIndex then
							free = false
						end
					end
					if free and (socket.Position - point).Magnitude < 0.75 then
						target = socketIndex
					end
				end
			end
			if target and sockets[target] == WIRE_COLORS[index] then
				connections[index] = target
				stretch(wire, tip(stubs[index]), socketParts[target].Position + base.LookVector * 0.15)
				table.insert(liveWires, wire)
				sparks(socketParts[target], PALETTE[WIRE_COLORS[index]])
				ctx.sound("wireConnect", 0.45)
			else
				if target then
					sparks(socketParts[target], Color3.new(1, 0.8, 0.4))
					ctx.sound("wireWrong", 0.45)
				end
				wire:Destroy()
			end
			updateHint()
		end,
	})

	updateHint()

	return {
		stop = function()
			stopListening()
			if dragWire then
				dragWire:Destroy()
			end
			for _, wire in liveWires do
				wire:Destroy()
			end
			lever:PivotTo(leverRest)
			workLight:Destroy()
			local close = TweenService:Create(doorAngle, TweenInfo.new(0.4), { Value = 0 })
			close:Play()
			close.Completed:Once(function()
				doorLink:Disconnect()
				doorAngle:Destroy()
				door:PivotTo(doorRest)
			end)
		end,
	}
end

return Module
