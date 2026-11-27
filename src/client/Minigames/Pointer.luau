--!strict
-- Entrée « pointeur » commune aux mini-jeux : souris et doigt.
-- Les clics sur une interface (gameProcessed) sont ignorés.
-- Les positions sont en coordonnées écran (hors barre du haut) : ScreenPointToRay.

local GuiService = game:GetService("GuiService")
local Players = game:GetService("Players")
local UserInputService = game:GetService("UserInputService")

export type Handlers = {
	down: ((position: Vector2) -> ())?,
	move: ((position: Vector2) -> ())?,
	up: ((position: Vector2) -> ())?,
}

local Pointer = {}

local function isPress(input: InputObject): boolean
	return input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch
end

-- Un panneau ouvert en fenêtre dans le terminal de bureau (TaskPanel, AppWindow)
-- est lui-même une interface : ses clics arrivent « traités ». On les accepte
-- quand ils tombent dans une fenêtre d'application.
local function overAppWindow(position: Vector2): boolean
	local playerGui = Players.LocalPlayer:FindFirstChildOfClass("PlayerGui")
	if not playerGui then return false end
	local inset = GuiService:GetGuiInset()
	for _, point in { position, position + inset } do
		for _, object in playerGui:GetGuiObjectsAtPosition(point.X, point.Y) do
			if object.Name == "AppWindow" or object:FindFirstAncestor("AppWindow") then
				return true
			end
		end
	end
	return false
end

-- Branche les gestionnaires ; retourne une fonction qui les débranche.
function Pointer.listen(handlers: Handlers): () -> ()
	local connections = {
		UserInputService.InputBegan:Connect(function(input, processed)
			if processed and isPress(input) then
				processed = not overAppWindow(Vector2.new(input.Position.X, input.Position.Y))
			end
			if not processed and isPress(input) and handlers.down then
				handlers.down(Vector2.new(input.Position.X, input.Position.Y))
			end
		end),
		UserInputService.InputChanged:Connect(function(input)
			if (input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch)
				and handlers.move then
				handlers.move(Vector2.new(input.Position.X, input.Position.Y))
			end
		end),
		UserInputService.InputEnded:Connect(function(input)
			if isPress(input) and handlers.up then
				handlers.up(Vector2.new(input.Position.X, input.Position.Y))
			end
		end),
	}
	return function()
		for _, connection in connections do
			connection:Disconnect()
		end
	end
end

-- Intersection du rayon écran avec un plan (point, normale), ou nil.
function Pointer.onPlane(camera: Camera, screen: Vector2, origin: Vector3, normal: Vector3): Vector3?
	local ray = camera:ScreenPointToRay(screen.X, screen.Y)
	local denominator = ray.Direction:Dot(normal)
	if math.abs(denominator) < 1e-4 then
		return nil
	end
	local t = (origin - ray.Origin):Dot(normal) / denominator
	return if t > 0 then ray.Origin + ray.Direction * t else nil
end

-- Pièce touchée sous le pointeur parmi `targets`, ou nil.
function Pointer.hit(camera: Camera, screen: Vector2, targets: { Instance }): (BasePart?, Vector3?)
	local ray = camera:ScreenPointToRay(screen.X, screen.Y)
	local params = RaycastParams.new()
	params.FilterType = Enum.RaycastFilterType.Include
	params.FilterDescendantsInstances = targets
	local result = workspace:Raycast(ray.Origin, ray.Direction * 60, params)
	if result then
		return result.Instance, result.Position
	end
	return nil, nil
end

return Pointer
