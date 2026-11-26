--!strict
-- Mini-jeu « manomètre » : maintenir le clic (ou le doigt, ou Espace) ouvre la
-- vanne et fait monter la pression ; relâcher la fait redescendre. Il faut garder
-- l'aiguille dans la zone verte 2,5 s au total. Trop de pression : soupape !

local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")

local Pointer = require(script.Parent.Pointer)

local HOLD_GOAL = 2.5
local RISE = 0.42
local FALL = 0.3

local Module = {}

function Module.start(ctx: any)
	local model: Model = ctx.model
	local pivot = model:GetPivot()
	local needle = model:FindFirstChild("Needle") :: BasePart?
	local valve = model:FindFirstChild("Valve") :: Model?
	local vent = model:FindFirstChild("SteamVent") :: BasePart?
	local dial = model:FindFirstChild("GaugeDial") :: BasePart?
	local zone = ctx.payload.zone
	local low = if typeof(zone) == "table" and typeof(zone[1]) == "number" then zone[1] else 0.5
	local high = if typeof(zone) == "table" and typeof(zone[2]) == "number" then zone[2] else low + 0.16
	local needleRest = if needle then pivot:ToObjectSpace(needle.CFrame) else CFrame.identity
	local valveRest = if valve then valve:GetPivot() else CFrame.identity

	-- Zone verte dessinée sur le cadran (local) : graduations recolorées.
	local painted: { [Frame]: Color3 } = {}
	local gui = dial and dial:FindFirstChildWhichIsA("SurfaceGui", true)
	if gui then
		for _, tick in gui:GetDescendants() do
			if tick:IsA("Frame") and tick.Name:sub(1, 4) == "Tick" then
				local index = tonumber(tick.Name:sub(5)) or 0
				local value = index / 24
				painted[tick] = tick.BackgroundColor3
				if value >= low and value <= high then
					tick.BackgroundColor3 = Color3.fromHex("3BA552")
				elseif value > 0.9 then
					tick.BackgroundColor3 = Color3.fromHex("D9342B")
				end
			end
		end
	end

	local steam = Instance.new("ParticleEmitter")
	steam.Texture = "rbxasset://textures/particles/smoke_main.dds"
	steam.Color = ColorSequence.new(Color3.new(1, 1, 1))
	steam.Transparency = NumberSequence.new(0.4, 1)
	steam.Size = NumberSequence.new(0.3, 1.4)
	steam.Lifetime = NumberRange.new(0.6, 1)
	steam.Speed = NumberRange.new(2, 4)
	steam.SpreadAngle = Vector2.new(15, 15)
	steam.EmissionDirection = Enum.NormalId.Top
	steam.Rate = 0
	steam.Parent = vent

	local value = 0.1
	local spin = 0
	local inZone = 0
	local pressing = false
	local submitted = false
	local hissing = false

	local stopListening = Pointer.listen({
		down = function() pressing = true end,
		up = function() pressing = false end,
	})

	local step = RunService.RenderStepped:Connect(function(dt)
		local holding = pressing or UserInputService:IsKeyDown(Enum.KeyCode.Space)
		value = math.clamp(value + (if holding then RISE else -FALL) * dt, 0, 1)
		if holding then
			spin += 220 * dt
			if valve then
				valve:PivotTo(valveRest * CFrame.Angles(math.rad(spin), 0, 0))
			end
		end
		steam.Rate = if holding then 40 else 0
		if holding and not hissing then
			ctx.sound("steam", 0.15) -- un souffle par appui
		end
		hissing = holding
		if value >= 0.98 then
			-- Soupape de sécurité : la pression retombe, la progression aussi.
			ctx.sound("fail", 0.5)
			ctx.hint("Trop de pression ! La soupape a lâché. Recommence, plus doucement.")
			value = 0.3
			inZone = 0
		end
		if value >= low and value <= high then
			inZone = math.min(HOLD_GOAL, inZone + dt)
		else
			inZone = math.max(0, inZone - dt * 0.5)
		end
		if needle then
			local angle = -120 + 240 * value
			needle.CFrame = pivot * CFrame.Angles(0, 0, math.rad(angle)) * needleRest
		end
		ctx.progress(inZone / HOLD_GOAL)
		if inZone >= HOLD_GOAL and not submitted then
			submitted = true
			ctx.sound("brew", 0.6)
			ctx.submit("done")
		end
	end)

	ctx.hint("Maintiens le clic (ou Espace) pour ouvrir la vanne. Garde l'aiguille dans la zone verte.")

	return {
		stop = function()
			stopListening()
			step:Disconnect()
			steam:Destroy()
			for tick, color in painted do
				tick.BackgroundColor3 = color
			end
			if needle then
				needle.CFrame = pivot * needleRest
			end
			if valve then
				valve:PivotTo(valveRest)
			end
		end,
	}
end

return Module
