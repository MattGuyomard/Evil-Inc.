--!strict

local RunService = game:GetService("RunService")
local Pointer = require(script.Parent.Pointer)
local WorkSurface = {}

-- Le repère plan est le même que celui transmis par le serveur.
function WorkSurface.listen(camera: Camera, frame: CFrame, update: (Vector2, boolean) -> (),
	release: () -> ())
	local last: Vector2? = nil
	local held = false
	local function point(screen: Vector2)
		local world = Pointer.onPlane(camera, screen, frame.Position, frame.LookVector)
		if not world then last = nil return end
		local localPoint = frame:PointToObjectSpace(world)
		last = Vector2.new(localPoint.X, localPoint.Y)
	end
	local unlisten = Pointer.listen({
		down = function(screen) held = true point(screen) end,
		move = point,
		up = function() held = false release() end,
	})
	local step = RunService.RenderStepped:Connect(function()
		local current = last
		if current then update(current, held) end
	end)
	return function()
		step:Disconnect()
		unlisten()
	end
end

return WorkSurface
