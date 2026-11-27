--!strict
-- Reboot the Espresso Machine, en panneau 2D façon Among Us.
-- Manomètre de la chaudière : maintenir le clic (ou Espace) ouvre la vanne et
-- fait monter la pression ; il faut garder l'aiguille dans la zone verte jusqu'à
-- remplir l'anneau de stabilité. Trop de pression : la soupape lâche.
-- Le serveur simule la pression (GestureRules.gauge).

local RunService = game:GetService("RunService")
local TweenService = game:GetService("TweenService")
local UserInputService = game:GetService("UserInputService")

local Pointer = require(script.Parent.Pointer)
local TaskPanel = require(script.Parent.Parent:WaitForChild("UI"):WaitForChild("TaskPanel")) :: any

local Module = {}
Module.mode = "panel"

local W, H = 560, 580
local C = Vector2.new(W / 2, 250)
local R = 170

function Module.start(ctx: any)
	local caption = TaskPanel.zoneName(ctx.model) or "Break Room"
	local panel = TaskPanel.open({ width = W, height = H, caption = caption, screen = Color3.fromRGB(70, 70, 76) })
	panel.onClose(ctx.close)
	local content = panel.content
	local zone = ctx.payload.zone
	local low = if typeof(zone) == "table" and typeof(zone[1]) == "number" then zone[1] else 0.5
	local high = if typeof(zone) == "table" and typeof(zone[2]) == "number" then zone[2] else low + 0.16

	-- façade chromée de la machine
	local chrome = TaskPanel.box(content, { pos = Vector2.new(W / 2, H / 2), size = Vector2.new(W, H), color = Color3.fromRGB(150, 154, 160), z = 1 })
	TaskPanel.gradient(chrome, Color3.fromRGB(200, 204, 210), Color3.fromRGB(110, 114, 120), 0)
	-- manomètre
	TaskPanel.circle(content, C, R * 2 + 40, Color3.fromRGB(176, 140, 70), 5, 2)
	local dial = TaskPanel.circle(content, C, R * 2, Color3.fromRGB(246, 240, 226), 4, 3)
	local _ = dial
	for i = 0, 24 do
		local value = i / 24
		local angle = math.rad(-120 + 240 * value)
		local dir = Vector2.new(math.sin(angle), -math.cos(angle))
		local color = if value >= low and value <= high then Color3.fromRGB(60, 190, 80)
			elseif value > 0.9 then Color3.fromRGB(220, 50, 40) else Color3.fromRGB(40, 36, 34)
		local tick = TaskPanel.box(content, { pos = C + dir * (R - 24), size = Vector2.new(if i % 4 == 0 then 10 else 6, if value >= low and value <= high then 34 else 22),
			color = color, rotation = math.deg(angle), z = 4 })
		tick.Active = false
	end
	TaskPanel.text(content, "PRESSURE", C + Vector2.new(0, 60), Vector2.new(200, 30), 24, Color3.fromRGB(60, 50, 44), 5).TextStrokeTransparency = 1
	-- aiguille dans un conteneur centré sur l'axe (rotation autour du centre du cadran)
	local needle = Instance.new("Frame")
	needle.BackgroundTransparency = 1
	needle.AnchorPoint = Vector2.new(0.5, 0.5)
	needle.Position = UDim2.fromOffset(C.X, C.Y)
	needle.Size = UDim2.fromOffset((R - 20) * 2, (R - 20) * 2)
	needle.ZIndex = 8
	needle.Parent = content
	TaskPanel.box(needle, { pos = Vector2.new(R - 20, R - 20 + 16), anchor = Vector2.new(0.5, 1), size = Vector2.new(10, R - 4), color = Color3.fromRGB(200, 30, 30), stroke = 2, radius = -1, z = 8 })
	TaskPanel.circle(content, C, 34, Color3.fromRGB(40, 36, 34), 3, 9)
	-- anneau de stabilité (8 segments)
	local segments: { Frame } = {}
	for i = 1, 8 do
		local angle = math.rad(i * 45 - 22.5)
		local dir = Vector2.new(math.sin(angle), -math.cos(angle))
		segments[i] = TaskPanel.box(content, { pos = C + dir * (R + 46), size = Vector2.new(46, 16), color = Color3.fromRGB(70, 70, 76), stroke = 3, radius = 6, rotation = math.deg(angle) + 90, z = 3 })
	end
	-- vanne
	local valve = TaskPanel.circle(content, Vector2.new(W / 2, 495), 120, Color3.fromRGB(200, 40, 40), 5, 10)
	for k = 0, 2 do
		TaskPanel.box(valve, { pos = Vector2.new(60, 60), size = Vector2.new(110, 16), color = Color3.fromRGB(160, 30, 30), stroke = 3, radius = -1, rotation = k * 60, z = 11 })
	end
	TaskPanel.circle(valve, Vector2.new(60, 60), 34, Color3.fromRGB(230, 230, 236), 3, 12)
	local hint = TaskPanel.text(content, "Hold click: keep the needle in the green", Vector2.new(W / 2, 28), Vector2.new(W - 40, 32), 22, nil, 50)

	local pressure, progress = 0.1, 0
	local shown = 0.1 -- aiguille affichée : suit la pression en douceur
	local pressing = false
	local spin = 0
	local hissing = false
	local stop = Pointer.listen({
		down = function() pressing = true end,
		up = function() pressing = false end,
	})
	local steamClock = 0
	local function steam()
		local puff = TaskPanel.circle(content, Vector2.new(W / 2 + 140, 470), 30, Color3.fromRGB(250, 250, 252), 0, 20)
		puff.BackgroundTransparency = 0.2
		TweenService:Create(puff, TweenInfo.new(0.8), { Position = UDim2.fromOffset(W / 2 + 180 + math.random(-20, 20), 360), Size = UDim2.fromOffset(110, 110), BackgroundTransparency = 1 }):Play()
		task.delay(0.85, function() puff:Destroy() end)
	end
	local step = RunService.RenderStepped:Connect(function(dt)
		local held = pressing or UserInputService:IsKeyDown(Enum.KeyCode.Space)
		ctx.sample(held)
		-- prédiction locale (le serveur corrige)
		pressure = math.clamp(pressure + (if held then 0.42 else -0.3) * dt, 0, 1)
		-- lissage : les corrections du serveur et les clics répétés ne font plus sauter l'aiguille
		shown += (pressure - shown) * math.min(1, dt * 12)
		needle.Rotation = -120 + 240 * shown
		if held then
			spin += 260 * dt
			valve.Rotation = spin
			steamClock += dt
			if steamClock > 0.12 then
				steamClock = 0
				steam()
			end
			if not hissing then
				ctx.sound("steam", 0.2, 1.1, 0.8)
			end
		end
		hissing = held
		for i, segment in segments do
			segment.BackgroundColor3 = if progress * 8 >= i then Color3.fromRGB(90, 220, 110) else Color3.fromRGB(70, 70, 76)
		end
	end)

	return {
		finishDelay = 1.2,
		sync = function(state: any)
			if typeof(state) ~= "table" then
				return
			end
			if typeof(state.pressure) == "number" then
				-- la prédiction locale converge vers le serveur sans à-coup
				pressure += (state.pressure - pressure) * 0.35
			end
			if typeof(state.progress) == "number" then
				progress = state.progress
			end
			if state.burst then
				pressure = state.pressure or 0.3
				ctx.sound("steamHiss", 0.6, 1, 1.4)
				panel.shake(12)
				panel.flash(Color3.fromRGB(255, 255, 255))
				hint.Text = "Too much pressure! The valve blew. Easy does it…"
				for _ = 1, 6 do
					steam()
				end
			end
		end,
		confirm = function()
			hint.Text = ""
			pressing = false
			-- tous les segments verts, même si le dernier instantané n'est pas arrivé
			progress = 1
			ctx.sound("brew", 0.6, 1)
			panel.stamp("COFFEE READY!")
		end,
		stop = function()
			stop()
			step:Disconnect()
			panel.close()
		end,
	}
end

return Module
