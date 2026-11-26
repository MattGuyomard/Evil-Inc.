--!strict
-- Mini-jeu « arrosoir » : maintenir le clic (ou Espace) incline l'arrosoir et
-- verse. L'humidimètre planté dans le pot réagit avec un temps de retard : il faut
-- s'arrêter avant d'atteindre la zone verte. Trop d'eau : le pot déborde, il faut
-- éponger la flaque, puis la plante doit rester dans la zone verte.

local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")

local Pointer = require(script.Parent.Pointer)
local Util = require(script.Parent.Util)

local FLOW_RATE = 0.2
local NEEDLE_LAG = 1.3
local OVERFLOW = 0.97
local HOLD_GOAL = 1.0
local DRY_SOIL = Color3.fromRGB(150, 118, 84)
local WET_SOIL = Color3.fromRGB(46, 30, 20)

local Module = {}

function Module.start(ctx: any)
	local model: Model = ctx.model
	local camera: Camera = ctx.camera
	local pivot = model:GetPivot()
	local up = Vector3.yAxis
	local out = Util.flat(pivot.LookVector)
	local right = Util.flat(pivot.RightVector)
	local potTop = pivot.Position
	local pot = model:FindFirstChild("Pot") :: BasePart?
	local soil = model:FindFirstChild("Soil") :: BasePart?
	local potRadius = if pot then pot.Size.Y / 2 else 0.75
	local floorY = if pot then pot.Position.Y - pot.Size.X / 2 else potTop.Y - 1.6
	local zone = ctx.payload.zone
	local low = if typeof(zone) == "table" and typeof(zone[1]) == "number" then zone[1] else 0.62
	local high = if typeof(zone) == "table" and typeof(zone[2]) == "number" then zone[2] else 0.82
	local leaves = if typeof(ctx.payload.leaves) == "table" then ctx.payload.leaves else {}

	local root = Instance.new("Model")
	root.Name = "LocalWatering"
	root.Parent = workspace

	-- Feuilles : état actuel (fané) mémorisé pour l'annulation
	type Leaf = { part: BasePart, from: CFrame, fromColor: Color3, cf: CFrame, color: Color3 }
	local leafStates: { Leaf } = {}
	for _, l in leaves do
		if typeof(l) == "table" and typeof(l.part) == "Instance" and l.part:IsA("BasePart") and typeof(l.cf) == "CFrame" and typeof(l.color) == "Color3" then
			table.insert(leafStates, { part = l.part, from = l.part.CFrame, fromColor = l.part.Color, cf = l.cf, color = l.color })
		end
	end
	local soilFrom = if soil then soil.Color else DRY_SOIL

	-- Arrosoir
	local canPos = potTop + up * 2.4 - right * 2.1 + out * 0.3
	local toward = Util.flat(potTop - canPos)
	local canCF = CFrame.lookAt(canPos, canPos + toward)
	local green = Color3.fromRGB(62, 122, 88)
	local can = Instance.new("Model")
	can.Name = "WateringCan"
	can.Parent = root
	local pieces: { [BasePart]: CFrame } = {}
	local function piece(p: BasePart, rel: CFrame)
		pieces[p] = rel
	end
	piece(Util.cylinder(can, "Body", 1.3, 1.5, canCF, green, Enum.Material.Metal), CFrame.identity)
	piece(Util.cylinder(can, "Cap", 0.12, 1.3, canCF, Color3.fromRGB(48, 98, 70), Enum.Material.Metal), CFrame.new(0, 0.7, 0))
	piece(Util.part(can, "HandleTop", Vector3.new(0.14, 0.14, 1.1), canCF, Color3.fromRGB(48, 98, 70), Enum.Material.Metal), CFrame.new(0, 1.15, 0.2))
	piece(Util.part(can, "HandleBack", Vector3.new(0.14, 0.8, 0.14), canCF, Color3.fromRGB(48, 98, 70), Enum.Material.Metal), CFrame.new(0, 0.8, 0.72))
	local spoutRel = CFrame.new(0, -0.25, -0.7) * CFrame.Angles(math.rad(35), 0, 0) * CFrame.new(0, 0, -0.95)
	piece(Util.part(can, "Spout", Vector3.new(0.18, 0.18, 1.9), canCF, green, Enum.Material.Metal), spoutRel)
	local roseRel = spoutRel * CFrame.new(0, 0, -1.0) * CFrame.Angles(0, math.rad(90), 0)
	piece(Util.cylinder(can, "Rose", 0.25, 0.45, canCF, Color3.fromRGB(190, 160, 70), Enum.Material.Metal), roseRel * CFrame.Angles(0, 0, math.rad(-90)))
	local tipRel = spoutRel * CFrame.new(0, 0, -1.15)

	local tilt = 0
	local function canFrame(): CFrame
		return canCF * CFrame.Angles(-math.rad(tilt), 0, 0)
	end
	local function placeCan()
		local f = canFrame()
		for p, rel in pieces do
			p.CFrame = f * rel
		end
	end
	placeCan()

	-- Jet d'eau et gouttes
	local stream = Util.part(root, "Stream", Vector3.new(0.12, 0.12, 1), CFrame.identity, Color3.fromRGB(160, 210, 255), Enum.Material.Glass, { Transparency = 1 })
	local tipHolder = Util.part(root, "Tip", Vector3.new(0.1, 0.1, 0.1), CFrame.identity, Color3.new(), Enum.Material.SmoothPlastic, { Transparency = 1 })
	local drops = Instance.new("ParticleEmitter")
	drops.Texture = "rbxasset://textures/particles/sparkles_main.dds"
	drops.Color = ColorSequence.new(Color3.fromRGB(170, 215, 255))
	drops.Size = NumberSequence.new(0.12, 0.05)
	drops.Lifetime = NumberRange.new(0.35, 0.6)
	drops.Speed = NumberRange.new(2, 4)
	drops.Acceleration = Vector3.new(0, -30, 0)
	drops.SpreadAngle = Vector2.new(20, 20)
	drops.Rate = 0
	drops.EmissionDirection = Enum.NormalId.Bottom
	drops.Parent = tipHolder
	local soilHolder = Util.part(root, "SoilSplash", Vector3.new(0.1, 0.1, 0.1), CFrame.new(potTop + up * 0.05), Color3.new(), Enum.Material.SmoothPlastic, { Transparency = 1 })
	local splash = Instance.new("ParticleEmitter")
	splash.Texture = "rbxasset://textures/particles/sparkles_main.dds"
	splash.Color = ColorSequence.new(Color3.fromRGB(180, 220, 255))
	splash.Size = NumberSequence.new(0.1)
	splash.Lifetime = NumberRange.new(0.2, 0.4)
	splash.Speed = NumberRange.new(1.5, 3)
	splash.Acceleration = Vector3.new(0, -25, 0)
	splash.SpreadAngle = Vector2.new(70, 70)
	splash.EmissionDirection = Enum.NormalId.Top
	splash.Rate = 0
	splash.Parent = soilHolder

	-- Humidimètre planté dans le pot
	local stakePos = potTop + right * potRadius * 0.45 + out * potRadius * 0.2
	Util.part(root, "Stake", Vector3.new(0.08, 1.3, 0.08), CFrame.new(stakePos + up * 0.45), Color3.fromRGB(170, 170, 166), Enum.Material.Metal)
	local headCF = CFrame.lookAt(stakePos + up * 1.45, stakePos + up * 1.45 + out) * CFrame.Angles(math.rad(-20), 0, 0)
	local head = Util.part(root, "MeterHead", Vector3.new(1.5, 0.8, 0.12), headCF, Color3.fromRGB(40, 40, 44), Enum.Material.SmoothPlastic)
	local gui = Instance.new("SurfaceGui")
	gui.Face = Enum.NormalId.Front
	gui.SizingMode = Enum.SurfaceGuiSizingMode.PixelsPerStud
	gui.PixelsPerStud = 120
	gui.LightInfluence = 0
	gui.Parent = head
	local face = Instance.new("Frame")
	face.Size = UDim2.new(1, -12, 1, -12)
	face.Position = UDim2.fromOffset(6, 6)
	face.BackgroundColor3 = Color3.fromRGB(240, 232, 212)
	face.BorderSizePixel = 0
	face.Parent = gui
	Instance.new("UICorner").Parent = face
	local title = Instance.new("TextLabel")
	title.BackgroundTransparency = 1
	title.Size = UDim2.fromScale(1, 0.3)
	title.Text = "HUMIDITÉ"
	title.TextScaled = true
	title.FontFace = Font.new(Font.fromEnum(Enum.Font.Oswald).Family, Enum.FontWeight.Bold)
	title.TextColor3 = Color3.fromRGB(40, 36, 32)
	title.Parent = face
	local scale = Instance.new("Frame")
	scale.Position = UDim2.fromScale(0.06, 0.38)
	scale.Size = UDim2.fromScale(0.88, 0.28)
	scale.BorderSizePixel = 0
	scale.BackgroundColor3 = Color3.new(1, 1, 1)
	scale.Parent = face
	local gradient = Instance.new("UIGradient")
	gradient.Color = ColorSequence.new({
		ColorSequenceKeypoint.new(0, Color3.fromRGB(214, 110, 50)),
		ColorSequenceKeypoint.new(low - 0.02, Color3.fromRGB(226, 190, 70)),
		ColorSequenceKeypoint.new(low, Color3.fromRGB(70, 170, 80)),
		ColorSequenceKeypoint.new(high, Color3.fromRGB(70, 170, 80)),
		ColorSequenceKeypoint.new(high + 0.01, Color3.fromRGB(70, 130, 220)),
		ColorSequenceKeypoint.new(OVERFLOW - 0.01, Color3.fromRGB(40, 70, 190)),
		ColorSequenceKeypoint.new(1, Color3.fromRGB(200, 40, 40)),
	})
	gradient.Parent = scale
	local labels = { { 0.02, "SEC" }, { (low + high) / 2 - 0.08, "OK" }, { 0.86, "TROP" } }
	for _, l in labels do
		local t = Instance.new("TextLabel")
		t.BackgroundTransparency = 1
		t.Position = UDim2.fromScale(0.06 + 0.88 * l[1], 0.7)
		t.Size = UDim2.fromScale(0.16, 0.26)
		t.Text = l[2]
		t.TextScaled = true
		t.Font = Enum.Font.GothamBold
		t.TextColor3 = Color3.fromRGB(60, 54, 48)
		t.Parent = face
	end
	local needle = Instance.new("Frame")
	needle.AnchorPoint = Vector2.new(0.5, 0.5)
	needle.Size = UDim2.new(0, 5, 0.44, 0)
	needle.BackgroundColor3 = Color3.fromRGB(20, 20, 20)
	needle.BorderSizePixel = 0
	needle.Parent = face

	local water = 0.12
	local shown = 0.12
	local stage = "pour" -- "pour" | "overflow" | "done"
	local holdTime = 0
	local pressing = false
	local submitted = false

	-- Flaque et éponge (débordement)
	local puddle = Util.cylinder(root, "Puddle", 0.04, 0.1, CFrame.new(potTop.X, floorY + 0.03, potTop.Z), Color3.fromRGB(120, 170, 210), Enum.Material.Glass, { Transparency = 1 })
	local puddleAmount = 0
	local puddleRadius = 2.2
	local sponge = Instance.new("Model")
	sponge.Name = "Sponge"
	local spongeBody = Util.part(sponge, "Sponge", Vector3.new(0.9, 0.3, 0.6), CFrame.identity, Color3.fromRGB(240, 210, 60), Enum.Material.Foil)
	local spongeTop = Util.part(sponge, "Scourer", Vector3.new(0.9, 0.1, 0.6), CFrame.identity, Color3.fromRGB(60, 130, 70), Enum.Material.Fabric)
	local spongeAt = potTop - up * 1.2 + out * (potRadius + 1.2)
	local function placeSponge()
		local base = CFrame.lookAt(Vector3.new(spongeAt.X, floorY + 0.2, spongeAt.Z), Vector3.new(spongeAt.X, floorY + 0.2, spongeAt.Z) + out)
		spongeBody.CFrame = base
		spongeTop.CFrame = base * CFrame.new(0, 0.2, 0)
	end

	local function render()
		placeCan()
		local x = math.clamp(shown, 0, 1)
		needle.Position = UDim2.fromScale(0.06 + 0.88 * x, 0.52)
		if soil then
			soil.Color = DRY_SOIL:Lerp(WET_SOIL, math.clamp(water / high, 0, 1))
		end
		local d = 0.1 + puddleRadius * 2 * math.clamp(puddleAmount, 0, 1)
		puddle.Size = Vector3.new(0.04, d, d)
		puddle.Transparency = if puddleAmount > 0.02 then 0.35 + 0.4 * (1 - puddleAmount) else 1
	end

	local function overflow()
		stage = "overflow"
		water = 1
		ctx.sound("splash", 0.6)
		ctx.hint("Ça déborde ! Frotte la flaque avec l'éponge pour l'absorber.")
		Util.burst(potTop + up * 0.2, Color3.fromRGB(170, 210, 240), 10, 3, 0.3)
		task.spawn(function()
			Util.animate(0.6, function(a)
				puddleAmount = Util.ease(a)
				render()
			end)
		end)
		sponge.Parent = root
		placeSponge()
	end

	local function perk()
		stage = "done"
		ctx.progress(1)
		ctx.hint("Elle revit !")
		Util.burst(potTop + up * 1.5, Color3.fromRGB(150, 230, 120), 14, 2.5, 0.35)
		Util.animate(0.9, function(a)
			local e = Util.ease(a)
			for _, l in leafStates do
				if l.part.Parent then
					l.part.CFrame = l.from:Lerp(l.cf, e)
					l.part.Color = l.fromColor:Lerp(l.color, e)
				end
			end
		end)
		task.wait(0.2)
		if not submitted then
			submitted = true
			ctx.submit("done")
		end
	end

	local lastWipe = 0
	local lastSpongePos: Vector3? = nil
	local stopListening = Pointer.listen({
		down = function(position)
			pressing = true
			lastSpongePos = nil
		end,
		move = function(position)
			if stage ~= "overflow" then
				return
			end
			local point = Pointer.onPlane(camera, position, Vector3.new(0, floorY + 0.2, 0), up)
			if not point then
				return
			end
			spongeAt = point
			placeSponge()
			if pressing then
				local flatDistance = Vector3.new(point.X - potTop.X, 0, point.Z - potTop.Z).Magnitude
				if lastSpongePos and flatDistance < puddleRadius * 2 * puddleAmount / 2 + 0.6 then
					local moved = (point - lastSpongePos).Magnitude
					puddleAmount = math.max(0, puddleAmount - moved * 0.09)
					if moved > 0.05 and os.clock() - lastWipe > 0.4 then
						lastWipe = os.clock()
						ctx.sound("wipe", 0.35, 0.9 + math.random() * 0.3)
					end
					render()
					ctx.progress(0.75 + 0.2 * (1 - puddleAmount))
					if puddleAmount <= 0 then
						stage = "pour"
						water = (low + high) / 2 + 0.02
						sponge.Parent = nil
						ctx.sound("click", 0.4)
						ctx.hint("Flaque épongée. Laisse l'humidimètre se stabiliser dans la zone verte.")
					end
				end
				lastSpongePos = point
			end
		end,
		up = function()
			pressing = false
		end,
	})

	local pourSound: Sound? = nil
	local step = RunService.RenderStepped:Connect(function(dt)
		if stage == "done" then
			return
		end
		local holding = stage == "pour" and (pressing or UserInputService:IsKeyDown(Enum.KeyCode.Space))
		tilt = tilt + ((if holding then 55 else 0) - tilt) * math.min(1, dt * 7)
		local flowing = tilt > 32 and stage == "pour"
		local f = canFrame()
		local tip = (f * tipRel).Position
		tipHolder.CFrame = CFrame.new(tip)
		if flowing then
			water += FLOW_RATE * dt
			local target = potTop + up * 0.05
			local length = (target - tip).Magnitude
			stream.Size = Vector3.new(0.1, 0.1, length)
			stream.CFrame = CFrame.lookAt((tip + target) / 2, target)
			stream.Transparency = 0.35
			drops.Rate = 40
			splash.Rate = 30
			if not pourSound or not pourSound.IsPlaying then
				pourSound = ctx.sound("pour", 0.45, 0.95 + math.random() * 0.1)
			end
		else
			stream.Transparency = 1
			drops.Rate = 0
			splash.Rate = 0
			if pourSound then
				pourSound:Stop()
				pourSound = nil
			end
		end
		shown += (water - shown) * math.min(1, dt * NEEDLE_LAG)
		if stage == "pour" then
			if water >= OVERFLOW then
				overflow()
			elseif not flowing and shown >= low and shown <= high and water >= low and water <= high then
				holdTime += dt
				if holdTime >= HOLD_GOAL then
					task.spawn(perk)
				end
			else
				holdTime = 0
			end
			if stage == "pour" then
				ctx.progress(math.clamp(shown / ((low + high) / 2), 0, 1) * 0.7 + 0.25 * math.clamp(holdTime / HOLD_GOAL, 0, 1))
			end
		end
		render()
	end)

	ctx.hint("Maintiens le clic (ou Espace) pour verser. L'humidimètre réagit avec retard : arrête-toi avant le vert.")
	render()

	return {
		stop = function()
			stopListening()
			step:Disconnect()
			root:Destroy()
			sponge:Destroy()
			if not submitted then
				for _, l in leafStates do
					if l.part.Parent then
						l.part.CFrame = l.from
						l.part.Color = l.fromColor
					end
				end
				if soil and soil.Parent then
					soil.Color = soilFrom
				end
			end
		end,
	}
end

return Module
