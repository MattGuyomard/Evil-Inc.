--!strict

local Equipment = {}

function Equipment.part(parent: Instance, name: string, size: Vector3, cf: CFrame, color: Color3): Part
	local part = Instance.new("Part")
	part.Name = name
	part.Size = size
	part.CFrame = cf
	part.Color = color
	part.Material = Enum.Material.SmoothPlastic
	part.Anchored = true
	part.CanCollide = false
	part.CanTouch = false
	part.CanQuery = false
	part.Parent = parent
	return part
end

function Equipment.prompt(parent: Instance, action: string, label: string): ProximityPrompt
	local prompt = Instance.new("ProximityPrompt")
	prompt.ActionText = action
	prompt.ObjectText = label
	prompt.MaxActivationDistance = 8
	prompt.RequiresLineOfSight = false
	prompt.Parent = parent
	return prompt
end

function Equipment.near(player: Player, position: Vector3, distance: number): boolean
	local character = player.Character
	local humanoid = character and character:FindFirstChildOfClass("Humanoid")
	local root = character and character:FindFirstChild("HumanoidRootPart")
	return humanoid ~= nil and humanoid.Health > 0 and root ~= nil and root:IsA("BasePart")
		and (root.Position - position).Magnitude <= distance
end

function Equipment.tool(name: string, size: Vector3, color: Color3): (Tool, Part)
	local tool = Instance.new("Tool")
	tool.Name = name
	tool.CanBeDropped = false
	tool.Grip = CFrame.new(0, -0.2, -0.45)
	local handle = Equipment.part(tool, "Handle", size, CFrame.identity, color)
	handle.Anchored = false
	handle.Massless = true
	return tool, handle
end

function Equipment.attach(tool: Tool, handle: BasePart, name: string, size: Vector3, relative: CFrame, color: Color3): Part
	local piece = Equipment.part(tool, name, size, handle.CFrame * relative, color)
	piece.Anchored = false
	piece.Massless = true
	local weld = Instance.new("WeldConstraint")
	weld.Part0, weld.Part1, weld.Parent = handle, piece, piece
	return piece
end

return Equipment
