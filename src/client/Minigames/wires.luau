--!strict
-- Restore Power, en panneau 2D façon Among Us : boîtier électrique, quatre fils
-- de couleur à gauche, quatre bornes mélangées à droite. Glisser chaque fil
-- jusqu'à la borne de sa couleur (étincelles), puis abaisser le levier.
-- Le serveur vérifie les branchements et le levier.

local RunService = game:GetService("RunService")
local TweenService = game:GetService("TweenService")

local Pointer = require(script.Parent.Pointer)
local TaskPanel = require(script.Parent.Parent:WaitForChild("UI"):WaitForChild("TaskPanel")) :: any

local Module = {}
Module.mode = "panel"

local W, H = 600, 600
local WIRE_COLORS = { "Red", "Blue", "Yellow", "Green" }
local PALETTE = {
	Red = Color3.fromRGB(230, 40, 40),
	Blue = Color3.fromRGB(40, 90, 230),
	Yellow = Color3.fromRGB(250, 220, 40),
	Green = Color3.fromRGB(60, 200, 80),
}
local ROWS = { 110, 200, 290, 380 }
local LEFT_X, RIGHT_X = 70, W - 70

function Module.start(ctx: any)
	local caption = TaskPanel.zoneName(ctx.model) or "Facilities"
	local panel = TaskPanel.open({ width = W, height = H, caption = caption, screen = Color3.fromRGB(24, 24, 28) })
	panel.onClose(ctx.close)
	local content = panel.content
	local sockets: { string } = ctx.payload.sockets

	-- fond du boîtier : faisceaux de câbles en vrac
	local back = TaskPanel.box(content, { pos = Vector2.new(W / 2, 250), size = Vector2.new(W - 120, 440), color = Color3.fromRGB(34, 34, 38), stroke = 3, z = 1 })
	TaskPanel.gradient(back, Color3.fromRGB(44, 44, 50), Color3.fromRGB(22, 22, 26))
	for i = 1, 7 do
		local x = 120 + i * 50
		local cable = TaskPanel.box(content, { pos = Vector2.new(x, 250), size = Vector2.new(14, 440), color = ({ Color3.fromRGB(120, 30, 30), Color3.fromRGB(30, 40, 110), Color3.fromRGB(120, 100, 20) })[i % 3 + 1],
			transparency = 0.5, radius = -1, rotation = (i % 2) * 6 - 3, z = 2 })
		cable.Active = false
	end
	-- montants latéraux avec repères jaunes
	for _, x in { LEFT_X - 30, RIGHT_X + 30 } do
		TaskPanel.box(content, { pos = Vector2.new(x, 250), size = Vector2.new(40, 460), color = Color3.fromRGB(70, 72, 80), stroke = 3, z = 3 })
	end
	-- bande de danger en bas
	for k = 0, 14 do
		local stripe = TaskPanel.box(content, { pos = Vector2.new(k * 44, 495), size = Vector2.new(22, 60), color = if k % 2 == 0 then Color3.fromRGB(240, 200, 40) else Color3.fromRGB(20, 20, 20), rotation = 30, z = 3 })
		stripe.Active = false
	end

	type Wire = { color: string, start: Vector2, line: Frame, tip: Frame, socket: number? }
	local wires: { Wire } = {}
	local socketFrames: { Frame } = {}
	local lamps: { Frame } = {}
	for i, row in ROWS do
		-- borne de droite
		local name = sockets[i]
		TaskPanel.box(content, { pos = Vector2.new(RIGHT_X + 30, row - 26), size = Vector2.new(36, 12), color = Color3.fromRGB(240, 200, 40), stroke = 2, z = 4 })
		local socket = TaskPanel.box(content, { pos = Vector2.new(RIGHT_X + 10, row), size = Vector2.new(70, 30), color = PALETTE[name] or Color3.new(1, 1, 1), stroke = 3, radius = 6, z = 5 })
		socketFrames[i] = socket
		local lamp = TaskPanel.circle(content, Vector2.new(RIGHT_X - 40, row), 16, Color3.fromRGB(60, 60, 64), 2, 6)
		lamps[i] = lamp
		-- fil de gauche
		local color = WIRE_COLORS[i]
		TaskPanel.box(content, { pos = Vector2.new(LEFT_X - 30, row - 26), size = Vector2.new(36, 12), color = Color3.fromRGB(240, 200, 40), stroke = 2, z = 4 })
		local start = Vector2.new(LEFT_X, row)
		TaskPanel.box(content, { pos = Vector2.new(LEFT_X - 10, row), size = Vector2.new(70, 30), color = PALETTE[color], stroke = 3, radius = 6, z = 5 })
		local line = TaskPanel.line(content, start, start + Vector2.new(30, 0), 22, PALETTE[color], 3, 7)
		local tip = TaskPanel.box(content, { pos = start + Vector2.new(30, 0), size = Vector2.new(26, 26), color = Color3.fromRGB(200, 120, 60), stroke = 3, radius = 6, z = 8 })
		wires[i] = { color = color, start = start, line = line, tip = tip, socket = nil }
	end

	-- levier
	local slot = TaskPanel.box(content, { pos = Vector2.new(W / 2, 540), size = Vector2.new(30, 90), color = Color3.fromRGB(16, 16, 18), stroke = 3, radius = 10, z = 10 })
	local _ = slot
	local LEVER_TOP, LEVER_BOTTOM = 504, 578
	local knob = TaskPanel.box(content, { pos = Vector2.new(W / 2, LEVER_TOP), size = Vector2.new(78, 34), color = Color3.fromRGB(200, 40, 40), stroke = 4, radius = 10, z = 12 })
	local leverLabel = TaskPanel.text(content, "LEVER", Vector2.new(W / 2 + 90, 540), Vector2.new(100, 24), 20, Color3.fromRGB(200, 200, 200), 12)
	local hint = TaskPanel.text(content, "Connect each wire to the matching color", Vector2.new(W / 2, 34), Vector2.new(W - 60, 34), 24, nil, 50)

	local function allConnected(): boolean
		for _, wire in wires do
			if not wire.socket then return false end
		end
		return true
	end
	local function drawWire(wire: Wire, to: Vector2)
		TaskPanel.setLine(wire.line, wire.start, to, 22)
		wire.tip.Position = UDim2.fromOffset(to.X, to.Y)
	end
	for _, wire in wires do
		drawWire(wire, wire.start + Vector2.new(34, 0))
	end
	local function spark(at: Vector2)
		for _ = 1, 8 do
			local s = TaskPanel.box(content, { pos = at, size = Vector2.new(6, 14), color = Color3.fromRGB(255, 240, 120), radius = -1, rotation = math.random(0, 360), z = 30 })
			local dir = Vector2.new(math.random(-60, 60), math.random(-60, 60))
			TweenService:Create(s, TweenInfo.new(0.25), { Position = UDim2.fromOffset(at.X + dir.X, at.Y + dir.Y), BackgroundTransparency = 1 }):Play()
			task.delay(0.3, function() s:Destroy() end)
		end
	end

	local openedAt = os.clock()
	local confirmed = false
	local held: Wire? = nil
	local leverHeld = false
	local leverY = LEVER_TOP
	local submitted = false
	local stop = Pointer.listen({
		down = function(screen)
			local px = panel.toLocal(screen)
			if allConnected() and (px - Vector2.new(W / 2, leverY)).Magnitude < 60 and not submitted then
				leverHeld = true
				ctx.sound("wireGrab", 0.4)
				return
			end
			for _, wire in wires do
				if not wire.socket and (px - wire.start).Magnitude < 70 then
					held = wire
					ctx.sound("wireGrab", 0.4)
					drawWire(wire, px)
					return
				end
			end
		end,
		move = function(screen)
			local px = panel.toLocal(screen)
			if held then
				drawWire(held, px)
			elseif leverHeld then
				leverY = math.clamp(px.Y, LEVER_TOP, LEVER_BOTTOM)
				knob.Position = UDim2.fromOffset(W / 2, leverY)
			end
		end,
		up = function(screen)
			local px = panel.toLocal(screen)
			local wire = held
			held = nil
			if wire then
				local target: number? = nil
				for i, row in ROWS do
					if (px - Vector2.new(RIGHT_X, row)).Magnitude < 60 then
						target = i
					end
				end
				local taken = false
				for _, other in wires do
					if other.socket == target then taken = true end
				end
				if target and not taken and sockets[target] == wire.color then
					wire.socket = target
					drawWire(wire, Vector2.new(RIGHT_X - 20, ROWS[target]))
					lamps[target].BackgroundColor3 = Color3.fromRGB(120, 255, 120)
					ctx.sound("wireConnect", 0.5)
					spark(Vector2.new(RIGHT_X - 20, ROWS[target]))
					if allConnected() then
						hint.Text = "Pull the lever down!"
						knob.BackgroundColor3 = Color3.fromRGB(80, 200, 90)
						ctx.sound("toggle", 0.5)
					end
				else
					if target then
						ctx.sound("wireWrong", 0.5)
						panel.shake(5)
						spark(px)
					end
					drawWire(wire, wire.start + Vector2.new(34, 0))
				end
			elseif leverHeld then
				leverHeld = false
				if leverY >= LEVER_BOTTOM - 6 and allConnected() and not submitted then
					submitted = true
					ctx.sound("lever", 0.7)
					local connections = {}
					for i, w in wires do
						connections[i] = w.socket
					end
					-- le serveur exige au moins 3 s de geste : on attend si besoin
					task.delay(math.max(0, 3.2 - (os.clock() - openedAt)), function()
						ctx.submit({ connections = connections, lever = true })
					end)
				else
					leverY = LEVER_TOP
					TweenService:Create(knob, TweenInfo.new(0.15, Enum.EasingStyle.Back), { Position = UDim2.fromOffset(W / 2, LEVER_TOP) }):Play()
				end
			end
		end,
	})
	local blink = RunService.Heartbeat:Connect(function()
		leverLabel.TextTransparency = if allConnected() and not submitted then (math.sin(os.clock() * 8) + 1) / 3 else 0
	end)

	return {
		finishDelay = 1.3,
		confirm = function()
			confirmed = true
			hint.Text = ""
			ctx.sound("powerUp", 0.6)
			panel.flash(Color3.fromRGB(255, 250, 200))
			for _, lamp in lamps do
				lamp.BackgroundColor3 = Color3.fromRGB(255, 255, 160)
			end
			panel.stamp("POWER RESTORED!")
		end,
		stop = function()
			stop()
			blink:Disconnect()
			panel.close()
		end,
	}
end

return Module
