--!strict
-- Les postes appartiennent à la session du serveur et sont libérés au départ.
local CollectionService = game:GetService("CollectionService")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local ServerScriptService = game:GetService("ServerScriptService")

local Career = require(ServerScriptService.Server.Services.Career)
local OfficeStaff = require(ServerScriptService.Server.Services.OfficeStaff)
local Config = require(ReplicatedStorage.Shared.WorkstationConfig)
local GameConfig = require(ReplicatedStorage.Shared.GameConfig)
local Remotes = require(ReplicatedStorage.Shared.Remotes)

local attributes = GameConfig.Attributes
local random = Random.new()
local Workstations = {}

type Station = { model: Model, screen: BasePart, plate: BasePart, mount: BasePart, surface: SurfaceGui, rank: TextLabel, username: TextLabel }
type Assignment = { station: Station, connections: { RBXScriptConnection } }

local function makePlate(model: Model, screen: BasePart, divider: BasePart): Station
	-- Tous les CRT tournent leur face avant vers le siège. La cloison est derrière eux.
	local depth = screen.CFrame:PointToObjectSpace(divider.Position).Z
	local top = divider.Position.Y + divider.Size.Y / 2 - screen.Position.Y
	local plate = Instance.new("Part")
	plate.Name = "Nameplate"
	plate.Size = Vector3.new(2.95, 0.64, 0.09)
	-- Surélevée au-dessus des classeurs et des CRT, sur un support fixé au rail.
	plate.CFrame = screen.CFrame * CFrame.new(2.6, top + 1.58, depth - divider.Size.Z / 2 - plate.Size.Z / 2 - 0.015)
	plate.Color = Color3.fromHex("514738")
	plate.Material = Enum.Material.Metal
	plate.Anchored = true
	plate.CanCollide = false
	plate.CanTouch = false
	plate.CanQuery = false
	plate.CastShadow = false
	plate.Transparency = 1
	local mount = plate:Clone()
	mount.Name = "RailMount"
	mount.Size = Vector3.new(0.22, 1.24, 0.1)
	mount.CFrame = plate.CFrame * CFrame.new(0, -0.87, 0.028)
	mount.Parent = plate

	local surface = Instance.new("SurfaceGui")
	surface.Name = "Engraving"
	surface.Face = Enum.NormalId.Front
	surface.LightInfluence = 0.78
	surface.MaxDistance = 32
	surface.SizingMode = Enum.SurfaceGuiSizingMode.FixedSize
	surface.CanvasSize = Vector2.new(592, 128)
	surface.Enabled = false
	surface.Parent = plate
	local inset = Instance.new("Frame")
	inset.Name = "Brass"
	inset.BorderSizePixel = 0
	inset.Position = UDim2.fromOffset(9, 9)
	inset.Size = UDim2.new(1, -18, 1, -18)
	inset.BackgroundColor3 = Color3.fromHex("CEB989")
	inset.Parent = surface
	local finish = Instance.new("UIGradient")
	finish.Color = ColorSequence.new(Color3.fromHex("FFF6DD"), Color3.fromHex("B3A48C"))
	finish.Rotation = 90
	finish.Parent = inset

	local function label(name: string, y: number, height: number, weight: Enum.FontWeight, maxSize: number): TextLabel
		local text = Instance.new("TextLabel")
		text.Name = name
		text.BackgroundTransparency = 1
		text.Position = UDim2.fromOffset(12, y)
		text.Size = UDim2.new(1, -24, 0, height)
		text.Text = ""
		text.TextScaled = true
		text.TextColor3 = Color3.fromHex("221D15")
		text.FontFace = Font.new(Font.fromEnum(Enum.Font.RobotoCondensed).Family, weight)
		local size = Instance.new("UITextSizeConstraint")
		size.MaxTextSize = maxSize
		size.Parent = text
		text.Parent = inset
		return text
	end
	local rank = label("RankTitle", 5, 57, Enum.FontWeight.Bold, 54)
	local username = label("Username", 62, 43, Enum.FontWeight.Medium, 41)
	plate.Parent = model
	return { model = model, screen = screen, plate = plate, mount = mount, surface = surface, rank = rank, username = username }
end

function Workstations.start()
	local office = workspace:FindFirstChild("Office")
	local map = office and office:FindFirstChild("Map")
	local openSpace = map and map:FindFirstChild("OpenSpace")
	if not openSpace then
		warn("[Workstations] Open space not found.")
		return
	end

	local free: { Station } = {}
	for _, computer in CollectionService:GetTagged(Config.computerTag) do
		local model = computer.Parent
		local cluster = model and model.Parent
		local divider = cluster and cluster:FindFirstChild("DividerLong")
		local screen = computer:FindFirstChild("Screen")
		if model and model:IsA("Model") and model.Name:match("^Workstation%d+$") and not OfficeStaff[model.Name]
			and cluster and cluster.Parent == openSpace and screen and screen:IsA("BasePart")
			and divider and divider:IsA("BasePart") then
			table.insert(free, makePlate(model, screen, divider))
		end
	end
	if #free == 0 then
		warn("[Workstations] No usable workstations found.")
		return
	end

	local assignments: { [Player]: Assignment } = {}
	local waiting: { Player } = {}
	local lastRequest: { [Player]: number } = {}
	local use = Remotes.event("UseWorkstation")

	local function assign(player: Player)
		if assignments[player] or player.Parent ~= Players then return end
		if #free == 0 then
			table.insert(waiting, player)
			return
		end
		local station = table.remove(free, random:NextInteger(1, #free))
		assert(station)
		local function refreshRank()
			local rank = player:GetAttribute(attributes.rank)
			local department = player:GetAttribute(attributes.department)
			station.rank.Text = if typeof(rank) == "number"
				then Career.displayedRank(rank, if typeof(department) == "string" then department else nil).title
				else "Employee"
		end
		assignments[player] = {
			station = station,
			connections = {
				player:GetAttributeChangedSignal(attributes.rank):Connect(refreshRank),
				player:GetAttributeChangedSignal(attributes.department):Connect(refreshRank),
			},
		}
		refreshRank()
		station.username.Text = "(@" .. player.Name .. ")"
		station.plate.Transparency = 0
		station.mount.Transparency = 0
		station.surface.Enabled = true
		player:SetAttribute(Config.assignmentAttribute, station.model.Name)
	end

	Players.PlayerAdded:Connect(assign)
	Players.PlayerRemoving:Connect(function(player)
		lastRequest[player] = nil
		local waitingIndex = table.find(waiting, player)
		if waitingIndex then table.remove(waiting, waitingIndex) end
		local assignment = assignments[player]
		if not assignment then return end
		assignments[player] = nil
		for _, connection in assignment.connections do connection:Disconnect() end
		local station = assignment.station
		station.rank.Text = ""
		station.username.Text = ""
		station.plate.Transparency = 1
		station.mount.Transparency = 1
		station.surface.Enabled = false
		table.insert(free, station)
		local nextPlayer = table.remove(waiting, 1)
		if nextPlayer then assign(nextPlayer) end
	end)
	for _, player in Players:GetPlayers() do assign(player) end

	use.OnServerEvent:Connect(function(player: Player)
		local now = os.clock()
		if now - (lastRequest[player] or -math.huge) < 0.45 then return end
		lastRequest[player] = now
		local assignment = assignments[player]
		if not assignment then return end
		local station = assignment.station
		local character = player.Character
		local root = character and character:FindFirstChild("HumanoidRootPart")
		local humanoid = character and character:FindFirstChildOfClass("Humanoid")
		if not root or not root:IsA("BasePart") or not humanoid or humanoid.Health <= 0
			or not station.screen:IsDescendantOf(openSpace)
			or (root.Position - station.screen.Position).Magnitude > Config.useDistance then return end
		-- Le côté arrière de la cloison n'est pas un point d'accès.
		if station.screen.CFrame:PointToObjectSpace(root.Position).Z >= 0 then return end
		use:FireClient(player, station.model.Name)
	end)
end

return Workstations
