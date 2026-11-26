--!strict
-- Clear the Paper Jam, en panneau 2D façon Among Us.
-- Ouvrir la trappe latérale de la photocopieuse, saisir la feuille coincée entre
-- les rouleaux et la tirer vers la gauche, doucement : la jauge de tension montre
-- la vitesse. Trop vite, le serveur déchire la feuille (GestureRules.paperJam).

local RunService = game:GetService("RunService")
local TweenService = game:GetService("TweenService")

local Pointer = require(script.Parent.Pointer)
local TaskPanel = require(script.Parent.Parent:WaitForChild("UI"):WaitForChild("TaskPanel")) :: any

local Module = {}
Module.mode = "panel"

local W, H = 620, 520
local ROLLER_X = 470 -- sortie des rouleaux
local SHEET_Y = 300
local LENGTH = 330 -- course de la feuille (pulled 0 → 1)
local TEAR_SPEED = 0.85

function Module.start(ctx: any)
	local caption = TaskPanel.zoneName(ctx.model) or "Printing"
	local panel = TaskPanel.open({ width = W, height = H, caption = caption, screen = Color3.fromRGB(70, 74, 80) })
	panel.onClose(ctx.close)
	local content = panel.content

	-- carrosserie de la photocopieuse
	local body = TaskPanel.box(content, { pos = Vector2.new(W / 2, H / 2), size = Vector2.new(W, H), color = Color3.fromRGB(196, 198, 190), z = 1 })
	TaskPanel.gradient(body, Color3.fromRGB(220, 222, 214), Color3.fromRGB(160, 162, 156))
	TaskPanel.box(content, { pos = Vector2.new(W / 2, 92), size = Vector2.new(W - 60, 30), color = Color3.fromRGB(70, 74, 80), stroke = 3, radius = 6, z = 2 })
	local lamp = TaskPanel.circle(content, Vector2.new(W - 70, 92), 18, Color3.fromRGB(230, 40, 30), 2, 3)
	TaskPanel.text(content, "PAPER JAM", Vector2.new(170, 92), Vector2.new(200, 26), 20, Color3.fromRGB(255, 120, 90), 3)

	-- intérieur (visible trappe ouverte) : rouleaux et couloir de papier
	local inside = TaskPanel.box(content, { pos = Vector2.new(300, SHEET_Y), size = Vector2.new(500, 260), color = Color3.fromRGB(40, 42, 46), stroke = 4, radius = 10, z = 2 })
	TaskPanel.gradient(inside, Color3.fromRGB(56, 58, 64), Color3.fromRGB(26, 28, 32))
	local rollers = {}
	for i, dy in { -26, 26 } do
		rollers[i] = TaskPanel.circle(content, Vector2.new(ROLLER_X + 20, SHEET_Y + dy), 50, Color3.fromRGB(60, 60, 64), 4, 6)
		TaskPanel.box(rollers[i], { pos = Vector2.new(25, 25), size = Vector2.new(34, 6), color = Color3.fromRGB(140, 140, 146), radius = -1, z = 7 })
	end

	-- feuille coincée : ancrée à droite sur la sortie des rouleaux, elle s'allonge
	-- vers la gauche à mesure qu'on tire
	local sheet = TaskPanel.box(content, { pos = Vector2.new(ROLLER_X, SHEET_Y), anchor = Vector2.new(1, 0.5), size = Vector2.new(70, 150),
		color = Color3.fromRGB(250, 248, 240), stroke = 3, radius = 3, z = 5 })
	for k = 1, 4 do
		local crease = TaskPanel.box(sheet, { pos = Vector2.new(18 + k * 9, 20 + k * 26), size = Vector2.new(30, 3), color = Color3.fromRGB(190, 186, 176), rotation = (k % 2) * 30 - 15, z = 6 })
		crease.Active = false
	end
	local grip = TaskPanel.box(sheet, { pos = Vector2.new(12, 75), size = Vector2.new(10, 60), color = Color3.fromRGB(255, 214, 72), radius = -1, z = 6, transparency = 0.2 })

	-- trappe latérale (couvre l'intérieur tant qu'elle est fermée)
	local door = TaskPanel.box(content, { pos = Vector2.new(300, SHEET_Y), size = Vector2.new(504, 264), color = Color3.fromRGB(176, 178, 170), stroke = 4, radius = 10, z = 10 })
	TaskPanel.gradient(door, Color3.fromRGB(206, 208, 200), Color3.fromRGB(150, 152, 146))
	TaskPanel.box(door, { pos = Vector2.new(470, 132), size = Vector2.new(22, 90), color = Color3.fromRGB(70, 74, 80), stroke = 3, radius = 8, z = 11 })
	TaskPanel.text(door, "A", Vector2.new(60, 50), Vector2.new(60, 60), 48, Color3.fromRGB(70, 74, 80), 11).TextStrokeTransparency = 1

	-- jauge de tension (vitesse de traction)
	local gaugeBack = TaskPanel.box(content, { pos = Vector2.new(W - 40, SHEET_Y), size = Vector2.new(30, 220), color = Color3.fromRGB(40, 42, 46), stroke = 3, radius = 8, z = 3 })
	local _ = gaugeBack
	local gauge = TaskPanel.box(content, { pos = Vector2.new(W - 40, SHEET_Y + 106), anchor = Vector2.new(0.5, 1), size = Vector2.new(20, 0),
		color = Color3.fromRGB(90, 220, 110), radius = 6, z = 4 })
	TaskPanel.text(content, "TENSION", Vector2.new(W - 40, SHEET_Y - 128), Vector2.new(90, 20), 16, nil, 4)

	local hint = TaskPanel.text(content, "Open the side hatch", Vector2.new(W / 2, 38), Vector2.new(W - 60, 32), 24, nil, 50)

	local hatch = false
	local pulled = 0
	local dragging = false
	local grabX, grabPulled = 0, 0
	local speed = 0
	local lastPulled, lastSound = 0, 0
	local done = false

	local function render()
		sheet.Size = UDim2.fromOffset(70 + pulled * LENGTH, 150)
	end
	render()

	local function openHatch()
		if hatch then return end
		hatch = true
		ctx.sound("snap", 0.5, 0.9)
		ctx.sound("toggle", 0.4, 0.8)
		TweenService:Create(door, TweenInfo.new(0.35, Enum.EasingStyle.Back, Enum.EasingDirection.In),
			{ Position = UDim2.fromOffset(300, H + 200), Rotation = -8 }):Play()
		hint.Text = "Grab the sheet and pull it out gently"
		ctx.input("hatch")
	end

	local function tear(toPulled: number)
		dragging = false
		ctx.sound("plasticRip", 0.6, 1.1)
		ctx.sound("paperGrab", 0.5, 0.8)
		panel.shake(10)
		panel.flash(Color3.fromRGB(255, 240, 230))
		-- morceau arraché qui s'envole
		local scrap = TaskPanel.box(content, { pos = Vector2.new(ROLLER_X - (70 + pulled * LENGTH) + 40, SHEET_Y), size = Vector2.new(80, 140),
			color = Color3.fromRGB(250, 248, 240), stroke = 3, radius = 3, z = 20 })
		TweenService:Create(scrap, TweenInfo.new(0.7), { Position = UDim2.fromOffset(60, H + 120), Rotation = -60 }):Play()
		task.delay(0.75, function() scrap:Destroy() end)
		pulled = toPulled
		lastPulled = toPulled
		render()
		hint.Text = "Too fast! It tore. Pull the rest out gently"
		hint.TextColor3 = Color3.fromRGB(255, 200, 90)
	end

	local stop = Pointer.listen({
		down = function(screen)
			if done then return end
			local p = panel.toLocal(screen)
			if not hatch then
				if math.abs(p.X - 300) < 252 and math.abs(p.Y - SHEET_Y) < 132 then
					openHatch()
				end
				return
			end
			local left = ROLLER_X - (70 + pulled * LENGTH)
			if p.X >= left - 20 and p.X <= ROLLER_X and math.abs(p.Y - SHEET_Y) < 80 then
				dragging = true
				grabX, grabPulled = p.X, pulled
				ctx.sound("paperGrab", 0.35, 1.1)
			end
		end,
		move = function(screen)
			if not dragging then return end
			local p = panel.toLocal(screen)
			local value = math.clamp(grabPulled + (grabX - p.X) / LENGTH, 0, 1)
			if value > pulled then
				pulled = value
				render()
			end
		end,
		up = function()
			dragging = false
		end,
	})

	local step = RunService.RenderStepped:Connect(function(dt)
		-- vitesse estimée (lissée) pour la jauge ; le serveur décide de la déchirure
		local instant = (pulled - lastPulled) / math.max(dt, 1 / 120)
		lastPulled = pulled
		speed = speed + (instant - speed) * math.min(1, dt * 10)
		local ratio = math.clamp(speed / TEAR_SPEED, 0, 1.2)
		gauge.Size = UDim2.fromOffset(20, math.min(212, ratio * 180))
		gauge.BackgroundColor3 = if ratio > 0.85 then Color3.fromRGB(230, 60, 40)
			elseif ratio > 0.55 then Color3.fromRGB(240, 190, 60) else Color3.fromRGB(90, 220, 110)
		if dragging then
			ctx.sample(pulled)
			if pulled > 0 and os.clock() - lastSound > 0.35 and instant > 0.05 then
				lastSound = os.clock()
				ctx.sound("paperGrab", 0.2, 0.8 + math.random() * 0.3, 0.4)
			end
			for i, roller in rollers do
				roller.Rotation += (if i == 1 then -1 else 1) * instant * 120 * dt
			end
		end
		lamp.BackgroundTransparency = if done then 0 else (math.sin(os.clock() * 8) > 0 and 0 or 0.6)
		local _ = grip
	end)

	return {
		finishDelay = 1.2,
		sync = function(state: any)
			if typeof(state) ~= "table" then return end
			if state.hatch and not hatch then
				openHatch()
			end
			if state.torn and typeof(state.pulled) == "number" then
				tear(state.pulled)
			end
		end,
		confirm = function()
			done = true
			dragging = false
			hint.Text = ""
			lamp.BackgroundColor3 = Color3.fromRGB(90, 220, 110)
			ctx.sound("paperDrop", 0.5, 1)
			TweenService:Create(sheet, TweenInfo.new(0.4), { Position = UDim2.fromOffset(-200, SHEET_Y - 40), Rotation = -20 }):Play()
			panel.stamp("DONE!")
		end,
		stop = function()
			stop()
			step:Disconnect()
			panel.close()
		end,
	}
end

return Module
