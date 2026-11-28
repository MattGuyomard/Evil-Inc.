--!strict
local CollectionService = game:GetService("CollectionService")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local ServerScriptService = game:GetService("ServerScriptService")

local Remotes = require(ReplicatedStorage.Shared.Remotes)
local TaskCatalog = require(ReplicatedStorage.Shared.TaskCatalog)
local Guide = require(ServerScriptService.Server.Services.Guide)
local Tasks = require(ServerScriptService.Server.Services.Tasks)
local DeskJobs = require(script.Parent.DeskJobs)

local OfficeMail = {}
type Destination = { source: Instance, target: Instance, position: Vector3, distance: number }
local last: { [Player]: number } = {}
local tracked: { [Player]: { RBXScriptConnection } } = {}

local function targetPosition(target: Instance): Vector3?
	if target:IsA("Attachment") then
		return target.WorldPosition
	end
	if target:IsA("BasePart") then
		return target.Position
	end
	if target:IsA("Model") then
		return target:GetPivot().Position
	end
	return nil
end

local function destinations(player: Player, only: string?): { [string]: Destination }
	local result: { [string]: Destination } = {}
	local character = player.Character
	local root = character and character:FindFirstChild("HumanoidRootPart")
	local humanoid = character and character:FindFirstChildOfClass("Humanoid")
	local office = workspace:FindFirstChild("Office")
	if not root or not root:IsA("BasePart") or not humanoid or humanoid.Health <= 0 or not office then
		return result
	end

	local function consider(source: Instance, target: Instance, taskId: string)
		if (only and taskId ~= only) or not target:IsDescendantOf(office) or not Tasks.canDo(player, taskId) then
			return
		end
		local position = targetPosition(target)
		if not position then
			return
		end
		local distance = (position - root.Position).Magnitude
		local previous = result[taskId]
		if not previous or distance < previous.distance then
			result[taskId] = { source = source, target = target, position = position, distance = distance }
		end
	end
	for _, source in CollectionService:GetTagged("OfficeTaskPrompt") do
		if source:IsA("ProximityPrompt") and source.Enabled and source.Parent then
			local id = source:GetAttribute("TaskId")
			if typeof(id) == "string" then
				consider(source, source.Parent, id)
			end
		end
	end
	local pending, screen = DeskJobs.mailTarget(player)
	if pending and screen then
		consider(screen, screen, pending)
	end
	return result
end

local function unbind(player: Player)
	for _, connection in tracked[player] or {} do
		connection:Disconnect()
	end
	tracked[player] = nil
end

function OfficeMail.start()
	Players.PlayerRemoving:Connect(function(player)
		last[player] = nil
		unbind(player)
	end)
	Remotes.func("OfficeMail").OnServerInvoke = function(player: Player, job: unknown)
		if job ~= nil and (typeof(job) ~= "string" or #job > 100) then
			return nil
		end
		local now = os.clock()
		if now - (last[player] or -math.huge) < 0.25 then
			return nil
		end
		last[player] = now
		if job == nil then
			local ids = {}
			for id in destinations(player, nil) do
				table.insert(ids, id)
			end
			return ids
		end
		if not Guide.canReplace(player) then
			return false, "Finish or cancel your current route first."
		end
		local id = job :: string
		local definition = TaskCatalog.get(id)
		local destination = definition and destinations(player, id)[id]
		if not definition or not destination then
			return false, "That assignment is no longer available."
		end
		local target, source = destination.target, destination.source
		unbind(player)
		Guide.show(player, target, definition.name, {
			taskId = id,
			position = destination.position,
			step = if definition.deskApp
				then "Use the matching app on your computer"
				else "Follow the yellow guide to the assignment",
		})
		local function clear()
			unbind(player)
			Guide.clear(player, target)
		end
		local connections = { source.Destroying:Connect(clear) }
		if source:IsA("ProximityPrompt") then
			table.insert(
				connections,
				source:GetPropertyChangedSignal("Enabled"):Connect(function()
					if not source.Enabled then
						clear()
					end
				end)
			)
		else
			table.insert(connections, player:GetAttributeChangedSignal("DeskTask"):Connect(clear))
		end
		tracked[player] = connections
		return true
	end
end

return OfficeMail
