--!strict
-- Mini-jeu « raclette » : la vitre du bassin est couverte de buée (cellules) et de
-- traces de ventouses (deux passages nécessaires). Maintenir le clic et passer la
-- raclette en bandes. Vitre propre : l'œil de la créature vient se coller dessus.

local RunService = game:GetService("RunService")

local Pointer = require(script.Parent.Pointer)
local Util = require(script.Parent.Util)

local NX, NY = 18, 20
local BLADE_HALF = Vector2.new(1.35, 0.3)
local GOAL = 0.96

local Module = {}

function Module.start(ctx: any)
	local model: Model = ctx.model
	local camera: Camera = ctx.camera
	local pivot = model:GetPivot()
	-- la caméra est en légère plongée : la vitre, elle, reste verticale
	local look = Util.flat(pivot.LookVector) -- normale de la vitre, vers la pièce
	local up = Vector3.yAxis
	local right = look:Cross(up).Unit
	-- repère de la vitre (centre de la surface), indépendant du point visé par la caméra
	local surface = model:FindFirstChild("Surface") :: BasePart?
	local glass = CFrame.fromMatrix(if surface then surface.Position else pivot.Position, right, up)
	local size = ctx.payload.size
	local w = if typeof(size) == "table" and typeof(size[1]) == "number" then size[1] else 9.9
	local h = if typeof(size) == "table" and typeof(size[2]) == "number" then size[2] else 11.2
	local marks = if typeof(ctx.payload.marks) == "table" then ctx.payload.marks else {}

	local unhide = Util.hide(Util.parts(model:FindFirstChild("Grime")))
	local root = Instance.new("Model")
	root.Name = "LocalGlass"
	root.Parent = workspace

	-- Grille de buée
	type Cell = { part: Part, x: number, y: number, strength: number, stroke: number }
	local cells: { Cell } = {}
	local cw, ch = w / NX, h / NY
	local total = 0
	for ix = 0, NX - 1 do
		for iy = 0, NY - 1 do
			local x = -w / 2 + cw * (ix + 0.5)
			local y = -h / 2 + ch * (iy + 0.5)
			local strength = 1
			for _, m in marks do
				if typeof(m) == "table" and typeof(m[1]) == "number" then
					local d = Vector2.new(x - m[1], y - m[2]).Magnitude
					if d < m[3] + 0.15 and d > m[3] * 0.35 then
						strength = 2
					end
				end
			end
			-- plus de buée vers le bas, quelques coulures plus claires
			local fog = 0.32 + 0.22 * (iy / NY) + math.random() * 0.12
			local color = if strength == 2 then Color3.fromRGB(140, 148, 132) else Color3.fromRGB(196 + math.random(-8, 8), 206 + math.random(-8, 8), 186)
			local p = Util.part(root, "Fog", Vector3.new(cw + 0.02, ch + 0.02, 0.02), glass * CFrame.new(x, y, 0.12 - 0.22), color, Enum.Material.SmoothPlastic, { Transparency = if strength == 2 then 0.15 else fog })
			table.insert(cells, { part = p, x = x, y = y, strength = strength, stroke = 0 })
			total += 1
		end
	end
	local cleared = 0

	-- Raclette locale
	local tool = Instance.new("Model")
	tool.Name = "Squeegee"
	tool.Parent = root
	local blade = Util.part(tool, "Blade", Vector3.new(2.7, 0.28, 0.16), CFrame.identity, Color3.fromRGB(24, 24, 26), Enum.Material.Rubber)
	local channel = Util.part(tool, "Channel", Vector3.new(2.8, 0.22, 0.3), CFrame.identity, Color3.fromRGB(200, 200, 196), Enum.Material.Metal)
	local handle = Util.part(tool, "Handle", Vector3.new(0.22, 1.9, 0.22), CFrame.identity, Color3.fromRGB(230, 190, 40), Enum.Material.SmoothPlastic)
	local grip = Util.part(tool, "Grip", Vector3.new(0.3, 0.7, 0.3), CFrame.identity, Color3.fromRGB(30, 30, 34), Enum.Material.Rubber)
	local bladePos = Vector2.new(0, -h / 2 - 1)
	local pressed = false
	local function placeTool()
		local depth = if pressed then 0.06 else 0.35
		local base = CFrame.fromMatrix(glass.Position + right * bladePos.X + up * bladePos.Y + look * depth, right, up)
		blade.CFrame = base
		-- -Z local = vers la caméra
		channel.CFrame = base * CFrame.new(0, 0.12, -0.16)
		handle.CFrame = base * CFrame.new(0, -0.95, -0.45) * CFrame.Angles(math.rad(25), 0, 0)
		grip.CFrame = base * CFrame.new(0, -1.75, -0.85) * CFrame.Angles(math.rad(25), 0, 0)
	end
	placeTool()

	-- Gouttes qui coulent
	local drips = 0
	local function drip(x: number, y: number)
		if drips > 12 then
			return
		end
		drips += 1
		local d = Util.part(root, "Drip", Vector3.new(0.08, 0.22, 0.03), glass * CFrame.new(x, y, 0.05), Color3.fromRGB(220, 235, 240), Enum.Material.Glass, { Transparency = 0.3 })
		task.spawn(function()
			local fall = math.random() * 2 + 1.5
			Util.animate(1.4, function(a)
				d.CFrame = glass * CFrame.new(x, y - fall * a, 0.05)
				d.Transparency = 0.3 + 0.7 * a
			end)
			d:Destroy()
			drips -= 1
		end)
	end

	local stroke = 0
	local submitted = false
	local finishing = false

	local function wipe()
		for _, c in cells do
			if c.strength > 0 and c.stroke ~= stroke and math.abs(c.x - bladePos.X) <= BLADE_HALF.X and math.abs(c.y - bladePos.Y) <= BLADE_HALF.Y then
				c.stroke = stroke
				c.strength -= 1
				if c.strength <= 0 then
					cleared += 1
					local p = c.part
					Util.tween(p, 0.15, { Transparency = 1 })
					if math.random() < 0.035 then
						drip(c.x, c.y)
					end
				else
					c.part.Color = Color3.fromRGB(196, 206, 186)
					c.part.Transparency = 0.45
				end
			end
		end
		ctx.progress(cleared / total)
	end

	-- L'œil de la créature vient se coller à la vitre
	local function eyeReveal()
		local eye = Instance.new("Model")
		eye.Name = "CreatureEye"
		eye.Parent = root
		local function at(depth: number): CFrame
			return CFrame.fromMatrix(glass.Position - look * depth + up * 0.4, right, up)
		end
		local sclera = Util.ball(eye, "Sclera", 3.0, at(6), Color3.fromRGB(222, 204, 128), Enum.Material.SmoothPlastic)
		local iris = Util.cylinder(eye, "Iris", 0.08, 2.0, at(6), Color3.fromRGB(255, 132, 36), Enum.Material.Neon)
		local pupil = Util.part(eye, "Pupil", Vector3.new(0.32, 1.7, 0.08), at(6), Color3.fromRGB(10, 10, 12), Enum.Material.SmoothPlastic)
		local shine = Util.ball(eye, "Shine", 0.35, at(6), Color3.new(1, 1, 1), Enum.Material.Neon)
		local pupilWidth = 0.32
		local open = 1
		local function place(depth: number)
			local base = at(depth)
			sclera.CFrame = base
			-- iris : disque face à la caméra (cylindre couché sur l'axe de regard)
			iris.CFrame = base * CFrame.new(0, 0, -1.42) * CFrame.Angles(0, math.rad(90), 0)
			iris.Size = Vector3.new(0.08, 2.0 * open, 2.0)
			pupil.CFrame = base * CFrame.new(0, 0, -1.5)
			pupil.Size = Vector3.new(pupilWidth, 1.7 * open, 0.08)
			shine.CFrame = base * CFrame.new(0.45, 0.45, -1.52)
			shine.Transparency = if open < 0.3 then 1 else 0
		end
		local light = Instance.new("PointLight")
		light.Color = Color3.fromRGB(255, 150, 60)
		light.Range = 8
		light.Brightness = 0
		light.Parent = iris
		Util.animate(1.3, function(a)
			place(6 - 4.1 * Util.ease(a))
			light.Brightness = a * 1.2
		end)
		ctx.sound("brew", 0.6, 0.7)
		-- pupille qui se dilate, puis clignement
		Util.animate(0.35, function(a)
			pupilWidth = 0.32 + 0.55 * a
			place(1.9)
		end)
		task.wait(0.25)
		Util.animate(0.12, function(a) open = 1 - a * 0.95; place(1.9) end)
		Util.animate(0.15, function(a) open = 0.05 + a * 0.95; place(1.9) end)
		task.wait(0.35)
	end

	local function finish()
		if finishing then
			return
		end
		finishing = true
		for _, c in cells do
			if c.strength > 0 then
				c.strength = 0
				Util.tween(c.part, 0.3, { Transparency = 1 })
			end
		end
		ctx.progress(1)
		ctx.sound("squeak", 0.5, 1.3)
		ctx.hint("Impeccable… Quelque chose s'approche de la vitre.")
		Util.tween(blade, 0.3, { Transparency = 1 })
		for _, p in { channel, handle, grip } do
			Util.tween(p, 0.3, { Transparency = 1 })
		end
		eyeReveal()
		if not submitted then
			submitted = true
			ctx.submit("done")
		end
	end

	local lastPoint: Vector2? = nil
	local lastSqueak = 0
	local stopListening = Pointer.listen({
		down = function()
			if finishing then
				return
			end
			pressed = true
			stroke += 1
			lastPoint = nil
			placeTool()
			wipe()
		end,
		move = function(position)
			if finishing then
				return
			end
			local point = Pointer.onPlane(camera, position, glass.Position, look)
			if not point then
				return
			end
			local relative = glass:PointToObjectSpace(point)
			bladePos = Vector2.new(math.clamp(relative.X, -w / 2, w / 2), math.clamp(relative.Y, -h / 2, h / 2))
			placeTool()
			if pressed then
				wipe()
				if lastPoint and (bladePos - lastPoint).Magnitude > 0.35 and os.clock() - lastSqueak > 0.28 then
					lastSqueak = os.clock()
					ctx.sound("squeak", 0.22, 0.9 + math.random() * 0.4)
				end
				lastPoint = bladePos
				if cleared / total >= GOAL then
					task.spawn(finish)
				end
			end
		end,
		up = function()
			pressed = false
			placeTool()
		end,
	})

	local step = RunService.Heartbeat:Connect(function()
		if not finishing and cleared / total >= GOAL then
			task.spawn(finish)
		end
	end)

	ctx.hint("Maintiens le clic et passe la raclette en bandes. Les traces de ventouses demandent deux passages.")
	ctx.progress(0)

	return {
		stop = function()
			stopListening()
			step:Disconnect()
			root:Destroy()
			unhide()
		end,
	}
end

return Module
