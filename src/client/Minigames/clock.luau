--!strict
-- Set the Wall Clocks, en panneau 2D façon Among Us.
-- Grande horloge Evil Inc. : tirer la grande aiguille autour du cadran jusqu'à
-- l'heure du bureau (afficheur en haut). La petite aiguille suit. Le serveur
-- vérifie l'écart (≤ 3 minutes).

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local TweenService = game:GetService("TweenService")

local OfficeTime = require(ReplicatedStorage.Shared.OfficeTime)
local Pointer = require(script.Parent.Pointer)
local TaskPanel = require(script.Parent.Parent:WaitForChild("UI"):WaitForChild("TaskPanel")) :: any

local Module = {}
Module.mode = "panel"

local W, H = 560, 600
local C = Vector2.new(W / 2, 340)
local R = 220
local TOLERANCE = 3

function Module.start(ctx: any)
	local caption = TaskPanel.zoneName(ctx.model) or "Clock"
	local panel = TaskPanel.open({ width = W, height = H, caption = caption, screen = Color3.fromRGB(96, 58, 42) })
	panel.onClose(ctx.close)
	local content = panel.content
	local stopped = ctx.payload.stopped
	local minutes = if typeof(stopped) == "number" then stopped else 0

	local wall = TaskPanel.box(content, { pos = Vector2.new(W / 2, H / 2), size = Vector2.new(W, H), color = Color3.fromRGB(96, 58, 42), z = 1 })
	TaskPanel.gradient(wall, Color3.fromRGB(112, 70, 50), Color3.fromRGB(76, 46, 32))
	-- afficheur de l'heure du bureau
	local display = TaskPanel.box(content, { pos = Vector2.new(W / 2, 62), size = Vector2.new(300, 72), color = Color3.fromRGB(20, 22, 20), stroke = 4, radius = 12, z = 5 })
	TaskPanel.text(display, "OFFICE TIME", Vector2.new(150, 16), Vector2.new(280, 20), 16, Color3.fromRGB(150, 220, 160), 6)
	local digital = TaskPanel.text(display, "--:--", Vector2.new(150, 46), Vector2.new(280, 40), 40, Color3.fromRGB(120, 255, 150), 6)
	-- cadran
	TaskPanel.circle(content, C, R * 2 + 30, Color3.fromRGB(46, 26, 20), 5, 3)
	local face = TaskPanel.circle(content, C, R * 2, Color3.fromRGB(244, 232, 206), 4, 4)
	TaskPanel.gradient(face, Color3.fromRGB(250, 242, 222), Color3.fromRGB(226, 210, 178))
	for i = 0, 59 do
		local a = math.rad(i * 6)
		local long = i % 5 == 0
		local dir = Vector2.new(math.sin(a), -math.cos(a))
		local tick = TaskPanel.box(content, { pos = C + dir * (R - (if long then 22 else 14)), size = Vector2.new(if long then 8 else 3, if long then 28 else 12),
			color = Color3.fromRGB(30, 24, 22), rotation = i * 6, z = 5 })
		tick.Active = false
		if long then
			local n = if i == 0 then 12 else i / 5
			TaskPanel.text(content, tostring(n), C + dir * (R - 62), Vector2.new(50, 40), 34, Color3.fromRGB(30, 24, 22), 5).TextStrokeTransparency = 1
		end
	end
	TaskPanel.text(content, "EVIL INC.", C + Vector2.new(0, 80), Vector2.new(200, 30), 26, Color3.fromRGB(150, 30, 30), 5).TextStrokeTransparency = 1
	-- aiguilles
	-- une aiguille = un conteneur centré sur l'axe (une GuiObject tourne autour de son centre)
	local function hand(length: number, width: number, z: number): Frame
		local pivot = Instance.new("Frame")
		pivot.BackgroundTransparency = 1
		pivot.AnchorPoint = Vector2.new(0.5, 0.5)
		pivot.Position = UDim2.fromOffset(C.X, C.Y)
		pivot.Size = UDim2.fromOffset(length * 2, length * 2)
		pivot.ZIndex = z
		pivot.Parent = content
		TaskPanel.box(pivot, { pos = Vector2.new(length, length + length * 0.12), anchor = Vector2.new(0.5, 1), size = Vector2.new(width, length * 1.12),
			color = Color3.fromRGB(26, 22, 22), stroke = 2, radius = -1, z = z })
		return pivot
	end
	local hourHand = hand(120, 16, 10)
	local minuteHand = hand(178, 11, 11)
	local grip = TaskPanel.circle(minuteHand, Vector2.new(178, 22), 30, Color3.fromRGB(240, 196, 60), 3, 12)
	TaskPanel.circle(content, C, 30, Color3.fromRGB(150, 30, 30), 3, 13)
	local hint = TaskPanel.text(content, "Set the hour hand, then the minute hand", Vector2.new(W / 2, H - 26), Vector2.new(W - 40, 32), 22, nil, 50)
	local _ = grip

	local function render()
		minuteHand.Rotation = (minutes % 60) * 6
		hourHand.Rotation = (minutes / 60 % 12) * 30
	end
	render()
	local function close(): boolean
		return OfficeTime.dialDifference(minutes, OfficeTime.minutes()) <= TOLERANCE
	end

	local dragging = false
	local dragHour = false -- petite aiguille : 1° = 2 minutes ; grande : 1° = 1/6 minute
	local lastAngle = 0
	local lastTick = math.floor(minutes / 5)
	local submitted = false
	local function angleOf(px: Vector2): number
		local d = px - C
		return math.deg(math.atan2(d.X, -d.Y))
	end
	local stop = Pointer.listen({
		down = function(screen)
			local px = panel.toLocal(screen)
			if (px - C).Magnitude < R + 20 and not submitted then
				dragging = true
				lastAngle = angleOf(px)
				-- quelle aiguille ? la plus proche de l'angle visé (la petite si l'on vise près du centre)
				local function gap(a: number, b: number): number
					return math.abs((a - b + 180) % 360 - 180)
				end
				local minuteAngle = (minutes % 60) * 6
				local hourAngle = (minutes / 60 % 12) * 30
				dragHour = gap(lastAngle, hourAngle) < gap(lastAngle, minuteAngle)
					or ((px - C).Magnitude < 125 and gap(lastAngle, hourAngle) < 25)
				ctx.sound("snap", 0.3, 0.9)
			end
		end,
		move = function(screen)
			if not dragging then
				return
			end
			local px = panel.toLocal(screen)
			if (px - C).Magnitude < 20 then
				return
			end
			local angle = angleOf(px)
			local delta = (angle - lastAngle + 180) % 360 - 180
			lastAngle = angle
			minutes = (minutes + (if dragHour then delta * 2 else delta / 6)) % 720
			render()
			local mark = math.floor(minutes / 5)
			if mark ~= lastTick then
				lastTick = mark
				ctx.sound("clockTick", 0.35, 1 + math.random() * 0.1, 0.3)
			end
		end,
		up = function()
			if dragging and not submitted and close() then
				submitted = true
				ctx.submit(minutes)
				task.delay(0.9, function() submitted = false end)
			end
			dragging = false
		end,
	})
	local step = RunService.Heartbeat:Connect(function()
		digital.Text = OfficeTime.format(OfficeTime.minutes())
		local good = close()
		digital.TextColor3 = if good then Color3.fromRGB(255, 240, 120) else Color3.fromRGB(120, 255, 150)
	end)

	return {
		finishDelay = 1.1,
		confirm = function()
			hint.Text = ""
			ctx.sound("clockTick", 0.6, 1)
			TweenService:Create(face, TweenInfo.new(0.3), { BackgroundColor3 = Color3.fromRGB(220, 255, 210) }):Play()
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
