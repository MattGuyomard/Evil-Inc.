--!strict

local CollectionService = game:GetService("CollectionService")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Services = script.Parent.Parent.Services
local GestureRules = require(Services.GestureRules)
local Notify = require(Services.Notify)
local Guide = require(Services.Guide)
local Tasks = require(Services.Tasks)
local TaskCatalog = require(ReplicatedStorage.Shared.TaskCatalog)
local GameConfig = require(ReplicatedStorage.Shared.GameConfig)
local Assets = require(ReplicatedStorage.Shared.Assets)

local PLAN = "facilities.erase_plan"
local FEED = "facilities.feed_specimens"
local MAIL = "supplies.sort_capsule"
local COLA = "supplies.restock_cola"
local JAM = "facilities.clear_paper_jam"
local TUBE = "facilities.replace_tube"
local CAMS = "facilities.fix_cameras"
local BLAST = "facilities.repair_blast_door"
local GENERATOR = "facilities.calibrate_generator"
local FILES = "supplies.deliver_files"
local PACKAGE = "supplies.inspect_package"
local PACK = "supplies.pack_order"
local WEIGH = "supplies.weigh_package"
local UNLOAD = "supplies.unload_delivery"
local COUNT = "supplies.count_inventory"
local CLASSIFIED = "supplies.deliver_classified"
local SHIPMENT = "supplies.secret_shipment"
local BRASS = Color3.fromRGB(173, 133, 70)
local METAL = Color3.fromRGB(47, 55, 52)
local RED = Color3.fromRGB(146, 43, 38)
local CREAM = Color3.fromRGB(236, 216, 174)
local random = Random.new()
local starters: { [string]: (Player) -> boolean } = {}
local OfficeJobs = {}

function OfficeJobs.handles(taskId: string): boolean
	return taskId == PLAN
		or taskId == FEED
		or taskId == MAIL
		or taskId == COLA
		or taskId == JAM
		or taskId == TUBE
		or taskId == CAMS
		or taskId == BLAST
		or taskId == GENERATOR
		or taskId == FILES
		or taskId == PACKAGE
		or taskId == PACK
		or taskId == WEIGH
		or taskId == UNLOAD
		or taskId == COUNT
		or taskId == CLASSIFIED
		or taskId == SHIPMENT
end

function OfficeJobs.devStart(player: Player, taskId: string): boolean
	local start = starters[taskId]
	return start ~= nil and start(player)
end

local function find(root: Instance, ...: string): Instance?
	local cursor: Instance? = root
	for _, name in { ... } do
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

local function promptAt(
	anchor: BasePart,
	name: string,
	action: string,
	taskId: string,
	continuation: boolean?
): ProximityPrompt
	local prompt = Instance.new("ProximityPrompt")
	prompt.Name = name
	prompt.ActionText = action
	local definition = assert(TaskCatalog.get(taskId))
	prompt.ObjectText = `{definition.department} · Rank {definition.minRank}+`
	prompt.MaxActivationDistance = 9
	prompt.RequiresLineOfSight = false
	prompt.Enabled = false
	Tasks.markPrompt(prompt, taskId, continuation)
	prompt.Parent = anchor
	return prompt
end

local function isNear(player: Player, prompt: ProximityPrompt, allowedAt: BasePart): boolean
	local character = player.Character
	local humanoid = character and character:FindFirstChildOfClass("Humanoid")
	local root = character and character:FindFirstChild("HumanoidRootPart")
	return prompt.Enabled
		and allowedAt:IsDescendantOf(workspace)
		and humanoid ~= nil
		and humanoid.Health > 0
		and root ~= nil
		and root:IsA("BasePart")
		and (root.Position - allowedAt.Position).Magnitude <= prompt.MaxActivationDistance + 1
end

local function admit(player: Player, prompt: ProximityPrompt, anchor: BasePart, id: string): boolean
	if not isNear(player, prompt, anchor) then
		return false
	end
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

local function setupFocus(
	id: string,
	model: Model,
	anchor: BasePart,
	action: string,
	firstDelay: number,
	delayRange: NumberRange,
	prepare: () -> (),
	display: (boolean) -> (),
	createGesture: () -> ({ [string]: any }, (any, number) -> (boolean, any?)),
	onSuccess: (() -> ())?
)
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
		if not admit(player, prompt, anchor, id) then
			return false
		end
		local payload, step = createGesture()
		payload.model = model
		return Tasks.openGesture(player, {
			taskId = id,
			key = id,
			payload = payload,
			step = step,
			origin = anchor.Position,
			maxDistance = 14,
			isCurrent = function()
				return active and model:IsDescendantOf(workspace)
			end,
			onSuccess = function()
				setActive(false)
				if onSuccess then
					onSuccess()
				end
				task.delay(random:NextNumber(delayRange.Min, delayRange.Max), spawn)
			end,
		})
	end
	prompt.Triggered:Connect(open)
	display(false)
	task.delay(firstDelay, spawn)
	starters[id] = function(player)
		if Tasks.busy(id) then
			return false
		end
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
	setupFocus(PLAN, model, anchor, "Erase the plan", 9, NumberRange.new(35, 55), function() end, function(active)
		ink.Enabled = active
	end, function()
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
	local panel = label(
		prop(model, "RationDisplay", Vector3.new(2.5, 0.72, 0.1), front * CFrame.new(2.7, 0.16, -0.76), METAL),
		"STANDBY",
		METAL
	)
	local specimens: { Model } = {}
	for _, child in terrarium:GetChildren() do
		if child:IsA("Model") and string.match(child.Name, "^SpecimenBob%d+$") then
			table.insert(specimens, child)
		end
	end
	local portions = { "Small", "Medium", "Large" }
	local clues = { "Light ration prescribed", "Standard ration prescribed", "Double ration prescribed" }
	local dose = 1
	setupFocus(FEED, model, anchor, "Feed the specimens", 14, NumberRange.new(72, 110), function()
		dose = random:NextInteger(1, #portions)
	end, function(active)
		panel.Text = if active then string.upper(clues[dose]) else "STANDBY"
	end, function()
		local responses = {}
		for index in portions do
			responses[index] = if index < dose
				then "Portion too small. The specimens are getting restless."
				else "Portion too big. They're starting to swell!"
		end
		return { title = "TERRARIUM FEEDER", clue = clues[dose], options = portions, specimens = specimens },
			GestureRules.stationChoice(dose, responses)
	end, function()
		panel.Text = "RATION DISPENSED"
	end)
end

local function setupMail(runtime: Folder, map: Instance)
	local cubbies = partAt(map, "Supplies", "Mailroom", "Cubbies")
	if not cubbies then
		warn("[OfficeJobs] Mailroom cubbies not found")
		return
	end
	local front = CFrame.lookAlong(cubbies.Position + Vector3.new(2.2, -1, -cubbies.Size.Z / 2 + 2), Vector3.xAxis)
	local model, anchor = station(runtime, "PneumaticMail", front, 17)
	local tube = prop(
		model,
		"Tube",
		Vector3.new(5.6, 1.14, 1.14),
		front * CFrame.new(0, 2.4, 0) * CFrame.Angles(0, 0, math.pi / 2),
		METAL
	)
	tube.Shape = Enum.PartType.Cylinder
	prop(model, "Receiver", Vector3.new(2.5, 1.4, 1.3), front * CFrame.new(0, -0.45, 0), BRASS)
	local screen = label(
		prop(model, "MailLabel", Vector3.new(2.3, 0.65, 0.08), front * CFrame.new(0, -0.3, -0.7), METAL),
		"WAITING",
		METAL
	)
	local capsule = prop(
		model,
		"Capsule",
		Vector3.new(1, 0.48, 0.48),
		front * CFrame.new(0, 0.55, -0.26),
		Color3.fromRGB(125, 177, 166)
	)
	capsule.Shape = Enum.PartType.Cylinder
	local departments = { "A · HR", "B · Laboratory", "C · Management" }
	for index, name in departments do
		local cf = CFrame.lookAlong(
			cubbies.Position + Vector3.new(cubbies.Size.X / 2 + 0.1, 1.8, -4 + (index - 1) * 4),
			Vector3.xAxis
		)
		label(prop(model, "Slot" .. index, Vector3.new(3.1, 0.7, 0.08), cf, METAL), name, METAL)
	end
	local destination = 1
	setupFocus(MAIL, model, anchor, "Sort the capsule", 16, NumberRange.new(48, 82), function()
		destination = random:NextInteger(1, #departments)
	end, function(active)
		screen.Text = if active then departments[destination] else "WAITING"
		capsule.Transparency = if active then 0 else 1
	end, function()
		return { title = "PNEUMATIC MAIL", clue = "Label: " .. departments[destination], options = departments },
			GestureRules.stationChoice(destination, { "Wrong cubby.", "Wrong cubby.", "Wrong cubby." })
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
	local dropCF =
		CFrame.lookAlong(vending.Position + Vector3.new(-vending.Size.X / 2 - 0.25, -1.7, -0.15), -Vector3.xAxis)
	local rack, source = station(runtime, "ColaStock", stockCF, 7)
	local drop, destination = station(runtime, "ColaDispenser", dropCF, 7)
	local display = prop(rack, "StockCrate", Vector3.new(2.25, 1.25, 1.5), stockCF, RED)
	label(display, "EVIL COLA", RED)
	local refill = label(
		prop(drop, "RefillPlate", Vector3.new(2.05, 0.5, 0.1), dropCF * CFrame.new(0, 0.85, 0), METAL),
		"EVIL COLA",
		METAL
	)

	local pickup = promptAt(source, "PickupCrate", "Take a crate", COLA)
	local deliver = promptAt(destination, "DeliverCrate", "Restock the machine", COLA, true)
	local cargo: Cargo? = nil
	local available = false
	local function setAvailable(value: boolean)
		available = value
		pickup.Enabled = value
		display.Transparency = if value then 0 else 1
		local sign = display:FindFirstChildOfClass("SurfaceGui")
		if sign then
			sign.Enabled = value
		end
	end
	local function finish(current: Cargo, completed: boolean)
		if cargo ~= current then
			return
		end
		cargo = nil
		if current.leaving then
			current.leaving:Disconnect()
		end
		current.tool:Destroy()
		Guide.clear(current.player)
		deliver.Enabled = false
		refill.Text = if completed then "FULL" else "EVIL COLA"
		task.delay(if completed then random:NextNumber(65, 105) else 3, function()
			if rack:IsDescendantOf(workspace) and not cargo then
				setAvailable(true)
			end
		end)
	end
	local function take(player: Player): boolean
		if cargo or not available or not admit(player, pickup, source, COLA) then
			return false
		end
		local character = player.Character
		local humanoid = character and character:FindFirstChildOfClass("Humanoid")
		local backpack = player:FindFirstChildOfClass("Backpack")
		if not humanoid or not backpack then
			return false
		end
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
		current.leaving = player.CharacterRemoving:Connect(function()
			finish(current, false)
		end)
		tool.Parent = backpack
		humanoid:EquipTool(tool)
		Notify.send(player, "info", "Deliver the Evil Cola crate to the Break Room vending machine.")
		Guide.show(player, destination, "Evil Cola machine", {
			taskId = COLA,
			step = "Deliver the crate to the Break Room vending machine",
			onCancel = function()
				finish(current, false)
			end,
		})
		task.delay(120, function()
			finish(current, false)
		end)
		return true
	end
	pickup.Triggered:Connect(take)
	deliver.Triggered:Connect(function(player)
		local current = cargo
		if not current or current.player ~= player or not admit(player, deliver, destination, COLA) then
			return
		end
		if current.tool.Parent ~= player.Character then
			Notify.send(player, "denied", "Equip the crate to drop it off.")
			return
		end
		if os.clock() - current.pickupTime < 3 then
			return
		end
		if Tasks.complete(player, COLA, current.occurrence, nil, { elapsed = os.clock() - current.pickupTime }) then
			finish(current, true)
			local stocked = prop(
				drop,
				"RestockLight",
				Vector3.new(0.32, 0.32, 0.24),
				dropCF * CFrame.new(1.15, 0.85, 0),
				Color3.fromRGB(106, 210, 124)
			)
			stocked.Material = Enum.Material.Neon
			task.delay(3, function()
				stocked:Destroy()
			end)
		end
	end)
	Players.PlayerRemoving:Connect(function(player)
		local current = cargo
		if current and current.player == player then
			finish(current, false)
		end
	end)
	setAvailable(false)
	task.delay(20, function()
		if not cargo then
			setAvailable(true)
		end
	end)
	starters[COLA] = function(player)
		if cargo then
			return false
		end
		setAvailable(true)
		approach(player, source)
		return take(player)
	end
end

-- Clear the Paper Jam : une photocopieuse de Printing (au hasard) se bloque,
-- feuille froissée qui dépasse et voyant rouge.
local function setupCopier(runtime: Folder, map: Instance)
	local printing = map:FindFirstChild("Printing")
	local copiers: { Model } = {}
	for _, child in if printing then printing:GetChildren() else {} do
		if child:IsA("Model") and child.Name == "Copier" then
			table.insert(copiers, child)
		end
	end
	if #copiers == 0 then
		warn("[OfficeJobs] No copier in Printing")
		return
	end
	local function top(copier: Model): CFrame
		local cf, size = copier:GetBoundingBox()
		return cf * CFrame.new(0, size.Y / 2 + 0.6, 0)
	end
	local model, anchor = station(runtime, "PaperJam", top(copiers[1]), 8)
	local sheet = prop(model, "JammedSheet", Vector3.new(1.3, 0.04, 0.9), anchor.CFrame, Color3.fromRGB(245, 243, 236))
	local current = copiers[1]
	local lamp: BasePart? = nil
	local lampColor = Color3.new()
	local blink = 0
	setupFocus(JAM, model, anchor, "Clear the jam", 20, NumberRange.new(45, 80), function()
		current = copiers[random:NextInteger(1, #copiers)]
		local cf = top(current)
		anchor.CFrame = cf
		sheet.CFrame = cf * CFrame.new(0, -0.45, 0) * CFrame.Angles(math.rad(18), 0, math.rad(-8))
	end, function(active)
		sheet.Transparency = if active then 0 else 1
		if lamp then
			lamp.Color = lampColor
		end
		blink += 1
		lamp = current:FindFirstChild("Display") :: BasePart?
		if lamp and lamp:IsA("BasePart") then
			lampColor = lamp.Color
			if active then
				local myBlink = blink
				task.spawn(function()
					local on = false
					while blink == myBlink and lamp and lamp.Parent do
						on = not on
						lamp.Color = if on then Color3.fromRGB(230, 40, 30) else lampColor
						task.wait(0.4)
					end
				end)
			end
		end
	end, function()
		return { model = current }, GestureRules.paperJam()
	end)
end

-- Replace Fluorescent Tubes : un plafonnier (CeilingLights) au hasard grésille
-- et clignote ; l'interaction se fait sous la lampe.
local function setupLights(runtime: Folder, map: Instance)
	local folder = map:FindFirstChild("CeilingLights")
	local diffusers: { BasePart } = {}
	for _, item in if folder then folder:GetDescendants() else {} do
		if item:IsA("BasePart") and item.Name == "Diffuser" then
			table.insert(diffusers, item)
		end
	end
	if #diffusers == 0 then
		warn("[OfficeJobs] No ceiling light diffusers")
		return
	end
	local model, anchor = station(runtime, "FlickeringLight", CFrame.new(diffusers[1].Position - Vector3.yAxis * 9), 8)
	local current = diffusers[1]
	local saved = { transparency = 0, color = Color3.new() }
	local flicker = 0
	setupFocus(TUBE, model, anchor, "Replace the tube", 30, NumberRange.new(50, 90), function()
		current = diffusers[random:NextInteger(1, #diffusers)]
		anchor.CFrame = CFrame.new(current.Position - Vector3.yAxis * 9)
	end, function(active)
		flicker += 1
		if active then
			saved.transparency, saved.color = current.Transparency, current.Color
			local myFlicker = flicker
			local diffuser = current
			task.spawn(function()
				while flicker == myFlicker and diffuser.Parent do
					diffuser.Transparency = if random:NextNumber() < 0.5 then 0.85 else saved.transparency
					diffuser.Color = if diffuser.Transparency > 0.5 then Color3.fromRGB(90, 90, 80) else saved.color
					task.wait(random:NextNumber(0.05, 0.35))
				end
			end)
		else
			current.Transparency, current.Color = saved.transparency, saved.color
		end
	end, function()
		return { model = model }, GestureRules.fluorescent()
	end)
end

-- Fix the Security Cameras : 6 caméras murales posées au plafond de plusieurs
-- pièces ; l'une tombe en panne (pend vers le bas, voyant éteint, étincelles).
local CAMERA_ZONES = { "Hall", "OpenSpace", "Accueil", "Stockage", "Pause", "Laboratoire" }
local function setupCameras(runtime: Folder, office: Instance)
	type Camera = { body: BasePart, led: BasePart, sparks: ParticleEmitter, rest: CFrame, center: Vector3 }
	local cameras: { Camera } = {}
	local folder = Instance.new("Folder")
	folder.Name = "SecurityCameras"
	folder.Parent = runtime
	for _, zoneName in CAMERA_ZONES do
		local zone = office:FindFirstChild(zoneName)
		local floor = zone and zone:FindFirstChildWhichIsA("BasePart")
		if floor then
			local corner = floor.CFrame
				* CFrame.new(floor.Size.X / 2 - 2, floor.Size.Y / 2 + 11.5, -floor.Size.Z / 2 + 2)
			local mount = CFrame.lookAt(corner.Position, floor.Position + Vector3.yAxis * (floor.Size.Y / 2 + 3))
			local model = Instance.new("Model")
			model.Name = "SecurityCamera"
			prop(model, "Bracket", Vector3.new(0.3, 0.9, 0.3), mount * CFrame.new(0, 0.45, 0.4), METAL)
			local body = prop(model, "Body", Vector3.new(0.7, 0.6, 1.4), mount, Color3.fromRGB(220, 220, 214))
			local lens = prop(
				model,
				"Lens",
				Vector3.new(0.2, 0.45, 0.45),
				mount * CFrame.new(0, 0, -0.75) * CFrame.Angles(0, math.rad(90), 0),
				Color3.fromRGB(20, 20, 24)
			)
			lens.Shape = Enum.PartType.Cylinder
			local led = prop(
				model,
				"LED",
				Vector3.new(0.12, 0.12, 0.05),
				mount * CFrame.new(0.22, 0.18, -0.71),
				Color3.fromRGB(230, 30, 30)
			)
			led.Material = Enum.Material.Neon
			local sparks = Instance.new("ParticleEmitter")
			sparks.Color = ColorSequence.new(Color3.fromRGB(255, 220, 120))
			sparks.LightEmission = 1
			sparks.Size = NumberSequence.new(0.12, 0)
			sparks.Lifetime = NumberRange.new(0.2, 0.5)
			sparks.Speed = NumberRange.new(4, 8)
			sparks.SpreadAngle = Vector2.new(60, 60)
			sparks.Acceleration = Vector3.new(0, -25, 0)
			sparks.Rate = 0
			sparks.Parent = body
			model.Parent = folder
			table.insert(
				cameras,
				{ body = body, led = led, sparks = sparks, rest = body.CFrame, center = floor.Position }
			)
			local _ = lens
		end
	end
	if #cameras == 0 then
		warn("[OfficeJobs] No zone floor for security cameras")
		return
	end
	local function anchorFor(camera: Camera): CFrame
		-- orienté vers le centre de la pièce (le Dev Tool place le joueur devant)
		local position = camera.rest.Position - Vector3.yAxis * 8
		return CFrame.lookAt(position, Vector3.new(camera.center.X, position.Y, camera.center.Z))
	end
	local model, anchor = station(runtime, "BrokenCamera", anchorFor(cameras[1]), 8)
	local current = cameras[1]
	local burst = 0
	local startX, startY, startA = 0.6, -0.5, 18
	setupFocus(CAMS, model, anchor, "Fix the camera", 40, NumberRange.new(60, 100), function()
		current = cameras[random:NextInteger(1, #cameras)]
		anchor.CFrame = anchorFor(current)
		local function side(): number
			return if random:NextNumber() < 0.5 then -1 else 1
		end
		startX = side() * random:NextNumber(0.45, 0.85)
		startY = side() * random:NextNumber(0.35, 0.75)
		startA = side() * random:NextNumber(12, 26)
	end, function(active)
		burst += 1
		local camera = current
		-- en panne : la caméra pique du nez, voyant éteint, étincelles régulières
		camera.body.CFrame = if active then camera.rest * CFrame.Angles(math.rad(-35), math.rad(20), 0) else camera.rest
		camera.led.Transparency = if active then 0.9 else 0
		if active then
			local myBurst = burst
			task.spawn(function()
				while burst == myBurst and camera.body.Parent do
					camera.sparks:Emit(random:NextInteger(6, 14))
					task.wait(random:NextNumber(0.8, 2.2))
				end
			end)
		end
	end, function()
		return { model = model, start = { x = startX, y = startY, a = startA } },
			GestureRules.cameraAlign(startX, startY, startA)
	end)
end

local function zoneFloor(office: Instance, name: string): BasePart?
	local zone = office:FindFirstChild(name)
	return zone and zone:FindFirstChildWhichIsA("BasePart")
end

local function warningLight(model: Model, cf: CFrame): (BasePart, PointLight)
	local lamp = prop(model, "WarningLight", Vector3.new(0.6, 0.4, 0.6), cf, Color3.fromRGB(230, 40, 30))
	lamp.Material = Enum.Material.Neon
	lamp.Transparency = 1
	local light = Instance.new("PointLight")
	light.Color = Color3.fromRGB(255, 60, 40)
	light.Range = 14
	light.Enabled = false
	light.Parent = lamp
	return lamp, light
end

-- Repair the Blast Doors : porte blindée à l'entrée du Laboratoire, coincée à
-- mi-hauteur quand elle est en panne, relevée une fois réparée.
local function setupBlastDoor(runtime: Folder, office: Instance)
	local floor = zoneFloor(office, "Laboratoire")
	if not floor then
		warn("[OfficeJobs] Laboratoire floor not found for the blast door")
		return
	end
	local top = floor.Size.Y / 2
	local base = floor.CFrame * CFrame.new(0, top, -floor.Size.Z / 2 + 1.2)
	local doorModel = Instance.new("Model")
	doorModel.Name = "BlastDoor"
	local STRIPE = Color3.fromRGB(230, 180, 40)
	prop(doorModel, "FrameLeft", Vector3.new(1.2, 11, 1.6), base * CFrame.new(-6.1, 5.5, 0), Color3.fromRGB(70, 72, 76))
	prop(doorModel, "FrameRight", Vector3.new(1.2, 11, 1.6), base * CFrame.new(6.1, 5.5, 0), Color3.fromRGB(70, 72, 76))
	prop(doorModel, "Lintel", Vector3.new(13.4, 1.4, 1.6), base * CFrame.new(0, 11.7, 0), Color3.fromRGB(70, 72, 76))
	local open = base * CFrame.new(0, 15.6, 0)
	local stuck = base * CFrame.new(0, 9.2, 0)
	local slab = prop(doorModel, "Slab", Vector3.new(11, 9.5, 0.9), open, Color3.fromRGB(110, 114, 118))
	slab.Material = Enum.Material.DiamondPlate
	for i = -2, 2 do
		local stripe = prop(
			doorModel,
			"Hazard",
			Vector3.new(1, 0.9, 0.95),
			open * CFrame.new(i * 2.2, -4.2, 0) * CFrame.Angles(0, 0, math.rad(35)),
			STRIPE
		)
		local weld = Instance.new("WeldConstraint")
		weld.Part0, weld.Part1 = slab, stripe
		weld.Parent = stripe
		stripe.Anchored = false
	end
	local lamp, light = warningLight(doorModel, base * CFrame.new(0, 12.8, -0.9))
	local sparks = Instance.new("ParticleEmitter")
	sparks.Color = ColorSequence.new(Color3.fromRGB(255, 220, 120))
	sparks.LightEmission = 1
	sparks.Size = NumberSequence.new(0.15, 0)
	sparks.Lifetime = NumberRange.new(0.2, 0.5)
	sparks.Speed = NumberRange.new(5, 9)
	sparks.SpreadAngle = Vector2.new(70, 70)
	sparks.Acceleration = Vector3.new(0, -25, 0)
	sparks.Rate = 0
	sparks.Parent = slab
	doorModel.Parent = runtime
	local anchorCf =
		CFrame.lookAt((base * CFrame.new(4.2, 3.2, -2.5)).Position, floor.Position + Vector3.yAxis * (top + 3.2))
	local model, anchor = station(runtime, "BlastDoorPanel", anchorCf, 8)
	local code = "0000"
	local cycle = 0
	setupFocus(BLAST, model, anchor, "Repair the door", 50, NumberRange.new(80, 130), function()
		code = string.format("%04d", random:NextInteger(0, 9999))
	end, function(active)
		cycle += 1
		lamp.Transparency = if active then 0 else 1
		light.Enabled = active
		if active then
			slab.CFrame = stuck
			local myCycle = cycle
			task.spawn(function()
				local on = true
				while cycle == myCycle and slab.Parent do
					on = not on
					lamp.Transparency = if on then 0 else 0.7
					light.Enabled = on
					if random:NextNumber() < 0.4 then
						sparks:Emit(random:NextInteger(8, 16))
					end
					task.wait(0.5)
				end
			end)
		else
			-- réparée : la porte remonte lentement
			local from = slab.CFrame
			task.spawn(function()
				for t = 0, 1, 0.05 do
					slab.CFrame = from:Lerp(open, t)
					task.wait(0.05)
				end
				slab.CFrame = open
			end)
		end
	end, function()
		return { model = model, code = code }, GestureRules.blastDoor(code)
	end)
end

-- Calibrate the Backup Generator : groupe électrogène de Facilities qui gronde
-- et fume quand il dérive.
local function setupGenerator(runtime: Folder, office: Instance)
	local floor = zoneFloor(office, "Technique")
	if not floor then
		warn("[OfficeJobs] Technique floor not found for the generator")
		return
	end
	local top = floor.Size.Y / 2
	local base = floor.CFrame * CFrame.new(floor.Size.X / 2 - 4, top, floor.Size.Z / 2 - 3.5)
	local genModel = Instance.new("Model")
	genModel.Name = "BackupGenerator"
	local OLIVE = Color3.fromRGB(86, 98, 62)
	prop(genModel, "Skid", Vector3.new(6.4, 0.4, 3.4), base * CFrame.new(0, 0.2, 0), Color3.fromRGB(40, 40, 44))
	local body = prop(genModel, "Body", Vector3.new(6, 3.4, 3), base * CFrame.new(0, 2.1, 0), OLIVE)
	prop(genModel, "Panel", Vector3.new(1.8, 1.4, 0.1), base * CFrame.new(-1.6, 2.4, -1.55), Color3.fromRGB(30, 32, 34))
	local pipe = prop(
		genModel,
		"Exhaust",
		Vector3.new(0.5, 2.2, 0.5),
		base * CFrame.new(2.2, 4.9, 0.6),
		Color3.fromRGB(60, 60, 64)
	)
	local smoke = Instance.new("ParticleEmitter")
	smoke.Color = ColorSequence.new(Color3.fromRGB(70, 70, 70))
	smoke.Size = NumberSequence.new(0.6, 2.4)
	smoke.Transparency = NumberSequence.new(0.4, 1)
	smoke.Lifetime = NumberRange.new(1.5, 2.5)
	smoke.Speed = NumberRange.new(2, 3)
	smoke.SpreadAngle = Vector2.new(15, 15)
	smoke.EmissionDirection = Enum.NormalId.Top
	smoke.Rate = 0
	smoke.Parent = pipe
	local lamp, light = warningLight(genModel, base * CFrame.new(-2.6, 4, -1.2))
	genModel.Parent = runtime
	local rest = body.CFrame
	local anchorCf =
		CFrame.lookAt((base * CFrame.new(-1.6, 2.6, -3.8)).Position, (base * CFrame.new(-1.6, 2.6, 0)).Position)
	local model, anchor = station(runtime, "GeneratorPanel", anchorCf, 8)
	local seed = 1
	local cycle = 0
	setupFocus(GENERATOR, model, anchor, "Calibrate the generator", 60, NumberRange.new(90, 140), function()
		seed = random:NextInteger(1, 1000000)
	end, function(active)
		cycle += 1
		smoke.Rate = if active then 6 else 0
		lamp.Transparency = if active then 0 else 1
		light.Enabled = active
		body.CFrame = rest
		if active then
			local myCycle = cycle
			task.spawn(function()
				while cycle == myCycle and body.Parent do
					-- grondement : légère vibration
					body.CFrame = rest * CFrame.new(random:NextNumber(-0.04, 0.04), 0, random:NextNumber(-0.04, 0.04))
					task.wait(0.06)
				end
				body.CFrame = rest
			end)
		end
	end, function()
		return { model = model }, GestureRules.generator(seed)
	end)
end

-- Deliver Internal Files : une pile de dossiers apparaît aux casiers du Mailroom ;
-- le dossier se livre à un poste de travail tiré au hasard (tag OfficeComputer),
-- avec chemin guidé et fiche (croix = abandon).
local function setupFiles(runtime: Folder, map: Instance)
	local cubbies = partAt(map, "Supplies", "Mailroom", "Cubbies")
	local desks = CollectionService:GetTagged("OfficeComputer")
	if not cubbies or #desks == 0 then
		warn("[OfficeJobs] Mailroom cubbies or office desks not found for file delivery")
		return
	end
	local pileCF = CFrame.lookAlong(cubbies.Position + Vector3.new(2.2, -1.6, 3), Vector3.xAxis)
	local shelf, source = station(runtime, "FileStack", pileCF, 7)
	local pile = prop(shelf, "Files", Vector3.new(1.4, 0.7, 1.9), pileCF, Color3.fromRGB(214, 180, 110))
	local tab = prop(
		shelf,
		"Tab",
		Vector3.new(0.4, 0.15, 0.5),
		pileCF * CFrame.new(0.3, 0.42, 0.4),
		Color3.fromRGB(200, 50, 40)
	)
	local dropModel, destination = station(runtime, "FileDesk", pileCF, 7)
	local _ = dropModel
	local pickup = promptAt(source, "PickupFiles", "Take the files", FILES)
	local deliver = promptAt(destination, "DeliverFiles", "Deliver the files", FILES, true)
	local cargo: Cargo? = nil
	local available = false
	local function setAvailable(value: boolean)
		available = value
		pickup.Enabled = value
		pile.Transparency = if value then 0 else 1
		tab.Transparency = if value then 0 else 1
	end
	local function finish(current: Cargo, completed: boolean)
		if cargo ~= current then
			return
		end
		cargo = nil
		if current.leaving then
			current.leaving:Disconnect()
		end
		current.tool:Destroy()
		Guide.clear(current.player)
		deliver.Enabled = false
		task.delay(if completed then random:NextNumber(40, 70) else 3, function()
			if shelf:IsDescendantOf(workspace) and not cargo then
				setAvailable(true)
			end
		end)
	end
	local function deskPosition(desk: Instance): Vector3?
		if desk:IsA("Model") then
			return desk:GetPivot().Position
		end
		if desk:IsA("BasePart") then
			return desk.Position
		end
		return nil
	end
	local function take(player: Player): boolean
		if cargo or not available or not admit(player, pickup, source, FILES) then
			return false
		end
		local character = player.Character
		local humanoid = character and character:FindFirstChildOfClass("Humanoid")
		local backpack = player:FindFirstChildOfClass("Backpack")
		if not humanoid or not backpack then
			return false
		end
		local target = desks[random:NextInteger(1, #desks)]
		local position = deskPosition(target)
		if not position then
			return false
		end
		destination.CFrame = CFrame.new(position + Vector3.new(0, 0.4, 0))
		local tool = Instance.new("Tool")
		tool.Name = "Internal Files"
		tool.ToolTip = "Deliver to the marked desk"
		tool.CanBeDropped = false
		tool.Grip = CFrame.new(0, -0.2, -0.4)
		local handle = prop(tool, "Handle", Vector3.new(1.1, 0.25, 1.5), CFrame.identity, Color3.fromRGB(214, 180, 110))
		handle.Anchored = false
		handle.Massless = true
		local current: Cargo = { player = player, tool = tool, pickupTime = os.clock(), occurrence = {} }
		cargo = current
		setAvailable(false)
		deliver.Enabled = true
		current.leaving = player.CharacterRemoving:Connect(function()
			finish(current, false)
		end)
		tool.Parent = backpack
		humanoid:EquipTool(tool)
		Assets.play("paperGrab", source, 0.5)
		Notify.send(player, "info", "Deliver the files to the marked desk.")
		Guide.show(player, destination, "File drop-off", {
			taskId = FILES,
			step = "Deliver the files to the marked desk",
			onCancel = function()
				finish(current, false)
			end,
		})
		task.delay(150, function()
			finish(current, false)
		end)
		return true
	end
	pickup.Triggered:Connect(take)
	deliver.Triggered:Connect(function(player)
		local current = cargo
		if not current or current.player ~= player or not admit(player, deliver, destination, FILES) then
			return
		end
		if current.tool.Parent ~= player.Character then
			Notify.send(player, "denied", "Equip the files to hand them over.")
			return
		end
		if os.clock() - current.pickupTime < 3 then
			return
		end
		if Tasks.complete(player, FILES, current.occurrence, nil, { elapsed = os.clock() - current.pickupTime }) then
			Assets.play("paperDrop", destination, 0.6)
			finish(current, true)
		end
	end)
	Players.PlayerRemoving:Connect(function(player)
		local current = cargo
		if current and current.player == player then
			finish(current, false)
		end
	end)
	setAvailable(false)
	task.delay(25, function()
		if not cargo then
			setAvailable(true)
		end
	end)
	starters[FILES] = function(player)
		if cargo then
			return false
		end
		setAvailable(true)
		approach(player, source)
		return take(player)
	end
end

-- Inspect Suspicious Packages : un colis tremble et fait du bruit au Stockage.
local function setupPackage(runtime: Folder, map: Instance)
	local pallet = partAt(map, "Supplies", "Stockroom", "Pallet")
	if not pallet then
		warn("[OfficeJobs] Stockroom pallet not found for the suspicious package")
		return
	end
	local boxCF = CFrame.lookAlong(pallet.Position + Vector3.new(2.6, 1.3, 1.2), -Vector3.zAxis)
	local model, anchor = station(runtime, "SuspiciousPackage", boxCF, 7)
	local box = prop(model, "Box", Vector3.new(2, 1.5, 1.6), boxCF, Color3.fromRGB(176, 132, 82))
	prop(model, "Tape", Vector3.new(2.05, 0.2, 1.65), boxCF * CFrame.new(0, 0.4, 0), Color3.fromRGB(220, 200, 150))
	local tape = model:FindFirstChild("Tape") :: BasePart
	local spot = { 0.5, 0.5 }
	local content = 1
	local cycle = 0
	setupFocus(PACKAGE, model, anchor, "Inspect the package", 35, NumberRange.new(70, 120), function()
		spot = { random:NextNumber(0.15, 0.85), random:NextNumber(0.2, 0.8) }
		content = random:NextInteger(1, #GestureRules.PackageContents)
	end, function(active)
		cycle += 1
		box.Transparency = if active then 0 else 1
		tape.Transparency = if active then 0 else 1
		box.CFrame = boxCF
		if active then
			local myCycle = cycle
			task.spawn(function()
				while cycle == myCycle and box.Parent do
					-- secousses et bruits suspects
					for _ = 1, 6 do
						box.CFrame = boxCF * CFrame.Angles(0, 0, math.rad(random:NextNumber(-6, 6)))
						task.wait(0.05)
					end
					box.CFrame = boxCF
					Assets.play(
						if random:NextNumber() < 0.5 then "creatureGrowl" else "binKnock",
						box,
						0.35,
						random:NextNumber(0.8, 1.4),
						0.8
					)
					task.wait(random:NextNumber(1.2, 2.8))
				end
				box.CFrame = boxCF
			end)
		end
	end, function()
		return { model = model, content = GestureRules.PackageContents[content] },
			GestureRules.package(spot[1], spot[2], content)
	end)
end

-- Supplies, rangs 13 à 20 ------------------------------------------------------

-- Repère devant un meuble, tourné vers lui (côté centre du Stockage).
local function frontOf(model: Model, center: Vector3, distance: number): CFrame
	local position = model:GetPivot().Position
	local flat = Vector3.new(center.X - position.X, 0, center.Z - position.Z)
	local dir = if flat.Magnitude > 0.1 then flat.Unit else Vector3.zAxis
	local at = Vector3.new(position.X, center.Y + 3.2, position.Z) + dir * distance
	return CFrame.lookAt(at, Vector3.new(position.X, at.Y, position.Z))
end

local function pickWanted(): ({ number }, { number })
	local pool = {}
	for i = 1, #GestureRules.PackItems do
		table.insert(pool, i)
	end
	for i = #pool, 2, -1 do
		local j = random:NextInteger(1, i)
		pool[i], pool[j] = pool[j], pool[i]
	end
	local shown = { pool[1], pool[2], pool[3], pool[4], pool[5], pool[6] }
	return shown, { shown[1], shown[3], shown[5] }
end

local function setupStockroomPanels(runtime: Folder, map: Instance, office: Instance)
	local stockroom = find(map, "Supplies", "Stockroom")
	local floor = zoneFloor(office, "Stockage")
	if not stockroom or not floor then
		warn("[OfficeJobs] Stockroom not found for Supplies panels")
		return
	end
	local shelves: { Model } = {}
	for _, child in stockroom:GetChildren() do
		if child:IsA("Model") and child.Name == "Shelving" then
			table.insert(shelves, child)
		end
	end
	if #shelves == 0 then
		warn("[OfficeJobs] No Shelving in the Stockroom")
		return
	end
	local center = floor.Position + Vector3.yAxis * (floor.Size.Y / 2)
	local function shelf(i: number): Model
		return shelves[(i - 1) % #shelves + 1]
	end

	-- 13 : table d'emballage
	do
		local cf = frontOf(shelf(1), center, 3.5)
		local model, anchor = station(runtime, "PackingTable", cf, 7)
		local carton = prop(
			model,
			"Carton",
			Vector3.new(1.6, 1.1, 1.3),
			cf * CFrame.new(0, -1.6, -0.6),
			Color3.fromRGB(190, 146, 92)
		)
		local shown, wanted = pickWanted()
		setupFocus(PACK, model, anchor, "Pack the order", 45, NumberRange.new(60, 100), function()
			shown, wanted = pickWanted()
		end, function(active)
			carton.Transparency = if active then 0 else 1
		end, function()
			return { model = model, shown = shown, wanted = wanted }, GestureRules.packOrder(shown, wanted)
		end)
	end
	-- 14 : balance
	do
		local cf = frontOf(shelf(2), center, 3.5)
		local model, anchor = station(runtime, "PackageScale", cf, 7)
		local scale = prop(
			model,
			"Scale",
			Vector3.new(1.8, 0.3, 1.8),
			cf * CFrame.new(0, -2.2, -0.6),
			Color3.fromRGB(120, 124, 130)
		)
		local parcel = prop(
			model,
			"Parcel",
			Vector3.new(1.2, 0.9, 1),
			cf * CFrame.new(0, -1.6, -0.6),
			Color3.fromRGB(190, 146, 92)
		)
		local target = 12
		setupFocus(WEIGH, model, anchor, "Weigh the package", 55, NumberRange.new(60, 100), function()
			target = random:NextInteger(7, 26)
		end, function(active)
			parcel.Transparency = if active then 0 else 1
		end, function()
			return { model = model, target = target }, GestureRules.weigh(target)
		end)
		local _ = scale
	end
	-- 17 : étagère en désordre
	do
		local cf = frontOf(shelf(3), center, 3.5)
		local model, anchor = station(runtime, "InventoryShelf", cf, 7)
		local clipboard = prop(
			model,
			"Clipboard",
			Vector3.new(0.8, 1.1, 0.1),
			cf * CFrame.new(0.9, -0.8, -0.4),
			Color3.fromRGB(150, 110, 60)
		)
		local count = 10
		setupFocus(COUNT, model, anchor, "Count the inventory", 65, NumberRange.new(70, 110), function()
			count = random:NextInteger(8, 19)
		end, function(active)
			clipboard.Transparency = if active then 0 else 1
		end, function()
			return { model = model, count = count, seed = random:NextInteger(1, 1000000) }, GestureRules.count(count)
		end)
	end
	-- 20 : poste d'expédition secrète
	do
		local cf = frontOf(shelf(4), center, 3.5)
		local model, anchor = station(runtime, "SecretShipping", cf, 7)
		local crate = prop(
			model,
			"SecretCrate",
			Vector3.new(1.8, 1.4, 1.4),
			cf * CFrame.new(0, -1.5, -0.6),
			Color3.fromRGB(40, 40, 44)
		)
		label(
			prop(
				model,
				"Stencil",
				Vector3.new(1.6, 0.5, 0.05),
				cf * CFrame.new(0, -1.3, 0.12),
				Color3.fromRGB(40, 40, 44)
			),
			"TOP SECRET",
			Color3.fromRGB(150, 30, 30)
		)
		local shown, wanted = pickWanted()
		local weight, code = 15, 1234
		setupFocus(SHIPMENT, model, anchor, "Prepare the shipment", 80, NumberRange.new(90, 140), function()
			shown, wanted = pickWanted()
			weight, code = random:NextInteger(9, 28), random:NextInteger(1000, 9999)
		end, function(active)
			crate.Transparency = if active then 0 else 1
		end, function()
			return { model = model, shown = shown, wanted = wanted, target = weight, code = code },
				GestureRules.secretShipment(shown, wanted, weight, code)
		end)
	end
end

-- Transport générique (Unload a Delivery, Deliver Classified Equipment).
type CarryJob = {
	id: string,
	name: string,
	source: CFrame,
	toolName: string,
	toolColor: Color3,
	toolSize: Vector3,
	trips: number,
	destination: () -> CFrame,
	destLabel: string,
	firstDelay: number,
	noRun: boolean,
	takeText: string,
	deliverText: string,
	stepText: (trip: number) -> string,
	returnText: string,
}
local function setupCarry(runtime: Folder, job: CarryJob)
	local pickupModel, source = station(runtime, job.name .. "Pickup", job.source, 7)
	local pile = prop(pickupModel, "Pile", job.toolSize * 1.3, job.source * CFrame.new(0, -2.4, -0.5), job.toolColor)
	local _, destination = station(runtime, job.name .. "Drop", job.source, 7)
	local pickup = promptAt(source, "Pickup", job.takeText, job.id)
	local deliver = promptAt(destination, "Deliver", job.deliverText, job.id, true)
	type Run = {
		player: Player,
		tool: Tool?,
		trip: number,
		startedAt: number,
		occurrence: {},
		leaving: RBXScriptConnection?,
	}
	local run: Run? = nil
	local available = false
	local function setAvailable(value: boolean)
		available = value
		pickup.Enabled = value
		pile.Transparency = if value then 0 else 1
	end
	local function finish(current: Run, completed: boolean)
		if run ~= current then
			return
		end
		run = nil
		if current.leaving then
			current.leaving:Disconnect()
		end
		if current.tool then
			current.tool:Destroy()
		end
		Guide.clear(current.player)
		deliver.Enabled = false
		setAvailable(false)
		task.delay(if completed then random:NextNumber(70, 120) else 4, function()
			if source:IsDescendantOf(workspace) and not run then
				setAvailable(true)
			end
		end)
	end
	local function giveTool(current: Run): boolean
		local character = current.player.Character
		local humanoid = character and character:FindFirstChildOfClass("Humanoid")
		local backpack = current.player:FindFirstChildOfClass("Backpack")
		if not humanoid or not backpack then
			return false
		end
		local tool = Instance.new("Tool")
		tool.Name = job.toolName
		tool.CanBeDropped = false
		tool.Grip = CFrame.new(0, -0.3, -0.6)
		local handle = prop(tool, "Handle", job.toolSize, CFrame.identity, job.toolColor)
		handle.Anchored = false
		handle.Massless = true
		tool.Parent = backpack
		humanoid:EquipTool(tool)
		current.tool = tool
		destination.CFrame = job.destination()
		deliver.Enabled = true
		pickup.Enabled = false
		Guide.show(current.player, destination, job.destLabel, {
			taskId = job.id,
			step = job.stepText(current.trip),
			onCancel = function()
				finish(current, false)
			end,
		})
		return true
	end
	local function take(player: Player): boolean
		local current = run
		if current and current.player == player and not current.tool then
			-- voyage suivant
			if not admit(player, pickup, source, job.id) then
				return false
			end
			return giveTool(current)
		end
		if current or not available or not admit(player, pickup, source, job.id) then
			return false
		end
		local fresh: Run = { player = player, trip = 1, startedAt = os.clock(), occurrence = {} }
		run = fresh
		fresh.leaving = player.CharacterRemoving:Connect(function()
			finish(fresh, false)
		end)
		pile.Transparency = 0
		if not giveTool(fresh) then
			finish(fresh, false)
			return false
		end
		local text = job.stepText(1)
		Notify.send(player, "info", if string.match(text, "[%.!?]$") then text else text .. ".")
		task.delay(240, function()
			finish(fresh, false)
		end)
		return true
	end
	pickup.Triggered:Connect(take)
	deliver.Triggered:Connect(function(player)
		local current = run
		if
			not current
			or current.player ~= player
			or not current.tool
			or not admit(player, deliver, destination, job.id)
		then
			return
		end
		if current.tool.Parent ~= player.Character then
			Notify.send(player, "denied", "Equip it to hand it over.")
			return
		end
		current.tool:Destroy()
		current.tool = nil
		deliver.Enabled = false
		Assets.play("bagDrop", destination, 0.5)
		if current.trip < job.trips then
			current.trip += 1
			pickup.Enabled = true
			Guide.show(player, source, "Delivery pallet", {
				taskId = job.id,
				step = `{job.returnText} ({current.trip}/{job.trips})`,
				onCancel = function()
					finish(current, false)
				end,
			})
			return
		end
		if os.clock() - current.startedAt < 3 * job.trips then
			return
		end
		-- chaque voyage du chariot compte dans le temps de référence
		local performance = { elapsed = os.clock() - current.startedAt, par = job.trips * 30 }
		if Tasks.complete(player, job.id, current.occurrence, nil, performance) then
			finish(current, true)
		end
	end)
	if job.noRun then
		-- règle de la mallette : courir avec déclenche l'alarme
		local threshold = GameConfig.Movement.walkSpeed + 1.5
		task.spawn(function()
			while source.Parent do
				task.wait(0.2)
				local current = run
				local character = current and current.tool and current.player.Character
				local humanoid = character and character:FindFirstChildOfClass("Humanoid")
				local root = humanoid and humanoid.RootPart
				if current and root and humanoid.FloorMaterial ~= Enum.Material.Air then
					local v = root.AssemblyLinearVelocity
					if Vector2.new(v.X, v.Z).Magnitude > threshold then
						Assets.play("denied", root, 0.8, 0.7)
						Assets.play("steamHiss", root, 0.5, 1.6, 1)
						Notify.send(
							current.player,
							"denied",
							"ALARM! You ran with classified equipment. The case was recalled."
						)
						finish(current, false)
					end
				end
			end
		end)
	end
	Players.PlayerRemoving:Connect(function(player)
		local current = run
		if current and current.player == player then
			finish(current, false)
		end
	end)
	setAvailable(false)
	task.delay(job.firstDelay, function()
		if not run then
			setAvailable(true)
		end
	end)
	starters[job.id] = function(player)
		if run then
			return false
		end
		setAvailable(true)
		approach(player, source)
		return take(player)
	end
end

local function setupSupplyCarries(runtime: Folder, map: Instance, office: Instance)
	local pallet = partAt(map, "Supplies", "Stockroom", "Pallet")
	local stockroom = find(map, "Supplies", "Stockroom")
	local approvals = find(map, "BranchManagement", "Approvals")
	if not pallet or not stockroom then
		warn("[OfficeJobs] Stockroom pallet not found for carry jobs")
		return
	end
	local shelves: { Model } = {}
	for _, child in stockroom:GetChildren() do
		if child:IsA("Model") and child.Name == "Shelving" then
			table.insert(shelves, child)
		end
	end
	local floor = zoneFloor(office, "Stockage")
	local center = if floor then floor.Position + Vector3.yAxis * (floor.Size.Y / 2) else pallet.Position
	local cubbies = partAt(map, "Supplies", "Mailroom", "Cubbies")
	local classifiedSource = if cubbies
		then CFrame.new(cubbies.Position + Vector3.new(2.2, -1, -3.5))
		else CFrame.new(pallet.Position + Vector3.new(0.5, 2.4, -6))
	setupCarry(runtime, {
		id = UNLOAD,
		name = "Unload",
		source = CFrame.new(pallet.Position + Vector3.new(-2.6, 2.4, 1.2)),
		toolName = "Delivery Box",
		toolColor = Color3.fromRGB(176, 132, 82),
		toolSize = Vector3.new(1.4, 1.1, 1.2),
		trips = 3,
		firstDelay = 30,
		noRun = false,
		destLabel = "Stockroom shelf",
		destination = function()
			if #shelves == 0 then
				return CFrame.new(center + Vector3.yAxis * 3)
			end
			-- sur le côté de l'étagère (l'avant accueille les postes à panneau)
			return frontOf(shelves[random:NextInteger(1, #shelves)], center, 2.2) * CFrame.new(3.8, 0, 0)
		end,
		takeText = "Take a box",
		deliverText = "Shelve the box",
		stepText = function(trip)
			return `Shelve the delivery box ({trip}/3)`
		end,
		returnText = "Grab the next box from the pallet",
	})
	setupCarry(runtime, {
		-- au Mailroom, loin des prompts de la palette (cola, déchargement, colis)
		id = CLASSIFIED,
		name = "Classified",
		source = classifiedSource,
		toolName = "Classified Case",
		toolColor = Color3.fromRGB(30, 30, 34),
		toolSize = Vector3.new(1.3, 0.9, 0.3),
		trips = 1,
		firstDelay = 70,
		noRun = true,
		destLabel = "Branch Management",
		destination = function()
			if approvals and approvals:IsA("Model") then
				local table_ = approvals:FindFirstChild("Table")
				local at = if table_ and table_:IsA("Model")
					then table_:GetPivot().Position
					elseif table_ and table_:IsA("BasePart") then table_.Position
					else approvals:GetPivot().Position
				return CFrame.new(at + Vector3.yAxis * 1)
			end
			return CFrame.new(center + Vector3.yAxis * 3)
		end,
		takeText = "Take the case",
		deliverText = "Hand over the case",
		stepText = function()
			return "Walk the case to Branch Management. Don't run!"
		end,
		returnText = "",
	})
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
	setupCopier(runtime, map)
	setupLights(runtime, map)
	setupCameras(runtime, office)
	setupBlastDoor(runtime, office)
	setupGenerator(runtime, office)
	setupFiles(runtime, map)
	setupPackage(runtime, map)
	setupStockroomPanels(runtime, map, office)
	setupSupplyCarries(runtime, map, office)
end

return OfficeJobs
