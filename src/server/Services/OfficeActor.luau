--!strict
local PathfindingService = game:GetService("PathfindingService")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local TweenService = game:GetService("TweenService")
local Remotes = require(ReplicatedStorage.Shared.Remotes)

local GROUP = "OfficeNPC"
local PLAYER_GROUP = "OfficePlayer"
local Actor = {}

export type Appearance = { outfit: string, skin: string, hair: string }
export type Actor = {
	model: Model, root: BasePart, humanoid: Humanoid, status: TextLabel,
	head: BasePart, nextSpeech: number,
	walk: AnimationTrack, idle: AnimationTrack, sit: AnimationTrack,
}

function Actor.setupCollisions()
	if not workspace:IsCollisionGroupRegistered(GROUP) then workspace:RegisterCollisionGroup(GROUP) end
	if not workspace:IsCollisionGroupRegistered(PLAYER_GROUP) then workspace:RegisterCollisionGroup(PLAYER_GROUP) end
	workspace:CollisionGroupSetCollidable(GROUP, GROUP, false)
	workspace:CollisionGroupSetCollidable(GROUP, PLAYER_GROUP, false)
	local function bind(player: Player)
		local function characterAdded(character: Model)
			local function assign(part: Instance)
				if part:IsA("BasePart") and not part:FindFirstAncestorWhichIsA("Tool") then
					part.CollisionGroup = PLAYER_GROUP
				end
			end
			character.DescendantAdded:Connect(assign)
			for _, part in character:GetDescendants() do assign(part) end
		end
		player.CharacterAdded:Connect(characterAdded)
		if player.Character then characterAdded(player.Character) end
	end
	Players.PlayerAdded:Connect(bind)
	for _, player in Players:GetPlayers() do bind(player) end
end

function Actor.template(description: HumanoidDescription?): Model?
	local look = description or Instance.new("HumanoidDescription")
	local success, model = pcall(Players.CreateHumanoidModelFromDescriptionAsync, Players, look, Enum.HumanoidRigType.R15)
	if not description then look:Destroy() end
	return if success then model else nil
end

local function label(parent: Instance, text: string, y: number, height: number, size: number, color: Color3): TextLabel
	local item = Instance.new("TextLabel")
	item.BackgroundTransparency = 1
	item.Position = UDim2.fromOffset(0, y)
	item.Size = UDim2.new(1, 0, 0, height)
	item.Font = Enum.Font.GothamMedium
	item.Text = text
	item.TextSize = size
	item.TextColor3 = color
	item.TextStrokeColor3 = Color3.fromHex("1B1714")
	item.TextStrokeTransparency = 0.22
	item.TextTruncate = Enum.TextTruncate.AtEnd
	item.Parent = parent
	return item
end

local function billboard(head: BasePart, name: string, size: Vector2, height: number): BillboardGui
	local gui = Instance.new("BillboardGui")
	gui.Name = name
	gui.Size = UDim2.fromOffset(size.X, size.Y)
	gui.StudsOffsetWorldSpace = Vector3.new(0, height, 0)
	gui.MaxDistance = 42
	gui.Adornee = head
	gui.LightInfluence = 0
	gui.Parent = head
	return gui
end

local function accessory(parent: BasePart, name: string, shape: Enum.PartType, size: Vector3, offset: CFrame, color: Color3)
	local part = Instance.new("Part")
	part.Name = name
	if shape == Enum.PartType.Ball then
		part.Size = Vector3.one
		local mesh = Instance.new("SpecialMesh")
		mesh.MeshType = Enum.MeshType.Sphere
		mesh.Scale = size
		mesh.Parent = part
	else
		part.Size = size
	end
	part.CFrame = parent.CFrame * offset
	part.Color = color
	part.CanCollide = false
	part.CanTouch = false
	part.CanQuery = false
	part.Massless = true
	part.CollisionGroup = GROUP
	local weld = Instance.new("WeldConstraint")
	weld.Part0 = parent
	weld.Part1 = part
	weld.Parent = part
	part.Parent = parent
end

local function track(animator: Animator, name: string, asset: string, priority: Enum.AnimationPriority): AnimationTrack
	local animation = Instance.new("Animation")
	animation.Name = name
	animation.AnimationId = "rbxassetid://" .. asset
	animation.Parent = animator
	local loaded = animator:LoadAnimation(animation)
	loaded.Priority = priority
	loaded.Looped = true
	return loaded
end

function Actor.spawn(template: Model, parent: Instance, name: string, role: string, at: CFrame, appearance: Appearance, variant: number): Actor
	local model = template:Clone()
	model.Name = name
	local humanoid = model:FindFirstChildOfClass("Humanoid")
	local root = model:FindFirstChild("HumanoidRootPart")
	local head = model:FindFirstChild("Head")
	local torso = model:FindFirstChild("UpperTorso")
	assert(humanoid and root and root:IsA("BasePart") and head and head:IsA("BasePart") and torso and torso:IsA("BasePart"))
	model.PrimaryPart = root
	humanoid.DisplayDistanceType = Enum.HumanoidDisplayDistanceType.None
	humanoid.WalkSpeed = 8.5
	for _, part in model:GetDescendants() do
		if part:IsA("BasePart") then part.CollisionGroup = GROUP end
	end
	if not model:FindFirstChildOfClass("Shirt") or not model:FindFirstChildOfClass("Pants") then
		local bodyColors = model:FindFirstChildOfClass("BodyColors")
		if bodyColors then bodyColors:Destroy() end
		local skin, outfit, hair = Color3.fromHex(appearance.skin), Color3.fromHex(appearance.outfit), Color3.fromHex(appearance.hair)
		for _, part in model:GetDescendants() do
			if part:IsA("BasePart") then
				if part == head or part.Name:match("Hand$") then
					part.Color = skin
				elseif part.Name:match("Foot$") then
					part.Color = Color3.fromHex("292522")
				elseif part.Name:match("Leg$") then
					part.Color = Color3.fromHex("393638")
				else
					part.Color = outfit
				end
			end
		end
		accessory(head, "Hair", Enum.PartType.Ball, Vector3.new(head.Size.X * 1.12, 0.72, head.Size.Z * 1.14),
			CFrame.new(0, 0.41, 0.04), hair)
		if variant % 3 == 0 then
			accessory(head, "HairBun", Enum.PartType.Ball, Vector3.new(0.48, 0.47, 0.47), CFrame.new(0.14, 0.48, 0.29), hair)
		else
			accessory(head, "SidePart", Enum.PartType.Ball, Vector3.new(0.55, 0.25, 0.24),
				CFrame.new(if variant % 2 == 0 then 0.16 else -0.16, 0.28, -head.Size.Z * 0.39) * CFrame.Angles(0, 0, 0.19), hair)
		end
		accessory(torso, "Collar", Enum.PartType.Block, Vector3.new(0.37, 0.22, 0.045),
			CFrame.new(0, torso.Size.Y * 0.36, -torso.Size.Z / 2), Color3.fromHex("E4D9C5"))
		accessory(torso, "Tie", Enum.PartType.Block, Vector3.new(0.12, 0.51, 0.045),
			CFrame.new(0, torso.Size.Y * 0.13, -torso.Size.Z / 2 - 0.025), Color3.fromHex("302C37"))
		if role ~= "Visitor" then
			accessory(torso, "StaffBadge", Enum.PartType.Block, Vector3.new(0.22, 0.12, 0.04),
				CFrame.new(0.43, torso.Size.Y * 0.21, -torso.Size.Z / 2), Color3.fromHex("C09758"))
		end
	end

	local info = billboard(head, "Identity", Vector2.new(198, 67), 1.48)
	local nameText = label(info, name, 0, 23, 18, Color3.fromHex("FFF1D9"))
	nameText.Name = "CharacterName"
	local roleText = label(info, role, 22, 19, 14, Color3.fromHex("E5BD75"))
	roleText.Name = "Role"
	local status = label(info, "", 40, 20, 14, Color3.fromHex("E9E5D9"))
	status.Name = "Activity"

	model:PivotTo(at)
	model.Parent = parent
	root:SetNetworkOwner(nil)
	local animator = humanoid:FindFirstChildOfClass("Animator") or Instance.new("Animator", humanoid)
	local walk = track(animator, "Walk", "507777826", Enum.AnimationPriority.Movement)
	local idle = track(animator, "Idle", "507766666", Enum.AnimationPriority.Idle)
	local sit = track(animator, "Sit", "2506281703", Enum.AnimationPriority.Action)
	idle:Play(0.25)
	return { model = model, root = root, humanoid = humanoid, status = status, head = head,
		nextSpeech = 0, walk = walk, idle = idle, sit = sit }
end

function Actor.say(npc: Actor, line: string, force: boolean?): boolean
	local now = os.clock()
	if not npc.model.Parent or (not force and now < npc.nextSpeech) then return false end
	npc.nextSpeech = now + 12
	Remotes.event("OfficeDialogue"):FireAllClients(npc.head, line)
	return true
end

local function horizontal(a: Vector3, b: Vector3): number
	local delta = a - b
	return Vector2.new(delta.X, delta.Z).Magnitude
end

function Actor.walkTo(npc: Actor, target: Vector3): boolean
	if horizontal(npc.root.Position, target) < 0.9 then return true end
	local path = PathfindingService:CreatePath({ AgentRadius = 1.25, AgentHeight = 5, AgentCanJump = false, WaypointSpacing = 5 })
	local found = pcall(path.ComputeAsync, path, npc.root.Position, target)
	if not found or path.Status ~= Enum.PathStatus.Success then
		path:Destroy()
		return false
	end
	npc.humanoid.AutoRotate = true
	local arrived = true
	for _, waypoint in path:GetWaypoints() do
		if horizontal(npc.root.Position, waypoint.Position) < 0.9 then continue end
		npc.humanoid:MoveTo(waypoint.Position)
		local position = npc.root.Position
		local progressedAt = os.clock()
		local deadline = progressedAt + horizontal(position, waypoint.Position) / npc.humanoid.WalkSpeed + 2
		repeat
			local dt = task.wait(0.1)
			local nextPosition = npc.root.Position
			local speed = horizontal(position, nextPosition) / dt
			position = nextPosition
			if speed > 0.7 then
				progressedAt = os.clock()
				if npc.idle.IsPlaying then npc.idle:Stop(0.12) end
				if not npc.walk.IsPlaying then npc.walk:Play(0.16) end
				npc.walk:AdjustSpeed(math.clamp(speed / 10, 0.35, 1.25))
			elseif os.clock() - progressedAt >= 0.24 then
				if npc.walk.IsPlaying then npc.walk:Stop(0.15) end
				if not npc.idle.IsPlaying then npc.idle:Play(0.18) end
			end
		until not npc.model.Parent or os.clock() >= deadline or os.clock() - progressedAt >= 0.95
			or horizontal(npc.root.Position, waypoint.Position) < 1.05
		if not npc.model.Parent or horizontal(npc.root.Position, waypoint.Position) >= 1.05 then
			arrived = false
			break
		end
	end
	path:Destroy()
	if npc.model.Parent then
		npc.humanoid:MoveTo(npc.root.Position)
		npc.walk:Stop(0.2)
		if not npc.idle.IsPlaying then npc.idle:Play(0.2) end
	end
	return arrived and horizontal(npc.root.Position, target) < 1.8
end

function Actor.face(npc: Actor, point: Vector3)
	local center = npc.root.Position
	local flat = Vector3.new(point.X, center.Y, point.Z)
	npc.humanoid.AutoRotate = false
	if (flat - center).Magnitude > 0.1 then npc.model:PivotTo(CFrame.lookAt(center, flat)) end
end

function Actor.sitAt(npc: Actor, seat: Seat, duration: number, typing: boolean): boolean
	if seat.Occupant then return false end
	local standing = npc.root.CFrame
	seat:Sit(npc.humanoid)
	task.wait(0.18)
	if seat.Occupant ~= npc.humanoid then return false end
	npc.idle:Stop(0.2)
	npc.sit:Play(0.2)
	local shoulders: { [Motor6D]: CFrame } = {}
	if typing then
		for _, part in npc.model:GetDescendants() do
			if part:IsA("Motor6D") and (part.Name == "RightShoulder" or part.Name == "LeftShoulder") then
				shoulders[part] = part.C0
			end
		end
	end
	local untilTime = os.clock() + duration
	local beat = false
	while npc.model.Parent and seat.Occupant == npc.humanoid and os.clock() < untilTime do
		for joint, base in shoulders do
			local angle = if beat == (joint.Name == "RightShoulder") then -0.58 else -0.46
			TweenService:Create(joint, TweenInfo.new(0.16), { C0 = base * CFrame.Angles(angle, 0, 0) }):Play()
		end
		beat = not beat
		task.wait(0.31)
	end
	if not npc.model.Parent then return true end
	for joint, base in shoulders do joint.C0 = base end
	npc.sit:Stop(0.2)
	npc.humanoid.Sit = false
	local releaseBy = os.clock() + 0.9
	repeat task.wait() until npc.humanoid.SeatPart ~= seat or os.clock() >= releaseBy
	local weld = seat:FindFirstChild("SeatWeld")
	if seat.Occupant == npc.humanoid and weld and weld:IsA("Weld")
		and weld.Part1 and weld.Part1:IsDescendantOf(npc.model) then
		weld:Destroy()
	end
	-- Le point d'approche a déjà été atteint à pied. Il dégage le fauteuil fixe.
	npc.model:PivotTo(standing)
	npc.root.AssemblyLinearVelocity = Vector3.zero
	npc.root.AssemblyAngularVelocity = Vector3.zero
	if npc.root:CanSetNetworkOwnership() then npc.root:SetNetworkOwner(nil) end
	npc.humanoid:ChangeState(Enum.HumanoidStateType.GettingUp)
	npc.idle:Play(0.2)
	return true
end

return Actor
