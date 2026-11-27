--!strict
-- Dust a Computer, sur le vrai ordinateur (mode focus 3D de Controllers.Focus,
-- caméra en légère plongée réglée par le serveur). La poussière de l'écran et du
-- clavier est montrée cellule par cellule ; la bombe d'air sec suit le pointeur,
-- maintenir le clic souffle. Le serveur (GestureRules.dust) décide.
--
-- Repère envoyé au serveur : GestureRules.DustLayout (écran et clavier « à plat »,
-- Y vers le haut). Le point touché sur la vraie dalle ou le vrai clavier est
-- converti en coordonnées relatives puis placé dans la région correspondante.

local RunService = game:GetService("RunService")

local Pointer = require(script.Parent.Pointer)
local Util = require(script.Parent.Util)

local Module = {}

local LAYOUT = {
	{ center = Vector2.new(0, 0.55), size = Vector2.new(2.5, 1.85), rows = 8 },
	{ center = Vector2.new(0, -1.55), size = Vector2.new(3.1, 0.62), rows = 3 },
}
local DUST = { Color3.fromRGB(168, 156, 132), Color3.fromRGB(182, 170, 146), Color3.fromRGB(150, 140, 118) }

function Module.start(ctx: any)
	local model: Model = ctx.model
	local camera: Camera = ctx.camera
	local screen = model:FindFirstChild("Screen") :: BasePart
	local keyboard = model:FindFirstChild("Keyboard") :: BasePart
	local root = Instance.new("Model")
	root.Name = "LocalDust"
	root.Parent = workspace

	-- axes vus par le joueur : sa droite, le haut de l'écran, le fond du clavier
	local right = -screen.CFrame.RightVector
	local up = screen.CFrame.UpVector
	local away = Util.flat(-screen.CFrame.LookVector)
	local screenW, screenH = Util.extent(screen, right), Util.extent(screen, up)
	local keyTop = keyboard.Position + keyboard.CFrame.UpVector * (keyboard.Size.Y / 2)
	local keyW, keyD = Util.extent(keyboard, right), Util.extent(keyboard, away)
	local screenFront = screen.Position + screen.CFrame.LookVector * (screen.Size.Z / 2)

	local restoreDust = Util.hide({ model:FindFirstChild("Dust") :: BasePart, model:FindFirstChild("KeyDust") :: BasePart })
	-- l'affichage de l'écran (SurfaceGui, dessiné par-dessus) s'éteint tant que la
	-- dalle est poussiéreuse, et se rallume une fois propre
	local display = screen:FindFirstChildOfClass("SurfaceGui")
	local displayWas = display and display.Enabled
	if display then display.Enabled = false end
	local screenCells = 10 * LAYOUT[1].rows
	local function lightUp()
		if display and not display.Enabled then
			display.Enabled = true
			ctx.sound("toggle", 0.5, 1)
		end
	end

	-- monde ↔ repère du serveur
	local function toWorld(region: number, rel: Vector2): CFrame
		if region == 1 then
			local at = screenFront + right * rel.X * screenW + up * rel.Y * screenH + screen.CFrame.LookVector * 0.02
			return CFrame.fromMatrix(at, right, up)
		end
		local at = keyTop + right * rel.X * keyW + away * rel.Y * keyD + Vector3.yAxis * 0.03
		return CFrame.fromMatrix(at, right, away)
	end

	-- cellules de poussière (même ordre que le serveur)
	local cells: { Part } = {}
	for region, layout in LAYOUT do
		local cw = (if region == 1 then screenW else keyW) / 10
		local ch = (if region == 1 then screenH else keyD) / layout.rows
		for ix = 0, 9 do
			for iy = 0, layout.rows - 1 do
				local rel = Vector2.new((ix + 0.5) / 10 - 0.5, (iy + 0.5) / layout.rows - 0.5)
				local cell = Util.part(root, "Dust", Vector3.new(cw * 1.08, ch * 1.08, 0.02), toWorld(region, rel),
					DUST[(ix + iy) % 3 + 1], Enum.Material.Sand, { Transparency = 0.08 })
				table.insert(cells, cell)
			end
		end
	end

	-- point du pointeur : région 1 (dalle) ou 2 (clavier), position relative −0,5..0,5
	local function aim(screenPos: Vector2): (number?, Vector2?, Vector3?)
		local hit = Pointer.onPlane(camera, screenPos, screenFront, screen.CFrame.LookVector)
		if hit then
			local d = hit - screenFront
			local rel = Vector2.new(d:Dot(right) / screenW, d:Dot(up) / screenH)
			if math.abs(rel.X) <= 0.55 and math.abs(rel.Y) <= 0.55 then
				return 1, rel, hit
			end
		end
		hit = Pointer.onPlane(camera, screenPos, keyTop, keyboard.CFrame.UpVector)
		if hit then
			local d = hit - keyTop
			local rel = Vector2.new(d:Dot(right) / keyW, d:Dot(away) / keyD)
			if math.abs(rel.X) <= 0.6 and math.abs(rel.Y) <= 0.7 then
				return 2, rel, hit
			end
		end
		return nil, nil, nil
	end

	-- bombe d'air sec
	local duster = Instance.new("Model")
	duster.Name = "AirDuster"
	duster.Parent = root
	local can = Util.cylinder(duster, "Can", 0.55, 0.26, CFrame.identity, Color3.fromRGB(200, 40, 40), Enum.Material.SmoothPlastic)
	local band = Util.cylinder(duster, "Band", 0.16, 0.27, CFrame.identity, Color3.fromRGB(240, 240, 240), Enum.Material.SmoothPlastic)
	local straw = Util.part(duster, "Straw", Vector3.new(0.03, 0.03, 0.45), CFrame.identity, Color3.fromRGB(220, 40, 40), Enum.Material.SmoothPlastic)

	local pressed = false
	local region: number?, rel: Vector2?, hit: Vector3? = nil, nil, nil
	local stop = Pointer.listen({
		down = function(position)
			pressed = true
			region, rel, hit = aim(position)
		end,
		move = function(position)
			region, rel, hit = aim(position)
		end,
		up = function()
			pressed = false
			ctx.input(false)
		end,
	})

	local puff, lastSound = 0, 0
	local step = RunService.RenderStepped:Connect(function(dt)
		duster.Parent = if hit then root else nil
		if hit then
			local back = (camera.CFrame.Position - hit).Unit
			local nozzle = hit + back * (if pressed then 0.35 else 0.6)
			local aimFrame = CFrame.lookAt(nozzle, hit)
			straw.CFrame = aimFrame * CFrame.new(0, 0, 0.1)
			can.CFrame = aimFrame * CFrame.new(0, -0.05, 0.55) * CFrame.Angles(math.rad(90), 0, 0)
			band.CFrame = can.CFrame
		end
		if pressed and region and rel then
			local layout = LAYOUT[region]
			local clamped = Vector2.new(math.clamp(rel.X, -0.5, 0.5), math.clamp(rel.Y, -0.5, 0.5))
			ctx.sample(layout.center + Vector2.new(clamped.X * layout.size.X, clamped.Y * layout.size.Y))
			puff += dt
			if puff > 0.08 and hit then
				puff = 0
				Util.burst(hit, DUST[1], 7, 2.4, 0.32)
			end
			if os.clock() - lastSound > 0.4 then
				lastSound = os.clock()
				ctx.sound("airSpray", 0.35, 0.95 + math.random() * 0.15, 0.5)
			end
		end
	end)
	ctx.hint("Hold to blow the dust off the screen and keyboard")

	return {
		finishDelay = 1,
		sync = function(state: any)
			if typeof(state) ~= "table" then return end
			if typeof(state.amounts) == "table" then
				local dusty = 0
				for i, amount in state.amounts do
					local cell = cells[i]
					if cell then
						local was = cell.Transparency
						cell.Transparency = 0.08 + (1 - math.clamp(amount, 0, 1)) * 0.92
						if was < 0.95 and cell.Transparency >= 0.99 then
							-- cellule propre : petit nuage qui s'envole
							Util.burst(cell.Position, DUST[2], 3, 2, 0.2)
						end
					end
					if i <= screenCells and amount > 0.05 then dusty += 1 end
				end
				if dusty <= screenCells * 0.08 then lightUp() end
			end
			if typeof(state.progress) == "number" then
				ctx.progress(math.clamp(state.progress / 0.88, 0, 1))
			end
		end,
		confirm = function()
			for _, cell in cells do cell.Transparency = 1 end
			lightUp()
			ctx.progress(1)
			ctx.sound("snap", 0.5, 1.2)
		end,
		stop = function()
			stop()
			step:Disconnect()
			root:Destroy()
			restoreDust()
			if display and display.Parent then display.Enabled = displayWas == true end
		end,
	}
end

return Module
