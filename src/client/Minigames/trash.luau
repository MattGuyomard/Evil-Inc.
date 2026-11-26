--!strict
-- Empty the Trash, en panneau 2D façon Among Us.
-- * Corbeille (vue de trois quarts) : 1) pousser les déchets qui débordent dans le
--   sac, 2) rapprocher les deux oreilles du sac (il se resserre), 3) tirer le nœud
--   vers le haut pour sortir le sac.
-- * Installation (vue de dessus) : étirer les quatre coins du sac propre jusqu'aux
--   encoches vertes du bord.
-- Le serveur rejoue chaque geste (CustodialRules.trash) : le client envoie les
-- points dans le même repère que lui, anime et attend sa confirmation.

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local TweenService = game:GetService("TweenService")

local Pointer = require(script.Parent.Pointer)
local TaskPanel = require(script.Parent.Parent:WaitForChild("UI"):WaitForChild("TaskPanel")) :: any
local _ = ReplicatedStorage

local Module = {}
Module.mode = "panel"

type Item = { start: Vector2, target: Vector2, radius: number }
type Piece = { frame: GuiObject, item: Item, index: number, done: boolean, pending: boolean, pos: Vector2 }

local OUTLINE = Color3.fromRGB(18, 17, 22)
local BAG = Color3.fromRGB(38, 38, 44)
local BAG_HI = Color3.fromRGB(70, 70, 80)
local METAL = Color3.fromRGB(122, 128, 136)
local METAL_DARK = Color3.fromRGB(84, 88, 96)
local GREEN = Color3.fromRGB(96, 214, 120)
local PAPERS = { Color3.fromRGB(246, 240, 222), Color3.fromRGB(236, 230, 205), Color3.fromRGB(214, 228, 240), Color3.fromRGB(250, 226, 150) }

local W, H = 560, 560

local function scene(ctx: any): (any, string)
	local caption = if typeof(ctx.payload.caption) == "string" then ctx.payload.caption else "Trash Bin"
	return TaskPanel.open({ width = W, height = H, caption = caption, screen = Color3.fromRGB(58, 38, 34) }), caption
end

-- Boule de papier froissé (cercle + plis) ou canette d'Evil Cola.
local function wasteFrame(parent: GuiObject, index: number): GuiObject
	local holder = Instance.new("Frame")
	holder.Name = "Waste"
	holder.BackgroundTransparency = 1
	holder.AnchorPoint = Vector2.new(0.5, 0.5)
	holder.Size = UDim2.fromOffset(64, 64)
	holder.ZIndex = 20
	holder.Parent = parent
	if index % 3 == 0 then
		local can = TaskPanel.box(holder, { pos = Vector2.new(32, 32), size = Vector2.new(30, 50), color = Color3.fromRGB(200, 40, 40), stroke = 3, radius = 7, rotation = 70, z = 21 })
		TaskPanel.box(can, { pos = Vector2.new(15, 25), size = Vector2.new(30, 12), color = Color3.fromRGB(245, 235, 220), z = 22 })
		TaskPanel.box(can, { pos = Vector2.new(15, 4), size = Vector2.new(22, 6), color = Color3.fromRGB(190, 190, 196), stroke = 2, radius = 3, z = 22 })
	else
		local d = 46 + (index * 7) % 14
		local ball = TaskPanel.circle(holder, Vector2.new(32, 32), d, PAPERS[index % #PAPERS + 1], 3, 21)
		for k = 1, 3 do
			local a = Vector2.new(d * 0.2 + k * 6, d * 0.3 + (k % 2) * 10)
			local b = a + Vector2.new(10 + k * 2, (if k % 2 == 0 then -8 else 9))
			TaskPanel.line(ball, a, b, 2, Color3.fromRGB(150, 140, 120), 0, 22)
		end
	end
	return holder
end

----------------------------------------------------------------------------
-- Corbeille pleine : déchets, oreilles, nœud
----------------------------------------------------------------------------
local function startPack(ctx: any)
	local panel = scene(ctx)
	local content: GuiObject = panel.content
	panel.onClose(ctx.close)
	local S, O = 125, Vector2.new(W / 2, 410)
	local function toPx(p: Vector2): Vector2 return Vector2.new(O.X + p.X * S, O.Y - p.Y * S) end
	local function toItem(px: Vector2): Vector2 return Vector2.new((px.X - O.X) / S, (O.Y - px.Y) / S) end

	-- Décor : mur boisé, plinthe, moquette, ombre
	local wall = TaskPanel.box(content, { pos = Vector2.new(W / 2, 170), size = Vector2.new(W, 340), color = Color3.fromRGB(92, 56, 40), z = 1 })
	TaskPanel.gradient(wall, Color3.fromRGB(110, 68, 48), Color3.fromRGB(72, 44, 32))
	for x = 40, W, 80 do
		TaskPanel.box(content, { pos = Vector2.new(x, 170), size = Vector2.new(3, 340), color = Color3.fromRGB(60, 36, 26), z = 1 })
	end
	TaskPanel.box(content, { pos = Vector2.new(W / 2, 345), size = Vector2.new(W + 10, 14), color = Color3.fromRGB(44, 28, 22), stroke = 3, z = 1 })
	local carpet = TaskPanel.box(content, { pos = Vector2.new(W / 2, 455), size = Vector2.new(W, 220), color = Color3.fromRGB(128, 42, 56), z = 1 })
	TaskPanel.gradient(carpet, Color3.fromRGB(110, 34, 48), Color3.fromRGB(146, 50, 64))
	for i = 0, 30 do
		TaskPanel.box(content, { pos = Vector2.new((i * 97) % W, 370 + (i * 53) % 180), size = Vector2.new(6, 6), color = Color3.fromRGB(160, 64, 76), radius = -1, z = 1 })
	end
	TaskPanel.box(content, { pos = Vector2.new(W / 2, 548), size = Vector2.new(300, 40), color = Color3.new(0, 0, 0), transparency = 0.6, radius = -1, z = 2 })

	-- Corbeille : corps grillagé (devant), bord ovale
	local body = TaskPanel.box(content, { pos = Vector2.new(W / 2, 482), size = Vector2.new(296, 158), color = METAL, stroke = 4, radius = 18, z = 8 })
	TaskPanel.gradient(body, Color3.fromRGB(140, 146, 154), Color3.fromRGB(92, 96, 104), 0)
	for k = -4, 4 do
		local slat = TaskPanel.box(body, { pos = Vector2.new(148 + k * 31, 79), size = Vector2.new(5, 140), color = METAL_DARK, radius = 2, z = 9 })
		slat.Active = false
	end
	TaskPanel.box(body, { pos = Vector2.new(148, 42), size = Vector2.new(286, 6), color = METAL_DARK, z = 9 })
	TaskPanel.box(body, { pos = Vector2.new(148, 112), size = Vector2.new(286, 6), color = METAL_DARK, z = 9 })
	TaskPanel.box(body, { pos = Vector2.new(44, 79), size = Vector2.new(10, 128), color = Color3.fromRGB(200, 206, 214), transparency = 0.5, radius = 4, z = 9 })
	-- ouverture : sac noir visible à l'intérieur
	local mouth = TaskPanel.box(content, { pos = Vector2.new(W / 2, 405), size = Vector2.new(300, 90), color = BAG, stroke = 0, radius = -1, z = 4 })
	local rim = TaskPanel.box(content, { pos = Vector2.new(W / 2, 405), size = Vector2.new(314, 98), color = Color3.new(), transparency = 1, radius = -1, z = 10 })
	local rimStroke = TaskPanel.stroke(rim, 9, METAL_DARK)
	local rimOutline = TaskPanel.box(content, { pos = Vector2.new(W / 2, 405), size = Vector2.new(332, 116), color = Color3.new(), transparency = 1, stroke = 3, radius = -1, z = 10 })
	rimOutline.Active = false
	local _ = rimStroke
	-- tas de déchets déjà dans le sac (décor, s'enfonce quand on ferme le sac)
	local pile: { GuiObject } = {}
	for k = 1, 9 do
		local x = W / 2 - 110 + (k * 37) % 220
		local y = 392 + (k * 13) % 26
		local piece = if k % 4 == 0
			then TaskPanel.box(content, { pos = Vector2.new(x, y), size = Vector2.new(34, 24), color = Color3.fromRGB(200, 170, 110), stroke = 3, radius = 4, rotation = k * 17, z = 6 })
			else TaskPanel.circle(content, Vector2.new(x, y), 30 + (k % 3) * 6, PAPERS[k % #PAPERS + 1], 3, 6)
		table.insert(pile, piece)
	end
	-- bord du sac rabattu sur le bord de la corbeille
	local folds: { GuiObject } = {}
	for _, side in { -1, 1 } do
		table.insert(folds, TaskPanel.box(content, { pos = Vector2.new(W / 2 + side * 140, 436), size = Vector2.new(34, 44), color = BAG, stroke = 3, radius = 8, rotation = side * -12, z = 11 }))
	end

	-- Oreilles et nœud (phases 2 et 3), sac complet (phase 3)
	local leftEdge, rightEdge = Vector2.new(W / 2 - 146, 400), Vector2.new(W / 2 + 146, 400)
	local gatherL = TaskPanel.line(content, leftEdge, toPx(Vector2.new(-0.65, 0.52)), 26, BAG, 3, 12)
	local gatherR = TaskPanel.line(content, rightEdge, toPx(Vector2.new(0.65, 0.52)), 26, BAG, 3, 12)
	gatherL.Visible, gatherR.Visible = false, false
	local sack = TaskPanel.box(content, { pos = Vector2.new(W / 2, 470), size = Vector2.new(270, 230), color = BAG, stroke = 4, radius = 90, z = 5 })
	local shine = TaskPanel.box(sack, { pos = Vector2.new(70, 70), size = Vector2.new(26, 70), color = BAG_HI, radius = -1, rotation = 20, z = 6 })
	shine.Active = false
	sack.Visible = false

	local hint = TaskPanel.text(content, "", Vector2.new(W / 2, 30), Vector2.new(W - 40, 36), 26, Color3.new(1, 1, 1), 50)
	local ghost = TaskPanel.box(content, { pos = Vector2.zero, size = Vector2.new(70, 70), color = Color3.new(1, 1, 1), transparency = 0.85, radius = -1, z = 15 })
	TaskPanel.stroke(ghost, 3, Color3.fromRGB(255, 255, 255))
	ghost.Visible = false

	local phase = 0
	local pieces: { Piece } = {}
	local held: Piece? = nil
	local pressed = false
	local lastSound = 0

	local function placePiece(piece: Piece)
		piece.frame.Position = UDim2.fromOffset(piece.pos.X, piece.pos.Y)
	end
	local function gather()
		if phase == 2 then
			local a, b = pieces[1], pieces[2]
			if a and b then
				TaskPanel.setLine(gatherL, leftEdge, a.pos, 26)
				TaskPanel.setLine(gatherR, rightEdge, b.pos, 26)
			end
		elseif phase == 3 then
			local knot = pieces[1]
			if knot then
				sack.Position = UDim2.fromOffset(knot.pos.X, knot.pos.Y + 118)
				local lifted = math.clamp((toPx(knot.item.start).Y - knot.pos.Y) / 240, 0, 1)
				mouth.BackgroundColor3 = BAG:Lerp(Color3.fromRGB(26, 22, 22), lifted)
			end
		end
	end

	local HINTS = { "Push the trash into the bag", "Bring the bag's two handles together", "Pull the knot up!" }
	local function setPhase(index: number)
		for _, piece in pieces do
			piece.frame:Destroy()
		end
		table.clear(pieces)
		held = nil
		phase = index
		hint.Text = HINTS[index] or ""
		local items: { Item } = if index == 1 then ctx.payload.papers elseif index == 2 then ctx.payload.handles else ctx.payload.lift
		gatherL.Visible = index == 2
		gatherR.Visible = index == 2
		for _, f in folds do
			f.Visible = index == 1
		end
		sack.Visible = index == 3
		mouth.Visible = index ~= 3
		for _, piece in pile do
			piece.Visible = index == 1
		end
		for i, item in items do
			local frame: GuiObject
			if index == 1 then
				frame = wasteFrame(content, i)
			elseif index == 2 then
				frame = TaskPanel.box(content, { pos = Vector2.zero, size = Vector2.new(46, 54), color = BAG, stroke = 4, radius = 14, rotation = (if i == 1 then -20 else 20), z = 20 })
				TaskPanel.box(frame, { pos = Vector2.new(23, 14), size = Vector2.new(18, 10), color = Color3.fromRGB(240, 196, 60), stroke = 2, radius = 4, z = 21 })
			else
				frame = TaskPanel.circle(content, Vector2.zero, 58, BAG, 4, 20)
				TaskPanel.box(frame, { pos = Vector2.new(29, -6), size = Vector2.new(20, 26), color = BAG, stroke = 3, radius = 8, rotation = -25, z = 19 })
				TaskPanel.box(frame, { pos = Vector2.new(42, -2), size = Vector2.new(18, 22), color = BAG, stroke = 3, radius = 8, rotation = 30, z = 19 })
				TaskPanel.box(frame, { pos = Vector2.new(29, 29), size = Vector2.new(30, 12), color = Color3.fromRGB(240, 196, 60), stroke = 2, radius = 6, z = 21 })
			end
			local piece: Piece = { frame = frame, item = item, index = i, done = false, pending = false, pos = toPx(item.start) }
			placePiece(piece)
			table.insert(pieces, piece)
		end
		gather()
	end
	setPhase(1)

	local function pointerItem(screen: Vector2): (Vector2, Vector2)
		local px = panel.toLocal(screen)
		return px, toItem(px)
	end

	local function settle(piece: Piece)
		-- retour animé (au départ si refusé, à la cible si confirmé)
		local goal = if piece.done or piece.pending then toPx(piece.item.target) else toPx(piece.item.start)
		local from = piece.pos
		task.spawn(function()
			local t0 = os.clock()
			while os.clock() - t0 < 0.15 do
				local a = (os.clock() - t0) / 0.15
				piece.pos = from:Lerp(goal, 1 - (1 - a) ^ 3)
				placePiece(piece)
				gather()
				RunService.RenderStepped:Wait()
			end
			piece.pos = goal
			placePiece(piece)
			gather()
		end)
	end

	local stop = Pointer.listen({
		down = function(screen)
			local px, p = pointerItem(screen)
			pressed = true
			held = nil
			local best = 0.42
			for _, piece in pieces do
				local d = (p - piece.item.start).Magnitude
				if not piece.done and not piece.pending and d < best then
					held, best = piece, d
				end
			end
			if held then
				local h = held
				h.frame.ZIndex = 40
				TweenService:Create(h.frame, TweenInfo.new(0.08), { Size = UDim2.fromOffset(h.frame.Size.X.Offset * 1.12, h.frame.Size.Y.Offset * 1.12) }):Play()
				ghost.Visible = true
				ghost.Position = UDim2.fromOffset(toPx(h.item.target).X, toPx(h.item.target).Y)
				ghost.Size = UDim2.fromOffset(h.item.radius * 2 * S, h.item.radius * 2 * S)
				if phase == 1 then
					ctx.sound("paperGrab", 0.5, 1 + math.random() * 0.2, 0.35)
				else
					ctx.sound("bagFlutter", 0.4, 1.1, 0.5)
				end
				h.pos = px
				placePiece(h)
				gather()
			end
			ctx.input({ action = "down", point = p })
		end,
		move = function(screen)
			if not pressed then
				return
			end
			local px, p = pointerItem(screen)
			local h = held
			if h then
				if phase == 3 then
					-- le nœud monte verticalement, avec un peu de résistance
					local start = toPx(h.item.start)
					px = Vector2.new(start.X + (px.X - start.X) * 0.2, math.min(start.Y, px.Y))
				end
				h.pos = px
				placePiece(h)
				gather()
				if os.clock() - lastSound > 0.35 and phase > 1 then
					lastSound = os.clock()
					ctx.sound(if phase == 2 then "plasticStretch" else "trashRustle", 0.35, 0.9 + math.random() * 0.3, 0.45)
				end
			end
			ctx.input({ action = "move", point = p })
		end,
		up = function(screen)
			if not pressed then
				return
			end
			pressed = false
			local _, p = pointerItem(screen)
			ghost.Visible = false
			local h = held
			held = nil
			if h then
				h.frame.ZIndex = 20
				TweenService:Create(h.frame, TweenInfo.new(0.08), { Size = UDim2.fromOffset(h.frame.Size.X.Offset / 1.12, h.frame.Size.Y.Offset / 1.12) }):Play()
				local close = (p - h.item.target).Magnitude <= h.item.radius
				h.pending = close
				settle(h)
				if close then
					if phase == 1 then
						ctx.sound("trashRustle", 0.5, 1.15, 0.5)
						TweenService:Create(h.frame, TweenInfo.new(0.18), { Size = UDim2.fromOffset(10, 10) }):Play()
					elseif phase == 2 then
						ctx.sound("plasticStretch", 0.4, 1.2, 0.35)
					end
				end
			end
			ctx.input({ action = "up", point = p })
		end,
	})

	return {
		finishDelay = 1.1,
		sync = function(state: any)
			if typeof(state) ~= "table" then
				return
			end
			if typeof(state.phase) == "number" and state.phase ~= phase then
				-- étape franchie : petit effet puis nouveau décor
				if phase == 1 then
					ctx.sound("trashRustle", 0.6, 0.9, 0.7)
				elseif phase == 2 then
					ctx.sound("knot", 0.7, 1)
					panel.shake(4)
				end
				panel.flash(Color3.fromRGB(255, 255, 255))
				setPhase(state.phase)
				return
			end
			if typeof(state.done) == "table" then
				for _, piece in pieces do
					local confirmed = state.done[piece.index] == true
					if confirmed and not piece.done then
						piece.done = true
						piece.pending = false
						if phase == 1 then
							piece.frame.Visible = false
						end
						ctx.sound("snap", 0.35, 1.2)
					elseif not confirmed and piece.pending and held ~= piece and state.selected == 0 then
						-- refusé par le serveur : retour au départ
						piece.pending = false
						settle(piece)
					end
				end
			end
		end,
		confirm = function(stage: boolean?)
			hint.Text = ""
			-- le sac quitte la corbeille, noué
			local knot = pieces[1]
			if knot then
				TweenService:Create(knot.frame, TweenInfo.new(0.35, Enum.EasingStyle.Back, Enum.EasingDirection.In), { Position = UDim2.fromOffset(knot.pos.X, -200) }):Play()
				TweenService:Create(sack, TweenInfo.new(0.35, Enum.EasingStyle.Back, Enum.EasingDirection.In), { Position = UDim2.fromOffset(knot.pos.X, -80) }):Play()
			end
			ctx.sound("bagFlutter", 0.6, 1, 0.8)
			task.wait(0.25)
			panel.stamp(if stage then "BAG READY!" else "DONE!", nil, if stage then "stageDone" else "taskDone")
		end,
		stop = function()
			stop()
			panel.close()
		end,
	}
end

----------------------------------------------------------------------------
-- Installation du sac propre (vue de dessus)
----------------------------------------------------------------------------
local function startInstall(ctx: any)
	local panel = scene(ctx)
	local content: GuiObject = panel.content
	panel.onClose(ctx.close)
	local S, O = 300, Vector2.new(W / 2, H / 2 + 10)
	local function toPx(p: Vector2): Vector2 return Vector2.new(O.X + p.X * S, O.Y - p.Y * S) end
	local function toItem(px: Vector2): Vector2 return Vector2.new((px.X - O.X) / S, (O.Y - px.Y) / S) end

	local floor = TaskPanel.box(content, { pos = Vector2.new(W / 2, H / 2), size = Vector2.new(W, H), color = Color3.fromRGB(128, 42, 56), z = 1 })
	TaskPanel.gradient(floor, Color3.fromRGB(140, 48, 62), Color3.fromRGB(104, 32, 46), 45)
	-- corbeille vue de dessus : bord épais, fond sombre
	local rimSize = 0.63 * 2 * S + 70
	local rim = TaskPanel.box(content, { pos = O, size = Vector2.new(rimSize, rimSize), color = METAL, stroke = 4, radius = 70, z = 2 })
	TaskPanel.gradient(rim, Color3.fromRGB(150, 156, 164), Color3.fromRGB(96, 100, 108), 45)
	local inside = TaskPanel.box(content, { pos = O, size = Vector2.new(rimSize - 56, rimSize - 56), color = Color3.fromRGB(30, 30, 36), stroke = 4, radius = 50, z = 3 })
	TaskPanel.gradient(inside, Color3.fromRGB(20, 20, 26), Color3.fromRGB(46, 46, 54), 45)
	for k = -3, 3 do
		local slat = TaskPanel.box(inside, { pos = Vector2.new((rimSize - 56) / 2 + k * 46, (rimSize - 56) / 2), size = Vector2.new(4, rimSize - 90), color = Color3.fromRGB(56, 58, 66), z = 4 })
		slat.Active = false
	end
	local corners: { Item } = ctx.payload.corners
	local notches: { GuiObject } = {}
	for i, item in corners do
		local notch = TaskPanel.box(content, { pos = toPx(item.target), size = Vector2.new(44, 44), color = GREEN, stroke = 3, radius = 10, z = 6, transparency = 0.15 })
		TaskPanel.box(notch, { pos = Vector2.new(22, 22), size = Vector2.new(16, 16), color = Color3.fromRGB(40, 120, 60), radius = -1, z = 7 })
		notches[i] = notch
	end
	-- sac : voile clair + bords élastiques entre les coins
	local veil = TaskPanel.box(content, { pos = O, size = Vector2.new(10, 10), color = Color3.fromRGB(222, 218, 204), transparency = 0.15, stroke = 0, radius = 14, z = 8 })
	local band = TaskPanel.box(veil, { pos = Vector2.new(5, 5), size = Vector2.new(10, 10), color = Color3.fromRGB(70, 160, 70), transparency = 0.2, z = 9 })
	band.AnchorPoint = Vector2.new(0.5, 0.5)
	local edges: { Frame } = {}
	for i = 1, 4 do
		edges[i] = TaskPanel.line(content, O, O, 10, Color3.fromRGB(196, 190, 172), 3, 10)
	end
	local pieces: { Piece } = {}
	for i, item in corners do
		local frame = TaskPanel.box(content, { pos = toPx(item.start), size = Vector2.new(40, 40), color = Color3.fromRGB(236, 232, 218), stroke = 4, radius = 10, rotation = 45, z = 20 })
		TaskPanel.box(frame, { pos = Vector2.new(20, 20), size = Vector2.new(14, 14), color = Color3.fromRGB(70, 160, 70), radius = -1, z = 21 })
		table.insert(pieces, { frame = frame, item = item, index = i, done = false, pending = false, pos = toPx(item.start) })
	end
	-- ordre des coins autour du sac (haut-gauche, haut-droit, bas-droit, bas-gauche)
	local order: { number } = {}
	for i, item in corners do
		table.insert(order, i)
		local _ = item
	end
	table.sort(order, function(a, b)
		local pa, pb = corners[a].start, corners[b].start
		return math.atan2(pa.Y, pa.X) > math.atan2(pb.Y, pb.X)
	end)
	local function render()
		local minP, maxP = Vector2.new(math.huge, math.huge), Vector2.new(-math.huge, -math.huge)
		for _, piece in pieces do
			piece.frame.Position = UDim2.fromOffset(piece.pos.X, piece.pos.Y)
			minP = Vector2.new(math.min(minP.X, piece.pos.X), math.min(minP.Y, piece.pos.Y))
			maxP = Vector2.new(math.max(maxP.X, piece.pos.X), math.max(maxP.Y, piece.pos.Y))
		end
		for k = 1, #order do
			local a = pieces[order[k]].pos
			local b = pieces[order[k % #order + 1]].pos
			TaskPanel.setLine(edges[k], a, b, 10)
		end
		local size = maxP - minP
		veil.Position = UDim2.fromOffset((minP.X + maxP.X) / 2, (minP.Y + maxP.Y) / 2)
		veil.Size = UDim2.fromOffset(size.X, size.Y)
		band.Position = UDim2.fromOffset(size.X / 2, size.Y * 0.78)
		band.Size = UDim2.fromOffset(size.X * 0.9, 10)
	end
	render()
	local hint = TaskPanel.text(content, "Stretch each corner of the bag to its notch", Vector2.new(W / 2, 30), Vector2.new(W - 40, 36), 26, Color3.new(1, 1, 1), 50)

	local held: Piece? = nil
	local pressed = false
	local lastSound = 0
	local function settle(piece: Piece)
		local goal = if piece.done or piece.pending then toPx(piece.item.target) else toPx(piece.item.start)
		local from = piece.pos
		task.spawn(function()
			local t0 = os.clock()
			while os.clock() - t0 < 0.15 do
				local a = (os.clock() - t0) / 0.15
				piece.pos = from:Lerp(goal, 1 - (1 - a) ^ 3)
				render()
				RunService.RenderStepped:Wait()
			end
			piece.pos = goal
			render()
		end)
	end
	local stop = Pointer.listen({
		down = function(screen)
			local px = panel.toLocal(screen)
			local p = toItem(px)
			pressed = true
			held = nil
			local best = 0.42
			for _, piece in pieces do
				local d = (p - piece.item.start).Magnitude
				if not piece.done and not piece.pending and d < best then
					held, best = piece, d
				end
			end
			if held then
				held.pos = px
				render()
				ctx.sound("plasticStretch", 0.4, 1.1, 0.4)
			end
			ctx.input({ action = "down", point = p })
		end,
		move = function(screen)
			if not pressed then
				return
			end
			local px = panel.toLocal(screen)
			local h = held
			if h then
				h.pos = px
				render()
				if os.clock() - lastSound > 0.4 then
					lastSound = os.clock()
					ctx.sound("plasticStretch", 0.3, 0.9 + math.random() * 0.3, 0.4)
				end
			end
			ctx.input({ action = "move", point = toItem(px) })
		end,
		up = function(screen)
			if not pressed then
				return
			end
			pressed = false
			local p = toItem(panel.toLocal(screen))
			local h = held
			held = nil
			if h then
				h.pending = (p - h.item.target).Magnitude <= h.item.radius
				settle(h)
			end
			ctx.input({ action = "up", point = p })
		end,
	})
	return {
		finishDelay = 1.2,
		sync = function(state: any)
			if typeof(state) ~= "table" or typeof(state.done) ~= "table" then
				return
			end
			for _, piece in pieces do
				local confirmed = state.done[piece.index] == true
				if confirmed and not piece.done then
					piece.done, piece.pending = true, false
					local notch = notches[piece.index]
					notch.BackgroundColor3 = Color3.fromRGB(240, 196, 60)
					ctx.sound("snap", 0.55, 1.1)
					panel.shake(2)
				elseif not confirmed and piece.pending and held ~= piece and state.selected == 0 then
					piece.pending = false
					settle(piece)
				end
			end
		end,
		confirm = function()
			hint.Text = ""
			for _, piece in pieces do
				piece.done = true
			end
			render()
			ctx.sound("snap", 0.6, 1.3)
			panel.flash(Color3.fromRGB(180, 255, 190))
			panel.stamp("DONE!", nil, "taskDone")
		end,
		stop = function()
			stop()
			panel.close()
		end,
	}
end

function Module.start(ctx: any)
	if ctx.payload.install == true then
		return startInstall(ctx)
	end
	return startPack(ctx)
end

return Module
