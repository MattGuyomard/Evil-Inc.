--!strict
-- Straighten a Crooked Frame, sur le vrai cadre (mode focus 3D de Controllers.Focus) :
-- la caméra se place face au cadre, un niveau à bulle en laiton est posé dessus.
-- Glisser à gauche/droite (souris ou doigt), ← → ou les boutons ◀ ▶ font pivoter
-- le cadre (rotation locale) ; relâcher quand la bulle est entre les repères.
-- Le serveur vérifie l'angle (± 1,5°) puis redresse le cadre pour tous.

local RunService = game:GetService("RunService")
local TweenService = game:GetService("TweenService")
local UserInputService = game:GetService("UserInputService")

local Pointer = require(script.Parent.Pointer)
local Kit = require(script.Parent.Parent:WaitForChild("UI"):WaitForChild("Kit")) :: any

local TOLERANCE = 1.5
local DRAG_DEGREES_PER_PIXEL = 0.05
local KEY_SPEED = 9
local LIMIT = 25

local Module = {}

local function part(parent: Instance, name: string, size: Vector3, cf: CFrame, color: Color3, material: Enum.Material,
	extra: { [string]: any }?): Part
	local p = Instance.new("Part")
	p.Name = name
	p.Size = size
	p.CFrame = cf
	p.Color = color
	p.Material = material
	p.Anchored = true
	p.CanCollide = false
	p.CanQuery = false
	p.CanTouch = false
	p.CastShadow = false
	if extra then
		for key, value in extra do
			(p :: any)[key] = value
		end
	end
	p.Parent = parent
	return p
end

-- Demi-largeur et haut du cadre dans l'espace du pivot.
local function extents(model: Model, frame: CFrame): (number, number)
	local halfWidth, top = 0, 0
	for _, descendant in model:GetDescendants() do
		if descendant:IsA("BasePart") then
			local size = descendant.Size / 2
			for _, corner in { Vector3.new(1, 1, 1), Vector3.new(-1, 1, 1), Vector3.new(1, -1, 1), Vector3.new(1, 1, -1),
				Vector3.new(-1, -1, 1), Vector3.new(-1, 1, -1), Vector3.new(1, -1, -1), Vector3.new(-1, -1, -1) } do
				local relative = frame:PointToObjectSpace(descendant.CFrame:PointToWorldSpace(size * corner))
				halfWidth = math.max(halfWidth, math.abs(relative.X))
				top = math.max(top, relative.Y)
			end
		end
	end
	return halfWidth, top
end

function Module.start(ctx: any)
	local model: Model = ctx.model
	local received = model:GetPivot()
	local tilt = if typeof(ctx.payload.angle) == "number" then ctx.payload.angle else 0
	-- le cadre reçu est incliné de `tilt` autour de son axe Z (vers la pièce)
	local straight = received * CFrame.Angles(0, 0, -math.rad(tilt))
	local initial = math.max(math.abs(tilt), 1)
	local halfWidth, top = extents(model, received)

	-- Niveau à bulle posé sur le haut du cadre (il tourne avec lui), côté pièce.
	local level = Instance.new("Model")
	level.Name = "SpiritLevel"
	local length = math.clamp(halfWidth * 1.1, 2, 5)
	local mountOffset = CFrame.new(0, top + 0.22, -0.25)
	local brass = Color3.fromHex("B08A4E")
	local bar = part(level, "Bar", Vector3.new(length, 0.4, 0.5), received * mountOffset, brass, Enum.Material.Metal)
	local vialLength = length * 0.45
	local vial = part(level, "Vial", Vector3.new(vialLength, 0.24, 0.12), received * mountOffset * CFrame.new(0, 0, -0.26),
		Color3.fromHex("B6E3A0"), Enum.Material.SmoothPlastic, { Transparency = 0.15 })
	local marks = {}
	for _, x in { -0.18, 0.18 } do
		table.insert(marks, { x = x, part = part(level, "Mark", Vector3.new(0.03, 0.28, 0.13),
			received * mountOffset * CFrame.new(x, 0, -0.27), Color3.fromHex("1E1A18"), Enum.Material.SmoothPlastic) })
	end
	local bubble = part(level, "Bubble", Vector3.new(0.2, 0.2, 0.2), received * mountOffset * CFrame.new(0, 0, -0.3),
		Color3.new(1, 1, 1), Enum.Material.SmoothPlastic, { Shape = Enum.PartType.Ball })
	level.Parent = workspace

	local lastTick = math.floor(tilt / 2)
	local function render()
		local pose = straight * CFrame.Angles(0, 0, math.rad(tilt))
		model:PivotTo(pose)
		local mount = pose * mountOffset
		bar.CFrame = mount
		vial.CFrame = mount * CFrame.new(0, 0, -0.26)
		for _, mark in marks do
			mark.part.CFrame = mount * CFrame.new(mark.x, 0, -0.27)
		end
		-- La bulle monte vers le côté le plus haut du niveau (tilt > 0 : sens
		-- horaire à l'écran, le côté gauche monte).
		local offset = math.clamp(tilt / 12, -1, 1) * (vialLength / 2 - 0.12)
		bubble.CFrame = mount * CFrame.new(offset, 0, -0.3)
		vial.Color = if math.abs(tilt) <= TOLERANCE then Color3.fromRGB(120, 230, 110) else Color3.fromHex("B6E3A0")
		ctx.progress(math.clamp(1 - math.abs(tilt) / initial, 0, 1))
		local mark = math.floor(tilt / 2)
		if mark ~= lastTick then
			lastTick = mark
			ctx.sound("clockTick", 0.3, 1.4)
		end
	end

	local dragging = false
	local lastX = 0
	local releasedAt = 0
	local submitted = false
	local function trySubmit()
		if not submitted and math.abs(tilt) <= TOLERANCE then
			submitted = true
			ctx.submit(tilt)
			-- si le serveur refuse (geste trop rapide), on peut réessayer
			task.delay(1, function() submitted = false end)
		end
	end

	local stopListening = Pointer.listen({
		down = function(position)
			dragging = true
			lastX = position.X
			ctx.sound("snap", 0.3, 0.8)
		end,
		move = function(position)
			if dragging and not submitted then
				tilt = math.clamp(tilt + (position.X - lastX) * DRAG_DEGREES_PER_PIXEL, -LIMIT, LIMIT)
				lastX = position.X
				render()
			end
		end,
		up = function()
			if dragging then
				dragging = false
				releasedAt = os.clock()
			end
		end,
	})

	-- Boutons ◀ ▶ (tactile et souris) et flèches du clavier.
	local direction = 0
	local buttons: { GuiObject } = {}
	for index, glyph in { "◀", "▶" } do
		local sign = if index == 1 then -1 else 1
		local button = Kit.button(ctx.gui, {
			name = if index == 1 then "TurnLeft" else "TurnRight", color = Color3.fromRGB(70, 66, 60), text = glyph, textSize = 30,
			size = UDim2.fromOffset(80, 80), anchor = Vector2.new(0.5, 0.5),
			position = UDim2.fromScale(if index == 1 then 0.12 else 0.88, 0.45), sound = "silent",
		})
		button.MouseButton1Down:Connect(function() direction = sign end)
		button.MouseButton1Up:Connect(function()
			direction = 0
			releasedAt = os.clock()
		end)
		button.MouseLeave:Connect(function()
			if direction == sign then
				direction = 0
				releasedAt = os.clock()
			end
		end)
		table.insert(buttons, button)
	end

	local step = RunService.RenderStepped:Connect(function(dt)
		if submitted then return end
		local keys = 0
		if UserInputService:IsKeyDown(Enum.KeyCode.Left) then keys -= 1 end
		if UserInputService:IsKeyDown(Enum.KeyCode.Right) then keys += 1 end
		local turning = direction + keys
		if turning ~= 0 then
			tilt = math.clamp(tilt + turning * KEY_SPEED * dt, -LIMIT, LIMIT)
			releasedAt = os.clock()
			render()
		elseif not dragging and releasedAt > 0 and os.clock() - releasedAt > 0.25 then
			releasedAt = 0
			trySubmit()
		end
	end)

	ctx.hint("Drag left or right (or ◀ ▶) until the bubble sits between the marks")
	render()

	return {
		finishDelay = 0.9,
		confirm = function()
			tilt = 0
			render()
			ctx.sound("knot", 0.5, 1.2)
			TweenService:Create(vial, TweenInfo.new(0.25), { Color = Color3.fromRGB(120, 230, 110) }):Play()
		end,
		stop = function()
			stopListening()
			step:Disconnect()
			level:Destroy()
			for _, button in buttons do
				button:Destroy()
			end
			-- abandon : le cadre reprend la position du serveur
			if model.Parent and model:GetAttribute("Tilt") ~= 0 then
				model:PivotTo(received)
			end
		end,
	}
end

return Module
