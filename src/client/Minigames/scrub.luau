--!strict
-- Clean the Floor et Clean Suspicious Residue, sur la vraie tache (mode focus 3D
-- de Controllers.Focus, caméra vue de dessus fournie par le serveur).
-- Un balai 3D suit le pointeur sur le sol ; maintenir le clic frotte. Le balai
-- reste propre (plus de rinçage). Les pastilles de la tache sont les pièces du
-- serveur, qui décide de chaque cellule nettoyée (CustodialRules.floor).
--
-- Repère envoyé au serveur : studs depuis le centre de la tache, (X, Z) du monde.

local RunService = game:GetService("RunService")
local Finishes = require(game:GetService("ReplicatedStorage").Shared.BroomFinishes)

local Pointer = require(script.Parent.Pointer)
local Util = require(script.Parent.Util)

local Module = {}


local function block(parent: Instance, name: string, size: Vector3, color: Color3, material: Enum.Material?): Part
	local p = Instance.new("Part")
	p.Name = name
	p.Size = size
	p.Color = color
	p.Material = material or Enum.Material.SmoothPlastic
	p.Anchored = true
	p.CanCollide = false
	p.CanQuery = false
	p.CanTouch = false
	p.CastShadow = false
	p.Parent = parent
	return p
end

function Module.start(ctx: any)
	local finish = Finishes.byId[ctx.payload.finishId] or Finishes.default
	local model: Model = ctx.model
	local center = model:GetPivot().Position
	local residue = ctx.payload.residue == true
	local dried = ctx.payload.dried == true

	-- Balai 3D : tête, poils et manche incliné vers le joueur (bas de l'écran).
	local broom = Instance.new("Model")
	broom.Name = "ScrubBroom"
	local head = block(broom, "Head", Vector3.new(1.5, 0.22, 0.4), finish.head, Enum.Material.Wood)
	local bristles = block(broom, "Bristles", Vector3.new(1.4, 0.25, 0.34), finish.bristles, Enum.Material.Fabric)
	local handle = block(broom, "Handle", Vector3.new(0.14, 0.14, 4.2), finish.handle, Enum.Material.Wood)
	broom.Parent = workspace

	ctx.hint(if residue then "Suspicious residue: scrub hard, it fights back!"
		elseif dried then "Dried coffee: scrub over it several times" else "Hold and drag to scrub the stain")

	local pressed = false
	local position = Vector2.new(0, 1.5) -- repère de la tache
	local last = position
	local lastSound = 0
	local lastFoam = 0
	-- mousse (café) ou bave verte (résidu) qui gicle sous les poils
	local foamColor = if residue then Color3.fromRGB(150, 240, 90) elseif dried then Color3.fromRGB(200, 170, 140)
		else Color3.fromRGB(240, 236, 226)

	local function place()
		local world = center + Vector3.new(position.X, 0, position.Y)
		local lift = if pressed then 0.14 else 0.45
		local sway = math.clamp((position.X - last.X) * 25, -12, 12)
		local base = CFrame.new(world + Vector3.yAxis * lift) * CFrame.Angles(0, math.rad(sway), 0)
		bristles.CFrame = base
		head.CFrame = base * CFrame.new(0, 0.22, 0)
		-- manche : part de la tête vers le bas de l'écran (+Z) en montant
		handle.CFrame = base * CFrame.new(0, 0.3, 0) * CFrame.Angles(math.rad(-35), 0, 0) * CFrame.new(0, 0, 2.1)
	end
	place()

	local function floorPoint(screen: Vector2): Vector2?
		local hit = Pointer.onPlane(ctx.camera, screen, center, Vector3.yAxis)
		if not hit then return nil end
		local p = Vector2.new(hit.X - center.X, hit.Z - center.Z)
		-- le balai reste dans la zone de la tache et du seau
		return Vector2.new(math.clamp(p.X, -4.5, 4.5), math.clamp(p.Y, -4.5, 4.5))
	end

	local stop = Pointer.listen({
		down = function(screen)
			local p = floorPoint(screen)
			if not p then return end
			pressed = true
			last, position = p, p
			place()
		end,
		move = function(screen)
			local p = floorPoint(screen)
			if not p then return end
			last, position = position, p
			place()
			if pressed and (p - last).Magnitude > 0.04 and os.clock() - lastSound > 0.3 then
				lastSound = os.clock()
				ctx.sound("wipe", 0.3, 0.9 + math.random() * 0.3, 0.45)
			end
			if pressed and (p - last).Magnitude > 0.03 and os.clock() - lastFoam > 0.12 then
				lastFoam = os.clock()
				Util.burst(center + Vector3.new(position.X, 0.15, position.Y), foamColor, 3, 1.6, 0.22)
			end
		end,
		up = function()
			pressed = false
			place()
			ctx.input(false)
		end,
	})

	local step = RunService.RenderStepped:Connect(function()
		-- position envoyée à chaque image tant que le clic est maintenu (le rinçage
		-- demande de rester 0,4 s dans le seau)
		if pressed then
			ctx.sample(position)
		end
	end)

	local cells = ctx.payload.cells or {}
	local total = #cells
	local cleaned: { [number]: boolean } = {}
	local lastShine = 0
	return {
		finishDelay = 0.9,
		sync = function(state: any)
			if typeof(state) ~= "table" then return end
			if typeof(state.strength) == "table" and total > 0 then
				local clean = 0
				local fresh: { Vector3 } = {}
				for i, value in state.strength do
					if value <= 0 then
						clean += 1
						if not cleaned[i] then
							cleaned[i] = true
							local cell = cells[i]
							if typeof(cell) == "table" and typeof(cell.point) == "Vector2" then
								table.insert(fresh, center + Vector3.new(cell.point.X, 0.1, cell.point.Y))
							end
						end
					end
				end
				ctx.progress(clean / total)
				-- des cellules viennent de briller : étincelles et note qui monte avec la propreté
				if #fresh > 0 and os.clock() - lastShine > 0.12 then
					lastShine = os.clock()
					local sum = Vector3.zero
					for _, at in fresh do
						sum += at
					end
					Util.sparkle(sum / #fresh, Color3.fromRGB(255, 250, 220), math.min(4 + #fresh * 2, 18), 0.35)
					ctx.sound("snap", 0.18, 1.1 + (clean / total) * 0.7)
				end
			end
		end,
		confirm = function()
			ctx.progress(1)
		end,
		stop = function()
			stop()
			step:Disconnect()
			broom:Destroy()
		end,
	}
end

return Module
