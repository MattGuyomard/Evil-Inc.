--!strict
-- Facilities : Clean the Floor. Taches de café aléatoires nettoyées au balai.
-- Variante Clean Suspicious Residue (rang 6) : résidu vert qui bulle, plus
-- tenace (2 à 3 passages), surtout au Laboratoire et aux Créatures.
-- Le serveur valide balai, distance, visibilité, cadence et appartenance à la tache.
local Module = {}

function Module.start()
	local CollectionService = game:GetService("CollectionService")
	local Players = game:GetService("Players")
	local Finishes = require(game:GetService("ReplicatedStorage").Shared.BroomFinishes)
	local ServerScriptService = game:GetService("ServerScriptService")

	local Notify = require(ServerScriptService.Server.Services.Notify)
	local Guide = require(ServerScriptService.Server.Services.Guide)
	local Rules = require(ServerScriptService.Server.Services.CustodialRules)
	local Tasks = require(ServerScriptService.Server.Services.Tasks)

	local MAX_STAINS = 5
	local SPAWN_MIN = 8
	local SPAWN_MAX = 18
	local INTERACTION_RANGE = 8
	local FLOOR_MARGIN = 3
	local MIN_STAIN_SPACING = 8
	local BROOM_NAME = "Broom"
	local FLOOR_TASK = "facilities.clean_floor"
	local RESIDUE_TASK = "facilities.clean_residue"
	local MAX_RESIDUES = 2
	local RESIDUE_CHANCE = 0.3
	local RESIDUE_ZONES = { Laboratoire = true, ["Créatures"] = true }
	local random = Random.new()

	local office = workspace:WaitForChild("Office", 10)
	if not office then
		warn("[CleanTheFloor] Workspace.Office is missing")
		return
	end
	local map = office:FindFirstChild("Map")
	local facilities = map and map:FindFirstChild("Facilities")
	local maintenance = facilities and facilities:FindFirstChild("Maintenance")
	if not maintenance then
		warn("[CleanTheFloor] Facilities Maintenance introuvable")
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
		tool.ToolTip = "Scrub stains and rinse in the bucket. Choose a finish at the Maintenance workbench."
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
	local rackPosition: Vector3? = nil
	-- Emplacement explicite du râtelier : une pièce taguée « BroomSpot » (posée au sol).
	for _, spot in CollectionService:GetTagged("BroomSpot") do
		if spot:IsA("BasePart") and spot:IsDescendantOf(maintenance) then
			rackPosition = spot.Position - Vector3.new(0, spot.Size.Y / 2, 0)
			break
		end
	end
	if not rackPosition then
		warn("[CleanTheFloor] Maintenance BroomSpot marker not found")
		return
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
	local function issueBroom(player: Player): Tool
		local broom = broomTemplate:Clone()
		local function paint()
			local id = player:GetAttribute(Finishes.equippedAttribute)
			local finish = (if typeof(id) == "string" then Finishes.byId[id] else nil) or Finishes.default
			local handle = broom:FindFirstChild("Handle") :: BasePart
			local head = broom:FindFirstChild("BroomHead") :: BasePart
			local bristles = broom:FindFirstChild("Bristles") :: BasePart
			handle.Color = finish.handle
			head.Color = finish.head
			bristles.Color = finish.bristles
			broom:SetAttribute("FinishId", finish.id)
		end
		paint()
		local connection = player:GetAttributeChangedSignal(Finishes.equippedAttribute):Connect(paint)
		broom.Destroying:Once(function() connection:Disconnect() end)
		granted[player] = broom
		return broom
	end
	local lastAction: { [Player]: number } = {}
	-- Tache visée par un joueur parti chercher le balai (pour le chemin guidé).
	local pendingStain: { [Player]: BasePart } = {}
	Players.PlayerRemoving:Connect(function(player)
		granted[player] = nil
		lastAction[player] = nil
		pendingStain[player] = nil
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
	local pickup = makePrompt(pickupPart, "TakeBroom", "Take the broom", "Broom")
	-- La caméra peut être derrière la cloison ; canInteract contrôle le trajet depuis le joueur.
	pickup.RequiresLineOfSight = false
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
		local broom = issueBroom(player)
		broom.Parent = backpack
		local humanoid = player.Character and player.Character:FindFirstChildOfClass("Humanoid")
		if humanoid then humanoid:EquipTool(broom) end
		local target = pendingStain[player]
		pendingStain[player] = nil
		if target and target.Parent then
			Notify.send(player, "info", "Broom in hand! Head back to the stain.")
			local isResidue = target.Parent ~= nil and target.Parent:GetAttribute("Residue") == true
			Guide.show(player, target, if isResidue then "Suspicious residue" else "Coffee stain",
				{taskId = if isResidue then RESIDUE_TASK else FLOOR_TASK,
					step = if isResidue then "Go back to the green residue and scrub it" else "Go back to the coffee stain and scrub it"})
		else
			Guide.clear(player, pickupPart)
		end
	end)

	local floorRay = RaycastParams.new()
	floorRay.RespectCanCollide = true
	local clearance = OverlapParams.new()
	clearance.RespectCanCollide = true
	clearance.MaxParts = 1

	local function choosePosition(residue: boolean): Vector3?
		local pool = floors
		if residue and random:NextNumber() < 0.75 then
			-- le résidu fuit surtout du Laboratoire et des Créatures
			local near = {}
			for _, floor in floors do
				if floor.Parent and RESIDUE_ZONES[floor.Parent.Name] then
					table.insert(near, floor)
				end
			end
			if #near > 0 then
				pool = near
			end
		end
		for _ = 1, 30 do
			local floor = pool[random:NextInteger(1, #pool)]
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

	local function residueCount(): number
		local count = 0
		for _, child in stains:GetChildren() do
			if child:GetAttribute("Residue") then count += 1 end
		end
		return count
	end

	local function spawnStain(residue: boolean?): Model?
		if #stains:GetChildren() >= MAX_STAINS then return nil end
		residue = residue == true
		if residue and residueCount() >= MAX_RESIDUES then return nil end
		local taskId = if residue then RESIDUE_TASK else FLOOR_TASK
		local point = choosePosition(residue :: boolean)
		if not point then return nil end
		local bucketPoint: Vector2? = nil
		for _, offset in {Vector2.new(2.9, 0), Vector2.new(-2.9, 0), Vector2.new(0, 2.9), Vector2.new(0, -2.9)} do
			local world = point + Vector3.new(offset.X, 0.65, offset.Y)
			local floor = workspace:Raycast(world, -Vector3.yAxis * 1.05, floorRay)
			if floor and math.abs(floor.Position.Y - point.Y) < 0.1
				and #workspace:GetPartBoundsInBox(CFrame.new(world), Vector3.new(1.25, 1.1, 1.25), clearance) == 0 then
				bucketPoint = offset
				break
			end
		end
		if not bucketPoint then return nil end
		local rinseAt = bucketPoint
		local stain = Instance.new("Model")
		stain.Name = if residue then "SuspiciousResidue" else "CoffeeStain"
		stain:SetAttribute("Residue", residue)
		stain.ModelStreamingMode = Enum.ModelStreamingMode.Atomic
		local root = visualPart("ScrubTarget", Vector3.new(0.3, 0.3, 0.3), Color3.new())
		root.CFrame, root.Anchored, root.Transparency = CFrame.new(point), true, 1
		root.Parent = stain
		stain.PrimaryPart = root
		local patches: { { center: Vector2, width: number, depth: number } } = {}
		local angle = random:NextNumber(0, math.pi * 2)
		for i = 1, random:NextInteger(2, 5) do
			local radius = if i == 1 then 0 else random:NextNumber(0.45, 1.42)
			table.insert(patches, {center = Vector2.new(math.cos(angle + i) * radius, math.sin(angle + i) * radius),
				width = if i == 1 then random:NextNumber(0.9, 1.55) else random:NextNumber(0.26, 0.8),
				depth = if i == 1 then random:NextNumber(0.7, 1.35) else random:NextNumber(0.24, 0.67)})
		end
		-- le résidu est toujours tenace (comme le café séché)
		local dried = residue or random:NextNumber() < 0.4
		local cells: {Rules.Dirt} = {}
		local blots: {Part} = {}
		for x = -6, 6 do
			for z = -6, 6 do
				local offset = Vector2.new(x, z) * 0.34
				for _, patch in patches do
					local delta = offset - patch.center
					if (delta.X / patch.width)^2 + (delta.Y / patch.depth)^2 > 1 then continue end
					local strength = if dried then random:NextInteger(2, 3) else 1
					table.insert(cells, {point = offset, strength = strength})
					local dot = visualPart("Blot", Vector3.new(0.018, 0.43, 0.43),
						if residue then Color3.fromRGB(110, 230, 70)
						elseif dried then Color3.fromRGB(91, 60, 43) else Color3.fromRGB(69, 36, 23))
					if residue then dot.Material = Enum.Material.Neon end
					dot.Shape = Enum.PartType.Cylinder
					dot.CFrame = CFrame.new(point + Vector3.new(offset.X, 0.026, offset.Y)) * CFrame.Angles(0, 0, math.pi / 2)
					dot.Anchored = true
					dot.Parent = stain
					table.insert(blots, dot)
					break
				end
			end
		end
		local bucketPos = point + Vector3.new(rinseAt.X, 0, rinseAt.Y)
		local bucket = visualPart("Bucket", Vector3.new(0.82, 1.04, 1.04), Color3.fromRGB(88, 113, 107))
		bucket.Shape = Enum.PartType.Cylinder
		bucket.Anchored = true
		bucket.CFrame = CFrame.new(bucketPos + Vector3.yAxis * 0.42) * CFrame.Angles(0, 0, math.pi / 2)
		bucket.Parent = stain
		local water = visualPart("RinseWater", Vector3.new(0.03, 0.89, 0.89), Color3.fromRGB(103, 156, 169))
		water.Shape, water.Anchored = Enum.PartType.Cylinder, true
		water.CFrame = bucket.CFrame * CFrame.new(0.42, 0, 0)
		water.Parent = stain
		if residue then
			-- bulles vertes et lueur
			local bubbles = Instance.new("ParticleEmitter")
			bubbles.Name = "Bubbles"
			bubbles.Color = ColorSequence.new(Color3.fromRGB(150, 255, 110))
			bubbles.LightEmission = 0.6
			bubbles.Size = NumberSequence.new({ NumberSequenceKeypoint.new(0, 0.12), NumberSequenceKeypoint.new(0.8, 0.3), NumberSequenceKeypoint.new(1, 0) })
			bubbles.Transparency = NumberSequence.new(0.25)
			bubbles.Lifetime = NumberRange.new(0.6, 1.1)
			bubbles.Rate = 9
			bubbles.Speed = NumberRange.new(0.6, 1.4)
			bubbles.SpreadAngle = Vector2.new(25, 25)
			bubbles.EmissionDirection = Enum.NormalId.Top
			bubbles.Shape = Enum.ParticleEmitterShape.Box
			bubbles.Parent = root
			root.Size = Vector3.new(2.2, 0.1, 2.2)
			local glow = Instance.new("PointLight")
			glow.Color = Color3.fromRGB(120, 255, 90)
			glow.Range = 7
			glow.Brightness = 1.4
			glow.Parent = root
		end
		local prompt = makePrompt(root, "StartScrubbing", if residue then "Clean the residue" else "Clean the stain",
			if residue then "Suspicious residue" elseif dried then "Dried coffee" else "Fresh coffee")
		prompt:SetAttribute("TaskId", taskId)
		-- le repère est au ras du sol : la ligne de vue du prompt échouait souvent
		-- (le serveur revérifie la visibilité dans canInteract)
		prompt.RequiresLineOfSight = false
		local key = game:GetService("HttpService"):GenerateGUID(false)
		local function open(player: Player)
			local broom = granted[player]
			if not prompt.Enabled or stain.Parent ~= stains or Tasks.busy(key) or not canInteract(player, point + Vector3.yAxis * 0.35) then return end
			if not broom or broom.Parent ~= player.Character then
				if broom and broom.Parent == player:FindFirstChildOfClass("Backpack") then
					Notify.send(player, "denied", "Take your broom out of your inventory to scrub.")
				else
					Notify.send(player, "denied", "You need a broom! Follow the path to Maintenance.")
					pendingStain[player] = root
					Guide.show(player, pickupPart, "Broom", {taskId = taskId, step = "Grab a broom from the Maintenance rack",
						onCancel = function() if pendingStain[player] == root then pendingStain[player] = nil end end})
				end
				return
			end
			Guide.clear(player, root)
			if not Tasks.canDo(player, taskId) then Tasks.deny(player, taskId) return end
			local function wear(): number
				local value = broom:GetAttribute("Dirt")
				return if typeof(value) == "number" then value else 0
			end
			local step = Rules.floor(cells, rinseAt, wear, function(value) broom:SetAttribute("Dirt", value) end)
			local center = point + Vector3.new(rinseAt.X, 0, rinseAt.Y) * 0.28
			Tasks.openGesture(player, {
				taskId = taskId, key = key, origin = point, maxDistance = 10,
				payload = {model = stain, bucket = rinseAt, dried = dried, residue = residue, wear = wear(), compact = true, cells = cells,
					finishId = broom:GetAttribute("FinishId"),
					camera = CFrame.lookAt(center + Vector3.yAxis * 11.5, center, -Vector3.zAxis)},
				isCurrent = function() return stain.Parent == stains end,
				canContinue = function(owner) return broom.Parent == owner.Character end,
				step = function(input, dt)
					local done, snapshot = step(input, dt)
					if snapshot then
						for i, strength in snapshot.strength do
							blots[i].Transparency = if strength == 0 then 1 elseif strength == 1 and dried then 0.5 else 0.08
						end
					end
					return done, snapshot
				end,
				onSuccess = function() stain:Destroy() end,
			})
		end
		prompt.Triggered:Connect(open)
		stain.Destroying:Once(function()
			task.defer(Tasks.closeGestures, key)
			for player, target in pendingStain do
				if target == root then
					pendingStain[player] = nil
				end
			end
			for _, player in Players:GetPlayers() do
				Guide.clear(player, root)
			end
		end)
		stain.Parent = stains
		return stain
	end

	Module.devStart = function(player: Player, taskId: string): boolean
		local character = player.Character
		local humanoid = character and character:FindFirstChildOfClass("Humanoid")
		if not character or not humanoid then return false end
		local wantResidue = taskId == RESIDUE_TASK
		local stain: Model? = nil
		for _, child in stains:GetChildren() do
			if child:IsA("Model") and (child:GetAttribute("Residue") == true) == wantResidue then
				stain = child
				break
			end
		end
		stain = stain or spawnStain(wantResidue)
		if not stain then return false end
		local broom = granted[player]
		if not broom or not broom.Parent then
			broom = issueBroom(player)
			broom.Parent = character
		else
			humanoid:EquipTool(broom)
		end
		local point = stain:GetPivot().Position
		character:PivotTo(CFrame.lookAt(point + Vector3.new(0, 3, 4), point + Vector3.yAxis * 3))
		Notify.send(player, "info", "Stain ready. Press E to clean it.")
		return true
	end
	runtime.Parent = office
	task.wait(random:NextNumber(2, 5))
	while runtime.Parent == office do
		spawnStain(random:NextNumber() < RESIDUE_CHANCE)
		task.wait(random:NextNumber(SPAWN_MIN, SPAWN_MAX))
	end
end

return Module
