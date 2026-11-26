--!strict

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Services = script.Parent.Parent.Services
local GestureRules = require(Services.GestureRules)
local Notify = require(Services.Notify)
local Guide = require(Services.Guide)
local Tasks = require(Services.Tasks)
local TaskCatalog = require(ReplicatedStorage.Shared.TaskCatalog)

local PLAN = "facilities.erase_plan"
local FEED = "facilities.feed_specimens"
local MAIL = "supplies.sort_capsule"
local COLA = "supplies.restock_cola"
local BRASS = Color3.fromRGB(173, 133, 70)
local METAL = Color3.fromRGB(47, 55, 52)
local RED = Color3.fromRGB(146, 43, 38)
local CREAM = Color3.fromRGB(236, 216, 174)
local random = Random.new()
local starters: {[string]: (Player) -> boolean} = {}
local OfficeJobs = {}

function OfficeJobs.handles(taskId: string): boolean
	return taskId == PLAN or taskId == FEED or taskId == MAIL or taskId == COLA
end

function OfficeJobs.devStart(player: Player, taskId: string): boolean
	local start = starters[taskId]
	return start ~= nil and start(player)
end

local function find(root: Instance, ...: string): Instance?
	local cursor: Instance? = root
	for _, name in {...} do
		cursor = cursor and cursor:FindFirstChild(name)
	end
	return cursor
end

local function partAt(root: Instance, ...: string): BasePart?
	local item = find(root, ...)
	return if item and item:IsA("BasePart") then item else nil
end

local function prop(root: Instance, name: string, size: Vector3, cf: CFrame, color: Color3): Part
	local part = Instance.new("Part")
	part.Name = name
	part.Size = size
	part.CFrame = cf
	part.Color = color
	part.Material = Enum.Material.SmoothPlastic
	part.Anchored = true
	part.CanCollide = false
	part.CanQuery = false
	part.CanTouch = false
	part.Parent = root
	return part
end

local function label(part: BasePart, text: string, background: Color3): TextLabel
	local surface = Instance.new("SurfaceGui")
	surface.CanvasSize = Vector2.new(480, 128)
	surface.LightInfluence = 0.3
	surface.Parent = part
	local title = Instance.new("TextLabel")
	title.Size = UDim2.fromScale(1, 1)
	title.BackgroundColor3 = background
	title.Font = Enum.Font.RobotoMono
	title.TextScaled = true
	title.TextColor3 = CREAM
	title.Text = text
	title.Parent = surface
	return title
end

local function station(runtime: Folder, name: string, cf: CFrame, zoom: number): (Model, BasePart)
	local model = Instance.new("Model")
	model.Name = name
	model.ModelStreamingMode = Enum.ModelStreamingMode.Atomic
	model:SetAttribute("FocusDistance", zoom)
	local anchor = prop(model, "Interaction", Vector3.one * 0.2, cf, METAL)
	anchor.Transparency = 1
	model.PrimaryPart = anchor
	model.Parent = runtime
	return model, anchor
end

local function promptAt(anchor: BasePart, name: string, action: string, taskId: string): ProximityPrompt
	local prompt = Instance.new("ProximityPrompt")
	prompt.Name = name
	prompt.ActionText = action
	local definition = assert(TaskCatalog.get(taskId))
	prompt.ObjectText = `{definition.department} · Rank {definition.minRank}+`
	prompt.MaxActivationDistance = 9
	prompt.RequiresLineOfSight = false
	prompt.Enabled = false
	prompt:SetAttribute("TaskId", taskId)
	prompt.Parent = anchor
	return prompt
end

local function isNear(player: Player, prompt: ProximityPrompt, allowedAt: BasePart): boolean
	local character = player.Character
	local humanoid = character and character:FindFirstChildOfClass("Humanoid")
	local root = character and character:FindFirstChild("HumanoidRootPart")
	return prompt.Enabled and allowedAt:IsDescendantOf(workspace) and humanoid ~= nil and humanoid.Health > 0
		and root ~= nil and root:IsA("BasePart")
		and (root.Position - allowedAt.Position).Magnitude <= prompt.MaxActivationDistance + 1
end

local function admit(player: Player, prompt: ProximityPrompt, anchor: BasePart, id: string): boolean
	if not isNear(player, prompt, anchor) then return false end
	if not Tasks.canDo(player, id) then
		Tasks.deny(player, id)
		return false
	end
	return true
end

local function approach(player: Player, anchor: BasePart)
	local character = player.Character
	if character then
		local point = anchor.Position + anchor.CFrame.LookVector * 5 - Vector3.yAxis * 1.5
		character:PivotTo(CFrame.lookAt(point, Vector3.new(anchor.Position.X, point.Y, anchor.Position.Z)))
	end
end

local function setupFocus(id: string, model: Model, anchor: BasePart, action: string, firstDelay: number,
	delayRange: NumberRange, prepare: () -> (), display: (boolean) -> (),
	createGesture: () -> ({[string]: any}, (any, number) -> (boolean, any?)), onSuccess: (() -> ())?)
	local prompt = promptAt(anchor, "JobPrompt", action, id)
	local active = false
	local function setActive(value: boolean)
		active = value
		prompt.Enabled = value
		display(value)
	end
	local function spawn()
		if not active and model:IsDescendantOf(workspace) then
			prepare()
			setActive(true)
		end
	end
	local function open(player: Player): boolean
		if not admit(player, prompt, anchor, id) then return false end
		local payload, step = createGesture()
		payload.model = model
		return Tasks.openGesture(player, {
			taskId = id,
			key = id,
			payload = payload,
			step = step,
			origin = anchor.Position,
			maxDistance = 14,
			isCurrent = function() return active and model:IsDescendantOf(workspace) end,
			onSuccess = function()
				setActive(false)
				if onSuccess then onSuccess() end
				task.delay(random:NextNumber(delayRange.Min, delayRange.Max), spawn)
			end,
		})
	end
	prompt.Triggered:Connect(open)
	display(false)
	task.delay(firstDelay, spawn)
	starters[id] = function(player)
		if Tasks.busy(id) then return false end
		spawn()
		approach(player, anchor)
		task.delay(0.3, open, player)
		return true
	end
end

local function setupBoard(runtime: Folder, map: Instance)
	local plan = partAt(map, "Meeting", "Plan")
	local ink = plan and plan:FindFirstChildOfClass("SurfaceGui")
	if not plan or not ink then
		warn("[OfficeJobs] Meeting room whiteboard and plan not found")
		return
	end
	local face = plan.CFrame * CFrame.new(0, 0, -plan.Size.Z / 2)
	local model, anchor = station(runtime, "MeetingWhiteboard", face, math.max(plan.Size.X * 0.9, 10))
	setupFocus(PLAN, model, anchor, "Erase the plan", 9, NumberRange.new(35, 55),
		function() end, function(active) ink.Enabled = active end,
		function()
			return { surface = face, size = Vector2.new(plan.Size.X, plan.Size.Y), ink = ink, cameraLift = 1.5 },
				GestureRules.whiteboard(plan.Size.X, plan.Size.Y)
		end)
end

local function setupFeeder(runtime: Folder, map: Instance)
	local terrarium = find(map, "CreatureCare", "Habitats", "Terrarium")
	local glass = terrarium and partAt(terrarium, "Glass")
	if not terrarium or not glass then
		warn("[OfficeJobs] Terrarium introuvable")
		return
	end
	local front = glass.CFrame * CFrame.new(0, -2.2, -1.4)
	local model, anchor = station(runtime, "SpecimenFeeder", front, 10)
	prop(model, "Hopper", Vector3.new(3.2, 2.1, 1.4), front * CFrame.new(2.7, 0, 0), METAL)
	prop(model, "Cap", Vector3.new(3.35, 0.3, 1.5), front * CFrame.new(2.7, 1.1, 0), BRASS)
	prop(model, "Chute", Vector3.new(1.4, 0.45, 1.6), front * CFrame.new(2.7, -1, 0.65), BRASS)
	local panel = label(prop(model, "RationDisplay", Vector3.new(2.5, 0.72, 0.1),
		front * CFrame.new(2.7, 0.16, -0.76), METAL), "STANDBY", METAL)
	local specimens: {Model} = {}
	for _, child in terrarium:GetChildren() do
		if child:IsA("Model") and string.match(child.Name, "^SpecimenBob%d+$") then
			table.insert(specimens, child)
		end
	end
	local portions = {"Small", "Medium", "Large"}
	local clues = {"Light ration prescribed", "Standard ration prescribed", "Double ration prescribed"}
	local dose = 1
	setupFocus(FEED, model, anchor, "Feed the specimens", 14, NumberRange.new(72, 110),
		function() dose = random:NextInteger(1, #portions) end,
		function(active) panel.Text = if active then string.upper(clues[dose]) else "STANDBY" end,
		function()
			local responses = {}
			for index in portions do
				responses[index] = if index < dose then "Portion too small. The specimens are getting restless."
					else "Portion too big. They're starting to swell!"
			end
			return { title = "TERRARIUM FEEDER", clue = clues[dose], options = portions, specimens = specimens },
				GestureRules.stationChoice(dose, responses)
		end, function() panel.Text = "RATION DISPENSED" end)
end

local function setupMail(runtime: Folder, map: Instance)
	local cubbies = partAt(map, "Supplies", "Mailroom", "Cubbies")
	if not cubbies then
		warn("[OfficeJobs] Mailroom cubbies not found")
		return
	end
	local front = CFrame.lookAlong(cubbies.Position + Vector3.new(2.2, -1, -cubbies.Size.Z / 2 + 2), Vector3.xAxis)
	local model, anchor = station(runtime, "PneumaticMail", front, 17)
	local tube = prop(model, "Tube", Vector3.new(5.6, 1.14, 1.14),
		front * CFrame.new(0, 2.4, 0) * CFrame.Angles(0, 0, math.pi / 2), METAL)
	tube.Shape = Enum.PartType.Cylinder
	prop(model, "Receiver", Vector3.new(2.5, 1.4, 1.3), front * CFrame.new(0, -0.45, 0), BRASS)
	local screen = label(prop(model, "MailLabel", Vector3.new(2.3, 0.65, 0.08), front * CFrame.new(0, -0.3, -0.7), METAL),
		"WAITING", METAL)
	local capsule = prop(model, "Capsule", Vector3.new(1, 0.48, 0.48),
		front * CFrame.new(0, 0.55, -0.26), Color3.fromRGB(125, 177, 166))
	capsule.Shape = Enum.PartType.Cylinder
	local departments = {"A · HR", "B · Laboratory", "C · Management"}
	for index, name in departments do
		local cf = CFrame.lookAlong(cubbies.Position + Vector3.new(cubbies.Size.X / 2 + 0.1, 1.8, -4 + (index - 1) * 4),
			Vector3.xAxis)
		label(prop(model, "Slot" .. index, Vector3.new(3.1, 0.7, 0.08), cf, METAL), name, METAL)
	end
	local destination = 1
	setupFocus(MAIL, model, anchor, "Sort the capsule", 16, NumberRange.new(48, 82),
		function() destination = random:NextInteger(1, #departments) end,
		function(active)
			screen.Text = if active then departments[destination] else "WAITING"
			capsule.Transparency = if active then 0 else 1
		end, function()
			return { title = "PNEUMATIC MAIL", clue = "Label: " .. departments[destination], options = departments },
				GestureRules.stationChoice(destination, {"Wrong cubby.", "Wrong cubby.", "Wrong cubby."})
		end)
end

type Cargo = { player: Player, tool: Tool, pickupTime: number, occurrence: {}, leaving: RBXScriptConnection? }

local function setupCola(runtime: Folder, map: Instance)
	local pallet = partAt(map, "Supplies", "Stockroom", "Pallet")
	local vending = partAt(map, "BreakRoom", "VendingMachine", "Body")
	if not pallet or not vending then
		warn("[OfficeJobs] Stockroom pallet or vending machine not found")
		return
	end
	local stockCF = CFrame.lookAlong(pallet.Position + Vector3.new(0, 1.1, -3.4), -Vector3.zAxis)
	local dropCF = CFrame.lookAlong(vending.Position + Vector3.new(-vending.Size.X / 2 - 0.25, -1.7, -0.15), -Vector3.xAxis)
	local rack, source = station(runtime, "ColaStock", stockCF, 7)
	local drop, destination = station(runtime, "ColaDispenser", dropCF, 7)
	local display = prop(rack, "StockCrate", Vector3.new(2.25, 1.25, 1.5), stockCF, RED)
	label(display, "EVIL COLA", RED)
	local refill = label(prop(drop, "RefillPlate", Vector3.new(2.05, 0.5, 0.1), dropCF * CFrame.new(0, 0.85, 0), METAL),
		"EVIL COLA", METAL)

	local pickup = promptAt(source, "PickupCrate", "Take a crate", COLA)
	local deliver = promptAt(destination, "DeliverCrate", "Restock the machine", COLA)
	local cargo: Cargo? = nil
	local available = false
	local function setAvailable(value: boolean)
		available = value
		pickup.Enabled = value
		display.Transparency = if value then 0 else 1
		local sign = display:FindFirstChildOfClass("SurfaceGui")
		if sign then sign.Enabled = value end
	end
	local function finish(current: Cargo, completed: boolean)
		if cargo ~= current then return end
		cargo = nil
		if current.leaving then current.leaving:Disconnect() end
		current.tool:Destroy()
		Guide.clear(current.player)
		deliver.Enabled = false
		refill.Text = if completed then "FULL" else "EVIL COLA"
		task.delay(if completed then random:NextNumber(65, 105) else 3, function()
			if rack:IsDescendantOf(workspace) and not cargo then setAvailable(true) end
		end)
	end
	local function take(player: Player): boolean
		if cargo or not available or not admit(player, pickup, source, COLA) then return false end
		local character = player.Character
		local humanoid = character and character:FindFirstChildOfClass("Humanoid")
		local backpack = player:FindFirstChildOfClass("Backpack")
		if not humanoid or not backpack then return false end
		local tool = Instance.new("Tool")
		tool.Name = "Evil Cola Crate"
		tool.ToolTip = "Deliver to the Break Room vending machine"
		tool.CanBeDropped = false
		tool.Grip = CFrame.new(0, -0.25, -0.7)
		local handle = prop(tool, "Handle", display.Size, CFrame.identity, RED)
		handle.Anchored = false
		handle.Massless = true
		label(handle, "EVIL COLA", RED)
		local current: Cargo = { player = player, tool = tool, pickupTime = os.clock(), occurrence = {} }
		cargo = current
		setAvailable(false)
		deliver.Enabled = true
		refill.Text = "DELIVERY"
		current.leaving = player.CharacterRemoving:Connect(function() finish(current, false) end)
		tool.Parent = backpack
		humanoid:EquipTool(tool)
		Notify.send(player, "info", "Deliver the Evil Cola crate to the Break Room vending machine.")
		Guide.show(player, destination, "Evil Cola machine", {taskId = COLA, step = "Deliver the crate to the Break Room vending machine",
			onCancel = function() finish(current, false) end})
		task.delay(120, function() finish(current, false) end)
		return true
	end
	pickup.Triggered:Connect(take)
	deliver.Triggered:Connect(function(player)
		local current = cargo
		if not current or current.player ~= player or not admit(player, deliver, destination, COLA) then return end
		if current.tool.Parent ~= player.Character then
			Notify.send(player, "denied", "Equip the crate to drop it off.")
			return
		end
		if os.clock() - current.pickupTime < 3 then return end
		if Tasks.complete(player, COLA, current.occurrence) then
			finish(current, true)
			local stocked = prop(drop, "RestockLight", Vector3.new(0.32, 0.32, 0.24),
				dropCF * CFrame.new(1.15, 0.85, 0), Color3.fromRGB(106, 210, 124))
			stocked.Material = Enum.Material.Neon
			task.delay(3, function() stocked:Destroy() end)
		end
	end)
	Players.PlayerRemoving:Connect(function(player)
		local current = cargo
		if current and current.player == player then finish(current, false) end
	end)
	setAvailable(false)
	task.delay(20, function() if not cargo then setAvailable(true) end end)
	starters[COLA] = function(player)
		if cargo then return false end
		setAvailable(true)
		approach(player, source)
		return take(player)
	end
end

function OfficeJobs.start()
	local office = workspace:FindFirstChild("Office")
	local map = office and office:FindFirstChild("Map")
	if not office or not map then
		warn("[OfficeJobs] Workspace.Office.Map introuvable")
		return
	end
	local runtime = Instance.new("Folder")
	runtime.Name = "OfficeJobs"
	runtime.Parent = office
	setupBoard(runtime, map)
	setupFeeder(runtime, map)
	setupMail(runtime, map)
	setupCola(runtime, map)
end

return OfficeJobs
