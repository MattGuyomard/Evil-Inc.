--!strict
-- Rendu des horloges murales : elles suivent l'heure du bureau, ou restent
-- figées (attribut « Stopped », minutes) après une panne de courant.

local CollectionService = game:GetService("CollectionService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")

local ClockFace = require(ReplicatedStorage.Shared.ClockFace)
local OfficeTime = require(ReplicatedStorage.Shared.OfficeTime)

local Module = {}

function Module.start()
	local clocks: { [Model]: boolean } = {}
	local function add(instance: Instance)
		if instance:IsA("Model") then
			ClockFace.prepare(instance)
			clocks[instance] = true
		end
	end
	for _, instance in CollectionService:GetTagged("OfficeClock") do
		add(instance)
	end
	CollectionService:GetInstanceAddedSignal("OfficeClock"):Connect(add)
	CollectionService:GetInstanceRemovedSignal("OfficeClock"):Connect(function(instance)
		clocks[instance :: Model] = nil
	end)

	local accumulator = 0
	RunService.Heartbeat:Connect(function(dt)
		accumulator += dt
		if accumulator < 0.2 then
			return
		end
		accumulator = 0
		local now = OfficeTime.minutes()
		for model in clocks do
			if model.Parent and not ClockFace.busy[model] then
				local stopped = model:GetAttribute("Stopped")
				ClockFace.set(model, if typeof(stopped) == "number" then stopped else now)
			end
		end
	end)
end

return Module
