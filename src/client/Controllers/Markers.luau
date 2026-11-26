--!strict
-- Repères d'incident : une petite étiquette (icône + distance) au-dessus des
-- tâches disponibles du département d'affectation du joueur. Les tâches des
-- autres départements restent faisables sur place, mais ne sont pas signalées.

local Players = game:GetService("Players")
local ProximityPromptService = game:GetService("ProximityPromptService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")

local Assets = require(ReplicatedStorage.Shared.Assets)
local TaskCatalog = require(ReplicatedStorage.Shared.TaskCatalog)

local player = Players.LocalPlayer
local MAX_DISTANCE = 150

local Module = {}

function Module.start()
	local markers: { [ProximityPrompt]: BillboardGui } = {}

	local function build(prompt: ProximityPrompt, iconName: string): BillboardGui
		local billboard = Instance.new("BillboardGui")
		billboard.Name = "TaskMarker"
		billboard.AlwaysOnTop = true
		billboard.Size = UDim2.fromOffset(46, 58)
		billboard.StudsOffsetWorldSpace = Vector3.new(0, 2.2, 0)
		billboard.LightInfluence = 0
		billboard.MaxDistance = MAX_DISTANCE
		local plate = Instance.new("Frame")
		plate.Size = UDim2.fromOffset(40, 40)
		plate.Position = UDim2.fromOffset(3, 0)
		plate.BackgroundColor3 = Color3.fromHex("1E1A18")
		plate.BackgroundTransparency = 0.15
		plate.Parent = billboard
		local corner = Instance.new("UICorner")
		corner.CornerRadius = UDim.new(1, 0)
		corner.Parent = plate
		local stroke = Instance.new("UIStroke")
		stroke.Color = Color3.fromHex("C9A25E")
		stroke.Thickness = 2
		stroke.Parent = plate
		local icon = Instance.new("ImageLabel")
		icon.BackgroundTransparency = 1
		icon.AnchorPoint = Vector2.new(0.5, 0.5)
		icon.Position = UDim2.fromScale(0.5, 0.5)
		icon.Size = UDim2.fromOffset(28, 28)
		icon.Image = Assets.image(iconName)
		icon.Parent = plate
		local distance = Instance.new("TextLabel")
		distance.Name = "Distance"
		distance.BackgroundTransparency = 1
		distance.Position = UDim2.fromOffset(0, 41)
		distance.Size = UDim2.fromOffset(46, 16)
		distance.Font = Enum.Font.GothamBold
		distance.TextSize = 12
		distance.TextColor3 = Color3.fromHex("F3EBD9")
		distance.TextStrokeTransparency = 0.4
		distance.Parent = billboard
		billboard.Adornee = prompt.Parent :: any
		billboard.Parent = player:WaitForChild("PlayerGui")
		return billboard
	end

	-- Prompts de tâche connus, tenus à jour (pas de balayage complet du Workspace).
	local prompts: { [ProximityPrompt]: boolean } = {}
	local function track(instance: Instance)
		if instance:IsA("ProximityPrompt") then
			prompts[instance] = true
		end
	end
	for _, descendant in workspace:GetDescendants() do
		track(descendant)
	end
	workspace.DescendantAdded:Connect(track)
	workspace.DescendantRemoving:Connect(function(instance)
		if instance:IsA("ProximityPrompt") then
			prompts[instance] = nil
		end
	end)

	local accumulator = 0
	-- masquage immédiat à l'ouverture / la fin d'un guidage
	player:GetAttributeChangedSignal("Guiding"):Connect(function()
		accumulator = 1
	end)
	RunService.Heartbeat:Connect(function(dt)
		accumulator += dt
		if accumulator < 0.25 then
			return
		end
		accumulator = 0
		local department = player:GetAttribute("Department")
		local rank = player:GetAttribute("CareerRank")
		local character = player.Character
		local root = character and character:FindFirstChild("HumanoidRootPart") :: BasePart?
		local seen: { [ProximityPrompt]: boolean } = {}
		for descendant in prompts do
			do
				local taskId = descendant:GetAttribute("TaskId")
				local definition = if typeof(taskId) == "string" then TaskCatalog.get(taskId) else nil
				if definition and descendant.Enabled and definition.department == department
					and typeof(rank) == "number" and rank >= definition.minRank
					and player:GetAttribute("ShowTaskMarkers") ~= false then
					seen[descendant] = true
					local marker = markers[descendant] or build(descendant, Assets.Icons[definition.icon] or "")
					markers[descendant] = marker
					local holder = descendant.Parent
					local position = if holder and holder:IsA("Attachment") then holder.WorldPosition
						elseif holder and holder:IsA("BasePart") then holder.Position else nil
					local label = marker:FindFirstChild("Distance", true) :: TextLabel?
					if label and root and position then
						label.Text = `{math.floor((root.Position - position).Magnitude)} m`
					end
					-- Discret pendant le mode focus (prompts désactivés) et pendant un
					-- guidage en pointillés (seule la destination reste signalée).
					marker.Enabled = ProximityPromptService.Enabled and player:GetAttribute("Guiding") ~= true
				end
			end
		end
		for prompt, marker in markers do
			if not seen[prompt] then
				marker:Destroy()
				markers[prompt] = nil
			end
		end
	end)
end

return Module
