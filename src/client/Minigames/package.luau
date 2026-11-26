--!strict
-- Inspect Suspicious Packages, en panneau 2D façon Among Us.
-- 1. Promener le stéthoscope sur le colis : le battement s'accélère près de la
--    source du bruit (intensité donnée par le serveur). Rester dessus 1 s.
-- 2. Couper le scotch au cutter, de gauche à droite, sans quitter la bande.
-- 3. Le colis s'ouvre sur son contenu absurde. Le serveur garde la position du
--    bruit et valide la découpe (GestureRules.package).

local RunService = game:GetService("RunService")
local TweenService = game:GetService("TweenService")

local Pointer = require(script.Parent.Pointer)
local TaskPanel = require(script.Parent.Parent:WaitForChild("UI"):WaitForChild("TaskPanel")) :: any

local Module = {}
Module.mode = "panel"

local W, H = 620, 540
local BOX_C = Vector2.new(W / 2, 270)
local BOX = Vector2.new(420, 260)

function Module.start(ctx: any)
	local caption = TaskPanel.zoneName(ctx.model) or "Stockroom"
	local panel = TaskPanel.open({ width = W, height = H, caption = caption, screen = Color3.fromRGB(72, 64, 54) })
	panel.onClose(ctx.close)
	local content = panel.content
	local contentText: string = ctx.payload.content or "something"

	local table_ = TaskPanel.box(content, { pos = Vector2.new(W / 2, H / 2), size = Vector2.new(W, H), color = Color3.fromRGB(120, 86, 56), z = 1 })
	TaskPanel.gradient(table_, Color3.fromRGB(140, 100, 64), Color3.fromRGB(96, 68, 44))

	-- colis
	local box = TaskPanel.box(content, { pos = BOX_C, size = BOX, color = Color3.fromRGB(190, 146, 92), stroke = 5, radius = 10, z = 3 })
	TaskPanel.gradient(box, Color3.fromRGB(206, 162, 104), Color3.fromRGB(168, 126, 78))
	local label = TaskPanel.box(box, { pos = Vector2.new(320, 60), size = Vector2.new(130, 70), color = Color3.fromRGB(250, 246, 232), stroke = 2, rotation = -6, z = 4 })
	TaskPanel.text(label, "FRAGILE\nDO NOT\nSHAKE", Vector2.new(65, 35), Vector2.new(120, 64), 16, Color3.fromRGB(180, 40, 30), 5).TextStrokeTransparency = 1
	local tape = TaskPanel.box(box, { pos = Vector2.new(BOX.X / 2, BOX.Y / 2), size = Vector2.new(BOX.X, 36), color = Color3.fromRGB(226, 208, 160), transparency = 0.1, z = 5 })
	local cutLine = TaskPanel.box(box, { pos = Vector2.new(0, BOX.Y / 2), anchor = Vector2.new(0, 0.5), size = Vector2.new(0, 4), color = Color3.fromRGB(40, 30, 20), z = 6 })
	for i = 0, 13 do
		TaskPanel.box(tape, { pos = Vector2.new(15 + i * 30, 18), size = Vector2.new(14, 3), color = Color3.fromRGB(120, 100, 70), z = 6 }).Active = false
	end
	local mark = TaskPanel.text(box, "X", Vector2.zero, Vector2.new(50, 50), 44, Color3.fromRGB(200, 40, 30), 7)
	mark.Visible = false

	-- outil qui suit le pointeur (stéthoscope puis cutter)
	local tool = Instance.new("Frame")
	tool.BackgroundTransparency = 1
	tool.Size = UDim2.fromOffset(1, 1)
	tool.ZIndex = 20
	tool.Parent = content
	local scope = TaskPanel.circle(tool, Vector2.zero, 54, Color3.fromRGB(190, 196, 204), 4, 20)
	TaskPanel.circle(scope, Vector2.new(27, 27), 26, Color3.fromRGB(60, 64, 70), 2, 21)
	local cutter = TaskPanel.box(tool, { pos = Vector2.new(20, -26), size = Vector2.new(22, 70), color = Color3.fromRGB(240, 180, 40), stroke = 3, radius = 6, rotation = 35, z = 20 })
	TaskPanel.box(cutter, { pos = Vector2.new(11, -6), size = Vector2.new(10, 18), color = Color3.fromRGB(220, 224, 230), stroke = 2, z = 21 })
	cutter.Visible = false

	-- indicateur de battement
	local pulse = TaskPanel.circle(content, Vector2.new(70, 70), 50, Color3.fromRGB(200, 40, 40), 3, 4)
	TaskPanel.text(content, "NOISE", Vector2.new(70, 112), Vector2.new(80, 20), 16, nil, 4)
	local hint = TaskPanel.text(content, "Listen: find where the noise comes from", Vector2.new(W / 2, 470), Vector2.new(W - 40, 30), 22, nil, 50)

	local stage = "listen"
	local intensity = 0
	local pressed = false
	local position = Vector2.new(W / 2, 470)
	local cut = 0
	local done = false
	local beatClock = 0

	local function toBox(p: Vector2): Vector2
		return Vector2.new((p.X - (BOX_C.X - BOX.X / 2)) / BOX.X, (p.Y - (BOX_C.Y - BOX.Y / 2)) / BOX.Y)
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
		end,
	})

	local step = RunService.RenderStepped:Connect(function(dt)
		tool.Position = UDim2.fromOffset(position.X, position.Y)
		if done then return end
		local inBox = toBox(position)
		if stage == "listen" then
			ctx.sample({ s = "listen", x = inBox.X, y = inBox.Y })
			-- battement d'autant plus rapide que le bruit est proche
			beatClock += dt * (1 + intensity * 7)
			if beatClock >= 1 then
				beatClock = 0
				pulse.Size = UDim2.fromOffset(70, 70)
				TweenService:Create(pulse, TweenInfo.new(0.25), { Size = UDim2.fromOffset(50, 50) }):Play()
				ctx.sound("binKnock", 0.15 + intensity * 0.35, 0.8 + intensity * 0.6, 0.3)
			end
		elseif stage == "cut" and pressed then
			ctx.sample({ s = "cut", x = inBox.X, y = inBox.Y })
		end
	end)

	return {
		finishDelay = 2.2,
		sync = function(state: any)
			if typeof(state) ~= "table" then return end
			if typeof(state.intensity) == "number" then
				intensity = state.intensity
			end
			if state.stage == "cut" and stage ~= "cut" then
				stage = "cut"
				local spot = state.spot
				if typeof(spot) == "table" then
					mark.Position = UDim2.fromOffset(spot[1] * BOX.X, spot[2] * BOX.Y)
					mark.Visible = true
				end
				ctx.sound("creatureGrowl", 0.5, 1.3)
				panel.shake(6)
				scope.Visible = false
				cutter.Visible = true
				hint.Text = "Found it! Now cut the tape from left to right, steady"
			end
			if typeof(state.cut) == "number" then
				if state.cut > cut + 0.02 then
					ctx.sound("plasticRip", 0.2, 1.5, 0.25)
				end
				cut = state.cut
				cutLine.Size = UDim2.fromOffset(BOX.X * cut, 4)
			end
			if state.slipped then
				ctx.sound("denied", 0.4)
				hint.Text = "You slipped off the tape! Start again from the left"
				hint.TextColor3 = Color3.fromRGB(255, 200, 90)
			end
		end,
		confirm = function()
			done = true
			hint.Text = ""
			cutLine.Size = UDim2.fromOffset(BOX.X, 4)
			cutter.Visible = false
			ctx.sound("plasticRip", 0.6, 1)
			TweenService:Create(tape, TweenInfo.new(0.3), { BackgroundTransparency = 1 }):Play()
			-- le colis s'ouvre : révélation du contenu
			local reveal = TaskPanel.box(content, { pos = Vector2.new(W / 2, 455), size = Vector2.new(460, 90), color = Color3.fromRGB(30, 26, 22), stroke = 4, radius = 12, z = 30 })
			local inside = TaskPanel.text(reveal, "It's " .. contentText .. "!", Vector2.new(230, 45), Vector2.new(430, 80), 26, Color3.fromRGB(255, 220, 120), 31)
			inside.TextWrapped = true
			reveal.Size = UDim2.fromOffset(10, 10)
			TweenService:Create(reveal, TweenInfo.new(0.35, Enum.EasingStyle.Back), { Size = UDim2.fromOffset(460, 90) }):Play()
			ctx.sound("creatureGlop", 0.5, 1)
			task.delay(1.2, function()
				panel.stamp("CLEARED!")
			end)
		end,
		stop = function()
			stop()
			step:Disconnect()
			panel.close()
		end,
	}
end

return Module
