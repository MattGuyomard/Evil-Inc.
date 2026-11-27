--!strict
-- Clean the Floor et Clean Suspicious Residue, sur la vraie tache (mode focus 3D
-- de Controllers.Focus, caméra vue de dessus fournie par le serveur).
-- Un balai 3D suit le pointeur sur le sol ; maintenir le clic frotte. Le balai
-- s'encrasse : on le rince en le maintenant dans le seau. Les pastilles de la
-- tache et le seau sont les pièces du serveur, qui décide de chaque cellule
-- nettoyée (CustodialRules.floor).
--
-- Repère envoyé au serveur : studs depuis le centre de la tache, (X, Z) du monde.

local RunService = game:GetService("RunService")
local Finishes = require(game:GetService("ReplicatedStorage").Shared.BroomFinishes)

local Pointer = require(script.Parent.Pointer)

local Module = {}

local BRISTLE_DIRTY = Color3.fromRGB(96, 66, 42)
local RINSE_RADIUS = 0.53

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
	local bucket: Vector2 = ctx.payload.bucket
	local residue = ctx.payload.residue == true
	local dried = ctx.payload.dried == true

	-- Balai 3D : tête, poils et manche incliné vers le joueur (bas de l'écran).
	local broom = Instance.new("Model")
	broom.Name = "ScrubBroom"
	local head = block(broom, "Head", Vector3.new(1.5, 0.22, 0.4), finish.head, Enum.Material.Wood)
	local bristles = block(broom, "Bristles", Vector3.new(1.4, 0.25, 0.34), finish.bristles, Enum.Material.Fabric)
	local handle = block(broom, "Handle", Vector3.new(0.14, 0.14, 4.2), finish.handle, Enum.Material.Wood)
	broom.Parent = workspace

	local wear = if typeof(ctx.payload.wear) == "number" then ctx.payload.wear else 0
	local baseHint = if residue then "Suspicious residue: scrub hard, it fights back!"
		elseif dried then "Dried coffee: scrub over it several times" else "Hold and drag to scrub the stain"
	local function paintWear()
		bristles.Color = finish.bristles:Lerp(BRISTLE_DIRTY, math.clamp(wear, 0, 1))
		ctx.hint(if wear >= 1 then "Broom too dirty! Hold it in the bucket to rinse it" else baseHint)
	end
	paintWear()

	local pressed = false
	local position = Vector2.new(0, 1.5) -- repère de la tache
	local last = position
	local lastSound, lastSplash = 0, 0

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
			if pressed and (p - bucket).Magnitude >= RINSE_RADIUS and (p - last).Magnitude > 0.04
				and os.clock() - lastSound > 0.3 then
				lastSound = os.clock()
				ctx.sound("wipe", 0.3, 0.9 + math.random() * 0.3, 0.45)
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
			if (position - bucket).Magnitude < RINSE_RADIUS and os.clock() - lastSplash > 0.3 then
				lastSplash = os.clock()
				ctx.sound("splash", 0.25, 1.2 + math.random() * 0.2, 0.4)
			end
		end
	end)

	local total = #(ctx.payload.cells or {})
	return {
		finishDelay = 0.9,
		sync = function(state: any)
			if typeof(state) ~= "table" then return end
			if typeof(state.strength) == "table" and total > 0 then
				local clean = 0
				for _, value in state.strength do
					if value <= 0 then clean += 1 end
				end
				ctx.progress(clean / total)
			end
			if typeof(state.wear) == "number" then
				wear = state.wear
				paintWear()
			end
			if state.rinsed then
				wear = 0
				paintWear()
				ctx.hint("Broom rinsed, keep going!")
				ctx.sound("splash", 0.6, 1)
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
