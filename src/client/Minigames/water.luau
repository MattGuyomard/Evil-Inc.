--!strict
-- Water the Plants, sur la vraie plante (mode focus 3D de Controllers.Focus).
-- Sept zones de terre dessinées sur le terreau du pot : sèche (claire) → bien
-- arrosée (sombre) → détrempée (bleutée, à éponger). Outils : arrosoir (maintenir
-- pour verser) et éponge. Les feuilles reverdissent avec la progression.
-- Validation serveur (CustodialRules.water).
--
-- Repère envoyé au serveur : (X, Z) du monde depuis le centre du terreau, divisé
-- par le rayon du terreau (disque unité).

local RunService = game:GetService("RunService")

local Pointer = require(script.Parent.Pointer)
local Util = require(script.Parent.Util)

local Module = {}

local DRY = Color3.fromRGB(184, 144, 100)
local GOOD = Color3.fromRGB(70, 44, 30)
local WET = Color3.fromRGB(58, 84, 108)

function Module.start(ctx: any)
	local camera: Camera = ctx.camera
	local soilCenter: Vector3 = ctx.payload.soilCenter
	local radius: number = ctx.payload.soilRadius or 0.8
	local root = Instance.new("Model")
	root.Name = "LocalWatering"
	root.Parent = workspace

	-- zones de terre : disques plats posés sur le terreau
	type Zone = { disc: Part, check: Part, moisture: number, target: number, good: boolean }
	local zones: { Zone } = {}
	for i, zone in ctx.payload.zones do
		local at = soilCenter + Vector3.new(zone.point.X, 0, zone.point.Y) * radius
		local disc = Util.cylinder(root, "Patch", 0.02, radius * 0.62, CFrame.new(at + Vector3.yAxis * (0.006 + i * 0.0008)),
			DRY, Enum.Material.Sand)
		local check = Util.ball(root, "Check", radius * 0.14, CFrame.new(at + Vector3.yAxis * 0.06),
			Color3.fromRGB(96, 214, 120), Enum.Material.Neon, { Transparency = 1 })
		zones[i] = { disc = disc, check = check, moisture = zone.moisture, target = zone.target, good = false }
	end
	local wasWet: { [number]: boolean } = {}
	local function paint()
		local goodCount = 0
		for _, zone in zones do
			if zone.moisture >= zone.target and zone.moisture <= zone.target + 0.18 then
				goodCount += 1
			end
		end
		for i, zone in zones do
			local m, t = zone.moisture, zone.target
			zone.disc.Color = if m < t then DRY:Lerp(GOOD, math.clamp(m / t, 0, 1) * 0.75)
				elseif m <= t + 0.18 then GOOD else GOOD:Lerp(WET, math.clamp((m - t - 0.18) / 0.25, 0, 1))
			zone.disc.Material = if m > t + 0.18 then Enum.Material.Glass else Enum.Material.Sand
			local good = m >= t and m <= t + 0.18
			zone.check.Transparency = if good then 0.1 else 1
			if good and not zone.good then
				-- zone réussie : la note monte à chaque zone, petite pousse d'étincelles vertes
				ctx.sound("snap", 0.4, 1 + goodCount * 0.08)
				Util.sparkle(zone.disc.Position + Vector3.yAxis * 0.15, Color3.fromRGB(140, 240, 150), 10, 0.35)
			end
			local wet = m > t + 0.18
			if wet and not wasWet[i] then
				-- trop d'eau : éclaboussure et rappel de l'éponge
				ctx.sound("splash", 0.3, 1.2)
			end
			wasWet[i] = wet
			zone.good = good
		end
	end
	paint()

	-- feuilles : fanées → saines selon la progression (pose locale)
	type Leaf = { part: BasePart, from: CFrame, fromColor: Color3, cf: CFrame, color: Color3 }
	local leaves: { Leaf } = {}
	for _, l in ctx.payload.leaves or {} do
		if typeof(l) == "table" and typeof(l.part) == "Instance" and l.part:IsA("BasePart") then
			table.insert(leaves, { part = l.part, from = l.part.CFrame, fromColor = l.part.Color, cf = l.cf, color = l.color })
		end
	end
	-- vue en plongée : les feuilles laissent voir le terreau pendant la tâche
	local restoreLeaves = Util.hide({})
	for _, leaf in leaves do
		leaf.part.LocalTransparencyModifier = 0.6
	end
	local function grow(progress: number)
		for i, leaf in leaves do
			local ratio = math.clamp(progress * #leaves - (i - 1), 0, 1)
			leaf.part.CFrame = leaf.from:Lerp(leaf.cf, ratio)
			leaf.part.Color = leaf.fromColor:Lerp(leaf.color, ratio)
		end
	end

	-- arrosoir et éponge (locaux)
	local green = Color3.fromRGB(62, 128, 96)
	local can = Instance.new("Model")
	can.Name = "WateringCan"
	can.Parent = root
	local body = Util.cylinder(can, "Body", 0.42, 0.46, CFrame.identity, green, Enum.Material.Metal)
	local spout = Util.part(can, "Spout", Vector3.new(0.07, 0.07, 0.6), CFrame.identity, green, Enum.Material.Metal)
	local rose = Util.cylinder(can, "Rose", 0.05, 0.18, CFrame.identity, Color3.fromRGB(190, 160, 70), Enum.Material.Metal)
	local sponge = Util.part(root, "Sponge", Vector3.new(0.55, 0.22, 0.38), CFrame.identity, Color3.fromRGB(240, 206, 60), Enum.Material.Fabric)
	local spongeTop = Util.part(root, "SpongeTop", Vector3.new(0.55, 0.06, 0.38), CFrame.identity, Color3.fromRGB(70, 140, 80), Enum.Material.Fabric)

	local tool = "pour"
	local capacity = if typeof(ctx.payload.capacity) == "number" then ctx.payload.capacity else 6
	local remaining = if typeof(ctx.payload.water) == "number" then ctx.payload.water else capacity
	local function hint()
		local anyWet = false
		for _, wet in wasWet do
			if wet then
				anyWet = true
				break
			end
		end
		if tool == "pour" and anyWet then
			ctx.hint("Too much water! Switch to the sponge (2) and soak it up")
		elseif tool == "pour" then
			ctx.hint("Hold to water each patch until it turns dark")
		else
			ctx.hint("Hold the sponge over soaked (blue) patches")
		end
	end
	local _, destroyTools = Util.tools(ctx, {
		{ id = "pour", label = "Watering Can", color = Color3.fromRGB(62, 128, 96) },
		{ id = "sponge", label = "Sponge", color = Color3.fromRGB(190, 150, 30) },
	}, function(id)
		tool = id
		ctx.sound("snap", 0.4, if id == "pour" then 1 else 1.2)
		hint()
	end)

	local pressed = false
	local point = Vector2.zero -- disque unité
	local over = false
	local function soilPoint(screen: Vector2)
		local hit = Pointer.onPlane(camera, screen, soilCenter, Vector3.yAxis)
		if not hit then return end
		local p = Vector2.new(hit.X - soilCenter.X, hit.Z - soilCenter.Z) / radius
		over = p.Magnitude <= 1
		point = if p.Magnitude > 1.4 then p.Unit * 1.4 else p
	end
	local stop = Pointer.listen({
		down = function(screen)
			pressed = true
			soilPoint(screen)
		end,
		move = function(screen)
			soilPoint(screen)
		end,
		up = function()
			pressed = false
			ctx.input(false)
		end,
	})

	local pourSound: Sound? = nil
	local lastSound, dropClock = 0, 0
	local step = RunService.RenderStepped:Connect(function(dt)
		local at = soilCenter + Vector3.new(point.X, 0, point.Y) * radius
		local pouring = tool == "pour"
		-- arrosoir : pomme juste au-dessus du point visé, corps sur le côté, incliné en versant
		local tilt = if pressed and pouring then 35 else 10
		local base = CFrame.new(at + Vector3.new(0.5, 0.75, 0)) * CFrame.Angles(0, math.rad(90), 0)
			* CFrame.Angles(-math.rad(tilt), 0, 0)
		body.CFrame = base * CFrame.Angles(0, 0, math.rad(90))
		spout.CFrame = base * CFrame.new(0, -0.05, -0.32) * CFrame.Angles(math.rad(30), 0, 0)
		rose.CFrame = base * CFrame.new(0, -0.2, -0.6) * CFrame.Angles(math.rad(30), 0, math.rad(90))
		for _, p in can:GetChildren() do
			(p :: BasePart).LocalTransparencyModifier = if pouring then 0 else 1
		end
		local squeeze = if pressed and not pouring then 0.6 else 1
		sponge.Size = Vector3.new(0.55, 0.22 * squeeze, 0.38)
		sponge.CFrame = CFrame.new(at + Vector3.yAxis * (0.12 * squeeze + 0.03))
		spongeTop.CFrame = sponge.CFrame * CFrame.new(0, 0.11 * squeeze + 0.03, 0)
		sponge.LocalTransparencyModifier = if pouring then 1 else 0
		spongeTop.LocalTransparencyModifier = sponge.LocalTransparencyModifier

		if pressed and over then
			ctx.sample({ tool = tool, point = point })
			if pouring and remaining > 0 then
				dropClock += dt
				if dropClock > 0.05 then
					dropClock = 0
					local drop = Util.ball(root, "Drop", 0.09, rose.CFrame, Color3.fromRGB(120, 190, 240), Enum.Material.Glass)
					Util.tween(drop, 0.25, { CFrame = CFrame.new(at + Vector3.new(math.random() - 0.5, 0, math.random() - 0.5) * 0.3) },
						Enum.EasingStyle.Quad, Enum.EasingDirection.In)
					task.delay(0.26, function() drop:Destroy() end)
				end
				if not pourSound or not pourSound.IsPlaying then
					pourSound = ctx.sound("pour", 0.4, 1)
				end
			elseif not pouring and os.clock() - lastSound > 0.35 then
				lastSound = os.clock()
				ctx.sound("wipe", 0.35, 1 + math.random() * 0.2, 0.4)
			end
		elseif pourSound then
			pourSound:Stop()
			pourSound = nil
		end
	end)
	hint()
	local confirmed = false

	return {
		finishDelay = 1,
		sync = function(state: any)
			if typeof(state) ~= "table" then return end
			if typeof(state.moisture) == "table" then
				for i, value in state.moisture do
					if zones[i] then zones[i].moisture = value end
				end
				paint()
				hint()
			end
			if typeof(state.remaining) == "number" then
				remaining = state.remaining
				hint()
			end
			if typeof(state.progress) == "number" then
				ctx.progress(state.progress)
				grow(state.progress)
			end
		end,
		confirm = function()
			confirmed = true
			-- toutes les zones cochées, même si le dernier instantané n'est pas arrivé
			for _, zone in zones do
				zone.moisture = zone.target + 0.05
			end
			paint()
			grow(1)
			ctx.progress(1)
			if pourSound then pourSound:Stop() end
			ctx.sound("snap", 0.5, 1.3)
		end,
		stop = function()
			stop()
			step:Disconnect()
			destroyTools()
			if pourSound then pourSound:Stop() end
			root:Destroy()
			for _, leaf in leaves do
				leaf.part.LocalTransparencyModifier = 0
			end
			restoreLeaves()
			-- abandon : les feuilles reprennent l'état du serveur (fanées)
			if not confirmed then
				for _, leaf in leaves do
					if leaf.part.Parent then
						leaf.part.CFrame, leaf.part.Color = leaf.from, leaf.fromColor
					end
				end
			end
		end,
	}
end

return Module
