--!strict
-- Confettis d'interface (récompenses, promotion). Ignorés en mouvement réduit.

local RunService = game:GetService("RunService")

local Motion = require(script.Parent.Motion)

local Confetti = {}

-- Lâche `count` confettis depuis `origin` (pixels de `layerParent`).
function Confetti.burst(layerParent: Instance, origin: Vector2, colors: { Color3 }, count: number, zIndex: number?)
	if Motion.reduced() or #colors == 0 then
		return
	end
	local layer = Instance.new("Frame")
	layer.Name = "Confetti"
	layer.BackgroundTransparency = 1
	layer.Size = UDim2.fromScale(1, 1)
	layer.ZIndex = zIndex or 50
	layer.Active = false
	layer.Parent = layerParent
	type Bit = { frame: Frame, pos: Vector2, vel: Vector2, spin: number }
	local bits: { Bit } = {}
	for i = 1, count do
		local frame = Instance.new("Frame")
		frame.AnchorPoint = Vector2.new(0.5, 0.5)
		frame.Size = UDim2.fromOffset(math.random(7, 12), math.random(12, 20))
		frame.BackgroundColor3 = colors[(i - 1) % #colors + 1]
		frame.BorderSizePixel = 0
		frame.Rotation = math.random(0, 360)
		frame.ZIndex = layer.ZIndex
		frame.Parent = layer
		local corner = Instance.new("UICorner")
		corner.CornerRadius = UDim.new(0, 2)
		corner.Parent = frame
		local angle = math.rad(math.random(200, 340))
		local speed = math.random(380, 820)
		table.insert(bits, {
			frame = frame,
			pos = origin + Vector2.new(math.random(-60, 60), 0),
			vel = Vector2.new(math.cos(angle), math.sin(angle)) * speed,
			spin = math.random(-540, 540),
		})
	end
	local started = os.clock()
	local connection: RBXScriptConnection
	connection = RunService.RenderStepped:Connect(function(dt)
		local age = os.clock() - started
		if not layer.Parent or age > 2.3 then
			connection:Disconnect()
			layer:Destroy()
			return
		end
		for _, bit in bits do
			bit.vel = Vector2.new(bit.vel.X * (1 - 1.2 * dt), bit.vel.Y + 1100 * dt)
			bit.pos += bit.vel * dt
			bit.frame.Position = UDim2.fromOffset(bit.pos.X, bit.pos.Y)
			bit.frame.Rotation += bit.spin * dt
			if age > 1.6 then
				bit.frame.BackgroundTransparency = math.min(1, (age - 1.6) / 0.6)
			end
		end
	end)
end

return Confetti
