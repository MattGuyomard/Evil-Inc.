--!strict
-- Mini-jeu « horloge » : tirer la grande aiguille autour du cadran jusqu'à
-- l'heure du bureau. La petite aiguille suit (1/12 du tour de la grande).

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")

local ClockFace = require(ReplicatedStorage.Shared.ClockFace)
local OfficeTime = require(ReplicatedStorage.Shared.OfficeTime)
local Pointer = require(script.Parent.Pointer)

local TOLERANCE = 3 -- minutes, comme le serveur

local Module = {}

function Module.start(ctx: any)
	local model: Model = ctx.model
	local pivot = model:GetPivot()
	ClockFace.prepare(model)
	ClockFace.busy[model] = true
	local stopped = ctx.payload.stopped
	local minutes = if typeof(stopped) == "number" then stopped else 0
	ClockFace.set(model, minutes)
	local initial = math.max(OfficeTime.dialDifference(minutes, OfficeTime.minutes()), 1)

	local dragging = false
	local lastAngle = 0
	local lastTick = math.floor(minutes / 5)
	local submitted = false

	local function close(): boolean
		return OfficeTime.dialDifference(minutes, OfficeTime.minutes()) <= TOLERANCE
	end

	local function refresh()
		local target = OfficeTime.format(OfficeTime.minutes())
		ctx.hint(`Il est {target} : tire la grande aiguille pour remettre l'horloge à l'heure.`)
		ctx.progress(1 - OfficeTime.dialDifference(minutes, OfficeTime.minutes()) / initial)
	end

	local stopListening = Pointer.listen({
		down = function(position)
			local point = Pointer.onPlane(ctx.camera, position, pivot.Position, pivot.LookVector)
			if point and (point - pivot.Position).Magnitude < 2.2 then
				dragging = true
				lastAngle = ClockFace.angleOf(model, point)
			end
		end,
		move = function(position)
			if not dragging then
				return
			end
			local point = Pointer.onPlane(ctx.camera, position, pivot.Position, pivot.LookVector)
			if not point or (point - pivot.Position).Magnitude < 0.15 then
				return
			end
			local angle = ClockFace.angleOf(model, point)
			local delta = (angle - lastAngle + 180) % 360 - 180
			lastAngle = angle
			minutes = (minutes + delta / 6) % 720
			ClockFace.set(model, minutes)
			local tickIndex = math.floor(minutes / 5)
			if tickIndex ~= lastTick then
				lastTick = tickIndex
				ctx.sound("tick", 0.25, 1.4)
			end
			refresh()
		end,
		up = function()
			if dragging and not submitted and close() then
				submitted = true
				ctx.submit(minutes)
			end
			dragging = false
		end,
	})

	-- La consigne suit l'heure du bureau, qui avance pendant la tâche.
	local accumulator = 0
	local heartbeat = RunService.Heartbeat:Connect(function(dt)
		accumulator += dt
		if accumulator > 0.5 then
			accumulator = 0
			refresh()
		end
	end)
	refresh()

	return {
		stop = function()
			stopListening()
			heartbeat:Disconnect()
			ClockFace.busy[model] = nil
		end,
	}
end

return Module
