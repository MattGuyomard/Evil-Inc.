--!strict
-- Facilities : Clean the Floor. Taches de café aléatoires nettoyées au balai.
-- Le serveur valide balai, distance, visibilité, cadence et appartenance à la tache.
local Module = {}

function Module.start()
	local CollectionService = game:GetService("CollectionService")
	local Players = game:GetService("Players")
	local ReplicatedStorage = game:GetService("ReplicatedStorage")
	local ServerScriptService = game:GetService("ServerScriptService")

	local Remotes = require(ReplicatedStorage.Shared.Remotes)
	local Tasks = require(ServerScriptService.Server.Services.Tasks)

	local MAX_STAINS = 5
	local SPAWN_MIN = 8
	local SPAWN_MAX = 18
	local INTERACTION_RANGE = 8
	local FLOOR_MARGIN = 3
	local MIN_STAIN_SPACING = 8
	local BROOM_NAME = "Broom"
	local random = Random.new()

	local office = workspace:WaitForChild("Office", 10)
	if not office then
		warn("[CleanTheFloor] Workspace.Office is missing")
		return
	end
	local printing = office:FindFirstChild("Printing")
	local printingFloor = printing and printing:FindFirstChild("Base_Printing")
	if not printingFloor or not printingFloor:IsA("BasePart") then
		warn("[CleanTheFloor] Printing floor is missing")
		return
	end
	if office:FindFirstChild("CleanTheFloor") then
		return
	end

	local floors: { BasePart } = {}
	for _, zone in office:GetChildren() do
		if zone:IsA("Folder") then
			local floor = zone:FindFirstChildWhichIsA("BasePart")
			if floor and floor.Anchored and floor.CanCollide and floor.Size.X > 2 * FLOOR_MARGIN
				and floor.Size.Z > 2 * FLOOR_MARGIN then
				table.insert(floors, floor)
			end
		end
	end
	if #floors == 0 then
		warn("[CleanTheFloor] No usable office floor")
		return
	end

	local runtime = Instance.new("Folder")
	runtime.Name = "CleanTheFloor"
	local stains = Instance.new("Folder")
	stains.Name = "Stains"
	stains.Parent = runtime

	local function visualPart(name: string, size: Vector3, color: Color3): Part
		local part = Instance.new("Part")
		part.Name = name
		part.Size = size
		part.Color = color
		part.Material = Enum.Material.SmoothPlastic
		part.CanCollide = false
		part.CanTouch = false
		part.CanQuery = false
		part.CastShadow = false
		return part
	end

	local function makeBroom(): Tool
		local tool = Instance.new("Tool")
		tool.Name = BROOM_NAME
		tool.ToolTip = "Maintiens le clic ou le doigt et frotte la tache."
		tool.CanBeDropped = false
		local handle = visualPart("Handle", Vector3.new(0.21, 4.5, 0.21), Color3.fromRGB(136, 94, 55))
		handle.Massless = true
		handle.Parent = tool
		tool.Grip = CFrame.new(0, 0.65, 0) * CFrame.Angles(0, 0, math.rad(-16))
		for _, name in { "BroomHead", "Bristles" } do
			local isHead = name == "BroomHead"
			local piece = visualPart(
				name,
				Vector3.new(isHead and 1.68 or 1.56, isHead and 0.24 or 0.48, 0.45),
				if isHead then Color3.fromRGB(74, 88, 74) else Color3.fromRGB(180, 141, 78)
			)
			piece.CFrame = handle.CFrame * CFrame.new(0, if isHead then -2.23 else -2.56, 0)
			piece.Massless = true
			local weld = Instance.new("WeldConstraint")
			weld.Part0 = handle
			weld.Part1 = piece
			weld.Parent = piece
			piece.Parent = tool
		end
		return tool
	end

	local function makePrompt(parent: Instance, name: string, action: string, object: string): ProximityPrompt
		local prompt = Instance.new("ProximityPrompt")
		prompt.Name = name
		prompt.ActionText = action
		prompt.ObjectText = object
		prompt.KeyboardKeyCode = Enum.KeyCode.E
		prompt.MaxActivationDistance = INTERACTION_RANGE
		prompt.RequiresLineOfSight = true
		prompt.Parent = parent
		return prompt
	end

	local broomTemplate = makeBroom()
	local rack = Instance.new("Model")
	rack.Name = "BroomRack"
	local floorHeight = printingFloor.Position.Y + printingFloor.Size.Y / 2
	local rackPosition = Vector3.new(printingFloor.Position.X - 14, floorHeight, printingFloor.Position.Z + 11)
	-- Emplacement explicite du râtelier : une pièce taguée « BroomSpot » (posée au sol).
	for _, spot in CollectionService:GetTagged("BroomSpot") do
		if spot:IsA("BasePart") and spot:IsDescendantOf(office) then
			rackPosition = spot.Position - Vector3.new(0, spot.Size.Y / 2, 0)
			break
		end
	end
	local displayPivot = CFrame.new(rackPosition + Vector3.new(0, 2.82, 0)) * CFrame.Angles(0, 0, math.rad(8))
	for _, piece in broomTemplate:GetChildren() do
		if piece:IsA("BasePart") then
			local display = visualPart(piece.Name, piece.Size, piece.Color)
			display.Anchored = true
			display.CFrame = displayPivot * (broomTemplate.Handle :: BasePart).CFrame:ToObjectSpace(piece.CFrame)
			display.Parent = rack
		end
	end
	rack.Parent = runtime

	local granted: { [Player]: Tool } = {}
	local lastAction: { [Player]: number } = {}
	Players.PlayerRemoving:Connect(function(player)
		granted[player] = nil
		lastAction[player] = nil
	end)

	local function canInteract(player: Player, target: Vector3): boolean
		local now = os.clock()
		if now - (lastAction[player] or -math.huge) < 0.25 then
			return false
		end
		lastAction[player] = now
		local character = player.Character
		local rootPart = character and character:FindFirstChild("HumanoidRootPart")
		local humanoid = character and character:FindFirstChildOfClass("Humanoid")
		if not character or not rootPart or not rootPart:IsA("BasePart") or not humanoid or humanoid.Health <= 0
			or (rootPart.Position - target).Magnitude > INTERACTION_RANGE + 0.5 then
			return false
		end
		local params = RaycastParams.new()
		params.FilterType = Enum.RaycastFilterType.Exclude
		params.FilterDescendantsInstances = { character, runtime }
		params.RespectCanCollide = true
		return workspace:Raycast(rootPart.Position, target - rootPart.Position, params) == nil
	end

	local pickupPart = rack:FindFirstChild("Handle") :: BasePart
	local pickup = makePrompt(pickupPart, "TakeBroom", "Prendre le balai", "Balai")
	pickup.Triggered:Connect(function(player)
		if not pickup.Enabled or not canInteract(player, pickupPart.Position) then
			return
		end
		local current = granted[player]
		local backpack = player:FindFirstChildOfClass("Backpack")
		if not backpack or (current and (current.Parent == backpack or current.Parent == player.Character)) then
			return
		end
		if current then
			current:Destroy()
		end
		local broom = broomTemplate:Clone()
		granted[player] = broom
		broom.Parent = backpack
	end)

	local floorRay = RaycastParams.new()
	floorRay.RespectCanCollide = true
	local clearance = OverlapParams.new()
	clearance.RespectCanCollide = true
	clearance.MaxParts = 1

	local function choosePosition(): Vector3?
		for _ = 1, 30 do
			local floor = floors[random:NextInteger(1, #floors)]
			if not floor:IsDescendantOf(office) then
				continue
			end
			local marginX = floor.Size.X / 2 - FLOOR_MARGIN
			local marginZ = floor.Size.Z / 2 - FLOOR_MARGIN
			local point = floor.CFrame:PointToWorldSpace(Vector3.new(
				random:NextNumber(-marginX, marginX),
				floor.Size.Y / 2,
				random:NextNumber(-marginZ, marginZ)
			))
			local hit = workspace:Raycast(point + Vector3.new(0, 5, 0), Vector3.new(0, -6, 0), floorRay)
			if not hit or hit.Instance ~= floor then
				continue
			end
			if #workspace:GetPartBoundsInBox(CFrame.new(point + Vector3.new(0, 2.55, 0)), Vector3.new(5, 4.8, 5), clearance) > 0 then
				continue
			end
			local separated = true
			for _, stain in stains:GetChildren() do
				if stain:IsA("Model") and (stain:GetPivot().Position - point).Magnitude < MIN_STAIN_SPACING then
					separated = false
					break
				end
			end
			if separated then
				return point
			end
		end
		return nil
	end

	local strokes = Remotes.event("CleanFloorStroke")

	type Stroke = { stain: Model, position: Vector3, time: number }
	local activeStain: { [Player]: Model } = {}
	local lastStroke: { [Player]: Stroke } = {}
	local lastSample: { [Player]: number } = {}
	Players.PlayerRemoving:Connect(function(player)
		lastStroke[player] = nil
		lastSample[player] = nil
		activeStain[player] = nil
	end)

	strokes.OnServerEvent:Connect(function(player: Player, candidate: unknown, hit: unknown)
		local now = os.clock()
		if now - (lastSample[player] or -math.huge) < 0.055 then
			return
		end
		lastSample[player] = now
		if candidate == nil and hit == nil then
			activeStain[player] = nil
			lastStroke[player] = nil
			return
		end

		local character = player.Character
		local broom = granted[player]
		if not character or not broom or broom.Parent ~= character then
			lastStroke[player] = nil
			return
		end
		if typeof(candidate) ~= "Instance" or not candidate:IsA("Model") or candidate.Parent ~= stains
			or activeStain[player] ~= candidate or typeof(hit) ~= "Vector3" then
			return
		end
		local target = candidate:FindFirstChild("ScrubTarget")
		local rootPart = character:FindFirstChild("HumanoidRootPart")
		local humanoid = character:FindFirstChildOfClass("Humanoid")
		if not target or not target:IsA("BasePart") or not rootPart or not rootPart:IsA("BasePart")
			or not humanoid or humanoid.Health <= 0 then
			return
		end
		local offset = hit - target.Position
		local planar = Vector3.new(offset.X, 0, offset.Z)
		if not (planar.Magnitude <= 1.85 and math.abs(offset.Y) <= 0.24
			and (hit - rootPart.Position).Magnitude <= INTERACTION_RANGE + 0.5) then
			return
		end
		local params = RaycastParams.new()
		params.FilterType = Enum.RaycastFilterType.Exclude
		params.FilterDescendantsInstances = { character, runtime }
		params.RespectCanCollide = true
		if workspace:Raycast(rootPart.Position, hit - rootPart.Position, params) then
			return
		end

		local previous = lastStroke[player]
		if not previous or previous.stain ~= candidate or now - previous.time > 0.6 then
			lastStroke[player] = { stain = candidate, position = planar, time = now }
			return
		end
		local distance = (planar - previous.position).Magnitude
		if distance < 0.09 then
			return
		end
		lastStroke[player] = { stain = candidate, position = planar, time = now }
		local progress = candidate:GetAttribute("ScrubProgress") :: number
		progress = math.min(1, progress + math.min(distance, 0.55) / 4.1)
		if progress >= 1 then
			for cleaner, stain in activeStain do
				if stain == candidate then
					activeStain[cleaner] = nil
					lastStroke[cleaner] = nil
				end
			end
			candidate:Destroy()
			Tasks.complete(player, "facilities.clean_floor")
			return
		end
		candidate:SetAttribute("ScrubProgress", progress)
		for _, blot in candidate:GetChildren() do
			if blot:IsA("BasePart") and blot.Name == "Blot" then
				blot.Transparency = progress
			end
		end
	end)

	local function spawnStain(force: boolean?): Model?
		if #stains:GetChildren() >= MAX_STAINS and not force then
			return nil
		end
		local point = choosePosition()
		if not point then
			return nil
		end
		local stain = Instance.new("Model")
		stain.Name = "CoffeeStain"
		local angle = random:NextNumber(0, 2 * math.pi)
		for i = 1, 5 do
			local diameter = if i == 1 then random:NextNumber(2.1, 2.7) else random:NextNumber(0.45, 1.15)
			local blot = visualPart(
				"Blot",
				Vector3.new(0.025, diameter, diameter * random:NextNumber(0.65, 0.95)),
				if i == 1 then Color3.fromRGB(80, 48, 30) else Color3.fromRGB(105, 62, 37)
			)
			local offset = if i == 1 then Vector3.zero else Vector3.new(math.cos(angle + i) * 1.05, 0, math.sin(angle + i) * 1.05)
			blot.Shape = Enum.PartType.Cylinder
			blot.Anchored = true
			blot.CFrame = CFrame.new(point + offset + Vector3.new(0, 0.07 + i * 0.004, 0))
				* CFrame.Angles(0, angle, math.pi / 2)
			blot.Parent = stain
			if i == 1 then
				stain.PrimaryPart = blot
			end
		end
		local target = visualPart("ScrubTarget", Vector3.new(0.24, 3.5, 3.5), Color3.new())
		target.Shape = Enum.PartType.Cylinder
		target.Anchored = true
		target.Transparency = 1
		target.CanQuery = true
		target.CFrame = CFrame.new(point + Vector3.new(0, 0.16, 0)) * CFrame.Angles(0, 0, math.pi / 2)
		target.Parent = stain
		stain:SetAttribute("ScrubProgress", 0)
		local anchor = Instance.new("Attachment")
		anchor.Position = target.CFrame:VectorToObjectSpace(Vector3.new(0, 0.34, 0))
		anchor.Parent = target
		local prompt = makePrompt(anchor, "StartScrubbing", "Nettoyer la tache", "Balai équipé requis")
		prompt:SetAttribute("TaskId", "facilities.clean_floor")
		prompt.Triggered:Connect(function(player)
			local broom = granted[player]
			if not prompt.Enabled or stain.Parent ~= stains or not player.Character or not broom
				or broom.Parent ~= player.Character or not canInteract(player, anchor.WorldPosition) then
				return
			end
			activeStain[player] = stain
			lastStroke[player] = nil
			strokes:FireClient(player, stain)
		end)
		stain.Parent = stains
		return stain
	end

	-- Dev Tool : tache existante (ou créée), balai en main, téléportation, vue de frottement.
	Module.devStart = function(player: Player, _taskId: string): boolean
		local character = player.Character
		local humanoid = character and character:FindFirstChildOfClass("Humanoid")
		if not character or not humanoid then
			return false
		end
		local stain: Model? = nil
		for _, existing in stains:GetChildren() do
			if existing:IsA("Model") then
				stain = existing
				break
			end
		end
		stain = stain or spawnStain(true)
		if not stain then
			return false
		end
		local broom = granted[player]
		if not broom or not broom.Parent then
			broom = broomTemplate:Clone()
			granted[player] = broom
		end
		broom.Parent = character
		local point = stain:GetPivot().Position
		character:PivotTo(CFrame.lookAt(point + Vector3.new(4, 3, 0), point + Vector3.new(0, 3, 0)))
		task.delay(0.3, function()
			if stain.Parent == stains then
				activeStain[player] = stain
				lastStroke[player] = nil
				strokes:FireClient(player, stain)
			end
		end)
		return true
	end

	runtime.Parent = office
	task.wait(random:NextNumber(2, 5))
	while runtime.Parent == office do
		spawnStain()
		task.wait(random:NextNumber(SPAWN_MIN, SPAWN_MAX))
	end
end

return Module
