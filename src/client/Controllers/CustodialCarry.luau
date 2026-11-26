--!strict

local Players = game:GetService("Players")
local RunService = game:GetService("RunService")

type Joint = Motor6D | AnimationConstraint
local Module = {}

local function shoulder(character: Model, torso: Instance, side: string): Joint?
	local arm = character:FindFirstChild(side .. "UpperArm")
	local item = if arm then arm:FindFirstChild(side .. "Shoulder")
		else torso:FindFirstChild(side .. " Shoulder")
	if item and (item:IsA("AnimationConstraint") or item:IsA("Motor6D")) then return item end
	return nil
end

function Module.start()
	local posing: {[Joint]: boolean} = {}
	local updated: {[Joint]: boolean} = {}
	RunService.PreSimulation:Connect(function()
		table.clear(updated)
		for _, player in Players:GetPlayers() do
			local character = player.Character
			local tool = character and character:FindFirstChildOfClass("Tool")
			if not character or not tool or tool:GetAttribute("CustodialCarry") ~= true then continue end
			local torso = character:FindFirstChild("UpperTorso") or character:FindFirstChild("Torso")
			if not torso or not torso:IsA("BasePart") then continue end
			local velocity = torso.AssemblyLinearVelocity
			local speed = Vector3.new(velocity.X, 0, velocity.Z).Magnitude
			local sway = math.sin(os.clock() * 8) * math.min(speed / 16, 1)
			for _, side in {"Left", "Right"} do
				local joint = shoulder(character, torso, side)
				if not joint then continue end
				local left = side == "Left"
				local sign = if left then -1 else 1
				if torso.Name == "Torso" then
					joint.Transform = CFrame.Angles(0, 0, math.rad(sign * (if left then 30 else 47) + sway * 6))
				else
					joint.Transform = CFrame.Angles(math.rad((if left then -32 else -52) + sway * 5),
						math.rad(-sign * 15), math.rad(sign * 12))
				end
				updated[joint] = true
			end
		end
		for joint in posing do
			if not updated[joint] and joint.Parent then joint.Transform = CFrame.identity end
		end
		posing, updated = updated, posing
	end)
end

return Module
