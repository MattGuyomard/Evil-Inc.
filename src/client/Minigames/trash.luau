--!strict
-- Empty the Trash, sur la vraie corbeille (mode focus 3D de Controllers.Focus,
-- caméra et plan de travail fournis par le serveur).
-- * Corbeille (vue de trois quarts) : 1) pousser les déchets qui débordent dans le
--   sac, 2) rapprocher les deux oreilles du sac, 3) tirer le nœud vers le haut.
-- * Installation (vue de dessus) : étirer les quatre coins du sac propre jusqu'aux
--   repères jaunes du bord.
-- Le serveur rejoue chaque geste (CustodialRules.trash) : le client envoie les
-- points dans le repère `payload.frame` (X, Y locaux du plan), anime et attend
-- sa confirmation.

local Pointer = require(script.Parent.Pointer)
local Util = require(script.Parent.Util)

local Module = {}

local BAG = Color3.fromRGB(34, 34, 38)
local YELLOW = Color3.fromRGB(240, 196, 60)
local GRAB = 0.42 -- rayon de prise du serveur

type Item = { start: Vector2, target: Vector2, radius: number }
type Piece = { parts: { BasePart }, offsets: { CFrame }, item: Item, index: number, pos: Vector2, done: boolean, pending: boolean }

function Module.start(ctx: any)
	local frame: CFrame = ctx.payload.frame
	local install = ctx.payload.install == true
	local model: Model = ctx.model
	local camera: Camera = ctx.camera
	local root = Instance.new("Model")
	root.Name = "LocalTrash"
	root.Parent = workspace

	local function world(p: Vector2, depth: number?): CFrame
		return frame * CFrame.new(p.X, p.Y, depth or -0.13)
	end
	local function planePoint(screen: Vector2): Vector2?
		local hit = Pointer.onPlane(camera, screen, frame.Position, frame.LookVector)
		if not hit then return nil end
		local relative = frame:PointToObjectSpace(hit)
		local p = Vector2.new(relative.X, relative.Y)
		return if p.Magnitude <= 3.9 then p else p.Unit * 3.9
	end

	-- Morceaux déplaçables (pièces locales ou papiers du serveur déplacés localement).
	local pieces: { Piece } = {}
	local moved: { [BasePart]: CFrame } = {} -- pièces du serveur : pose d'origine
	local function place(piece: Piece)
		for i, part in piece.parts do
			part.CFrame = world(piece.pos) * piece.offsets[i]
		end
	end
	local function clear()
		for _, piece in pieces do
			for _, part in piece.parts do
				if not moved[part] then part:Destroy() end
			end
		end
		table.clear(pieces)
	end

	-- Repères de cible (anneaux jaunes) : visibles pendant l'étape en cours.
	local markers = Instance.new("Folder")
	markers.Name = "Targets"
	markers.Parent = root
	local function marker(p: Vector2, radius: number)
		local ring = Util.cylinder(markers, "Target", 0.02, radius * 2, world(p, -0.02) * CFrame.Angles(math.rad(90), 0, 0),
			YELLOW, Enum.Material.Neon, { Transparency = 0.55 })
		return ring
	end

	local phase = 1
	local HINTS = { "Push the overflowing trash into the bag", "Bring the bag's two handles together", "Pull the knot up!" }
	local overflow = model:FindFirstChild("TrashOverflow")
	local function setPhase(index: number)
		clear()
		markers:ClearAllChildren()
		phase = index
		local items: { Item }
		if install then
			items = ctx.payload.corners
			ctx.hint("Stretch each corner of the bag to the yellow marks")
		else
			items = if index == 1 then ctx.payload.papers elseif index == 2 then ctx.payload.handles else ctx.payload.lift
			ctx.hint(HINTS[index] or "")
		end
		for i, item in items do
			local parts, offsets = {}, {}
			if not install and index == 1 and overflow then
				-- papier du serveur le plus proche de son point de départ
				local best, distance = nil, math.huge
				for _, child in overflow:GetChildren() do
					if child:IsA("BasePart") and not moved[child] then
						local d = (child.Position - world(item.start).Position).Magnitude
						if d < distance then best, distance = child, d end
					end
				end
				if best then
					moved[best] = best.CFrame
					table.insert(parts, best)
					table.insert(offsets, world(item.start):ToObjectSpace(best.CFrame))
				end
			end
			if #parts == 0 then
				local cf = world(item.start)
				if install then
					table.insert(parts, Util.part(root, "Corner", Vector3.new(0.22, 0.22, 0.06), cf, YELLOW, Enum.Material.SmoothPlastic))
				elseif index == 1 then
					table.insert(parts, Util.ball(root, "Paper", 0.3, cf, Color3.fromRGB(236, 232, 220), Enum.Material.SmoothPlastic))
				elseif index == 2 then
					-- oreille du sac et poignée jaune bien visible sur la corbeille sombre
					table.insert(parts, Util.part(root, "Handle", Vector3.new(0.22, 0.3, 0.08), cf, Color3.fromRGB(70, 70, 78), Enum.Material.Plastic))
					table.insert(parts, Util.part(root, "Grip", Vector3.new(0.18, 0.1, 0.1), cf, YELLOW, Enum.Material.SmoothPlastic))
					table.insert(offsets, CFrame.identity) -- oreille
					table.insert(offsets, CFrame.new(0, 0.1, -0.03)) -- poignée
				else
					table.insert(parts, Util.ball(root, "Knot", 0.36, cf, BAG, Enum.Material.Plastic))
				end
				while #offsets < #parts do
					table.insert(offsets, CFrame.identity)
				end
			end
			marker(item.target, math.min(item.radius, 0.36))
			local piece: Piece = { parts = parts, offsets = offsets, item = item, index = i, pos = item.start, done = false, pending = false }
			place(piece)
			table.insert(pieces, piece)
		end
	end

	-- installation : sac propre tendu entre les coins
	local sheet: BasePart? = nil
	if install then
		sheet = Util.part(root, "CleanBag", Vector3.new(0.6, 0.6, 0.02), world(Vector2.zero, -0.01), BAG, Enum.Material.Plastic,
			{ Transparency = 0.15 })
	end
	-- sac en place : on le soulève à l'étape du nœud
	local bags: { BasePart } = {}
	for _, name in { "Bag", "BagFold" } do
		local bag = model:FindFirstChild(name)
		if bag and bag:IsA("BasePart") then
			table.insert(bags, bag)
			moved[bag] = bag.CFrame
		end
	end

	local function render()
		for _, piece in pieces do
			place(piece)
		end
		if sheet then
			local extent = 0.29
			for _, piece in pieces do
				extent = math.max(extent, math.min(math.abs(piece.pos.X), math.abs(piece.pos.Y)))
			end
			sheet.Size = Vector3.new(extent * 2, extent * 2, 0.02)
		end
		if not install and phase == 3 and pieces[1] then
			local lift = math.max(0, pieces[1].pos.Y - pieces[1].item.start.Y)
			for _, bag in bags do
				bag.CFrame = (moved[bag] :: CFrame) + frame.UpVector * lift * 0.6
			end
		end
	end

	local held: Piece? = nil
	local pressed = false
	local function settle(piece: Piece)
		local goal = if piece.done or piece.pending then piece.item.target else piece.item.start
		local from = piece.pos
		task.spawn(function()
			Util.animate(0.15, function(a)
				piece.pos = from:Lerp(goal, Util.ease(a))
				render()
			end)
		end)
	end

	local stop = Pointer.listen({
		down = function(screen)
			local p = planePoint(screen)
			if not p then return end
			pressed = true
			held = nil
			local best = GRAB
			for _, piece in pieces do
				local d = (p - piece.item.start).Magnitude
				if not piece.done and not piece.pending and d < best then
					held, best = piece, d
				end
			end
			if held then ctx.sound("snap", 0.3, 1.1) end
			ctx.input({ action = "down", point = p })
		end,
		move = function(screen)
			if not pressed then return end
			local p = planePoint(screen)
			if not p then return end
			if held then
				held.pos = p
				render()
			end
			ctx.input({ action = "move", point = p })
		end,
		up = function(screen)
			if not pressed then return end
			pressed = false
			local p = planePoint(screen) or (if held then held.pos else Vector2.zero)
			local piece = held
			held = nil
			if piece then
				-- en attente du serveur : posé sur la cible s'il est assez près
				piece.pending = (p - piece.item.target).Magnitude <= piece.item.radius
				settle(piece)
			end
			ctx.input({ action = "up", point = p })
		end,
	})
	-- cadrage plus serré que la caméra du serveur (corbeille et nœud tiré vers le haut)
	if ctx.reframe then
		if install then
			ctx.reframe(CFrame.lookAt(frame.Position + Vector3.yAxis * 3.2, frame.Position, frame.UpVector))
		else
			local center = frame.Position + Vector3.yAxis * 1.1
			ctx.reframe(CFrame.lookAt(center + frame.LookVector * 3.8 + Vector3.yAxis * 1.1, center))
		end
	end
	setPhase(1)
	local confirmed = false

	return {
		finishDelay = 0.9,
		sync = function(state: any)
			if typeof(state) ~= "table" then return end
			if typeof(state.progress) == "number" then
				ctx.progress(state.progress)
			end
			if not install and typeof(state.phase) == "number" and state.phase ~= phase then
				ctx.sound(if phase == 1 then "trashRustle" else "knot", 0.6, 1, 0.7)
				setPhase(state.phase)
				return
			end
			if typeof(state.done) == "table" then
				for _, piece in pieces do
					local ok = state.done[piece.index] == true
					if ok and not piece.done then
						piece.done, piece.pending = true, false
						if not install and phase == 1 then
							for _, part in piece.parts do part.LocalTransparencyModifier = 1 end
						end
						ctx.sound("snap", 0.4, 1.2)
						settle(piece)
					elseif not ok and piece.pending and held ~= piece and state.selected == 0 then
						piece.pending = false
						settle(piece)
					end
				end
			end
		end,
		confirm = function()
			confirmed = true
			ctx.progress(1)
			ctx.sound(if install then "snap" else "bagFlutter", 0.6, 1.2, 0.8)
			if not install then
				for _, bag in bags do
					Util.tween(bag, 0.35, { CFrame = (moved[bag] :: CFrame) + frame.UpVector * 2.5 }, Enum.EasingStyle.Back, Enum.EasingDirection.In)
				end
			end
		end,
		stop = function()
			stop()
			clear()
			root:Destroy()
			-- pièces du serveur : pose et visibilité d'origine (le serveur les remplace s'il a validé)
			for part, cf in moved do
				if part.Parent then
					part.LocalTransparencyModifier = 0
					if not confirmed then part.CFrame = cf end
				end
			end
		end,
	}
end

return Module
