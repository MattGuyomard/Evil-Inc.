--!strict
-- Straighten a Crooked Frame, en panneau 2D façon Among Us.
-- Le tableau est de travers sur le mur ; un grand niveau à bulle est posé dessus.
-- Glisser à gauche/droite (ou ← →) pour le faire pivoter ; relâcher quand la
-- bulle est entre les repères. Le serveur vérifie l'angle (± 1,5°).

local RunService = game:GetService("RunService")
local TweenService = game:GetService("TweenService")
local UserInputService = game:GetService("UserInputService")

local Pointer = require(script.Parent.Pointer)
local TaskPanel = require(script.Parent.Parent:WaitForChild("UI"):WaitForChild("TaskPanel")) :: any

local Module = {}
Module.mode = "panel"

local W, H = 560, 560
local TOLERANCE = 1.5

local ART = {
	Portrait = { canvas = Color3.fromRGB(70, 52, 44), accent = Color3.fromRGB(210, 170, 110), title = "THE FOUNDER" },
	DominationPoster = { canvas = Color3.fromRGB(176, 42, 34), accent = Color3.fromRGB(30, 20, 20), title = "DOMINATION" },
	HenchPoster = { canvas = Color3.fromRGB(40, 70, 110), accent = Color3.fromRGB(240, 220, 160), title = "WE'RE HIRING" },
	SoulPoster = { canvas = Color3.fromRGB(60, 40, 80), accent = Color3.fromRGB(230, 120, 200), title = "YOUR SOUL" },
}

function Module.start(ctx: any)
	local model: Model = ctx.model
	local caption = TaskPanel.zoneName(model) or "Frame"
	local panel = TaskPanel.open({ width = W, height = H, caption = caption, screen = Color3.fromRGB(96, 58, 42) })
	panel.onClose(ctx.close)
	local content = panel.content
	local tilt = if typeof(ctx.payload.angle) == "number" then ctx.payload.angle else 10

	-- mur lambrissé
	local wall = TaskPanel.box(content, { pos = Vector2.new(W / 2, H / 2), size = Vector2.new(W, H), color = Color3.fromRGB(96, 58, 42), z = 1 })
	TaskPanel.gradient(wall, Color3.fromRGB(112, 70, 50), Color3.fromRGB(76, 46, 32))
	for x = 35, W, 70 do
		local plank = TaskPanel.box(content, { pos = Vector2.new(x, H / 2), size = Vector2.new(3, H), color = Color3.fromRGB(64, 38, 28), z = 1 })
		plank.Active = false
	end
	TaskPanel.circle(content, Vector2.new(W / 2, 150), 14, Color3.fromRGB(200, 200, 206), 3, 2) -- clou

	-- tableau (pivote autour du clou)
	local art = ART[model.Name] or ART.Portrait
	local frame = TaskPanel.box(content, { pos = Vector2.new(W / 2, 320), size = Vector2.new(290, 330), color = Color3.fromRGB(176, 132, 64), stroke = 5, radius = 6, z = 5 })
	TaskPanel.gradient(frame, Color3.fromRGB(214, 170, 90), Color3.fromRGB(150, 108, 50), 45)
	local canvas = TaskPanel.box(frame, { pos = Vector2.new(145, 165), size = Vector2.new(236, 276), color = art.canvas, stroke = 3, z = 6 })
	if model.Name == "Portrait" then
		TaskPanel.circle(canvas, Vector2.new(118, 110), 90, Color3.fromRGB(226, 196, 160), 3, 7)
		TaskPanel.box(canvas, { pos = Vector2.new(118, 230), size = Vector2.new(170, 110), color = Color3.fromRGB(30, 26, 30), stroke = 3, radius = 30, z = 7 })
		TaskPanel.box(canvas, { pos = Vector2.new(118, 92), size = Vector2.new(70, 10), color = Color3.fromRGB(40, 30, 30), radius = -1, z = 8 })
		TaskPanel.box(canvas, { pos = Vector2.new(118, 132), size = Vector2.new(46, 8), color = Color3.fromRGB(120, 40, 40), radius = -1, z = 8 })
	else
		for k = 0, 5 do
			local h = 40 + ((k * 37) % 90)
			TaskPanel.box(canvas, { pos = Vector2.new(20 + k * 39, 200), anchor = Vector2.new(0.5, 1), size = Vector2.new(34, h), color = art.accent, z = 7 })
		end
		TaskPanel.circle(canvas, Vector2.new(70, 70), 60, Color3.fromRGB(250, 220, 170), 0, 7)
	end
	TaskPanel.text(canvas, art.title, Vector2.new(118, 250), Vector2.new(220, 36), 24, Color3.fromRGB(250, 240, 220), 9)
	-- ficelle du clou
	local stringL = TaskPanel.line(content, Vector2.new(W / 2, 150), Vector2.new(W / 2 - 100, 170), 3, Color3.fromRGB(40, 30, 24), 0, 4)
	local stringR = TaskPanel.line(content, Vector2.new(W / 2, 150), Vector2.new(W / 2 + 100, 170), 3, Color3.fromRGB(40, 30, 24), 0, 4)

	-- niveau à bulle (fixé sur le cadre)
	local level = TaskPanel.box(content, { pos = Vector2.new(W / 2, 140), size = Vector2.new(300, 46), color = Color3.fromRGB(240, 196, 60), stroke = 4, radius = 10, z = 20 })
	local vial = TaskPanel.box(level, { pos = Vector2.new(150, 23), size = Vector2.new(170, 26), color = Color3.fromRGB(180, 230, 150), stroke = 3, radius = -1, z = 21 })
	for _, x in { 70, 100 } do
		TaskPanel.box(vial, { pos = Vector2.new(x, 13), size = Vector2.new(4, 30), color = Color3.fromRGB(20, 20, 20), z = 23 })
	end
	local bubble = TaskPanel.circle(vial, Vector2.new(85, 13), 22, Color3.fromRGB(250, 255, 245), 2, 22)
	local hint = TaskPanel.text(content, "Drag left or right to straighten the frame", Vector2.new(W / 2, 40), Vector2.new(W - 40, 36), 24, nil, 50)

	local function render()
		local rotation = -tilt
		frame.Rotation = rotation
		local pivot = Vector2.new(W / 2, 150)
		local function rotate(offset: Vector2): Vector2
			local r = math.rad(rotation)
			return pivot + Vector2.new(offset.X * math.cos(r) - offset.Y * math.sin(r), offset.X * math.sin(r) + offset.Y * math.cos(r))
		end
		frame.Position = UDim2.fromOffset(rotate(Vector2.new(0, 170)).X, rotate(Vector2.new(0, 170)).Y)
		TaskPanel.setLine(stringL, pivot, rotate(Vector2.new(-110, 20)), 3)
		TaskPanel.setLine(stringR, pivot, rotate(Vector2.new(110, 20)), 3)
		level.Rotation = rotation
		local top = rotate(Vector2.new(0, -6))
		level.Position = UDim2.fromOffset(top.X, top.Y)
		local offset = math.clamp(tilt / 12, -1, 1) * 70
		bubble.Position = UDim2.fromOffset(85 + offset, 13)
		local good = math.abs(tilt) <= TOLERANCE
		vial.BackgroundColor3 = if good then Color3.fromRGB(120, 230, 110) else Color3.fromRGB(180, 230, 150)
	end
	render()

	local dragging = false
	local lastX = 0
	local submitted = false
	local lastTick = math.floor(tilt / 2)
	local function changed()
		local mark = math.floor(tilt / 2)
		if mark ~= lastTick then
			lastTick = mark
			ctx.sound("clockTick", 0.3, 1.4)
		end
		render()
	end
	local function trySubmit()
		if not submitted and math.abs(tilt) <= TOLERANCE then
			submitted = true
			ctx.submit(tilt)
			task.delay(0.9, function() submitted = false end)
		end
	end
	local stop = Pointer.listen({
		down = function(screen)
			dragging = true
			lastX = screen.X
			ctx.sound("snap", 0.3, 0.8)
		end,
		move = function(screen)
			if dragging and not submitted then
				tilt = math.clamp(tilt - (screen.X - lastX) * 0.06, -25, 25)
				lastX = screen.X
				changed()
			end
		end,
		up = function()
			dragging = false
			trySubmit()
		end,
	})
	local releasedAt = 0
	local step = RunService.RenderStepped:Connect(function(dt)
		if submitted then
			return
		end
		local keys = 0
		if UserInputService:IsKeyDown(Enum.KeyCode.Left) then keys -= 1 end
		if UserInputService:IsKeyDown(Enum.KeyCode.Right) then keys += 1 end
		if keys ~= 0 then
			tilt = math.clamp(tilt - keys * 9 * dt, -25, 25)
			releasedAt = os.clock()
			changed()
		elseif not dragging and releasedAt > 0 and os.clock() - releasedAt > 0.25 then
			releasedAt = 0
			trySubmit()
		end
	end)

	return {
		finishDelay = 1.1,
		confirm = function()
			hint.Text = ""
			tilt = 0
			render()
			ctx.sound("knot", 0.5, 1.2)
			TweenService:Create(level, TweenInfo.new(0.25), { BackgroundColor3 = Color3.fromRGB(120, 230, 110) }):Play()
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
