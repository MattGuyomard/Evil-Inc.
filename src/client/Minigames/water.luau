--!strict
-- Water the Plants, en panneau 2D (pot vu de dessus) façon Among Us.
-- Sept zones de terre : sèche (claire) → bien arrosée (sombre, coche verte) →
-- détrempée (flaque bleue, à éponger). Outils : arrosoir (maintenir pour verser)
-- et éponge. Jauge de l'eau restante dans l'arrosoir. Validation serveur
-- (CustodialRules.water).

local RunService = game:GetService("RunService")
local TweenService = game:GetService("TweenService")

local Pointer = require(script.Parent.Pointer)
local TaskPanel = require(script.Parent.Parent:WaitForChild("UI"):WaitForChild("TaskPanel")) :: any

local Module = {}
Module.mode = "panel"

local W, H = 560, 560
local R = 205
local C = Vector2.new(250, 300)
local DRY = Color3.fromRGB(184, 144, 100)
local GOOD = Color3.fromRGB(70, 44, 30)
local WET = Color3.fromRGB(58, 84, 108)
local LEAF = Color3.fromRGB(86, 160, 70)
local LEAF_DRY = Color3.fromRGB(176, 158, 80)

function Module.start(ctx: any)
	local caption = TaskPanel.zoneName(ctx.model) or "Plant"
	local panel = TaskPanel.open({ width = W, height = H, caption = caption, screen = Color3.fromRGB(46, 50, 58) })
	panel.onClose(ctx.close)
	local content = panel.content
	local function toItem(px: Vector2): Vector2 return (px - C) / R end
	local function toPx(p: Vector2): Vector2 return C + p * R end

	-- sol de la pièce, pot
	local floor = TaskPanel.box(content, { pos = Vector2.new(W / 2, H / 2), size = Vector2.new(W, H), color = Color3.fromRGB(120, 40, 54), z = 1 })
	TaskPanel.gradient(floor, Color3.fromRGB(132, 46, 60), Color3.fromRGB(100, 32, 46), 45)
	-- feuilles autour (fanées au départ)
	local leaves: { Frame } = {}
	for i = 1, 10 do
		local angle = i * math.pi * 2 / 10 + 0.3
		local dir = Vector2.new(math.cos(angle), math.sin(angle))
		local leaf = TaskPanel.box(content, { pos = C + dir * (R + 40), size = Vector2.new(48, 120), color = LEAF_DRY, stroke = 3, radius = -1,
			rotation = math.deg(angle) + 90, z = 2 })
		TaskPanel.box(leaf, { pos = Vector2.new(24, 60), size = Vector2.new(4, 100), color = Color3.fromRGB(120, 110, 60), z = 3 })
		table.insert(leaves, leaf)
	end
	TaskPanel.circle(content, C, R * 2 + 46, Color3.fromRGB(226, 220, 206), 4, 4)
	TaskPanel.circle(content, C, R * 2 + 16, Color3.fromRGB(196, 188, 172), 3, 5)
	local soil = TaskPanel.circle(content, C, R * 2, DRY, 3, 6)
	local _ = soil

	-- zones de terre
	type Zone = { patch: Frame, check: Frame, shine: Frame, moisture: number, target: number }
	local zones: { Zone } = {}
	for i, zone in ctx.payload.zones do
		local p = toPx(zone.point)
		local patch = TaskPanel.box(content, { pos = p, size = Vector2.new(150, 150), color = DRY, radius = -1, z = 7 })
		local shine = TaskPanel.box(patch, { pos = Vector2.new(50, 50), size = Vector2.new(40, 18), color = Color3.fromRGB(170, 210, 240), transparency = 1, radius = -1, rotation = -25, z = 9 })
		local check = TaskPanel.circle(content, p + Vector2.new(0, 0), 40, Color3.fromRGB(96, 214, 120), 3, 12)
		check.Visible = false
		TaskPanel.box(check, { pos = Vector2.new(14, 22), size = Vector2.new(14, 6), color = Color3.new(1, 1, 1), rotation = 45, z = 13 })
		TaskPanel.box(check, { pos = Vector2.new(24, 18), size = Vector2.new(22, 6), color = Color3.new(1, 1, 1), rotation = -50, z = 13 })
		zones[i] = { patch = patch, check = check, shine = shine, moisture = zone.moisture, target = zone.target }
	end
	local function paint()
		for _, zone in zones do
			local m, t = zone.moisture, zone.target
			local color
			if m < t then
				color = DRY:Lerp(GOOD, math.clamp(m / t, 0, 1) * 0.75)
			elseif m <= t + 0.18 then
				color = GOOD
			else
				color = GOOD:Lerp(WET, math.clamp((m - t - 0.18) / 0.25, 0, 1))
			end
			zone.patch.BackgroundColor3 = color
			zone.shine.BackgroundTransparency = if m > t + 0.18 then 0.2 else 1
			local good = m >= t and m <= t + 0.18
			if good ~= zone.check.Visible then
				zone.check.Visible = good
				if good then
					ctx.sound("snap", 0.4, 1.2)
				end
			end
		end
	end
	paint()

	-- jauge d'eau de l'arrosoir
	local capacity = if typeof(ctx.payload.capacity) == "number" then ctx.payload.capacity else 6
	local remaining = if typeof(ctx.payload.water) == "number" then ctx.payload.water else capacity
	TaskPanel.box(content, { pos = Vector2.new(W - 40, 250), size = Vector2.new(34, 300), color = Color3.fromRGB(30, 32, 38), stroke = 3, radius = 10, z = 20 })
	local fill = TaskPanel.box(content, { pos = Vector2.new(W - 40, 398), anchor = Vector2.new(0.5, 1), size = Vector2.new(26, 292), color = Color3.fromRGB(90, 170, 230), radius = 8, z = 21 })
	TaskPanel.text(content, "EAU", Vector2.new(W - 40, 420), Vector2.new(60, 24), 20, nil, 22)
	local function paintWater()
		fill.Size = UDim2.fromOffset(26, math.max(0, 292 * remaining / capacity))
	end
	paintWater()

	-- outils
	local tool = "pour"
	local buttons: { [string]: TextButton } = {}
	local function toolButton(name: string, label: string, y: number, color: Color3)
		local b = Instance.new("TextButton")
		b.Name = name
		b.AnchorPoint = Vector2.new(0.5, 0.5)
		b.Position = UDim2.fromOffset(W - 40, y)
		b.Size = UDim2.fromOffset(66, 50)
		b.BackgroundColor3 = color
		b.Text = label
		b.FontFace = TaskPanel.FONT
		b.TextSize = 15
		b.TextColor3 = Color3.new(1, 1, 1)
		b.TextStrokeTransparency = 0
		b.ZIndex = 25
		b.Parent = content
		local c = Instance.new("UICorner"); c.CornerRadius = UDim.new(0, 10); c.Parent = b
		TaskPanel.stroke(b, 3)
		buttons[name] = b
		b.Activated:Connect(function()
			tool = name
			ctx.sound("snap", 0.4, if name == "pour" then 1 else 1.2)
			for n, other in buttons do
				local s = other:FindFirstChildOfClass("UIStroke")
				if s then s.Color = if n == name then Color3.fromRGB(255, 220, 80) else TaskPanel.OUTLINE end
			end
		end)
	end
	toolButton("pour", "Watering Can", 470, Color3.fromRGB(62, 128, 96))
	toolButton("sponge", "Sponge", 526, Color3.fromRGB(214, 176, 40))
	local s = buttons.pour:FindFirstChildOfClass("UIStroke")
	if s then s.Color = Color3.fromRGB(255, 220, 80) end

	-- curseurs : arrosoir et éponge
	local can = Instance.new("Frame")
	can.BackgroundTransparency = 1
	can.Size = UDim2.fromOffset(1, 1)
	can.ZIndex = 30
	can.Parent = content
	TaskPanel.box(can, { pos = Vector2.new(-70, -60), size = Vector2.new(80, 62), color = Color3.fromRGB(62, 128, 96), stroke = 3, radius = 12, z = 31 })
	TaskPanel.box(can, { pos = Vector2.new(-24, -34), size = Vector2.new(64, 12), color = Color3.fromRGB(62, 128, 96), stroke = 3, radius = -1, rotation = 35, z = 30 })
	TaskPanel.box(can, { pos = Vector2.new(-70, -100), size = Vector2.new(46, 14), color = Color3.fromRGB(48, 100, 76), stroke = 3, radius = -1, z = 30 })
	local sponge = TaskPanel.box(content, { pos = Vector2.zero, size = Vector2.new(70, 46), color = Color3.fromRGB(240, 206, 60), stroke = 3, radius = 10, z = 30 })
	TaskPanel.box(sponge, { pos = Vector2.new(35, 8), size = Vector2.new(70, 14), color = Color3.fromRGB(70, 140, 80), radius = 6, z = 31 })
	sponge.Visible = false

	local hint = TaskPanel.text(content, "Hold click to water each patch of soil", Vector2.new(W / 2 - 20, 30), Vector2.new(W - 80, 36), 24, nil, 50)
	local pressed = false
	local position = C
	local lastSound = 0
	local pourSound: Sound? = nil
	local function inside(px: Vector2): boolean
		return (px - C).Magnitude <= R
	end
	local function drop(px: Vector2)
		local d = TaskPanel.circle(content, px + Vector2.new(-18 + math.random(-6, 6), -24), 12, Color3.fromRGB(120, 190, 240), 2, 29)
		TweenService:Create(d, TweenInfo.new(0.22, Enum.EasingStyle.Quad, Enum.EasingDirection.In), { Position = UDim2.fromOffset(px.X + math.random(-14, 14), px.Y + math.random(-10, 10)), BackgroundTransparency = 0.6 }):Play()
		task.delay(0.25, function() d:Destroy() end)
	end
	local stop = Pointer.listen({
		down = function(screen)
			pressed = true
			position = panel.toLocal(screen)
		end,
		move = function(screen)
			position = panel.toLocal(screen)
		end,
		up = function()
			pressed = false
			ctx.input(false)
			if pourSound then pourSound:Stop() pourSound = nil end
		end,
	})
	local dropClock = 0
	local step = RunService.RenderStepped:Connect(function(dt)
		local pouring = tool == "pour"
		can.Visible = pouring
		sponge.Visible = not pouring
		can.Position = UDim2.fromOffset(position.X, position.Y)
		can.Rotation = if pressed and pouring then -30 else 0
		sponge.Position = UDim2.fromOffset(position.X, position.Y)
		sponge.Size = if pressed and not pouring then UDim2.fromOffset(78, 38) else UDim2.fromOffset(70, 46)
		if pressed and inside(position) then
			ctx.sample({ tool = tool, point = toItem(position) })
			if pouring and remaining > 0 then
				dropClock += dt
				if dropClock > 0.04 then
					dropClock = 0
					drop(position)
				end
				if not pourSound or not pourSound.IsPlaying then
					pourSound = ctx.sound("pour", 0.4, 1)
				end
			elseif not pouring and os.clock() - lastSound > 0.35 then
				lastSound = os.clock()
				ctx.sound("wipe", 0.35, 1 + math.random() * 0.2, 0.4)
			end
		elseif pourSound then
			pourSound:Stop()
			pourSound = nil
		end
	end)

	return {
		finishDelay = 1.2,
		sync = function(state: any)
			if typeof(state) ~= "table" then
				return
			end
			if typeof(state.moisture) == "table" then
				for i, value in state.moisture do
					if zones[i] then zones[i].moisture = value end
				end
				paint()
			end
			if typeof(state.remaining) == "number" then
				remaining = state.remaining
				paintWater()
				if remaining <= 0 then
					hint.Text = "Watering can empty! Refill it at the faucet."
				end
			end
			if typeof(state.progress) == "number" then
				for i, leaf in leaves do
					local ratio = math.clamp(state.progress * #leaves - (i - 1), 0, 1)
					leaf.BackgroundColor3 = LEAF_DRY:Lerp(LEAF, ratio)
				end
			end
		end,
		confirm = function()
			hint.Text = ""
			if pourSound then pourSound:Stop() end
			for _, leaf in leaves do
				leaf.BackgroundColor3 = LEAF
				local size = leaf.Size
				TweenService:Create(leaf, TweenInfo.new(0.3, Enum.EasingStyle.Back, Enum.EasingDirection.Out), { Size = UDim2.fromOffset(size.X.Offset * 1.15, size.Y.Offset * 1.15) }):Play()
			end
			panel.stamp("DONE!")
		end,
		stop = function()
			stop()
			step:Disconnect()
			if pourSound then pourSound:Stop() end
			panel.close()
		end,
	}
end

return Module
