--!strict
-- Set the Wall Clocks, sur la vraie horloge murale (mode focus 3D de
-- Controllers.Focus). On attrape une aiguille (la plus proche de l'endroit visé)
-- et on la fait tourner autour du cadran jusqu'à l'heure du bureau, affichée
-- dans la consigne. Petite aiguille : 1° = 2 minutes ; grande : 1° = 1/6 minute.
-- Le serveur vérifie l'écart (≤ 3 minutes).

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")

local ClockFace = require(ReplicatedStorage.Shared.ClockFace)
local OfficeTime = require(ReplicatedStorage.Shared.OfficeTime)
local OfficeDay = require(ReplicatedStorage.Shared.OfficeDay)
local Pointer = require(script.Parent.Pointer)

local TOLERANCE = 3 -- minutes, comme le serveur

local Module = {}

local function gap(a: number, b: number): number
	return math.abs((a - b + 180) % 360 - 180)
end

function Module.start(ctx: any)
	local model: Model = ctx.model
	local pivot = model:GetPivot()
	local _, size = model:GetBoundingBox()
	local radius = math.max(size.X, size.Y) / 2
	ClockFace.prepare(model)
	ClockFace.busy[model] = true
	local stopped = ctx.payload.stopped
	local minutes = if typeof(stopped) == "number" then stopped else 0
	ClockFace.set(model, minutes)
	local initial = math.max(OfficeTime.dialDifference(minutes, OfficeTime.minutes()), 1)

	local dragging = false
	local dragHour = false
	local lastAngle = 0
	local lastTick = math.floor(minutes / 5)
	local submitted = false

	local function close(): boolean
		return OfficeTime.dialDifference(minutes, OfficeTime.minutes()) <= TOLERANCE
	end

	local function refresh()
		local now = OfficeTime.minutes()
		local hour = if OfficeDay.running() then OfficeDay.formatHour(now) else OfficeTime.format(now)
		ctx.hint(`Office time is {hour}. Drag the hands to set the clock`)
		ctx.progress(math.clamp(1 - OfficeTime.dialDifference(minutes, now) / initial, 0, 1))
	end

	local stopListening = Pointer.listen({
		down = function(position)
			local point = Pointer.onPlane(ctx.camera, position, pivot.Position, pivot.LookVector)
			if submitted or not point then return end
			local distance = (point - pivot.Position).Magnitude
			if distance > radius * 1.15 then return end
			dragging = true
			lastAngle = ClockFace.angleOf(model, point)
			-- aiguille la plus proche de l'angle visé ; près du centre, la petite
			local minuteAngle = (minutes % 60) * 6
			local hourAngle = (minutes / 60 % 12) * 30
			dragHour = gap(lastAngle, hourAngle) < gap(lastAngle, minuteAngle)
				or (distance < radius * 0.55 and gap(lastAngle, hourAngle) < 25)
			ctx.sound("snap", 0.3, 0.9)
		end,
		move = function(position)
			if not dragging then return end
			local point = Pointer.onPlane(ctx.camera, position, pivot.Position, pivot.LookVector)
			if not point or (point - pivot.Position).Magnitude < radius * 0.08 then return end
			local angle = ClockFace.angleOf(model, point)
			local delta = (angle - lastAngle + 180) % 360 - 180
			lastAngle = angle
			minutes = (minutes + (if dragHour then delta * 2 else delta / 6)) % 720
			ClockFace.set(model, minutes)
			local mark = math.floor(minutes / 5)
			if mark ~= lastTick then
				lastTick = mark
				ctx.sound("clockTick", 0.35, 1 + math.random() * 0.1, 0.3)
			end
			refresh()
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

	-- La consigne suit l'heure du bureau, qui avance pendant la tâche.
	local accumulator = 0
	local heartbeat = RunService.Heartbeat:Connect(function(dt)
		accumulator += dt
		if accumulator > 0.25 then
			accumulator = 0
			refresh()
		end
	end)
	refresh()

	return {
		finishDelay = 0.9,
		confirm = function()
			ctx.sound("clockTick", 0.6, 1)
		end,
		stop = function()
			stopListening()
			heartbeat:Disconnect()
			ClockFace.busy[model] = nil
		end,
	}
end

return Module
