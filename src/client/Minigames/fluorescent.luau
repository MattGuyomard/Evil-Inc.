--!strict
-- Replace Fluorescent Tubes, en panneau 2D façon Among Us (vue de dessous).
-- 1. Dévisser les 2 vis du capot (3 clics chacune) ; les vis sautent, le capot tombe.
-- 2. Tirer l'ancien tube vers le bas pour le décrocher.
-- 3. Pousser le tube neuf vers le haut, dans les douilles.
-- 4. Tourner la molette d'un quart de tour pour le verrouiller ; il grésille puis s'allume.
-- Chaque geste est montré par une flèche animée. Le serveur suit les étapes
-- (GestureRules.fluorescent) : l'étape 2 envoie un angle 0 → 90 (tirage), l'étape 4
-- un angle 90 → 0 (rotation), comme l'ancien quart de tour.

local RunService = game:GetService("RunService")
local TweenService = game:GetService("TweenService")

local Pointer = require(script.Parent.Pointer)
local TaskPanel = require(script.Parent.Parent:WaitForChild("UI"):WaitForChild("TaskPanel")) :: any

local Module = {}
Module.mode = "panel"

local W, H = 640, 480
local TUBE_Y = 210
local TUBE_W = 420
local SPARE_Y = H - 62
local PULL = 90 -- pixels à tirer pour décrocher l'ancien tube
local SCREWS = { Vector2.new(92, TUBE_Y), Vector2.new(W - 92, TUBE_Y) }
local KNOB = Vector2.new(W / 2, TUBE_Y)

function Module.start(ctx: any)
	local caption = TaskPanel.zoneName(ctx.model) or "Ceiling"
	local panel = TaskPanel.open({ width = W, height = H, caption = caption, screen = Color3.fromRGB(60, 62, 66) })
	panel.onClose(ctx.close)
	local content = panel.content

	-- dalles de plafond
	local ceiling = TaskPanel.box(content, { pos = Vector2.new(W / 2, H / 2), size = Vector2.new(W, H), color = Color3.fromRGB(214, 210, 198), z = 1 })
	TaskPanel.gradient(ceiling, Color3.fromRGB(226, 222, 210), Color3.fromRGB(184, 180, 168))
	for x = 0, W, 160 do
		TaskPanel.box(content, { pos = Vector2.new(x, H / 2), size = Vector2.new(4, H), color = Color3.fromRGB(150, 146, 136), z = 1 }).Active = false
	end
	for y = 0, H, 160 do
		TaskPanel.box(content, { pos = Vector2.new(W / 2, y), size = Vector2.new(W, 4), color = Color3.fromRGB(150, 146, 136), z = 1 }).Active = false
	end

	-- boîtier et douilles
	local housing = TaskPanel.box(content, { pos = Vector2.new(W / 2, TUBE_Y), size = Vector2.new(W - 120, 130), color = Color3.fromRGB(120, 124, 130), stroke = 4, radius = 8, z = 2 })
	TaskPanel.gradient(housing, Color3.fromRGB(150, 154, 160), Color3.fromRGB(96, 100, 106))
	local sockets = {}
	for _, side in { -1, 1 } do
		table.insert(sockets, TaskPanel.box(content, { pos = Vector2.new(W / 2 + side * (TUBE_W / 2 + 18), TUBE_Y), size = Vector2.new(26, 46),
			color = Color3.fromRGB(50, 50, 54), stroke = 3, radius = 4, z = 3 }))
	end
	-- halo de lumière (allumage final)
	local glow = TaskPanel.box(content, { pos = Vector2.new(W / 2, TUBE_Y), size = Vector2.new(TUBE_W + 80, 90), color = Color3.fromRGB(255, 252, 220),
		radius = -1, z = 3, transparency = 1 })

	-- tube (ancien puis neuf)
	local tube = TaskPanel.box(content, { pos = Vector2.new(W / 2, TUBE_Y), size = Vector2.new(TUBE_W, 30), color = Color3.fromRGB(150, 150, 140), stroke = 3, radius = -1, z = 4 })
	local stripe = TaskPanel.box(tube, { pos = Vector2.new(TUBE_W / 2, 10), size = Vector2.new(TUBE_W - 30, 4), color = Color3.fromRGB(255, 255, 255), transparency = 0.4, radius = -1, z = 5 })
	local pins = {}
	for i, x in { 0, TUBE_W } do
		local cap = TaskPanel.circle(tube, Vector2.new(x, 15), 34, Color3.fromRGB(40, 40, 44), 3, 6)
		pins[i] = TaskPanel.box(cap, { pos = Vector2.new(17, 17), size = Vector2.new(24, 5), color = Color3.fromRGB(220, 190, 90), radius = -1, z = 7 })
	end

	-- molette de verrouillage (étape 4)
	local knob = TaskPanel.circle(content, KNOB, 86, Color3.fromRGB(240, 196, 60), 4, 12)
	local _knobBar = TaskPanel.box(knob, { pos = Vector2.new(43, 43), size = Vector2.new(70, 14), color = Color3.fromRGB(120, 86, 20), radius = -1, z = 13 })
	knob.Visible = false

	-- capot diffuseur et vis
	local cover = TaskPanel.box(content, { pos = Vector2.new(W / 2, TUBE_Y), size = Vector2.new(W - 110, 140), color = Color3.fromRGB(246, 246, 240), stroke = 4, radius = 10, z = 8, transparency = 0.12 })
	TaskPanel.gradient(cover, Color3.fromRGB(255, 255, 250), Color3.fromRGB(220, 220, 212))
	local screws, slots = {}, {}
	for i, at in SCREWS do
		screws[i] = TaskPanel.circle(content, at, 44, Color3.fromRGB(190, 192, 198), 3, 9)
		slots[i] = TaskPanel.box(screws[i], { pos = Vector2.new(22, 22), size = Vector2.new(30, 6), color = Color3.fromRGB(70, 72, 78), radius = 2, z = 10 })
	end

	-- tube neuf (en bas)
	local spare = TaskPanel.box(content, { pos = Vector2.new(W / 2, SPARE_Y), size = Vector2.new(TUBE_W, 30), color = Color3.fromRGB(250, 250, 255), stroke = 3, radius = -1, z = 11 })
	spare.Visible = false

	-- flèche animée qui montre le geste
	local arrow = TaskPanel.text(content, "", Vector2.new(W / 2, TUBE_Y + 80), Vector2.new(80, 80), 64, Color3.fromRGB(255, 220, 80), 40)
	arrow.TextStrokeTransparency = 0
	local hint = TaskPanel.text(content, "Unscrew the cover: click each screw", Vector2.new(W / 2, 36), Vector2.new(W - 60, 32), 24, nil, 50)

	local stage = "screws"
	local turns = { 0, 0 }
	local pulled = 0 -- 0 → 90 (étape 2)
	local twist = 90 -- 90 → 0 (étape 4)
	local dragging = false
	local grab = Vector2.zero
	local grabValue = 0
	local lastAngle = 0
	local lastTick = 0
	local alive = true

	-- l'ancien tube clignote faiblement
	task.spawn(function()
		while alive do
			if stage == "screws" or stage == "twistOut" then
				tube.BackgroundColor3 = if math.random() < 0.5 then Color3.fromRGB(150, 150, 140) else Color3.fromRGB(210, 210, 190)
			end
			task.wait(0.08 + math.random() * 0.25)
		end
	end)

	local function spark(at: Vector2)
		for _ = 1, 4 do
			local s = TaskPanel.box(content, { pos = at, size = Vector2.new(6, 6), color = Color3.fromRGB(255, 230, 120), radius = -1, z = 30 })
			TweenService:Create(s, TweenInfo.new(0.35), { Position = UDim2.fromOffset(at.X + math.random(-40, 40), at.Y + math.random(-30, 30)),
				BackgroundTransparency = 1 }):Play()
			task.delay(0.36, function() s:Destroy() end)
		end
	end

	local function setArrow(text: string, at: Vector2)
		arrow.Text = text
		arrow.Position = UDim2.fromOffset(at.X, at.Y)
	end

	local function setStage(newStage: string)
		if newStage == stage then return end
		stage = newStage
		dragging = false
		if stage == "twistOut" then
			ctx.sound("snap", 0.5, 0.8)
			TweenService:Create(cover, TweenInfo.new(0.55, Enum.EasingStyle.Bounce, Enum.EasingDirection.Out),
				{ Position = UDim2.fromOffset(W / 2, H + 120), Rotation = 8, BackgroundTransparency = 1 }):Play()
			hint.Text = "Pull the old tube down to unhook it"
			setArrow("↓", Vector2.new(W / 2, TUBE_Y + 70))
		elseif stage == "remove" then
			ctx.sound("snap", 0.5, 1.2)
			spark(Vector2.new(W / 2 - TUBE_W / 2, TUBE_Y + 40))
			spark(Vector2.new(W / 2 + TUBE_W / 2, TUBE_Y + 40))
			TweenService:Create(tube, TweenInfo.new(0.45, Enum.EasingStyle.Quad, Enum.EasingDirection.In),
				{ Position = UDim2.fromOffset(W / 2, H + 80), Rotation = 12 }):Play()
			ctx.input("remove")
			hint.Text = "Push the new tube up into the sockets"
			spare.Visible = true
			spare.Position = UDim2.fromOffset(W / 2, SPARE_Y + 80)
			TweenService:Create(spare, TweenInfo.new(0.35, Enum.EasingStyle.Back), { Position = UDim2.fromOffset(W / 2, SPARE_Y) }):Play()
			setArrow("↑", Vector2.new(W / 2, SPARE_Y - 70))
		elseif stage == "twistIn" then
			spare.Visible = false
			tube.Rotation = 0
			tube.Position = UDim2.fromOffset(W / 2, TUBE_Y)
			tube.BackgroundColor3 = Color3.fromRGB(240, 240, 248)
			twist = 90
			knob.Visible = true
			knob.Rotation = 0
			hint.Text = "Turn the knob a quarter turn to lock the tube"
			setArrow("→", KNOB + Vector2.new(0, -78)) -- haut de la molette : tourner vers la droite
		end
	end

	local function angleAround(p: Vector2): number
		local d = p - KNOB
		return math.deg(math.atan2(d.Y, d.X))
	end

	local stop = Pointer.listen({
		down = function(screen)
			local p = panel.toLocal(screen)
			if stage == "screws" then
				for i, at in SCREWS do
					if (p - at).Magnitude < 34 and turns[i] < 3 then
						ctx.input(if i == 1 then "s1" else "s2")
						ctx.sound("clockTick", 0.5, 0.9)
					end
				end
			elseif stage == "twistOut" then
				if math.abs(p.Y - TUBE_Y) < 60 then
					dragging, grab, grabValue = true, p, pulled
				end
			elseif stage == "insert" then
				if math.abs(p.Y - SPARE_Y) < 50 then
					dragging, grab = true, p
				end
			elseif stage == "twistIn" then
				if (p - KNOB).Magnitude < 120 then
					dragging = true
					lastAngle = angleAround(p)
				end
			end
		end,
		move = function(screen)
			if not dragging then return end
			local p = panel.toLocal(screen)
			if stage == "twistOut" then
				-- tirer vers le bas décroche le tube (jamais de retour en arrière)
				pulled = math.max(pulled, math.clamp(grabValue + (p.Y - grab.Y) / PULL * 90, 0, 90))
				local drop = pulled / 90 * 60
				tube.Position = UDim2.fromOffset(W / 2, TUBE_Y + drop)
				tube.Rotation = math.sin(os.clock() * 30) * pulled / 90 * 2
				ctx.sample(pulled)
				if math.floor(pulled / 15) ~= lastTick then
					lastTick = math.floor(pulled / 15)
					ctx.sound("clockTick", 0.3, 1.3)
					spark(Vector2.new(W / 2 + (if lastTick % 2 == 0 then -1 else 1) * TUBE_W / 2, TUBE_Y + drop))
				end
			elseif stage == "insert" then
				local y = math.clamp(SPARE_Y + (p.Y - grab.Y), TUBE_Y, SPARE_Y)
				spare.Position = UDim2.fromOffset(W / 2, y)
				if y <= TUBE_Y + 14 then
					-- emboîté dans les douilles
					stage = "inserting"
					dragging = false
					spare.Position = UDim2.fromOffset(W / 2, TUBE_Y)
					ctx.sound("snap", 0.6, 1)
					for _, socket in sockets do
						TweenService:Create(socket, TweenInfo.new(0.12, Enum.EasingStyle.Quad, Enum.EasingDirection.Out, 0, true),
							{ BackgroundColor3 = Color3.fromRGB(240, 196, 60) }):Play()
					end
					arrow.Text = ""
					ctx.input("insert")
				end
			elseif stage == "twistIn" then
				local a = angleAround(p)
				local delta = (a - lastAngle + 180) % 360 - 180
				lastAngle = a
				-- sens horaire : la molette verrouille (jamais de retour en arrière)
				twist = math.clamp(twist - math.max(0, delta), 0, 90)
				knob.Rotation = 90 - twist
				for _, pin in pins do pin.Rotation = twist end
				stripe.Position = UDim2.fromOffset(TUBE_W / 2, 10 + twist / 90 * 10)
				ctx.sample(twist)
				if math.floor(twist / 15) ~= lastTick then
					lastTick = math.floor(twist / 15)
					ctx.sound("clockTick", 0.35, 1.1)
				end
			end
		end,
		up = function()
			dragging = false
			if stage == "insert" then
				TweenService:Create(spare, TweenInfo.new(0.2), { Position = UDim2.fromOffset(W / 2, SPARE_Y) }):Play()
			end
		end,
	})

	-- flèche qui rebondit
	local bob = 0
	local step = RunService.RenderStepped:Connect(function(dt)
		bob += dt
		arrow.TextTransparency = 0.15 + (math.sin(bob * 6) + 1) * 0.2
		arrow.Rotation = if arrow.Text == "→" then math.sin(bob * 4) * 15 else 0
	end)

	return {
		finishDelay = 1.8,
		sync = function(state: any)
			if typeof(state) ~= "table" then return end
			if typeof(state.turns) == "table" then
				for i = 1, 2 do
					local value = state.turns[i]
					if typeof(value) == "number" and value ~= turns[i] then
						turns[i] = value
						slots[i].Rotation = value * 120
						ctx.sound("squeak", 0.25, 1.4, 0.3)
						if value >= 3 then
							-- la vis saute en tournoyant
							TweenService:Create(screws[i], TweenInfo.new(0.45, Enum.EasingStyle.Quad, Enum.EasingDirection.In),
								{ Position = UDim2.fromOffset(SCREWS[i].X + (if i == 1 then -60 else 60), H + 40), Rotation = 540 }):Play()
						end
					end
				end
			end
			if typeof(state.stage) == "string" and state.stage ~= "done" then
				setStage(state.stage)
			end
		end,
		confirm = function()
			stage = "done"
			alive = false
			hint.Text = ""
			arrow.Text = ""
			knob.Visible = false
			task.spawn(function()
				for k = 1, 6 do
					tube.BackgroundColor3 = if k % 2 == 1 then Color3.fromRGB(255, 255, 255) else Color3.fromRGB(150, 150, 150)
					glow.BackgroundTransparency = if k % 2 == 1 then 0.5 else 1
					ctx.sound("keyTap", 0.3, 0.6 + k * 0.1)
					task.wait(0.08)
				end
				tube.BackgroundColor3 = Color3.fromRGB(255, 255, 240)
				TweenService:Create(glow, TweenInfo.new(0.4), { BackgroundTransparency = 0.35, Size = UDim2.fromOffset(TUBE_W + 160, 160) }):Play()
				panel.flash(Color3.fromRGB(255, 255, 235))
				panel.stamp("LIGHTS ON!")
			end)
		end,
		stop = function()
			alive = false
			stop()
			step:Disconnect()
			panel.close()
		end,
	}
end

return Module
