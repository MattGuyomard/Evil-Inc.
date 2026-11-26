--!strict
-- Mini-jeu « cadre » : un niveau à bulle en laiton est posé sur le cadre.
-- On fait pivoter le cadre (glisser à gauche/droite, flèches ◀ ▶ ou ← →)
-- jusqu'à ce que la bulle soit entre les repères, puis on relâche.

local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")

local Pointer = require(script.Parent.Pointer)

local TOLERANCE = 1.5
local DRAG_DEGREES_PER_PIXEL = 0.05
local KEY_SPEED = 9

local Module = {}

local function part(parent: Instance, name: string, size: Vector3, cf: CFrame, color: Color3, material: Enum.Material, extra: { [string]: any }?): Part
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
				local world = descendant.CFrame:PointToWorldSpace(size * corner)
				local relative = frame:PointToObjectSpace(world)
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
	local straight = received * CFrame.Angles(0, 0, -math.rad(tilt))
	local initial = math.max(math.abs(tilt), 1)
	local halfWidth, top = extents(model, received)

	-- Niveau à bulle, fixé sur le haut du cadre (il tourne avec lui).
	local level = Instance.new("Model")
	level.Name = "SpiritLevel"
	local length = math.clamp(halfWidth * 1.1, 2, 5)
	local mount = received * CFrame.new(0, top + 0.22, -0.25) -- posé sur le cadre, incliné avec lui
	local brass = Color3.fromHex("B08A4E")
	part(level, "Bar", Vector3.new(length, 0.4, 0.5), mount, brass, Enum.Material.Metal)
	local vialLength = length * 0.45
	part(level, "Vial", Vector3.new(vialLength, 0.24, 0.12), mount * CFrame.new(0, 0, -0.26), Color3.fromHex("B6E3A0"), Enum.Material.SmoothPlastic, { Transparency = 0.15 })
	for _, x in { -0.18, 0.18 } do
		part(level, "Mark", Vector3.new(0.03, 0.28, 0.13), mount * CFrame.new(x, 0, -0.27), Color3.fromHex("1E1A18"), Enum.Material.SmoothPlastic)
	end
	local bubble = part(level, "Bubble", Vector3.new(0.2, 0.2, 0.2), mount * CFrame.new(0, 0, -0.3), Color3.new(1, 1, 1), Enum.Material.SmoothPlastic, { Shape = Enum.PartType.Ball })
	level.Parent = model

	local function render()
		local pose = straight * CFrame.Angles(0, 0, math.rad(tilt))
		model:PivotTo(pose)
		-- La bulle monte vers le côté le plus haut du niveau.
		-- Tilt positif = sens horaire à l'écran : le côté gauche monte, la bulle aussi.
		local offset = math.clamp(tilt / 12, -1, 1) * (vialLength / 2 - 0.12)
		bubble.CFrame = pose * CFrame.new(0, top + 0.22, -0.25) * CFrame.new(offset, 0, -0.3)
		ctx.progress(1 - math.abs(tilt) / initial)
	end

	local dragging = false
	local lastX = 0
	local releasedAt = 0
	local submitted = false
	local function trySubmit()
		if not submitted and math.abs(tilt) <= TOLERANCE then
			submitted = true
			ctx.submit(tilt)
		end
	end

	local stopListening = Pointer.listen({
		down = function(position)
			dragging = true
			lastX = position.X
		end,
		move = function(position)
			if dragging then
				tilt = math.clamp(tilt + (position.X - lastX) * DRAG_DEGREES_PER_PIXEL, -25, 25)
				lastX = position.X
				render()
			end
		end,
		up = function()
			dragging = false
			releasedAt = os.clock()
		end,
	})

	-- Boutons tactiles ◀ ▶ et flèches du clavier.
	local direction = 0
	local buttons = {}
	for index, label in { "◀", "▶" } do
		local button = Instance.new("TextButton")
		button.Name = if index == 1 then "TurnLeft" else "TurnRight"
		button.Text = label
		button.Font = Enum.Font.GothamBold
		button.TextSize = 26
		button.TextColor3 = Color3.fromHex("F3EBD9")
		button.BackgroundColor3 = Color3.fromHex("1E1A18")
		button.BackgroundTransparency = 0.15
		button.AnchorPoint = Vector2.new(0.5, 0.5)
		button.Size = UDim2.fromOffset(64, 64)
		button.Position = UDim2.fromScale(if index == 1 then 0.08 else 0.92, 0.5)
		Instance.new("UICorner").Parent = button
		local sign = if index == 1 then 1 else -1
		button.MouseButton1Down:Connect(function() direction = sign end)
		button.MouseButton1Up:Connect(function() direction = 0; releasedAt = os.clock() end)
		button.MouseLeave:Connect(function() if direction == sign then direction = 0 end end)
		button.Parent = ctx.gui
		table.insert(buttons, button)
	end

	local step = RunService.RenderStepped:Connect(function(dt)
		local keys = 0
		if UserInputService:IsKeyDown(Enum.KeyCode.Left) then keys += 1 end
		if UserInputService:IsKeyDown(Enum.KeyCode.Right) then keys -= 1 end
		local turning = direction + keys
		if turning ~= 0 then
			tilt = math.clamp(tilt - turning * KEY_SPEED * dt, -25, 25)
			releasedAt = os.clock()
			render()
		elseif not dragging and os.clock() - releasedAt > 0.25 then
			trySubmit()
		end
	end)

	ctx.hint("Glisse à gauche ou à droite (ou ◀ ▶) pour centrer la bulle entre les repères.")
	render()

	return {
		stop = function()
			stopListening()
			step:Disconnect()
			level:Destroy()
			for _, button in buttons do
				button:Destroy()
			end
			if not submitted and model.Parent then
				model:PivotTo(received)
			end
		end,
	}
end

return Module
