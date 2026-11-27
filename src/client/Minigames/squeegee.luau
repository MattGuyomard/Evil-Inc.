--!strict
-- Clean the Tank Glass, sur la vraie vitre du bassin (mode focus 3D de
-- Controllers.Focus, caméra fournie par le serveur). Trois outils : pulvérisateur
-- (mousse sur la saleté), éponge (frotte la mousse), raclette (sèche les traces
-- mouillées). À mi-parcours, la créature crache sur la vitre.
-- Validation serveur (CustodialRules.glass).
--
-- Repère envoyé au serveur : X, Y locaux de la face avant de la vitre
-- (`payload.face`), comme les traces de ventouse posées par le serveur.

local RunService = game:GetService("RunService")

local Pointer = require(script.Parent.Pointer)
local Util = require(script.Parent.Util)

local Module = {}

local COLORS = {
	[1] = { Color3.fromRGB(104, 116, 70), 0.12 }, -- crasse épaisse
	[2] = { Color3.fromRGB(150, 160, 140), 0.2 }, -- ventouse
	[3] = { Color3.fromRGB(196, 206, 192), 0.35 }, -- buée
	[4] = { Color3.fromRGB(248, 250, 252), 0.08 }, -- mousse
	[5] = { Color3.fromRGB(176, 220, 240), 0.5 }, -- mouillé
}

function Module.start(ctx: any)
	local model: Model = ctx.model
	local camera: Camera = ctx.camera
	local face: CFrame = ctx.payload.face
	local gw, gh = ctx.payload.size[1], ctx.payload.size[2]
	local root = Instance.new("Model")
	root.Name = "LocalGlass"
	root.Parent = workspace

	-- la saleté du serveur est remplacée localement par des taches par cellule
	local restoreGrime = Util.hide(Util.parts(model:FindFirstChild("Grime")))
	local cellW, cellH = gw / 14, gh / 14
	local blobs: { Part } = {}
	local states: { number } = {}
	local function apply(i: number, value: number)
		if states[i] == value then return end
		states[i] = value
		local style = COLORS[value]
		local blob = blobs[i]
		if style then
			blob.Color = style[1]
			blob.Transparency = style[2]
		else
			blob.Transparency = 1
		end
	end
	for i, cell in ctx.payload.cells do
		local size = 1.35 + ((i * 37) % 10) / 40
		blobs[i] = Util.cylinder(root, "Grime", 0.02, math.max(cellW, cellH) * size,
			face * CFrame.new(cell.point.X, cell.point.Y, -0.04) * CFrame.Angles(math.rad(90), 0, 0),
			Color3.new(1, 1, 1), Enum.Material.SmoothPlastic, { Transparency = 1 })
		states[i] = -1
		apply(i, if cell.dirt > 0 then (if cell.foam then 4 else cell.kind) elseif cell.wet then 5 else 0)
	end

	-- outils 3D (curseurs)
	local spray = Instance.new("Model")
	spray.Name = "SprayBottle"
	spray.Parent = root
	local bottle = Util.cylinder(spray, "Bottle", 0.7, 0.34, CFrame.identity, Color3.fromRGB(70, 140, 220), Enum.Material.SmoothPlastic)
	local trigger = Util.part(spray, "Trigger", Vector3.new(0.14, 0.3, 0.32), CFrame.identity, Color3.fromRGB(40, 40, 46), Enum.Material.SmoothPlastic)
	local sponge = Util.part(root, "Sponge", Vector3.new(0.8, 0.55, 0.3), CFrame.identity, Color3.fromRGB(230, 196, 50), Enum.Material.Fabric)
	local blade = Instance.new("Model")
	blade.Name = "Squeegee"
	blade.Parent = root
	local rubber = Util.part(blade, "Blade", Vector3.new(2.9, 0.12, 0.12), CFrame.identity, Color3.fromRGB(30, 30, 34), Enum.Material.Rubber)
	local holder = Util.part(blade, "Holder", Vector3.new(2.9, 0.22, 0.14), CFrame.identity, Color3.fromRGB(160, 166, 172), Enum.Material.Metal)
	local stick = Util.part(blade, "Stick", Vector3.new(0.12, 1.6, 0.12), CFrame.identity, Color3.fromRGB(60, 60, 66), Enum.Material.Metal)

	local tool = "spray"
	local function hint(text: string?)
		ctx.hint(text or (if tool == "spray" then "Spray the grime" elseif tool == "sponge" then "Scrub the foam with the sponge"
			else "Dry the wet streaks with the squeegee"))
	end
	local _, destroyTools = Util.tools(ctx, {
		{ id = "spray", label = "Spray", color = Color3.fromRGB(70, 140, 220) },
		{ id = "sponge", label = "Sponge", color = Color3.fromRGB(190, 150, 30) },
		{ id = "blade", label = "Squeegee", color = Color3.fromRGB(60, 60, 66) },
	}, function(id)
		tool = id
		ctx.sound("snap", 0.4, 1)
		hint()
	end)

	local pressed = false
	local point = Vector2.zero
	local inside = false
	local function glassPoint(screen: Vector2)
		local hit = Pointer.onPlane(camera, screen, face.Position, face.LookVector)
		if not hit then return end
		local relative = face:PointToObjectSpace(hit)
		point = Vector2.new(math.clamp(relative.X, -gw / 2 - 1, gw / 2 + 1), math.clamp(relative.Y, -gh / 2 - 1, gh / 2 + 1))
		inside = math.abs(relative.X) <= gw / 2 and math.abs(relative.Y) <= gh / 2
	end
	local stop = Pointer.listen({
		down = function(screen)
			glassPoint(screen)
			pressed = true
			if tool == "spray" then
				ctx.sound("sprayBottle", 0.5, 1)
				Util.burst(face * CFrame.new(point.X, point.Y, -0.3).Position, Color3.new(1, 1, 1), 8, 1.2, 0.35)
			end
		end,
		move = function(screen)
			glassPoint(screen)
		end,
		up = function()
			pressed = false
			ctx.input(false)
		end,
	})

	local lastSound = 0
	local step = RunService.RenderStepped:Connect(function()
		local at = face * CFrame.new(point.X, point.Y, 0)
		local press = if pressed then 0.12 else 0.45
		for _, p in spray:GetChildren() do (p :: BasePart).LocalTransparencyModifier = if tool == "spray" then 0 else 1 end
		for _, p in blade:GetChildren() do (p :: BasePart).LocalTransparencyModifier = if tool == "blade" then 0 else 1 end
		sponge.LocalTransparencyModifier = if tool == "sponge" then 0 else 1
		bottle.CFrame = at * CFrame.new(0.35, -0.35, -0.9) * CFrame.Angles(math.rad(-20), 0, 0)
		trigger.CFrame = bottle.CFrame * CFrame.new(0.3, 0.1, 0) * CFrame.Angles(0, 0, math.rad(90))
		sponge.CFrame = at * CFrame.new(0, 0, -press - 0.15)
		rubber.CFrame = at * CFrame.new(0, 0, -press)
		holder.CFrame = at * CFrame.new(0, 0.12, -press - 0.08)
		stick.CFrame = at * CFrame.new(0, -0.8, -press - 0.18) * CFrame.Angles(math.rad(25), 0, 0)
		if pressed and inside then
			ctx.sample({ tool = tool, point = point })
			if tool ~= "spray" and os.clock() - lastSound > 0.3 then
				lastSound = os.clock()
				ctx.sound(if tool == "blade" then "squeak" else "wipe", 0.3, 0.9 + math.random() * 0.3, 0.45)
			elseif tool == "spray" and os.clock() - lastSound > 0.45 then
				lastSound = os.clock()
				ctx.sound("sprayBottle", 0.4, 1 + math.random() * 0.1)
				Util.burst(at * CFrame.new(0, 0, -0.3).Position, Color3.new(1, 1, 1), 6, 1.2, 0.35)
			end
		end
	end)
	hint()

	return {
		finishDelay = 1,
		sync = function(state: any)
			if typeof(state) ~= "table" then return end
			if typeof(state.grid) == "table" then
				for i, value in state.grid do
					if blobs[i] then apply(i, value) end
				end
			end
			if typeof(state.progress) == "number" then
				ctx.progress(state.progress)
			end
			if state.reaction then
				-- la créature crache sur la vitre
				ctx.sound("creatureGlop", 0.7, 1)
				ctx.sound("creatureGrowl", 0.4, 1.1)
				local spot = ctx.payload.eventPoint
				if typeof(spot) == "Vector2" then
					local splat = Util.cylinder(root, "Spit", 0.03, 0.4, face * CFrame.new(spot.X, spot.Y, -0.06) * CFrame.Angles(math.rad(90), 0, 0),
						Color3.fromRGB(120, 200, 90), Enum.Material.Neon, { Transparency = 0.1 })
					Util.tween(splat, 0.2, { Size = Vector3.new(0.03, 2.2, 2.2) }, Enum.EasingStyle.Back)
					Util.tween(splat, 1.4, { Transparency = 1 })
				end
				hint("Yuck! The creature spat on the glass!")
				return
			end
			if typeof(state.needsSpray) == "number" then
				hint(if state.needsSpray > 0 then "Spray the grime"
					elseif (state.needsScrub or 0) > 0 then "Scrub the foam with the sponge"
					else "Dry the wet streaks with the squeegee")
			end
		end,
		confirm = function()
			for i in states do apply(i, 0) end
			ctx.progress(1)
			ctx.sound("creatureGlop", 0.5, 0.8)
		end,
		stop = function()
			stop()
			step:Disconnect()
			destroyTools()
			root:Destroy()
			restoreGrime()
		end,
	}
end

return Module
