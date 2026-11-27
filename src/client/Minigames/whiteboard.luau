--!strict
-- Erase the Plan, sur le vrai tableau blanc de la salle de réunion (mode focus 3D
-- de Controllers.Focus). Le « plan de domination » au feutre est recopié en
-- cellules sur une SurfaceGui locale ; une brosse 3D suit le pointeur sur le
-- tableau et maintenir le clic efface. Même découpage que le serveur
-- (SurfaceWipe.Board), rejoué localement pour un affichage immédiat ; le
-- serveur valide (GestureRules.whiteboard).
--
-- Repère envoyé au serveur : studs depuis le centre du tableau, X vers la droite
-- du joueur, Y vers le haut (iy = 0 en bas). Le joueur regarde la face avant :
-- sa droite est le −X de la surface.

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local TweenService = game:GetService("TweenService")

local SurfaceWipe = require(ReplicatedStorage.Shared.SurfaceWipe)
local Pointer = require(script.Parent.Pointer)

local Module = {}

local function block(parent: Instance, name: string, size: Vector3, color: Color3, material: Enum.Material): Part
	local p = Instance.new("Part")
	p.Name = name
	p.Size = size
	p.Color = color
	p.Material = material
	p.Anchored = true
	p.CanCollide = false
	p.CanQuery = false
	p.CanTouch = false
	p.CastShadow = false
	p.Parent = parent
	return p
end

function Module.start(ctx: any)
	local size: Vector2 = ctx.payload.size
	local surface: CFrame = ctx.payload.surface
	local ink: SurfaceGui? = ctx.payload.ink
	local layout = SurfaceWipe.Board
	local camera: Camera = ctx.camera

	-- Copie locale du texte, découpée en cellules effaçables, à la place de l'original.
	local copy: SurfaceGui? = nil
	local cells: { [number]: TextLabel } = {}
	local source = ink and ink:FindFirstChildOfClass("TextLabel")
	if ink and source then
		local gui = ink:Clone()
		gui.Name = "PlanErasable"
		for _, child in gui:GetChildren() do
			child:Destroy()
		end
		for ix = 0, layout.columns - 1 do
			for iy = 0, layout.rows - 1 do
				local top = layout.rows - iy - 1
				local cell = Instance.new("Frame")
				cell.BackgroundTransparency = 1
				cell.ClipsDescendants = true
				cell.Position = UDim2.fromScale(ix / layout.columns, top / layout.rows)
				cell.Size = UDim2.new(1 / layout.columns, 1, 1 / layout.rows, 1)
				cell.Parent = gui
				-- calque pleine taille décalé : chaque cellule montre sa part du texte
				local canvas = Instance.new("Frame")
				canvas.BackgroundTransparency = 1
				canvas.Position = UDim2.fromScale(-ix, -top)
				canvas.Size = UDim2.fromScale(layout.columns, layout.rows)
				canvas.Parent = cell
				local text = source:Clone()
				text.Parent = canvas
				cells[ix * layout.rows + iy + 1] = text
			end
		end
		gui.Enabled = true
		gui.Parent = ink.Parent
		ink.Enabled = false
		copy = gui
	end

	-- Brosse effaceuse : feutre gris et poignée bleue, à plat contre le tableau.
	local brush = Instance.new("Model")
	brush.Name = "PlanEraser"
	local felt = block(brush, "Felt", Vector3.new(layout.halfWidth * 2, layout.halfHeight * 2, 0.18),
		Color3.fromRGB(70, 70, 76), Enum.Material.Fabric)
	local handle = block(brush, "Handle", Vector3.new(layout.halfWidth * 1.8, layout.halfHeight * 1.5, 0.35),
		Color3.fromRGB(40, 90, 180), Enum.Material.SmoothPlastic)
	brush.Parent = workspace
	local function placeBrush(point: Vector3?, pressed: boolean)
		if not point then
			felt.Transparency, handle.Transparency = 1, 1
			return
		end
		felt.Transparency, handle.Transparency = 0, 0
		local wobble = if pressed then math.rad(math.sin(os.clock() * 20) * 3) else 0
		local base = CFrame.new(point) * (surface - surface.Position) * CFrame.Angles(0, 0, wobble)
		local lift = if pressed then 0.1 else 0.35
		felt.CFrame = base * CFrame.new(0, 0, -lift)
		handle.CFrame = base * CFrame.new(0, 0, -lift - 0.26)
	end
	placeBrush(nil, false)

	local wipe = SurfaceWipe.new(size.X, size.Y, layout)
	local confirmed = false
	local pressed = false
	local lastSound, lastTime = 0, os.clock()

	-- Point du tableau sous le pointeur (repère du serveur), ou nil hors du tableau.
	local function boardPoint(screen: Vector2): (Vector2?, Vector3?)
		local hit = Pointer.onPlane(camera, screen, surface.Position, surface.LookVector)
		if not hit then return nil, nil end
		local relative = surface:PointToObjectSpace(hit)
		local p = Vector2.new(-relative.X, relative.Y)
		if math.abs(p.X) > size.X / 2 or math.abs(p.Y) > size.Y / 2 then
			return nil, nil -- hors du tableau : brosse masquée
		end
		return p, hit
	end

	local function erase(p: Vector2)
		ctx.input(p)
		local now = os.clock()
		local _, coverage, changed = wipe(p, math.max(now - lastTime, 1 / 60))
		lastTime = now
		for _, index in changed or {} do
			local text = cells[index]
			if text then
				TweenService:Create(text, TweenInfo.new(0.12), { TextTransparency = 1, TextStrokeTransparency = 1 }):Play()
			end
		end
		if coverage then
			ctx.progress(math.clamp(coverage / layout.goal, 0, 1))
		end
		if now - lastSound > 0.3 then
			lastSound = now
			ctx.sound("marker", 0.3, 1.3 + math.random() * 0.2, 0.4)
		end
	end

	local stop = Pointer.listen({
		down = function(screen)
			pressed = true
			lastTime = os.clock()
			local p, hit = boardPoint(screen)
			placeBrush(hit, true)
			if p then erase(p) end
		end,
		move = function(screen)
			local p, hit = boardPoint(screen)
			placeBrush(hit, pressed)
			if pressed then
				if p then
					erase(p)
				else
					-- sorti du tableau : le prochain passage repart d'un nouveau trait
					ctx.input(false)
					wipe(false, 0)
				end
			end
		end,
		up = function()
			pressed = false
			ctx.input(false)
			wipe(false, 0)
		end,
	})

	ctx.hint("Hold and drag the eraser across the board")
	ctx.progress(0)

	return {
		finishDelay = 1,
		confirm = function()
			confirmed = true
			for _, text in cells do
				text.TextTransparency = 1
			end
			ctx.sound("snap", 0.4, 1.1)
		end,
		stop = function()
			stop()
			brush:Destroy()
			if copy then copy:Destroy() end
			-- l'original reprend l'état du serveur : effacé si la tâche est validée,
			-- sinon toujours au tableau
			if ink and ink.Parent then
				ink.Enabled = not confirmed
			end
		end,
	}
end

return Module
