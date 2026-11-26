--!strict
-- Mini-jeu « corbeille » en trois temps :
-- 1. tirer le sac vers le haut (il colle un peu au début, puis se libère) ;
-- 2. le nouer : deux tours de doigt ou de souris autour du col ;
-- 3. le glisser jusqu'au chariot qui arrive à côté, et le lâcher dedans.

local RunService = game:GetService("RunService")

local Pointer = require(script.Parent.Pointer)
local Util = require(script.Parent.Util)

local PULL_HEIGHT = 2.3
local STICKY = 0.4
local KNOT_TURNS = 2
local BAG = Color3.fromRGB(26, 26, 30)

local Module = {}

function Module.start(ctx: any)
	local model: Model = ctx.model
	local camera: Camera = ctx.camera
	local pivot = model:GetPivot()
	local up = Vector3.yAxis
	local out = Util.flat(pivot.LookVector)
	local right = Util.flat(pivot.RightVector)
	-- le chariot arrive du côté dégagé (à l'opposé du bureau, à droite de l'écran)
	local cartSide = -right
	local rim = model:FindFirstChild("Rim") :: BasePart?
	local top = if rim then rim.Position else pivot.Position - Vector3.new(0, 1, 0)
	local floorY = top.Y - 2.1

	local realBag = model:FindFirstChild("Bag") :: BasePart?
	local realFold = model:FindFirstChild("BagFold") :: BasePart?
	local overflow = model:FindFirstChild("Overflow")
	local hidden: { BasePart } = {}
	if realBag then table.insert(hidden, realBag) end
	if realFold then table.insert(hidden, realFold) end
	local insideBalls: { BasePart } = {}
	if overflow then
		for _, p in overflow:GetChildren() do
			if p:IsA("BasePart") and p:GetAttribute("Inside") then
				table.insert(hidden, p)
				table.insert(insideBalls, p)
			end
		end
	end
	local unhide = Util.hide(hidden)

	-- Sac local animé
	local root = Instance.new("Model")
	root.Name = "LocalTrashBag"
	root.Parent = workspace
	local bodyHeight, bodyDiameter = 2.0, 1.62
	local body0 = CFrame.new(top - up * 0.9)
	local body = Util.cylinder(root, "Body", bodyHeight, bodyDiameter, body0, BAG, Enum.Material.SmoothPlastic, { Reflectance = 0.08 })
	local fold = Util.cylinder(root, "Fold", 0.35, 1.9, CFrame.new(top - up * 0.1), BAG, Enum.Material.SmoothPlastic, { Reflectance = 0.08 })
	local bottomBall = Util.ball(root, "Bottom", bodyDiameter, body0, BAG, Enum.Material.SmoothPlastic, { Reflectance = 0.08 })
	local shoulder = Util.ball(root, "Shoulder", bodyDiameter, body0, BAG, Enum.Material.SmoothPlastic, { Reflectance = 0.08, Transparency = 1 })
	local neck = Util.cylinder(root, "Neck", 0.5, 1.3, body0, BAG, Enum.Material.SmoothPlastic, { Reflectance = 0.08, Transparency = 1 })
	local ears: { Part } = {}
	for i = 1, 2 do
		table.insert(ears, Util.part(root, "Ear", Vector3.new(0.5, 0.5, 0.1), body0, BAG, Enum.Material.SmoothPlastic, { Transparency = 1, Reflectance = 0.08 }))
	end
	type Ball = { part: Part, offset: Vector3, size: number }
	local balls: { Ball } = {}
	for _, real in insideBalls do
		local p = Util.ball(root, "Paper", real.Size.X, real.CFrame, real.Color, Enum.Material.SmoothPlastic)
		table.insert(balls, { part = p, offset = real.Position - body0.Position, size = real.Size.X })
	end

	local stage = "pull"
	local rise = 0
	local knot = 0 -- degrés cumulés
	local sack: CFrame = body0 -- origine du sac une fois noué
	local submitted = false

	local function render()
		local center = body0.Position + up * rise
		local k = math.clamp(math.abs(knot) / (360 * KNOT_TURNS), 0, 1)
		local diameter = bodyDiameter - 0.3 * k
		local height = bodyHeight - 0.25 * k
		local spin = CFrame.Angles(0, math.rad(knot), 0)
		local bodyCF = if stage == "throw" or stage == "done" then sack else CFrame.new(center)
		-- sac arrondi : cylindre + fond et épaules en boules ; une fois sorti il se tasse
		local out_ = if stage == "pull" then 0 else 1
		local bodyH = height - 0.7 * out_
		body.Size = Vector3.new(bodyH, diameter, diameter)
		body.CFrame = bodyCF * CFrame.Angles(0, 0, math.rad(90))
		bottomBall.Size = Vector3.new(diameter, diameter * 0.8, diameter)
		bottomBall.CFrame = bodyCF * CFrame.new(0, -bodyH / 2, 0)
		local sh = diameter * (1 - 0.35 * k)
		shoulder.Size = Vector3.new(sh, sh * 0.75, sh)
		shoulder.CFrame = bodyCF * CFrame.new(0, bodyH / 2, 0)
		shoulder.Transparency = if stage == "pull" then 1 else 0
		height = bodyH + diameter * 0.35
		-- bord du sac : reste sur la corbeille au début, puis suit
		if stage == "pull" then
			local foldY = math.max(0, rise - 0.5)
			fold.CFrame = CFrame.new(top - up * 0.1 + up * foldY) * CFrame.Angles(0, 0, math.rad(90))
			fold.Transparency = 0
		else
			fold.Transparency = 1
		end
		-- col qui se resserre en tournant
		local neckOn = stage ~= "pull"
		neck.Transparency = if neckOn then 0 else 1
		local neckDiameter = 1.3 - 1.05 * k
		neck.Size = Vector3.new(0.55, neckDiameter, neckDiameter)
		neck.CFrame = bodyCF * CFrame.new(0, height / 2 + 0.2, 0) * spin * CFrame.Angles(0, 0, math.rad(90))
		for i, ear in ears do
			ear.CFrame = bodyCF * CFrame.new(0, height / 2 + 0.6, 0) * spin * CFrame.Angles(0, 0, math.rad(if i == 1 then 35 else -35)) * CFrame.new(0, 0.18, 0)
		end
		-- papiers : montent avec le sac, puis s'enfoncent quand on noue
		for _, b in balls do
			local offset = b.offset * (1 - k) + Vector3.new(0, -0.6 * k, 0)
			b.part.CFrame = bodyCF * CFrame.new(offset)
			local s = b.size * (1 - k * 0.9)
			b.part.Size = Vector3.new(s, s, s)
			b.part.Transparency = if k > 0.95 or stage == "throw" or stage == "done" then 1 else 0
		end
	end

	local progress = function()
		if stage == "pull" then
			ctx.progress(0.35 * rise / PULL_HEIGHT)
		elseif stage == "knot" then
			ctx.progress(0.35 + 0.35 * math.clamp(math.abs(knot) / (360 * KNOT_TURNS), 0, 1))
		else
			ctx.progress(0.75)
		end
	end

	-- Chariot de ménage (local) qui arrive à côté de la corbeille
	local cart = Instance.new("Model")
	cart.Name = "LocalTrashCart"
	local cartBase = CFrame.lookAt(Vector3.new(top.X, floorY, top.Z), Vector3.new(top.X, floorY, top.Z) + out) + cartSide * 3.7 - out * 0.4
	local cartParts: { [Part]: CFrame } = {}
	local function cp(name: string, size: Vector3, rel: CFrame, color: Color3, material: Enum.Material, extra: { [string]: any }?)
		local p = Util.part(cart, name, size, cartBase * rel, color, material, extra)
		cartParts[p] = rel
		return p
	end
	local green = Color3.fromRGB(46, 78, 58)
	cp("Bottom", Vector3.new(2.6, 0.2, 2.2), CFrame.new(0, 0.55, 0), green, Enum.Material.SmoothPlastic)
	cp("WallL", Vector3.new(0.15, 2.4, 2.2), CFrame.new(-1.25, 1.65, 0), green, Enum.Material.SmoothPlastic)
	cp("WallR", Vector3.new(0.15, 2.4, 2.2), CFrame.new(1.25, 1.65, 0), green, Enum.Material.SmoothPlastic)
	cp("WallF", Vector3.new(2.6, 2.4, 0.15), CFrame.new(0, 1.65, -1.05), green, Enum.Material.SmoothPlastic)
	cp("WallB", Vector3.new(2.6, 2.4, 0.15), CFrame.new(0, 1.65, 1.05), green, Enum.Material.SmoothPlastic)
	cp("Inside", Vector3.new(2.3, 0.05, 1.9), CFrame.new(0, 0.7, 0), Color3.fromRGB(20, 26, 22), Enum.Material.SmoothPlastic)
	cp("Rim", Vector3.new(2.8, 0.18, 2.4), CFrame.new(0, 2.85, 0), Color3.fromRGB(232, 190, 40), Enum.Material.Metal)
	cp("Lid", Vector3.new(2.7, 0.12, 2.2), CFrame.new(0, 3.5, 1.5) * CFrame.Angles(math.rad(-70), 0, 0), Color3.fromRGB(36, 60, 44), Enum.Material.SmoothPlastic)
	cp("Handle", Vector3.new(2.4, 0.15, 0.15), CFrame.new(0, 3.3, 1.35), Color3.fromRGB(232, 190, 40), Enum.Material.Metal)
	for _, x in { -1, 1 } do
		for _, z in { -0.8, 0.8 } do
			local w = cp("Wheel", Vector3.new(0.25, 0.7, 0.7), CFrame.new(x * 1.15, 0.35, z), Color3.fromRGB(24, 24, 24), Enum.Material.Rubber)
			w.Shape = Enum.PartType.Cylinder
		end
	end
	local cartOffset = 9
	local function placeCart(offset: number, wobble: number?)
		local base = cartBase + cartSide * offset
		for p, rel in cartParts do
			p.CFrame = base * CFrame.Angles(0, 0, math.rad(wobble or 0)) * rel
		end
	end
	placeCart(cartOffset)

	local function cartOpening(): Vector3
		return (cartBase + cartSide * cartOffset).Position + up * 2.9
	end

	local function rollIn()
		cart.Parent = workspace
		ctx.sound("lever", 0.25, 0.55)
		task.spawn(function()
			Util.animate(0.8, function(a)
				cartOffset = 9 * (1 - Util.ease(a))
				placeCart(cartOffset, math.sin(a * math.pi * 3) * 2 * (1 - a))
			end)
		end)
	end

	-- Fin : le sac tombe dans le chariot
	local function dropInCart()
		stage = "done"
		local from = sack
		local target = CFrame.new(cartOpening() - up * 1.3)
		local peak = from.Position:Lerp(target.Position, 0.5) + up * 1.2
		Util.animate(0.45, function(a)
			local p1 = from.Position:Lerp(peak, a)
			local p2 = peak:Lerp(target.Position, a)
			sack = CFrame.new(p1:Lerp(p2, a)) * CFrame.Angles(0, 0, math.rad(25 * a))
			render()
		end)
		ctx.sound("bagDrop", 0.7)
		Util.burst(target.Position + up * 1.2, Color3.fromRGB(180, 170, 150), 6, 2, 0.4)
		Util.animate(0.35, function(a)
			placeCart(cartOffset, math.sin(a * math.pi * 2) * 3 * (1 - a))
		end)
		ctx.progress(1)
		task.wait(0.35)
		if not submitted then
			submitted = true
			ctx.submit("done")
		end
	end

	local dragging = false
	local lastPos = Vector2.zero
	local lastAngle = 0
	local lastSound = 0
	local flutterMark = 0

	local function neckScreen(): Vector2
		return (Util.screen(camera, (CFrame.new(body0.Position + up * rise) * CFrame.new(0, bodyHeight / 2 + 0.2, 0)).Position))
	end

	local stopListening = Pointer.listen({
		down = function(position)
			lastPos = position
			if stage == "pull" then
				local bagTop = Util.screen(camera, body0.Position + up * (rise + bodyHeight / 2))
				dragging = (position - bagTop).Magnitude < 220
			elseif stage == "knot" then
				dragging = true
				local c = neckScreen()
				lastAngle = math.deg(math.atan2(position.Y - c.Y, position.X - c.X))
			elseif stage == "throw" then
				local s = Util.screen(camera, sack.Position)
				dragging = (position - s).Magnitude < 200
				if dragging then
					ctx.sound("trashRustle", 0.25, 1.2)
				end
			end
		end,
		move = function(position)
			if not dragging then
				return
			end
			if stage == "pull" then
				local dy = lastPos.Y - position.Y
				local gain = if rise < STICKY then 0.0045 else 0.012
				rise = math.clamp(rise + dy * gain, 0, PULL_HEIGHT)
				if dy > 4 and os.clock() - lastSound > 0.45 then
					lastSound = os.clock()
					ctx.sound("trashRustle", 0.35, 0.9 + math.random() * 0.3)
				end
				render()
				progress()
				if rise >= PULL_HEIGHT then
					dragging = false
					stage = "knot"
					ctx.sound("bagFlutter", 0.45)
					ctx.hint("Noue le sac : fais deux tours autour du col (souris ou doigt).")
					render()
				end
			elseif stage == "knot" then
				local c = neckScreen()
				if (position - c).Magnitude > 25 then
					local angle = math.deg(math.atan2(position.Y - c.Y, position.X - c.X))
					local delta = (angle - lastAngle + 180) % 360 - 180
					lastAngle = angle
					knot += delta
					local mark = math.floor(math.abs(knot) / 180)
					if mark > flutterMark then
						flutterMark = mark
						ctx.sound("bagFlutter", 0.3, 0.9 + mark * 0.05)
					end
					render()
					progress()
					if math.abs(knot) >= 360 * KNOT_TURNS then
						dragging = false
						stage = "throw"
						knot = 360 * KNOT_TURNS * (if knot < 0 then -1 else 1)
						sack = CFrame.new(body0.Position + up * rise)
						ctx.sound("click", 0.5)
						for _, ear in ears do
							ear.Transparency = 0
						end
						render()
						rollIn()
						ctx.hint("Glisse le sac jusqu'au chariot et lâche-le dedans.")
					end
				end
			elseif stage == "throw" then
				local point = Pointer.onPlane(camera, position, sack.Position, camera.CFrame.LookVector)
				if point then
					local y = math.max(point.Y, floorY + 1)
					sack = CFrame.new(point.X, y, point.Z)
					render()
				end
			end
			lastPos = position
		end,
		up = function()
			if stage == "throw" and dragging then
				dragging = false
				local opening = cartOpening()
				local s = Util.screen(camera, sack.Position)
				local o = Util.screen(camera, opening)
				local horizontal = Vector3.new(sack.Position.X - opening.X, 0, sack.Position.Z - opening.Z).Magnitude
				if cartOffset < 0.5 and ((s - o).Magnitude < 130 or horizontal < 1.7) then
					task.spawn(dropInCart)
				else
					-- raté : le sac retombe au sol, on peut le reprendre
					local from = sack
					local land = CFrame.new(Vector3.new(from.Position.X, floorY + 0.9, from.Position.Z))
					task.spawn(function()
						Util.animate(0.3, function(a)
							sack = from:Lerp(land, a * a)
							render()
						end)
						ctx.sound("bagDrop", 0.35, 0.8)
					end)
				end
			else
				dragging = false
			end
		end,
	})

	-- Le sac se balance doucement tant qu'il est suspendu
	local t = 0
	local sway = RunService.RenderStepped:Connect(function(dt)
		t += dt
		if stage == "knot" then
			render()
		end
	end)

	ctx.hint("Tire le sac vers le haut pour le sortir de la corbeille.")
	render()
	progress()

	return {
		stop = function()
			stopListening()
			sway:Disconnect()
			root:Destroy()
			cart:Destroy()
			unhide()
		end,
	}
end

return Module
