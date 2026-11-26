--!strict
-- Replace Fluorescent Tubes, en panneau 2D façon Among Us (vue de dessous).
-- 1. Dévisser les 2 vis du capot (3 clics chacune) ; le capot tombe.
-- 2. Glisser vers la droite : quart de tour de l'ancien tube, il se décroche.
-- 3. Cliquer le tube neuf pour le mettre en place.
-- 4. Glisser vers la gauche : quart de tour retour ; il grésille puis s'allume.
-- Le serveur suit chaque étape (GestureRules.fluorescent) ; l'affichage suit ses
-- instantanés (tours de vis, étape).

local TweenService = game:GetService("TweenService")

local Pointer = require(script.Parent.Pointer)
local TaskPanel = require(script.Parent.Parent:WaitForChild("UI"):WaitForChild("TaskPanel")) :: any

local Module = {}
Module.mode = "panel"

local W, H = 640, 460
local TUBE_Y = 220
local TUBE_W = 420
local SCREWS = { Vector2.new(92, TUBE_Y), Vector2.new(W - 92, TUBE_Y) }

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

	-- boîtier
	local housing = TaskPanel.box(content, { pos = Vector2.new(W / 2, TUBE_Y), size = Vector2.new(W - 120, 130), color = Color3.fromRGB(120, 124, 130), stroke = 4, radius = 8, z = 2 })
	TaskPanel.gradient(housing, Color3.fromRGB(150, 154, 160), Color3.fromRGB(96, 100, 106))
	for _, side in { -1, 1 } do
		TaskPanel.box(content, { pos = Vector2.new(W / 2 + side * (TUBE_W / 2 + 18), TUBE_Y), size = Vector2.new(26, 46), color = Color3.fromRGB(50, 50, 54), stroke = 3, radius = 4, z = 3 })
	end

	-- tube (ancien puis neuf), avec deux embouts dont l'ergot tourne avec l'angle
	local tube = TaskPanel.box(content, { pos = Vector2.new(W / 2, TUBE_Y), size = Vector2.new(TUBE_W, 30), color = Color3.fromRGB(150, 150, 140), stroke = 3, radius = -1, z = 4 })
	local stripe = TaskPanel.box(tube, { pos = Vector2.new(TUBE_W / 2, 10), size = Vector2.new(TUBE_W - 30, 4), color = Color3.fromRGB(255, 255, 255), transparency = 0.4, radius = -1, z = 5 })
	local pins = {}
	for i, x in { 0, TUBE_W } do
		local cap = TaskPanel.circle(tube, Vector2.new(x, 15), 34, Color3.fromRGB(40, 40, 44), 3, 6)
		pins[i] = TaskPanel.box(cap, { pos = Vector2.new(17, 17), size = Vector2.new(24, 5), color = Color3.fromRGB(220, 190, 90), radius = -1, z = 7 })
	end

	-- capot diffuseur et vis
	local cover = TaskPanel.box(content, { pos = Vector2.new(W / 2, TUBE_Y), size = Vector2.new(W - 110, 140), color = Color3.fromRGB(246, 246, 240), stroke = 4, radius = 10, z = 8, transparency = 0.12 })
	TaskPanel.gradient(cover, Color3.fromRGB(255, 255, 250), Color3.fromRGB(220, 220, 212))
	local screws, slots = {}, {}
	for i, at in SCREWS do
		screws[i] = TaskPanel.circle(content, at, 44, Color3.fromRGB(190, 192, 198), 3, 9)
		slots[i] = TaskPanel.box(screws[i], { pos = Vector2.new(22, 22), size = Vector2.new(30, 6), color = Color3.fromRGB(70, 72, 78), radius = 2, z = 10 })
	end

	-- tube neuf dans son carton (en bas)
	local spare = TaskPanel.box(content, { pos = Vector2.new(W / 2, H - 58), size = Vector2.new(TUBE_W, 30), color = Color3.fromRGB(250, 250, 255), stroke = 3, radius = -1, z = 4, transparency = 1 })
	local spareStroke = spare:FindFirstChildOfClass("UIStroke")
	if spareStroke then spareStroke.Transparency = 1 end

	local hint = TaskPanel.text(content, "Unscrew the cover (click each screw)", Vector2.new(W / 2, 38), Vector2.new(W - 60, 32), 24, nil, 50)

	local stage = "screws"
	local turns = { 0, 0 }
	local angle = 0
	local dragging = false
	local grabX, grabAngle = 0, 0
	local lastTick = 0
	local flickerAlive = true

	-- l'ancien tube clignote faiblement
	task.spawn(function()
		while flickerAlive do
			if stage ~= "twistIn" and stage ~= "done" then
				tube.BackgroundColor3 = if math.random() < 0.5 then Color3.fromRGB(150, 150, 140) else Color3.fromRGB(210, 210, 190)
			end
			task.wait(0.08 + math.random() * 0.25)
		end
	end)

	local function renderAngle()
		for _, pin in pins do
			pin.Rotation = angle
		end
		stripe.Position = UDim2.fromOffset(TUBE_W / 2, 10 + angle / 90 * 10)
	end

	local function setStage(newStage: string)
		if newStage == stage then return end
		stage = newStage
		if stage == "twistOut" then
			ctx.sound("snap", 0.5, 0.8)
			TweenService:Create(cover, TweenInfo.new(0.5, Enum.EasingStyle.Quad, Enum.EasingDirection.In),
				{ Position = UDim2.fromOffset(W / 2, H + 120), Rotation = 6, BackgroundTransparency = 1 }):Play()
			for _, screw in screws do
				screw.Visible = false
			end
			hint.Text = "Drag right: give the old tube a quarter turn"
		elseif stage == "remove" then
			dragging = false
			ctx.sound("snap", 0.5, 1.2)
			TweenService:Create(tube, TweenInfo.new(0.4, Enum.EasingStyle.Quad, Enum.EasingDirection.In),
				{ Position = UDim2.fromOffset(W / 2, H + 60) }):Play()
			ctx.input("remove")
			hint.Text = "Click the new tube to fit it"
			spare.BackgroundTransparency = 0
			if spareStroke then spareStroke.Transparency = 0 end
		elseif stage == "twistIn" then
			angle = 90
			tube.Position = UDim2.fromOffset(W / 2, TUBE_Y)
			tube.BackgroundColor3 = Color3.fromRGB(240, 240, 248)
			renderAngle()
			hint.Text = "Drag left: lock it with a quarter turn back"
		end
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
			elseif stage == "twistOut" or stage == "twistIn" then
				dragging = true
				grabX, grabAngle = p.X, angle
			elseif stage == "insert" then
				if math.abs(p.Y - (H - 58)) < 40 then
					stage = "inserting"
					ctx.sound("toggle", 0.5, 1)
					spare.BackgroundTransparency = 1
					if spareStroke then spareStroke.Transparency = 1 end
					tube.Position = UDim2.fromOffset(W / 2, H - 58)
					tube.BackgroundColor3 = Color3.fromRGB(240, 240, 248)
					angle = 90
					renderAngle()
					TweenService:Create(tube, TweenInfo.new(0.35, Enum.EasingStyle.Back), { Position = UDim2.fromOffset(W / 2, TUBE_Y) }):Play()
					ctx.input("insert")
				end
			end
		end,
		move = function(screen)
			if not dragging then return end
			local p = panel.toLocal(screen)
			local value = math.clamp(grabAngle + (p.X - grabX) * 0.4, 0, 90)
			if stage == "twistOut" then
				angle = math.max(angle, value)
			elseif stage == "twistIn" then
				angle = math.min(angle, value)
			else
				return
			end
			renderAngle()
			ctx.sample(angle)
			if math.floor(angle / 15) ~= lastTick then
				lastTick = math.floor(angle / 15)
				ctx.sound("clockTick", 0.3, 1.3)
			end
		end,
		up = function()
			dragging = false
		end,
	})

	return {
		finishDelay = 1.6,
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
							TweenService:Create(screws[i], TweenInfo.new(0.25), { BackgroundTransparency = 1, Size = UDim2.fromOffset(10, 10) }):Play()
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
			flickerAlive = false
			hint.Text = ""
			-- grésillement puis allumage franc
			task.spawn(function()
				for k = 1, 5 do
					tube.BackgroundColor3 = if k % 2 == 1 then Color3.fromRGB(255, 255, 255) else Color3.fromRGB(150, 150, 150)
					ctx.sound("keyTap", 0.3, 0.6 + k * 0.1)
					task.wait(0.09)
				end
				tube.BackgroundColor3 = Color3.fromRGB(255, 255, 240)
				panel.flash(Color3.fromRGB(255, 255, 235))
				panel.stamp("LIGHTS ON!")
			end)
		end,
		stop = function()
			flickerAlive = false
			stop()
			panel.close()
		end,
	}
end

return Module
