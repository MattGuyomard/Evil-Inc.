--!strict
-- Dust a Computer, en panneau 2D façon Among Us.
-- Écran CRT et clavier couverts de poussière (cellules du serveur, même
-- disposition que GestureRules.DustLayout). La bombe d'air sec suit le pointeur :
-- maintenir le clic souffle la poussière. Écran propre : il se rallume.

local RunService = game:GetService("RunService")
local TweenService = game:GetService("TweenService")

local Pointer = require(script.Parent.Pointer)
local TaskPanel = require(script.Parent.Parent:WaitForChild("UI"):WaitForChild("TaskPanel")) :: any

local Module = {}
Module.mode = "panel"

local W, H = 560, 580
local S = 130
local C = Vector2.new(W / 2, 300)
local LAYOUT = {
	{ center = Vector2.new(0, 0.55), size = Vector2.new(2.5, 1.85), rows = 8 },
	{ center = Vector2.new(0, -1.55), size = Vector2.new(3.1, 0.62), rows = 3 },
}
local DUST = { Color3.fromRGB(168, 156, 132), Color3.fromRGB(182, 170, 146), Color3.fromRGB(150, 140, 118) }
local BEIGE = Color3.fromRGB(226, 214, 186)

function Module.start(ctx: any)
	local caption = TaskPanel.zoneName(ctx.model) or "Open Space"
	local panel = TaskPanel.open({ width = W, height = H, caption = caption, screen = Color3.fromRGB(96, 58, 40) })
	panel.onClose(ctx.close)
	local content = panel.content
	local function toPx(p: Vector2): Vector2 return Vector2.new(C.X + p.X * S, C.Y - p.Y * S) end
	local function toItem(px: Vector2): Vector2 return Vector2.new((px.X - C.X) / S, (C.Y - px.Y) / S) end

	-- bureau en bois
	local desk = TaskPanel.box(content, { pos = Vector2.new(W / 2, H / 2), size = Vector2.new(W, H), color = Color3.fromRGB(120, 72, 44), z = 1 })
	TaskPanel.gradient(desk, Color3.fromRGB(138, 84, 52), Color3.fromRGB(100, 60, 36))
	for y = 30, H, 46 do
		local grain = TaskPanel.box(content, { pos = Vector2.new(W / 2, y), size = Vector2.new(W, 3), color = Color3.fromRGB(96, 56, 34), z = 1 })
		grain.Active = false
	end
	-- moniteur CRT
	local screenRegion, keyRegion = LAYOUT[1], LAYOUT[2]
	local screenPx = toPx(screenRegion.center)
	local screenSize = screenRegion.size * S
	TaskPanel.box(content, { pos = screenPx + Vector2.new(0, 10), size = screenSize + Vector2.new(70, 90), color = BEIGE, stroke = 4, radius = 22, z = 2 })
	local screen = TaskPanel.box(content, { pos = screenPx, size = screenSize, color = Color3.fromRGB(18, 64, 42), stroke = 4, radius = 16, z = 3 })
	TaskPanel.gradient(screen, Color3.fromRGB(40, 110, 74), Color3.fromRGB(14, 50, 32))
	local tower = Instance.new("Frame")
	tower.BackgroundTransparency = 1
	tower.Size = UDim2.fromScale(1, 1)
	tower.ZIndex = 4
	tower.Parent = screen
	local GREEN = Color3.fromRGB(120, 255, 170)
	local function line(x: number, y: number, w: number, h: number)
		local f = Instance.new("Frame")
		f.BackgroundColor3 = GREEN
		f.BorderSizePixel = 0
		f.Position = UDim2.fromScale(x, y)
		f.Size = UDim2.fromScale(w, h)
		f.ZIndex = 4
		f.Parent = tower
	end
	line(0.44, 0.2, 0.02, 0.6); line(0.54, 0.2, 0.02, 0.6); line(0.44, 0.2, 0.12, 0.02)
	line(0.32, 0.45, 0.02, 0.35); line(0.66, 0.38, 0.02, 0.42); line(0.2, 0.8, 0.6, 0.02)
	TaskPanel.circle(content, screenPx + Vector2.new(screenSize.X / 2 + 20, screenSize.Y / 2 + 34), 12, Color3.fromRGB(90, 255, 120), 2, 4)
	-- clavier
	local keyPx = toPx(keyRegion.center)
	local keySize = keyRegion.size * S
	TaskPanel.box(content, { pos = keyPx, size = keySize + Vector2.new(24, 24), color = BEIGE, stroke = 4, radius = 10, z = 2 })
	for row = 0, 2 do
		for col = 0, 13 do
			local key = TaskPanel.box(content, { pos = keyPx + Vector2.new(-keySize.X / 2 + 15 + col * 28.5, -keySize.Y / 2 + 14 + row * 26), size = Vector2.new(24, 21),
				color = Color3.fromRGB(240, 232, 210), stroke = 2, radius = 4, z = 3 })
			key.Active = false
		end
	end

	-- poussière (même ordre que le serveur)
	local cells: { Frame } = {}
	for _, region in LAYOUT do
		for ix = 0, 9 do
			for iy = 0, region.rows - 1 do
				local offset = Vector2.new(region.size.X * ((ix + 0.5) / 10 - 0.5), region.size.Y * ((iy + 0.5) / region.rows - 0.5))
				local cellSize = Vector2.new(region.size.X / 10, region.size.Y / region.rows) * S
				local index = #cells + 1
				local f = TaskPanel.box(content, { pos = toPx(region.center + offset), size = cellSize + Vector2.new(6, 6), color = DUST[index % 3 + 1], radius = 8, z = 10,
					transparency = 0.04 + (index % 5) * 0.03 })
				cells[index] = f
			end
		end
	end

	-- bombe d'air sec (curseur)
	local can = Instance.new("Frame")
	can.BackgroundTransparency = 1
	can.Size = UDim2.fromOffset(1, 1)
	can.ZIndex = 40
	can.Parent = content
	local body = TaskPanel.box(can, { pos = Vector2.new(46, 56), size = Vector2.new(40, 84), color = Color3.fromRGB(210, 50, 50), stroke = 3, radius = 10, rotation = -35, z = 41 })
	TaskPanel.box(body, { pos = Vector2.new(20, 46), size = Vector2.new(40, 24), color = Color3.fromRGB(240, 236, 226), z = 42 })
	TaskPanel.box(can, { pos = Vector2.new(14, 16), size = Vector2.new(44, 6), color = Color3.fromRGB(220, 40, 40), stroke = 2, radius = -1, rotation = 45, z = 41 })
	local hint = TaskPanel.text(content, "Hold click to blow the dust away", Vector2.new(W / 2, 28), Vector2.new(W - 40, 36), 24, nil, 50)

	local pressed = false
	local position = C
	local hissClock = -1
	local hiss: Sound? = nil
	local function puff(px: Vector2)
		local d = TaskPanel.circle(content, px, 20, DUST[math.random(1, 3)], 0, 30)
		d.BackgroundTransparency = 0.2
		local drift = Vector2.new(math.random(-90, 90), math.random(-110, -30))
		TweenService:Create(d, TweenInfo.new(0.7, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {
			Position = UDim2.fromOffset(px.X + drift.X, px.Y + drift.Y), Size = UDim2.fromOffset(60, 60), BackgroundTransparency = 1 }):Play()
		task.delay(0.75, function() d:Destroy() end)
	end
	local stop = Pointer.listen({
		down = function(screenPos)
			pressed = true
			position = panel.toLocal(screenPos)
		end,
		move = function(screenPos)
			position = panel.toLocal(screenPos)
		end,
		up = function()
			pressed = false
			if hiss then hiss:Stop() hiss = nil end
			hissClock = -1
		end,
	})
	local puffClock = 0
	local step = RunService.RenderStepped:Connect(function(dt)
		can.Position = UDim2.fromOffset(position.X, position.Y)
		if pressed then
			local p = toItem(position)
			if math.abs(p.X) <= 2.2 and math.abs(p.Y) <= 2.2 then
				ctx.sample(p)
			end
			puffClock += dt
			if puffClock > 0.05 then
				puffClock = 0
				puff(position)
			end
			if os.clock() - hissClock > 1.1 then
				hissClock = os.clock()
				hiss = ctx.sound("airSpray", 0.35, 0.95 + math.random() * 0.15)
			end
		end
	end)

	local function powerOn()
		local overlay = TaskPanel.box(content, { pos = screenPx, size = screenSize, color = Color3.new(0, 0, 0), radius = 16, z = 20 })
		local beam = TaskPanel.box(overlay, { pos = screenSize / 2, size = Vector2.new(0, 6), color = Color3.fromRGB(210, 255, 225), z = 21 })
		ctx.sound("toggle", 0.5, 1)
		TweenService:Create(beam, TweenInfo.new(0.18), { Size = UDim2.fromOffset(screenSize.X, 6) }):Play()
		task.wait(0.2)
		TweenService:Create(beam, TweenInfo.new(0.2), { Size = UDim2.fromOffset(screenSize.X, screenSize.Y) }):Play()
		task.wait(0.22)
		TweenService:Create(beam, TweenInfo.new(0.3), { BackgroundTransparency = 1 }):Play()
		TweenService:Create(overlay, TweenInfo.new(0.3), { BackgroundTransparency = 1 }):Play()
	end

	return {
		finishDelay = 1.5,
		sync = function(state: any)
			if typeof(state) ~= "table" or typeof(state.amounts) ~= "table" then
				return
			end
			for i, amount in state.amounts do
				local f = cells[i]
				if f then
					f.BackgroundTransparency = if amount <= 0 then 1 else 1 - amount * 0.92
				end
			end
		end,
		confirm = function()
			hint.Text = ""
			pressed = false
			if hiss then hiss:Stop() end
			for _, f in cells do
				TweenService:Create(f, TweenInfo.new(0.25), { BackgroundTransparency = 1 }):Play()
			end
			powerOn()
			panel.stamp("DONE!")
		end,
		stop = function()
			stop()
			step:Disconnect()
			if hiss then hiss:Stop() end
			panel.close()
		end,
	}
end

return Module
