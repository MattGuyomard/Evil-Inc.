--!strict
-- Repair the Blast Doors, en panneau 2D façon Among Us.
-- 1. Pomper le levier hydraulique (glisser de haut en bas, 6 fois) : la jauge de
--    pression se remplit.
-- 2. Taper le code de dérogation noté sur le post-it au clavier.
-- La porte remonte dans le panneau. Le serveur compte les coups de pompe et
-- vérifie le code (GestureRules.blastDoor).

local TweenService = game:GetService("TweenService")

local Pointer = require(script.Parent.Pointer)
local TaskPanel = require(script.Parent.Parent:WaitForChild("UI"):WaitForChild("TaskPanel")) :: any

local Module = {}
Module.mode = "panel"

local W, H = 640, 540
local LEVER = Vector2.new(110, 300)
local KEYPAD = Vector2.new(470, 330)
local AMBER = Color3.fromRGB(255, 190, 70)

function Module.start(ctx: any)
	local caption = TaskPanel.zoneName(ctx.model) or "Laboratory"
	local panel = TaskPanel.open({ width = W, height = H, caption = caption, screen = Color3.fromRGB(52, 56, 60) })
	panel.onClose(ctx.close)
	local content = panel.content
	local code: string = ctx.payload.code or "0000"

	local wall = TaskPanel.box(content, { pos = Vector2.new(W / 2, H / 2), size = Vector2.new(W, H), color = Color3.fromRGB(80, 84, 90), z = 1 })
	TaskPanel.gradient(wall, Color3.fromRGB(96, 100, 106), Color3.fromRGB(56, 58, 64))

	-- mini porte blindée (en haut) : remonte à la fin
	local doorway = TaskPanel.box(content, { pos = Vector2.new(W / 2, 92), size = Vector2.new(300, 120), color = Color3.fromRGB(18, 18, 20), stroke = 4, z = 2 })
	local door = TaskPanel.box(doorway, { pos = Vector2.new(150, 75), size = Vector2.new(292, 110), color = Color3.fromRGB(130, 134, 140), stroke = 3, z = 3 })
	for i = 0, 5 do
		TaskPanel.box(door, { pos = Vector2.new(25 + i * 48, 92), size = Vector2.new(22, 14), color = AMBER, rotation = 35, z = 4 }).Active = false
	end
	local lamp = TaskPanel.circle(content, Vector2.new(W / 2 + 175, 50), 26, Color3.fromRGB(230, 40, 30), 3, 3)

	-- levier de pompe hydraulique + jauge de pression
	TaskPanel.box(content, { pos = LEVER + Vector2.new(0, 40), size = Vector2.new(60, 260), color = Color3.fromRGB(40, 42, 46), stroke = 4, radius = 10, z = 2 })
	local handle = TaskPanel.box(content, { pos = LEVER + Vector2.new(0, -50), size = Vector2.new(110, 34), color = Color3.fromRGB(200, 50, 40), stroke = 4, radius = -1, z = 5 })
	local rod = TaskPanel.box(content, { pos = LEVER + Vector2.new(0, 0), size = Vector2.new(16, 100), color = Color3.fromRGB(170, 174, 180), stroke = 3, z = 4 })
	TaskPanel.box(content, { pos = Vector2.new(215, 310), size = Vector2.new(40, 250), color = Color3.fromRGB(20, 22, 24), stroke = 3, radius = 8, z = 2 })
	local pressure = TaskPanel.box(content, { pos = Vector2.new(215, 432), anchor = Vector2.new(0.5, 1), size = Vector2.new(28, 0), color = Color3.fromRGB(90, 200, 240), radius = 6, z = 3 })
	TaskPanel.text(content, "PRESSURE", Vector2.new(215, 170), Vector2.new(110, 22), 16, nil, 3)

	-- clavier + écran + post-it
	TaskPanel.box(content, { pos = KEYPAD, size = Vector2.new(250, 300), color = Color3.fromRGB(36, 38, 42), stroke = 4, radius = 14, z = 2 })
	local display = TaskPanel.box(content, { pos = KEYPAD + Vector2.new(0, -112), size = Vector2.new(200, 48), color = Color3.fromRGB(30, 22, 10), stroke = 3, radius = 8, z = 3 })
	local readout = TaskPanel.text(display, "LOCKED", Vector2.new(100, 24), Vector2.new(190, 40), 30, AMBER, 4)
	readout.TextStrokeTransparency = 1
	local note = TaskPanel.box(content, { pos = Vector2.new(W - 60, 160), size = Vector2.new(96, 86), color = Color3.fromRGB(255, 236, 120), stroke = 2, rotation = 8, z = 6 })
	TaskPanel.text(note, "OVERRIDE", Vector2.new(48, 22), Vector2.new(90, 20), 14, Color3.fromRGB(80, 60, 20), 7).TextStrokeTransparency = 1
	TaskPanel.text(note, code, Vector2.new(48, 54), Vector2.new(90, 34), 26, Color3.fromRGB(40, 30, 10), 7).TextStrokeTransparency = 1
	local keys: { [number]: Frame } = {}
	for n = 0, 9 do
		local col = if n == 0 then 1 else (n - 1) % 3
		local row = if n == 0 then 3 else math.floor((n - 1) / 3)
		local at = KEYPAD + Vector2.new(-62 + col * 62, -40 + row * 56)
		local key = TaskPanel.box(content, { pos = at, size = Vector2.new(52, 46), color = Color3.fromRGB(70, 74, 80), stroke = 3, radius = 8, z = 4 })
		TaskPanel.text(key, tostring(n), Vector2.new(26, 23), Vector2.new(40, 40), 26, nil, 5)
		keys[n] = key
	end

	local hint = TaskPanel.text(content, "Pump the lever to build hydraulic pressure", Vector2.new(W / 2, 175), Vector2.new(W - 280, 30), 20, nil, 50)
	hint.Position = UDim2.fromOffset(W / 2 - 20, 500)

	local pumps = 0
	local typed = 0
	local grabbing = false
	local grabY = 0
	local wentDown = false
	local done = false

	local function setHandle(offset: number)
		handle.Position = UDim2.fromOffset(LEVER.X, LEVER.Y - 50 + offset)
		rod.Size = UDim2.fromOffset(16, math.max(10, 100 - offset))
		rod.Position = UDim2.fromOffset(LEVER.X, LEVER.Y - offset / 2 + offset)
	end

	local stop = Pointer.listen({
		down = function(screen)
			if done then return end
			local p = panel.toLocal(screen)
			if pumps < 6 and (p - (LEVER + Vector2.new(0, -50))).Magnitude < 70 then
				grabbing = true
				grabY = p.Y
				wentDown = false
				return
			end
			if pumps >= 6 then
				for n, key in keys do
					local at = Vector2.new(key.Position.X.Offset, key.Position.Y.Offset)
					if math.abs(p.X - at.X) < 28 and math.abs(p.Y - at.Y) < 25 then
						ctx.sound("keyTap", 0.5, 1 + n * 0.03)
						key.BackgroundColor3 = AMBER
						task.delay(0.12, function() key.BackgroundColor3 = Color3.fromRGB(70, 74, 80) end)
						ctx.input("key:" .. n)
						typed = math.min(4, typed + 1)
						readout.Text = string.rep("*", typed) .. string.rep("_", 4 - typed)
					end
				end
			end
		end,
		move = function(screen)
			if not grabbing then return end
			local offset = math.clamp(panel.toLocal(screen).Y - grabY, 0, 120)
			setHandle(offset)
			if offset > 100 and not wentDown then
				wentDown = true
				ctx.sound("steamHiss", 0.25, 1.4, 0.3)
				ctx.input("pump")
			elseif offset < 20 and wentDown then
				wentDown = false
				ctx.sound("snap", 0.3, 0.8)
			end
		end,
		up = function()
			grabbing = false
			TweenService:Create(handle, TweenInfo.new(0.15), { Position = UDim2.fromOffset(LEVER.X, LEVER.Y - 50) }):Play()
			rod.Size = UDim2.fromOffset(16, 100)
			rod.Position = UDim2.fromOffset(LEVER.X, LEVER.Y)
		end,
	})

	return {
		finishDelay = 1.8,
		sync = function(state: any)
			if typeof(state) ~= "table" then return end
			if typeof(state.pumps) == "number" then
				pumps = state.pumps
				TweenService:Create(pressure, TweenInfo.new(0.2), { Size = UDim2.fromOffset(28, 236 * pumps / 6) }):Play()
				if pumps >= 6 then
					grabbing = false
					ctx.sound("toggle", 0.5, 1)
					hint.Text = "Pressure OK! Enter the override code"
					readout.Text = "____"
				end
			end
			if state.wrong then
				typed = 0
				readout.Text = "DENIED"
				readout.TextColor3 = Color3.fromRGB(255, 80, 60)
				ctx.sound("denied", 0.5)
				panel.shake(8)
				task.delay(0.9, function()
					readout.Text = "____"
					readout.TextColor3 = AMBER
				end)
			end
		end,
		confirm = function()
			done = true
			readout.Text = "OPEN"
			readout.TextColor3 = Color3.fromRGB(120, 255, 140)
			lamp.BackgroundColor3 = Color3.fromRGB(90, 220, 110)
			hint.Text = ""
			ctx.sound("door", 0.6, 0.8)
			TweenService:Create(door, TweenInfo.new(1.1, Enum.EasingStyle.Quad), { Position = UDim2.fromOffset(150, -60) }):Play()
			task.delay(1.1, function()
				panel.shake(6)
				panel.stamp("DOOR OPEN!")
			end)
		end,
		stop = function()
			stop()
			panel.close()
		end,
	}
end

return Module
