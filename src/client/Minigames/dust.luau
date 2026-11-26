--!strict
-- Mini-jeu « soufflette » : l'écran et le clavier sont couverts de poussière
-- (cellules). La bombe d'air sec suit le pointeur ; maintenir le clic souffle la
-- poussière en nuage. Tout est propre : l'écran se rallume façon CRT.

local RunService = game:GetService("RunService")

local Pointer = require(script.Parent.Pointer)
local Util = require(script.Parent.Util)

local RADIUS = 0.34
local POWER = 2.8
local GOAL = 0.92
local DUST = { Color3.fromRGB(150, 140, 120), Color3.fromRGB(162, 152, 130), Color3.fromRGB(138, 128, 110) }

local Module = {}

function Module.start(ctx: any)
	local model: Model = ctx.model
	local camera: Camera = ctx.camera
	local screen = model:FindFirstChild("Screen") :: BasePart
	local keyboard = model:FindFirstChild("Keyboard") :: BasePart
	local targets: { Instance } = {}
	for _, n in { "Screen", "Keyboard", "Keys", "Body", "Back", "Stand" } do
		local p = model:FindFirstChild(n)
		if p then
			table.insert(targets, p)
		end
	end
	local serverDust: { BasePart } = {}
	for _, n in { "Dust", "KeyDust" } do
		local p = model:FindFirstChild(n)
		if p and p:IsA("BasePart") then
			table.insert(serverDust, p)
		end
	end
	local unhide = Util.hide(serverDust)

	local root = Instance.new("Model")
	root.Name = "LocalDust"
	root.Parent = workspace

	type Cell = { part: Part, position: Vector3, amount: number, base: number }
	local cells: { Cell } = {}
	local function grid(surface: CFrame, width: number, depthOrHeight: number, nx: number, ny: number, horizontal: boolean)
		local cw, ch = width / nx, depthOrHeight / ny
		for ix = 0, nx - 1 do
			for iy = 0, ny - 1 do
				local x = -width / 2 + cw * (ix + 0.5)
				local y = -depthOrHeight / 2 + ch * (iy + 0.5)
				local cf = if horizontal then surface * CFrame.new(x, 0, y) else surface * CFrame.new(x, y, 0)
				local size = if horizontal then Vector3.new(cw + 0.01, 0.02, ch + 0.01) else Vector3.new(cw + 0.01, ch + 0.01, 0.02)
				local base = 0.04 + math.random() * 0.16
				local p = Util.part(root, "Dust", size, cf, DUST[math.random(1, #DUST)], Enum.Material.Sand, { Transparency = base })
				table.insert(cells, { part = p, position = cf.Position, amount = 1, base = base })
			end
		end
	end
	grid(screen.CFrame * CFrame.new(0, 0, -0.05), screen.Size.X + 0.04, screen.Size.Y + 0.04, 10, 8, false)
	grid(keyboard.CFrame * CFrame.new(0, keyboard.Size.Y / 2 + 0.09, 0), keyboard.Size.X, keyboard.Size.Z, 10, 3, true)
	local total = #cells
	local removed = 0

	-- Bombe d'air sec
	local can = Instance.new("Model")
	can.Name = "AirDuster"
	can.Parent = root
	local body = Util.cylinder(can, "Body", 1.0, 0.42, CFrame.identity, Color3.fromRGB(200, 40, 40), Enum.Material.SmoothPlastic)
	local label = Util.cylinder(can, "Label", 0.45, 0.43, CFrame.identity, Color3.fromRGB(236, 232, 220), Enum.Material.SmoothPlastic)
	local cap = Util.cylinder(can, "Cap", 0.18, 0.3, CFrame.identity, Color3.fromRGB(30, 30, 34), Enum.Material.SmoothPlastic)
	local straw = Util.part(can, "Straw", Vector3.new(0.05, 0.05, 0.7), CFrame.identity, Color3.fromRGB(220, 40, 40), Enum.Material.SmoothPlastic)
	local nozzle = Util.part(can, "Nozzle", Vector3.new(0.06, 0.06, 0.06), CFrame.identity, Color3.new(1, 1, 1), Enum.Material.SmoothPlastic, { Transparency = 1 })
	local air = Instance.new("ParticleEmitter")
	air.Texture = "rbxasset://textures/particles/smoke_main.dds"
	air.Color = ColorSequence.new(Color3.fromRGB(235, 240, 245))
	air.Size = NumberSequence.new(0.06, 0.3)
	air.Transparency = NumberSequence.new(0.5, 1)
	air.Lifetime = NumberRange.new(0.12, 0.2)
	air.Speed = NumberRange.new(8, 12)
	air.SpreadAngle = Vector2.new(6, 6)
	air.EmissionDirection = Enum.NormalId.Front
	air.Rate = 0
	air.Parent = nozzle

	local cloudHolder = Util.part(root, "Cloud", Vector3.new(0.1, 0.1, 0.1), CFrame.identity, Color3.new(), Enum.Material.SmoothPlastic, { Transparency = 1 })
	local cloud = Instance.new("ParticleEmitter")
	cloud.Texture = "rbxasset://textures/particles/smoke_main.dds"
	cloud.Color = ColorSequence.new(Color3.fromRGB(176, 164, 140))
	cloud.Size = NumberSequence.new(0.2, 0.9)
	cloud.Transparency = NumberSequence.new({ NumberSequenceKeypoint.new(0, 0.35), NumberSequenceKeypoint.new(1, 1) })
	cloud.Lifetime = NumberRange.new(0.8, 1.5)
	cloud.Speed = NumberRange.new(0.8, 2.2)
	cloud.SpreadAngle = Vector2.new(70, 70)
	cloud.Acceleration = Vector3.new(0, 0.6, 0)
	cloud.Drag = 2
	cloud.EmissionDirection = Enum.NormalId.Front
	cloud.Rate = 0
	cloud.Parent = cloudHolder

	local aimPoint = screen.Position
	local aimNormal = screen.CFrame.LookVector
	local function placeCan()
		local toCamera = (camera.CFrame.Position - aimPoint).Unit
		local pos = aimPoint + toCamera * 1.5 + camera.CFrame.RightVector * 0.3 - camera.CFrame.UpVector * 0.25
		local cf = CFrame.lookAt(pos, aimPoint)
		body.CFrame = cf * CFrame.new(0, 0, 0.55) * CFrame.Angles(0, math.rad(90), 0)
		label.CFrame = body.CFrame
		cap.CFrame = cf * CFrame.new(0, 0, -0.05) * CFrame.Angles(0, math.rad(90), 0)
		straw.CFrame = cf * CFrame.new(0, 0, -0.45)
		nozzle.CFrame = cf * CFrame.new(0, 0, -0.8)
		cloudHolder.CFrame = CFrame.lookAt(aimPoint + aimNormal * 0.05, aimPoint + aimNormal)
	end

	local pressing = false
	local finishing = false
	local submitted = false
	local hiss: Sound? = nil
	local lastHiss = 0

	local function powerOn()
		-- Effet d'allumage CRT : trait blanc qui s'ouvre, flash, puis l'écran revient.
		local overlay = Util.part(root, "PowerOn", Vector3.new(screen.Size.X, screen.Size.Y, 0.01), screen.CFrame * CFrame.new(0, 0, -0.07), Color3.new(0, 0, 0), Enum.Material.SmoothPlastic, { Transparency = 1 })
		local gui = Instance.new("SurfaceGui")
		gui.Face = Enum.NormalId.Front
		gui.LightInfluence = 0
		gui.SizingMode = Enum.SurfaceGuiSizingMode.PixelsPerStud
		gui.PixelsPerStud = 80
		gui.Parent = overlay
		local black = Instance.new("Frame")
		black.Size = UDim2.fromScale(1, 1)
		black.BackgroundColor3 = Color3.new(0, 0, 0)
		black.BorderSizePixel = 0
		black.Parent = gui
		local line = Instance.new("Frame")
		line.AnchorPoint = Vector2.new(0.5, 0.5)
		line.Position = UDim2.fromScale(0.5, 0.5)
		line.Size = UDim2.fromScale(0, 0.03)
		line.BackgroundColor3 = Color3.fromRGB(200, 255, 220)
		line.BorderSizePixel = 0
		line.Parent = black
		ctx.sound("tick", 0.4, 0.6)
		Util.tween(line, 0.18, { Size = UDim2.fromScale(1, 0.03) })
		task.wait(0.2)
		Util.tween(line, 0.2, { Size = UDim2.fromScale(1, 1) })
		task.wait(0.22)
		Util.tween(line, 0.35, { BackgroundTransparency = 1 })
		Util.tween(black, 0.35, { BackgroundTransparency = 1 })
		ctx.sound("success", 0.3, 1.2)
		task.wait(0.4)
	end

	local function finish()
		if finishing then
			return
		end
		finishing = true
		pressing = false
		air.Rate = 0
		cloud.Rate = 0
		for _, c in cells do
			if c.amount > 0 then
				c.amount = 0
				Util.tween(c.part, 0.3, { Transparency = 1 })
			end
		end
		ctx.progress(1)
		ctx.hint("Comme neuf.")
		for _, p in { body, label, cap, straw } do
			Util.tween(p, 0.25, { Transparency = 1 })
		end
		powerOn()
		if not submitted then
			submitted = true
			ctx.submit("done")
		end
	end

	local stopListening = Pointer.listen({
		down = function()
			pressing = true
		end,
		move = function(position)
			local part, point = Pointer.hit(camera, position, targets)
			if part and point then
				aimPoint = point
				aimNormal = if part == keyboard or part.Name == "Keys" then Vector3.yAxis else screen.CFrame.LookVector
			else
				local p = Pointer.onPlane(camera, position, screen.Position, screen.CFrame.LookVector)
				if p then
					aimPoint = p
					aimNormal = screen.CFrame.LookVector
				end
			end
		end,
		up = function()
			pressing = false
		end,
	})

	local step = RunService.RenderStepped:Connect(function(dt)
		if finishing then
			return
		end
		placeCan()
		air.Rate = if pressing then 70 else 0
		local blown = 0
		if pressing then
			if os.clock() - lastHiss > 1.1 then
				lastHiss = os.clock()
				hiss = ctx.sound("airSpray", 0.35, 0.95 + math.random() * 0.15)
			end
			for _, c in cells do
				if c.amount > 0 then
					local d = (c.position - aimPoint).Magnitude
					if d < RADIUS then
						local before = c.amount
						c.amount = math.max(0, c.amount - dt * POWER * (1 - d / RADIUS * 0.6))
						blown += before - c.amount
						c.part.Transparency = c.base + (1 - c.base) * (1 - c.amount)
						if c.amount <= 0 then
							removed += 1
						end
					end
				end
			end
		elseif hiss then
			hiss:Stop()
			hiss = nil
			lastHiss = 0
		end
		cloud.Rate = math.clamp(blown * 900, 0, 60)
		ctx.progress(removed / total)
		if removed / total >= GOAL then
			task.spawn(finish)
		end
	end)

	ctx.hint("Vise la poussière et maintiens le clic pour souffler l'écran, puis le clavier.")
	placeCan()

	return {
		stop = function()
			stopListening()
			step:Disconnect()
			if hiss then
				hiss:Stop()
			end
			root:Destroy()
			unhide()
		end,
	}
end

return Module
