--!strict
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local ServerScriptService = game:GetService("ServerScriptService")

local Energy = require(ServerScriptService.Server.Services.Energy)
local Staff = require(ServerScriptService.Server.Services.OfficeStaff)
type Drink = Energy.Drink

local OfficeRefreshments = {}
local config = require(ReplicatedStorage.Shared.GameConfig).Energy
local ceramic = Color3.fromHex("D4C8AB")
local metal = Color3.fromHex("4D5554")
local glass = Color3.fromHex("63B1C5")

local function nearby(player: Player, position: Vector3, range: number): Humanoid?
	local character = player.Character
	local root = character and character:FindFirstChild("HumanoidRootPart")
	local humanoid = character and character:FindFirstChildOfClass("Humanoid")
	if humanoid and humanoid.Health > 0 and root and root:IsA("BasePart")
		and (root.Position - position).Magnitude <= range then
		return humanoid
	end
	return nil
end

local function addDrink(anchor: BasePart, position: Vector3, kind: Drink)
	local attachment = Instance.new("Attachment")
	attachment.Name = "DrinkPoint"
	attachment.Position = anchor.CFrame:PointToObjectSpace(position)
	attachment.Parent = anchor

	local prompt = Instance.new("ProximityPrompt")
	prompt.Name = "RefreshmentPrompt"
	prompt.ObjectText = if kind == "water" then "Water cooler" else "Coffee machine"
	prompt.ActionText = if kind == "water" then `Drink water  +{config.water}` else `Make coffee  +{config.coffee}`
	prompt.MaxActivationDistance = 7
	prompt.ClickablePrompt = true
	prompt.HoldDuration = if kind == "water" then 0.35 else 0.8
	prompt.Triggered:Connect(function(player)
		if not prompt.Enabled or not nearby(player, attachment.WorldPosition, prompt.MaxActivationDistance) then return end
		Energy.drink(player, kind)
	end)
	prompt.Parent = attachment
end

local function cooler(parent: Instance, name: string, base: CFrame)
	local model = Instance.new("Model")
	model.Name = name
	local function piece(partName: string, size: Vector3, offset: CFrame, color: Color3, material: Enum.Material, collide: boolean?): Part
		local part = Instance.new("Part")
		part.Name = partName
		part.Size = size
		part.CFrame = base * offset
		part.Color = color
		part.Material = material
		part.Anchored = true
		part.CanCollide = collide == true
		part.CanTouch = false
		part.Parent = model
		return part
	end
	local plastic = Enum.Material.SmoothPlastic
	local case = piece("Cabinet", Vector3.new(1.82, 3.34, 1.55), CFrame.new(0, 1.67, 0), ceramic, plastic, true)
	model.PrimaryPart = case
	piece("Plinth", Vector3.new(1.95, 0.18, 1.68), CFrame.new(0, 0.09, 0), metal, plastic)
	piece("ServicePanel", Vector3.new(1.55, 1.30, 0.12), CFrame.new(0, 2.48, -0.82), metal, plastic)
	piece("DripTray", Vector3.new(1.40, 0.12, 0.65), CFrame.new(0, 1.86, -1.13), metal, Enum.Material.Metal)
	piece("Tap", Vector3.new(0.2, 0.15, 0.46), CFrame.new(0, 2.72, -1.06), ceramic, plastic)
	piece("ColdLever", Vector3.new(0.23, 0.28, 0.14), CFrame.new(0, 2.88, -1.20), glass, plastic)
	local upright = CFrame.Angles(0, 0, math.pi / 2)
	local bottle = piece("WaterBottle", Vector3.new(1.35, 1.50, 1.50), CFrame.new(0, 4.16, 0) * upright, glass, Enum.Material.Glass)
	bottle.Shape = Enum.PartType.Cylinder
	bottle.Transparency = 0.22
	local neck = piece("BottleCollar", Vector3.new(0.32, 0.67, 0.67), CFrame.new(0, 3.46, 0) * upright, glass, plastic)
	neck.Shape = Enum.PartType.Cylinder
	local cup = piece("PaperCup", Vector3.new(0.43, 0.34, 0.34), CFrame.new(0, 2.13, -1.20) * upright, Color3.fromHex("EFE4CB"), plastic)
	cup.Shape = Enum.PartType.Cylinder
	addDrink(case, base:PointToWorldSpace(Vector3.new(0, 2.75, -1.45)), "water")
	model.Parent = parent
end

local function addSeat(cushion: BasePart, furniture: Model)
	local back = furniture:FindFirstChild("Back")
	local forward = if furniture.Name == "Chair" and back and back:IsA("BasePart")
		then cushion.Position - back.Position else furniture:GetPivot().LookVector
	local horizontal = Vector3.new(forward.X, 0, forward.Z)
	if horizontal.Magnitude < 0.1 then return end
	local top = cushion.Position + Vector3.new(0, cushion.Size.Y / 2 + 0.05, 0)
	local seat = Instance.new("Seat")
	seat.Name = "RestSeat"
	seat.Size = Vector3.new(0.8, 0.1, 0.8)
	seat.CFrame = CFrame.lookAt(top, top + horizontal)
	seat.Anchored = true
	seat.Transparency = 1
	seat.CanCollide = false
	seat.CanTouch = false
	seat.CanQuery = false
	seat.Parent = cushion

	local prompt = Instance.new("ProximityPrompt")
	prompt.Name = "RestPrompt"
	prompt.ActionText = "Sit down"
	prompt.ObjectText = if furniture.Name == "Sofa" then "Sofa" else "Chair"
	prompt.KeyboardKeyCode = Enum.KeyCode.F
	prompt.GamepadKeyCode = Enum.KeyCode.ButtonY
	prompt.MaxActivationDistance = 4.5
	prompt.RequiresLineOfSight = false
	prompt.ClickablePrompt = true
	prompt.Triggered:Connect(function(player)
		local humanoid = nearby(player, seat.Position, prompt.MaxActivationDistance)
		if prompt.Enabled and humanoid and not humanoid.SeatPart and not seat.Occupant then
			seat:Sit(humanoid)
		end
	end)
	seat:GetPropertyChangedSignal("Occupant"):Connect(function()
		prompt.Enabled = seat.Occupant == nil
	end)
	prompt.Parent = seat
end

function OfficeRefreshments.start()
	local office = workspace:WaitForChild("Office", 10)
	local map = office and office:FindFirstChild("Map")
	if not map then return end
	local room = map:FindFirstChild("BreakRoom")
	local counter = room and room:FindFirstChild("Counter")
	local coffee = counter and counter:FindFirstChild("CoffeeMachine")
	if coffee and coffee:IsA("Model") then
		local anchor = coffee:FindFirstChildWhichIsA("BasePart", true)
		if anchor then
			local box, size = coffee:GetBoundingBox()
			addDrink(anchor, box.Position - Vector3.new(0, 0, size.Z / 2 + 0.45), "coffee")
		end
	end
	for _, furniture in map:GetDescendants() do
		if not furniture:IsA("Model") then continue end
		if furniture.Name == "Chair" then
			local cushion = furniture:FindFirstChild("Seat")
			local station = furniture.Parent
			if cushion and cushion:IsA("BasePart") and not cushion:IsA("Seat")
				and not (station and Staff[station.Name]) then
				addSeat(cushion, furniture)
			end
		elseif furniture.Name == "Sofa" then
			for _, cushion in furniture:GetChildren() do
				if cushion:IsA("BasePart") and cushion.Name == "Cushion" then
					addSeat(cushion, furniture)
				end
			end
		end
	end
	local dispensers = Instance.new("Folder")
	dispensers.Name = "WaterCoolers"
	-- Les deux distributeurs donnent sur les allées de l'open space.
	cooler(dispensers, "EastWaterCooler", CFrame.new(-12, 2, 70.55) * CFrame.Angles(0, math.pi, 0))
	cooler(dispensers, "WestWaterCooler", CFrame.new(-110, 2, 70) * CFrame.Angles(0, math.pi, 0))
	dispensers.Parent = map
end

return OfficeRefreshments
