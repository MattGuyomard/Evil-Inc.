--!strict
-- Fix the Security Cameras, en panneau 2D façon Among Us.
-- Écran de surveillance : l'image de la caméra est décalée, inclinée et
-- parasitée. Glisser sur l'écran recentre l'image ; tourner la molette (glisser
-- gauche/droite dessus) la redresse. Logo dans le viseur et horizon droit : le
-- signal se verrouille. Le serveur suit l'alignement (GestureRules.cameraAlign).

local RunService = game:GetService("RunService")
local TweenService = game:GetService("TweenService")

local Pointer = require(script.Parent.Pointer)
local TaskPanel = require(script.Parent.Parent:WaitForChild("UI"):WaitForChild("TaskPanel")) :: any

local Module = {}
Module.mode = "panel"

local W, H = 620, 540
local SCREEN = Vector2.new(440, 290)
local SCREEN_C = Vector2.new(W / 2 - 40, 200)
local PAN = 150 -- pixels d'écran pour un décalage de 1
local KNOB_C = Vector2.new(W - 70, 200)

function Module.start(ctx: any)
	local caption = TaskPanel.zoneName(ctx.model) or "Security"
	local panel = TaskPanel.open({ width = W, height = H, caption = caption, screen = Color3.fromRGB(40, 44, 48) })
	panel.onClose(ctx.close)
	local content = panel.content
	local start = ctx.payload.start or {}
	local x = if typeof(start.x) == "number" then start.x else 0.6
	local y = if typeof(start.y) == "number" then start.y else -0.5
	local a = if typeof(start.a) == "number" then start.a else 18

	-- console de surveillance
	local desk = TaskPanel.box(content, { pos = Vector2.new(W / 2, H / 2), size = Vector2.new(W, H), color = Color3.fromRGB(58, 62, 66), z = 1 })
	TaskPanel.gradient(desk, Color3.fromRGB(78, 82, 86), Color3.fromRGB(38, 40, 44))
	TaskPanel.box(content, { pos = SCREEN_C, size = SCREEN + Vector2.new(44, 44), color = Color3.fromRGB(30, 30, 34), stroke = 4, radius = 18, z = 2 })

	-- écran (CanvasGroup : coupe l'image tournée)
	local screen = Instance.new("CanvasGroup")
	screen.Name = "Screen"
	screen.AnchorPoint = Vector2.new(0.5, 0.5)
	screen.Position = UDim2.fromOffset(SCREEN_C.X, SCREEN_C.Y)
	screen.Size = UDim2.fromOffset(SCREEN.X, SCREEN.Y)
	screen.BackgroundColor3 = Color3.fromRGB(10, 14, 12)
	screen.ZIndex = 3
	screen.Parent = content
	local screenCorner = Instance.new("UICorner")
	screenCorner.CornerRadius = UDim.new(0, 12)
	screenCorner.Parent = screen

	-- image de la caméra (scène de bureau stylisée, plus grande que l'écran)
	local feed = TaskPanel.box(screen, { pos = SCREEN / 2, size = Vector2.new(760, 560), color = Color3.fromRGB(70, 60, 58), z = 4 })
	TaskPanel.box(feed, { pos = Vector2.new(380, 450), size = Vector2.new(760, 240), color = Color3.fromRGB(120, 36, 44), z = 4 }) -- moquette
	TaskPanel.box(feed, { pos = Vector2.new(380, 330), size = Vector2.new(760, 6), color = Color3.fromRGB(40, 30, 28), z = 5 }) -- horizon
	for k = 0, 2 do
		local deskX = 200 + k * 180
		TaskPanel.box(feed, { pos = Vector2.new(deskX, 390), size = Vector2.new(120, 40), color = Color3.fromRGB(110, 70, 44), stroke = 2, z = 5 })
		TaskPanel.box(feed, { pos = Vector2.new(deskX, 356), size = Vector2.new(46, 34), color = Color3.fromRGB(190, 196, 186), stroke = 2, z = 6 })
	end
	-- logo cible au centre de l'image
	local logo = TaskPanel.circle(feed, Vector2.new(380, 280), 70, Color3.fromRGB(230, 170, 50), 3, 6)
	TaskPanel.text(logo, "E", Vector2.new(35, 35), Vector2.new(60, 60), 40, Color3.fromRGB(60, 30, 10), 7).TextStrokeTransparency = 1

	-- parasites
	local noise: { Frame } = {}
	for i = 1, 70 do
		local dot = TaskPanel.box(screen, { pos = Vector2.zero, size = Vector2.new(math.random(10, 60), 2), color = Color3.new(1, 1, 1), z = 9, transparency = 0.5 })
		noise[i] = dot
	end
	local scan = TaskPanel.box(screen, { pos = Vector2.new(SCREEN.X / 2, 0), size = Vector2.new(SCREEN.X, 18), color = Color3.new(1, 1, 1), z = 9, transparency = 0.85 })

	-- viseur fixe et incrustations
	for _, corner in { Vector2.new(-1, -1), Vector2.new(1, -1), Vector2.new(-1, 1), Vector2.new(1, 1) } do
		local c = SCREEN / 2 + corner * 46
		TaskPanel.box(screen, { pos = c + Vector2.new(-corner.X * 8, 0), size = Vector2.new(18, 4), color = Color3.fromRGB(120, 255, 150), z = 10 })
		TaskPanel.box(screen, { pos = c + Vector2.new(0, -corner.Y * 8), size = Vector2.new(4, 18), color = Color3.fromRGB(120, 255, 150), z = 10 })
	end
	local camLabel = TaskPanel.text(screen, "CAM 0" .. math.random(1, 6), Vector2.new(70, 22), Vector2.new(120, 24), 20, Color3.fromRGB(120, 255, 150), 10)
	camLabel.TextStrokeTransparency = 1
	local rec = TaskPanel.circle(screen, Vector2.new(SCREEN.X - 30, 22), 14, Color3.fromRGB(230, 40, 30), 0, 10)

	-- molette d'inclinaison
	TaskPanel.circle(content, KNOB_C, 110, Color3.fromRGB(30, 30, 34), 4, 2)
	local knob = TaskPanel.circle(content, KNOB_C, 86, Color3.fromRGB(176, 180, 186), 3, 3)
	TaskPanel.box(knob, { pos = Vector2.new(43, 16), size = Vector2.new(8, 26), color = Color3.fromRGB(40, 40, 44), radius = -1, z = 4 })
	TaskPanel.text(content, "TILT", KNOB_C + Vector2.new(0, 72), Vector2.new(80, 22), 18, nil, 3)

	-- jauge de verrouillage du signal
	TaskPanel.box(content, { pos = Vector2.new(W / 2, 400), size = Vector2.new(420, 26), color = Color3.fromRGB(20, 24, 22), stroke = 3, radius = -1, z = 2 })
	local lock = TaskPanel.box(content, { pos = Vector2.new(W / 2 - 207, 400), anchor = Vector2.new(0, 0.5), size = Vector2.new(0, 18), color = Color3.fromRGB(90, 220, 110), radius = -1, z = 3 })
	TaskPanel.text(content, "SIGNAL LOCK", Vector2.new(W / 2, 432), Vector2.new(200, 22), 18, nil, 3)
	local hint = TaskPanel.text(content, "Drag the picture to center it, turn the knob to level it", Vector2.new(W / 2, 470), Vector2.new(W - 40, 30), 22, nil, 50)

	local function render()
		feed.Position = UDim2.fromOffset(SCREEN.X / 2 + x * PAN, SCREEN.Y / 2 + y * PAN)
		feed.Rotation = a
		knob.Rotation = a * 4
	end
	render()

	local mode: string? = nil
	local grabScreen, grabX, grabY, grabA = Vector2.zero, 0, 0, 0
	local lastTick = math.floor(a / 2)
	local locked = false
	local stop = Pointer.listen({
		down = function(point)
			if locked then return end
			local p = panel.toLocal(point)
			grabScreen, grabX, grabY, grabA = p, x, y, a
			if (p - KNOB_C).Magnitude < 60 then
				mode = "tilt"
				ctx.sound("snap", 0.3, 1.2)
			elseif math.abs(p.X - SCREEN_C.X) < SCREEN.X / 2 and math.abs(p.Y - SCREEN_C.Y) < SCREEN.Y / 2 then
				mode = "pan"
				ctx.sound("toggle", 0.3, 1.1)
			end
		end,
		move = function(point)
			if not mode or locked then return end
			local p = panel.toLocal(point)
			local d = p - grabScreen
			if mode == "pan" then
				x = math.clamp(grabX + d.X / PAN, -1, 1)
				y = math.clamp(grabY + d.Y / PAN, -1, 1)
			else
				a = math.clamp(grabA + d.X * 0.15, -40, 40)
				local mark = math.floor(a / 2)
				if mark ~= lastTick then
					lastTick = mark
					ctx.sound("clockTick", 0.25, 1.5)
				end
			end
			render()
		end,
		up = function()
			mode = nil
		end,
	})

	local clock = 0
	local step = RunService.RenderStepped:Connect(function(dt)
		clock += dt
		if not locked then
			ctx.sample({ x = x, y = y, a = a })
		end
		-- parasites d'autant plus forts que l'image est mal alignée
		local misalign = math.clamp((math.abs(x) + math.abs(y)) * 0.8 + math.abs(a) / 30, 0, 1)
		for _, dot in noise do
			dot.Visible = not locked and math.random() < 0.15 + misalign * 0.85
			if dot.Visible then
				dot.Position = UDim2.fromOffset(math.random(0, SCREEN.X), math.random(0, SCREEN.Y))
				dot.BackgroundTransparency = 0.3 + (1 - misalign) * 0.6
			end
		end
		scan.Position = UDim2.fromOffset(SCREEN.X / 2, (clock * 120) % SCREEN.Y)
		rec.BackgroundTransparency = if math.sin(clock * 5) > 0 then 0 else 1
	end)

	return {
		finishDelay = 1.3,
		sync = function(state: any)
			if typeof(state) ~= "table" then return end
			if typeof(state.hold) == "number" then
				lock.Size = UDim2.fromOffset(414 * state.hold, 18)
			end
			if typeof(state.x) == "number" and typeof(state.y) == "number" and typeof(state.a) == "number" then
				-- saut refusé par le serveur : on reprend sa position
				x, y, a = state.x, state.y, state.a
				mode = nil
				render()
			end
		end,
		confirm = function()
			locked = true
			hint.Text = ""
			lock.Size = UDim2.fromOffset(414, 18)
			ctx.sound("snap", 0.5, 1)
			TweenService:Create(feed, TweenInfo.new(0.2), { Position = UDim2.fromOffset(SCREEN.X / 2, SCREEN.Y / 2), Rotation = 0 }):Play()
			camLabel.Text = "ONLINE"
			panel.stamp("CAMERA ONLINE!")
		end,
		stop = function()
			stop()
			step:Disconnect()
			panel.close()
		end,
	}
end

return Module
