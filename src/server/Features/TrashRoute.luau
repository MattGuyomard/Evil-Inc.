--!strict

local CollectionService = game:GetService("CollectionService")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Services = script.Parent.Parent.Services
local Equipment = require(Services.CustodialEquipment)
local Guide = require(Services.Guide)
local Rules = require(Services.CustodialRules)
local Notify = require(Services.Notify)
local Tasks = require(Services.Tasks)
local Assets = require(ReplicatedStorage.Shared.Assets)

local TASK = "facilities.empty_trash"
local DARK = Color3.fromRGB(39, 42, 39)
local GREEN = Color3.fromRGB(60, 91, 69)
local PAPER = { Color3.fromRGB(229, 215, 178), Color3.fromRGB(225, 233, 224), Color3.fromRGB(174, 200, 202) }
local random = Random.new()

type Bin = {
	model: Model,
	rim: BasePart,
	prompt: ProximityPrompt,
	key: string,
	frame: CFrame,
	stage: string,
	papers: { Rules.DragItem },
	overflow: Folder?,
	bags: { BasePart },
	caption: string,
}
type Route = { bin: Bin, tool: Tool?, connection: RBXScriptConnection? }

-- Nom affiché sous le panneau : zone dont le sol est sous la corbeille.
local ZONE_NAMES = {
	OpenSpace = "Open Space",
	Accueil = "Reception",
	Technique = "Facilities",
	["Créatures"] = "Creature Care",
	Direction = "Branch Management",
	["Réunion"] = "Meeting",
	Laboratoire = "Laboratory",
	Pause = "Break Room",
	RH = "People Office",
	Printing = "Printing",
	Stockage = "Supplies",
	Hall = "Hall",
}
local function zoneName(office: Instance, position: Vector3): string
	local params = RaycastParams.new()
	params.FilterType = Enum.RaycastFilterType.Include
	local floors = {}
	for _, zone in office:GetChildren() do
		if zone:IsA("Folder") then
			local floor = zone:FindFirstChildWhichIsA("BasePart")
			if floor then
				table.insert(floors, floor)
			end
		end
	end
	params.FilterDescendantsInstances = floors
	local hit = workspace:Raycast(position + Vector3.new(0, 2, 0), Vector3.new(0, -20, 0), params)
	local zone = hit and hit.Instance.Parent
	return if zone then ZONE_NAMES[zone.Name] or zone.Name else "Trash Bin"
end

-- Habille l'outil avec un modèle de ReplicatedStorage.AssetLibrary (sac plein ou propre).
local function dress(tool: Tool, handle: BasePart, modelName: string, scale: number): boolean
	local library = ReplicatedStorage:FindFirstChild("AssetLibrary")
	local tools = library and library:FindFirstChild("Models") and library.Models:FindFirstChild("Tools")
	local source = tools and tools:FindFirstChild(modelName)
	if not source or not source:IsA("Model") then
		return false
	end
	local model = source:Clone()
	if scale ~= 1 then
		model:ScaleTo(model:GetScale() * scale)
	end
	local main: BasePart? = nil
	for _, d in model:GetDescendants() do
		if d:IsA("BasePart") and (not main or d.Size.Magnitude > main.Size.Magnitude) then
			main = d
		end
	end
	if not main then
		return false
	end
	handle.Size, handle.Color, handle.Material, handle.Shape = main.Size, main.Color, main.Material, Enum.PartType.Block
	if main:IsA("Part") then
		handle.Shape = main.Shape
	end
	for _, d in model:GetDescendants() do
		if d:IsA("BasePart") and d ~= main then
			Equipment.attach(tool, handle, d.Name, d.Size, main.CFrame:ToObjectSpace(d.CFrame), d.Color)
		end
	end
	model:Destroy()
	return true
end

local Module = {}

function Module.start()
	local office = workspace:FindFirstChild("Office")
	local spot
	for _, candidate in CollectionService:GetTagged("BroomSpot") do
		if candidate:IsA("BasePart") and office and candidate:IsDescendantOf(office) then
			spot = candidate
			break
		end
	end
	if not office or not spot then
		warn("[TrashRoute] Maintenance marker not found")
		return
	end
	local runtime = Instance.new("Folder")
	runtime.Name = "TrashCollection"
	runtime.Parent = office
	local floor = spot.Position.Y - spot.Size.Y / 2
	local base = Vector3.new(spot.Position.X - 6.6, floor, spot.Position.Z + 6.5)
	local cf = CFrame.new(base)
	Equipment.part(runtime, "CartBase", Vector3.new(3.6, 0.28, 2.4), cf * CFrame.new(0, 0.68, 0), GREEN)
	for _, x in { -1.72, 1.72 } do
		Equipment.part(runtime, "CartSide", Vector3.new(0.16, 1.42, 2.4), cf * CFrame.new(x, 1.51, 0), GREEN)
		for _, z in { -0.87, 0.87 } do
			local wheel =
				Equipment.part(runtime, "Wheel", Vector3.new(0.23, 0.67, 0.67), cf * CFrame.new(x, 0.36, z), DARK)
			wheel.Shape = Enum.PartType.Cylinder
		end
	end
	for _, z in { -1.14, 1.14 } do
		Equipment.part(runtime, "CartEnd", Vector3.new(3.6, 1.42, 0.16), cf * CFrame.new(0, 1.51, z), GREEN)
	end
	local dock =
		Equipment.part(runtime, "CollectionCart", Vector3.new(1.1, 0.2, 0.8), cf * CFrame.new(0, 1.95, 0), GREEN)
	dock.Transparency = 1
	local roll =
		Equipment.part(runtime, "CleanRoll", Vector3.new(0.83, 0.65, 0.65), cf * CFrame.new(2.45, 1.43, 0), DARK)
	roll.Shape = Enum.PartType.Cylinder
	Equipment.part(runtime, "RollStand", Vector3.new(0.91, 0.15, 0.75), cf * CFrame.new(2.45, 1.03, 0), GREEN)
	local dropPrompt = Equipment.prompt(dock, "Drop the bag", "Collection cart")
	local takePrompt = Equipment.prompt(roll, "Take a clean bag", "Bag roll")
	local routes: { [Player]: Route } = {}
	local bins: { Bin } = {}

	local function bagVisible(bin: Bin, visible: boolean)
		for _, bag in bin.bags do
			bag.Transparency = if visible then 0 else 1
		end
	end
	local function refresh()
		dropPrompt.Enabled, takePrompt.Enabled = false, false
		for _, route in routes do
			if route.bin.stage == "carry" then
				dropPrompt.Enabled = true
			end
			if route.bin.stage == "roll" then
				takePrompt.Enabled = true
			end
		end
	end
	local function spawn(bin: Bin)
		if bin.overflow then
			bin.overflow:Destroy()
		end
		local overflow = Instance.new("Folder")
		overflow.Name = "TrashOverflow"
		bin.overflow = overflow
		bin.papers = {}
		local amount = random:NextInteger(3, 5)
		for i = 1, amount do
			local start = Vector2.new((i - (amount + 1) / 2) * 0.41, random:NextNumber(0.43, 0.91))
			local target = Vector2.new(math.clamp(start.X, -0.46, 0.46), -0.17 + random:NextNumber(-0.15, 0.09))
			table.insert(bin.papers, { start = start, target = target, radius = 0.36 })
			local size = random:NextNumber(0.27, 0.42)
			local scrap = Equipment.part(
				overflow,
				"OverflowPaper",
				Vector3.one * size,
				bin.frame * CFrame.new(start.X, start.Y, -0.13) * CFrame.Angles(0.21 * i, 0.97 * i, -0.39 * i),
				PAPER[(i - 1) % #PAPER + 1]
			)
			scrap.Shape = if i % 2 == 0 then Enum.PartType.Ball else Enum.PartType.Block
		end
		overflow.Parent = bin.model
		bin.stage, bin.prompt.Enabled = "full", true
		bin.prompt:AddTag("OfficeTaskPrompt")
		bin.prompt.ActionText = "Pack the bag"
		bagVisible(bin, true)
	end
	local function reset(player: Player, route: Route, complete: boolean)
		if routes[player] ~= route then
			return
		end
		routes[player] = nil
		if route.connection then
			route.connection:Disconnect()
		end
		if route.tool then
			route.tool:Destroy()
		end
		Guide.clear(player)
		local bin = route.bin
		if complete then
			bin.stage, bin.prompt.Enabled = "clean", false
			bagVisible(bin, true)
		else
			Tasks.closeGestures(bin.key)
			spawn(bin)
		end
		refresh()
	end

	local function issue(player: Player, full: boolean): Tool?
		local character = player.Character
		local humanoid = character and character:FindFirstChildOfClass("Humanoid")
		local backpack = player:FindFirstChildOfClass("Backpack")
		if not humanoid or humanoid.Health <= 0 or not backpack then
			return nil
		end
		local size = if full then Vector3.new(1.25, 1.44, 1.19) else Vector3.new(0.58, 0.18, 0.53)
		local tool, body = Equipment.tool(if full then "Trash bag" else "Clean bag", size, DARK)
		tool:SetAttribute("CustodialCarry", full)
		if
			not dress(tool, body, if full then "TrashBagFull" else "TrashBagEmpty", if full then 1.15 else 1) and full
		then
			body.Shape = Enum.PartType.Ball
			Equipment.attach(tool, body, "Knot", Vector3.new(0.39, 0.27, 0.34), CFrame.new(0, 0.67, 0), DARK)
		end
		if full then
			tool.Grip = CFrame.new(0, 0.34, -0.28) * CFrame.Angles(0, 0, math.rad(19))
		end
		tool.Parent = backpack
		humanoid:EquipTool(tool)
		return tool
	end

	local function startCarry(player: Player, bin: Bin): boolean
		if bin.stage ~= "full" or routes[player] then
			return false
		end
		local tool = issue(player, true)
		if not tool then
			return false
		end
		local route: Route = { bin = bin, tool = tool }
		routes[player] = route
		route.connection = player.CharacterRemoving:Connect(function()
			reset(player, route, false)
		end)
		if bin.overflow then
			bin.overflow:Destroy()
			bin.overflow = nil
		end
		bin.stage, bin.prompt.Enabled = "carry", false
		bin.prompt:RemoveTag("OfficeTaskPrompt")
		bagVisible(bin, false)
		refresh()
		Assets.play("bagFlutter", bin.rim, 0.48)
		Notify.send(player, "info", "Take the bag to the collection cart (Maintenance).")
		Guide.show(player, dock, "Collection cart", {
			taskId = TASK,
			step = "Take the bag to the collection cart (Maintenance)",
			onCancel = function()
				reset(player, route, false)
			end,
		})
		task.delay(240, function()
			reset(player, route, false)
		end)
		return true
	end

	dropPrompt.Triggered:Connect(function(player)
		local route = routes[player]
		if
			not dropPrompt.Enabled
			or not route
			or route.bin.stage ~= "carry"
			or not Equipment.near(player, dock.Position, 9)
			or not route.tool
			or route.tool.Parent ~= player.Character
		then
			return
		end
		route.tool:Destroy()
		route.tool = nil
		route.bin.stage = "roll"
		refresh()
		Assets.play("bagDrop", dock, 0.7)
		Assets.play("binKnock", dock, 0.35, 1, 0.6)
		Notify.send(player, "info", "Grab a clean bag from the roll next to the cart.")
		Guide.show(player, roll, "Bag roll", {
			taskId = TASK,
			step = "Grab a clean bag from the roll next to the cart",
			onCancel = function()
				reset(player, route, false)
			end,
		})
	end)
	takePrompt.Triggered:Connect(function(player)
		local route = routes[player]
		if
			not takePrompt.Enabled
			or not route
			or route.bin.stage ~= "roll"
			or not Equipment.near(player, roll.Position, 9)
		then
			return
		end
		local tool = issue(player, false)
		if not tool then
			return
		end
		route.tool = tool
		route.bin.stage = "install"
		route.bin.prompt.Enabled = true
		route.bin.prompt.ActionText = "Fit the clean bag"
		refresh()
		Assets.play("plasticRip", roll, 0.6)
		Notify.send(player, "info", "Go back to the bin to fit the clean bag.")
		Guide.show(player, route.bin.rim, "Trash Bin", {
			taskId = TASK,
			step = "Go back to the bin to fit the clean bag",
			onCancel = function()
				reset(player, route, false)
			end,
		})
	end)
	Players.PlayerRemoving:Connect(function(player)
		local route = routes[player]
		if route then
			reset(player, route, false)
		end
	end)

	local handles = {
		{ start = Vector2.new(-0.65, 0.52), target = Vector2.new(-0.055, 0.81), radius = 0.22 },
		{ start = Vector2.new(0.65, 0.52), target = Vector2.new(0.055, 0.81), radius = 0.22 },
	}
	-- nœud : tiré de 0,8 stud seulement (le sac ne monte plus trop haut)
	local lift = { { start = Vector2.new(0, 0.81), target = Vector2.new(0, 1.6), radius = 0.42 } }
	local corners = {}
	for _, corner in { Vector2.new(-1, -1), Vector2.new(1, -1), Vector2.new(-1, 1), Vector2.new(1, 1) } do
		table.insert(corners, { start = corner * 0.29, target = corner * 0.63, radius = 0.18 })
	end

	local function open(player: Player, bin: Bin): boolean
		if not bin.prompt.Enabled or Tasks.busy(bin.key) or not Equipment.near(player, bin.rim.Position, 9) then
			return false
		end
		if not Tasks.canDo(player, TASK) then
			Tasks.deny(player, TASK)
			return false
		end
		local install = bin.stage == "install"
		local route = routes[player]
		if install then
			if not route or route.bin ~= bin or not route.tool or route.tool.Parent ~= player.Character then
				return false
			end
		elseif bin.stage ~= "full" or route then
			return false
		end
		local center = bin.rim.Position + Vector3.yAxis * 0.065
		local frame = if install
			then CFrame.fromMatrix(center, bin.frame.RightVector, -bin.frame.LookVector)
			else bin.frame
		local camera = if install
			then CFrame.lookAt(center + Vector3.yAxis * 4.5, center, -bin.frame.LookVector)
			else CFrame.lookAt(
				center + bin.frame.LookVector * 6 + Vector3.yAxis * 2.35,
				center + Vector3.yAxis * 0.88
			)
		return Tasks.openGesture(player, {
			taskId = TASK,
			key = bin.key,
			origin = bin.rim.Position,
			maxDistance = 10,
			payload = {
				model = bin.model,
				camera = camera,
				frame = frame,
				install = install,
				compact = true,
				papers = bin.papers,
				caption = bin.caption,
				handles = handles,
				lift = lift,
				corners = corners,
			},
			isCurrent = function()
				return bin.stage == (if install then "install" else "full") and bin.model.Parent ~= nil
			end,
			canContinue = function(owner)
				return not install
					or (
						route ~= nil
						and routes[owner] == route
						and route.tool ~= nil
						and route.tool.Parent == owner.Character
					)
			end,
			step = Rules.trash(bin.papers, handles, lift, corners, install),
			onStage = if not install
				then function(owner)
					return startCarry(owner, bin)
				end
				else nil,
			onSuccess = function(owner)
				if route then
					reset(owner, route, true)
					Assets.play("bagFlutter", bin.rim, 0.5)
				end
			end,
		})
	end

	for i, model in CollectionService:GetTagged("TrashBin") do
		if not model:IsA("Model") or not model:IsDescendantOf(office) then
			continue
		end
		local rim = model:FindFirstChild("Rim")
		if not rim or not rim:IsA("BasePart") then
			continue
		end
		local look = model:GetPivot().LookVector
		local out = Vector3.new(look.X, 0, look.Z).Unit
		local frame = CFrame.lookAt(rim.Position, rim.Position + out)
		local prompt = Equipment.prompt(rim, "Pack the bag", "Trash Bin")
		prompt.Enabled = false
		Tasks.markPrompt(prompt, TASK)
		local bin: Bin = {
			model = model,
			rim = rim,
			prompt = prompt,
			key = TASK .. ":" .. i,
			stage = "clean",
			frame = frame,
			papers = {},
			bags = {},
			caption = zoneName(office, rim.Position),
		}
		-- Sac : le repli d'origine était un disque plein posé sur le bord (il se lisait
		-- comme un couvercle, sac « hors de la poubelle »). On l'échange contre un fin
		-- liseré autour du bord et le sac descend dans la corbeille, ouverture visible.
		local bag = model:FindFirstChild("Bag")
		if bag and bag:IsA("BasePart") then
			local top = rim.Position.Y - 0.3
			bag.Size = Vector3.new(1.75, bag.Size.Y, bag.Size.Z)
			bag.CFrame = CFrame.new(rim.Position.X, top - 0.875, rim.Position.Z) * (bag.CFrame - bag.CFrame.Position)
			table.insert(bin.bags, bag)
		end
		local fold = model:FindFirstChild("BagFold")
		if fold and fold:IsA("BasePart") then
			fold.Transparency = 1
			fold.CanQuery = false
			local radius = rim.Size.Y / 2 + 0.03
			for k = 0, 17 do
				local angle = k / 18 * math.pi * 2
				local lip = Equipment.part(
					model,
					"BagLip",
					Vector3.new(0.34, 0.24, 0.04),
					CFrame.new(rim.Position + Vector3.new(math.cos(angle) * radius, -0.06, math.sin(angle) * radius))
						* CFrame.Angles(0, -angle + math.pi / 2, 0),
					fold.Color
				)
				lip.CanQuery = false
				table.insert(bin.bags, lip)
			end
		end
		prompt.Triggered:Connect(function(player)
			open(player, bin)
		end)
		table.insert(bins, bin)
	end
	refresh()

	local function spawnNext(): Bin?
		local activeCount = 0
		local clean = {}
		for _, bin in bins do
			if bin.stage == "clean" then
				table.insert(clean, bin)
			else
				activeCount += 1
			end
		end
		if #clean == 0 or activeCount >= 3 then
			return nil
		end
		local bin = clean[random:NextInteger(1, #clean)]
		spawn(bin)
		return bin
	end

	Module.devStart = function(player: Player): boolean
		if routes[player] then
			return false
		end
		local choice
		for _, bin in bins do
			if bin.stage == "full" and not Tasks.busy(bin.key) then
				choice = bin
				break
			end
		end
		choice = choice or spawnNext()
		local character = player.Character
		if not choice or not character then
			return false
		end
		local selected = choice
		local at = selected.rim.Position + selected.frame.LookVector * 4
		character:PivotTo(CFrame.lookAt(at, selected.rim.Position))
		task.delay(0.25, function()
			open(player, selected)
		end)
		return true
	end

	task.wait(12)
	while runtime:IsDescendantOf(workspace) do
		spawnNext()
		task.wait(random:NextNumber(35, 80))
	end
end

return Module
