--!strict
-- Incidents d'arrosage, de vitrage et de poussière. Les modèles Studio sont repérés par tags.

local TweenService = game:GetService("TweenService")
local CollectionService = game:GetService("CollectionService")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local ServerScriptService = game:GetService("ServerScriptService")

local TaskCatalog = require(ReplicatedStorage.Shared.TaskCatalog)
local Assets = require(ReplicatedStorage.Shared.Assets)
local Tasks = require(ServerScriptService.Server.Services.Tasks)
local GestureRules = require(ServerScriptService.Server.Services.GestureRules)

local Rules = require(ServerScriptService.Server.Services.CustodialRules)
local Equipment = require(ServerScriptService.Server.Services.CustodialEquipment)
local Notify = require(ServerScriptService.Server.Services.Notify)
local Guide = require(ServerScriptService.Server.Services.Guide)
local PLANTS = "facilities.water_plants"
local GLASS = "facilities.clean_tank_glass"
local DUST = "facilities.dust_computer"

local random = Random.new()

type Kind = {
	taskId: string,
	tag: string,
	action: string,
	delay: NumberRange,
	max: number,
	step: (model: Model, payload: { [string]: any }, player: Player) -> ((any, number) -> (boolean, any?))?,
	ready: ((player: Player) -> boolean)?,
	holder: (model: Model) -> BasePart?,
	dirty: (model: Model) -> (),
	clean: (model: Model) -> (),
	payload: (model: Model) -> { [string]: any },
}

local Module = {}
local devStarters: { [string]: (Player) -> () } = {}
local devBypass: { [Player]: boolean } = {}

local function part(
	parent: Instance,
	name: string,
	size: Vector3,
	cf: CFrame,
	color: Color3,
	material: Enum.Material,
	extra: { [string]: any }?
): Part
	local p = Instance.new("Part")
	p.Name = name
	p.Size = size
	p.CFrame = cf
	p.Color = color
	p.Material = material
	p.Anchored = true
	p.CanCollide = false
	p.CanQuery = false
	p.CanTouch = false
	p.CastShadow = false
	if extra then
		for key, value in extra do
			(p :: any)[key] = value
		end
	end
	p.Parent = parent
	return p
end

local function flat(v: Vector3): Vector3
	local f = Vector3.new(v.X, 0, v.Z)
	return if f.Magnitude > 1e-3 then f.Unit else Vector3.zAxis
end

-- Pivot de caméra : point visé, regard vers `outward` incliné de `pitch` degrés.
local function aimPivot(center: Vector3, outward: Vector3, pitch: number): CFrame
	local look = (flat(outward) * math.cos(math.rad(pitch)) + Vector3.yAxis * math.sin(math.rad(pitch))).Unit
	return CFrame.lookAt(center, center + look)
end

-- Place le joueur debout devant l'objet, face à lui.
local function teleportTo(player: Player, model: Model)
	local character = player.Character
	if not character then
		return
	end
	local pivot = model:GetPivot()
	local spot = pivot.Position + flat(pivot.LookVector) * 4.5
	local params = RaycastParams.new()
	params.FilterDescendantsInstances = { character }
	local hit = workspace:Raycast(spot + Vector3.new(0, 4, 0), Vector3.new(0, -30, 0), params)
	local floor = if hit then hit.Position.Y else spot.Y - 3
	local stand = Vector3.new(spot.X, floor + 3, spot.Z)
	character:PivotTo(CFrame.lookAt(stand, Vector3.new(pivot.Position.X, stand.Y, pivot.Position.Z)))
end

----------------------------------------------------------------------------
-- Plantes
----------------------------------------------------------------------------
local CAPACITY = 6
local wateringCans: { [Player]: Tool } = {}
-- Chemin guidé de l'arrosage : arrosoir → robinet → plante en attente.
local waterPoint: { can: BasePart?, tap: BasePart? } = {}
local pendingPlant: { [Player]: BasePart } = {}
local soilStates: { [Model]: { Rules.Soil } } = {}

local function equippedCan(player: Player): Tool?
	local can = wateringCans[player]
	return if can and player.Character and can.Parent == player.Character then can else nil
end

local function waterLeft(can: Tool): number
	local value = can:GetAttribute("Water")
	return if typeof(value) == "number" then value else 0
end

local function setupWaterStation()
	local office = workspace:FindFirstChild("Office")
	local map = office and office:FindFirstChild("Map")
	local facilities = map and map:FindFirstChild("Facilities")
	local maintenance = facilities and facilities:FindFirstChild("Maintenance")
	local bench = maintenance and maintenance:FindFirstChild("BenchTop")
	if not bench or not bench:IsA("BasePart") or not maintenance then
		warn("[Custodial] Watering can workbench not found")
		return
	end
	local station = Instance.new("Model")
	station.Name = "WaterStation"
	station.Parent = maintenance
	local shelf = bench.Position + Vector3.new(-2, bench.Size.Y / 2 + 0.48, -0.58)
	local green = Color3.fromRGB(70, 118, 105)
	local metal = Color3.fromRGB(133, 152, 145)
	local body = Equipment.part(station, "Can", Vector3.new(1.34, 0.86, 0.79), CFrame.new(shelf), green)
	Equipment.part(
		station,
		"Spout",
		Vector3.new(1.07, 0.22, 0.22),
		CFrame.new(shelf + Vector3.new(0.94, 0.17, 0)) * CFrame.Angles(0, 0, math.rad(26)),
		green
	)
	local tapAt = shelf + Vector3.new(5, 0.1, 0)
	Equipment.part(station, "Basin", Vector3.new(2.4, 0.21, 1.55), CFrame.new(tapAt - Vector3.yAxis * 0.42), metal)
	Equipment.part(
		station,
		"Faucet",
		Vector3.new(0.22, 0.86, 0.22),
		CFrame.new(tapAt + Vector3.new(0, 0.18, 0.46)),
		metal
	)
	local spout = Equipment.part(
		station,
		"TapSpout",
		Vector3.new(0.22, 0.22, 0.76),
		CFrame.new(tapAt + Vector3.new(0, 0.56, 0.14)),
		metal
	)
	waterPoint.can, waterPoint.tap = body, spout
	local take = Equipment.prompt(body, "Take the watering can", "Maintenance")
	local refill = Equipment.prompt(spout, "Fill the watering can", "Faucet")
	refill.HoldDuration = 0.85
	-- arrosoir à contenance infinie (27 novembre 2026) : le robinet ne sert plus
	refill.Enabled = false
	take.Triggered:Connect(function(player)
		if not take.Enabled or not Equipment.near(player, body.Position, 9) then
			return
		end
		local backpack = player:FindFirstChildOfClass("Backpack")
		local previous = wateringCans[player]
		if not backpack or (previous and (previous.Parent == backpack or previous.Parent == player.Character)) then
			return
		end
		if previous then
			previous:Destroy()
		end
		local tool, handle = Equipment.tool("Watering Can", Vector3.new(1.25, 0.78, 0.8), green)
		Equipment.attach(
			tool,
			handle,
			"Spout",
			Vector3.new(0.9, 0.21, 0.21),
			CFrame.new(0.92, 0.16, 0) * CFrame.Angles(0, 0, math.rad(26)),
			green
		)
		Equipment.attach(tool, handle, "Loop", Vector3.new(0.62, 0.16, 0.32), CFrame.new(-0.33, 0.51, 0), green)
		tool:SetAttribute("Water", CAPACITY)
		tool.ToolTip = "Water the thirsty plants."
		wateringCans[player] = tool
		tool.Parent = backpack
		local humanoid = player.Character and player.Character:FindFirstChildOfClass("Humanoid")
		if humanoid then
			humanoid:EquipTool(tool)
		end
		Assets.play("snap", body, 0.5)
		local target = pendingPlant[player]
		if target and target.Parent then
			Notify.send(player, "info", "Watering can taken! Go water the plant.")
			Guide.show(
				player,
				target,
				"Thirsty plant",
				{ taskId = "facilities.water_plants", step = "Go water the thirsty plant" }
			)
		else
			Notify.send(player, "info", "Watering can taken.")
			Guide.clear(player, body)
		end
	end)
	refill.Triggered:Connect(function(player)
		if not refill.Enabled or not Equipment.near(player, spout.Position, 9) then
			return
		end
		local can = equippedCan(player)
		if not can then
			Notify.send(player, "denied", "Equip the watering can to fill it.")
			return
		end
		can:SetAttribute("Water", CAPACITY)
		Assets.play("pour", spout, 0.6, 1, 1.2)
		local target = pendingPlant[player]
		if target and target.Parent then
			Notify.send(player, "info", "Watering can full! Go water the plant.")
			Guide.show(
				player,
				target,
				"Thirsty plant",
				{ taskId = "facilities.water_plants", step = "Go water the thirsty plant" }
			)
		else
			Notify.send(player, "info", "Watering can full.")
			Guide.clear(player, spout)
		end
	end)
end

type LeafState = { part: BasePart, cf: CFrame, color: Color3 }
local healthy: { [Model]: { LeafState } } = {}
local DRY = Color3.fromRGB(156, 140, 74)
local DRY_DARK = Color3.fromRGB(122, 104, 58)

local function plantCenter(model: Model): Vector3
	local pot = model:FindFirstChild("Pot") :: BasePart
	return pot.Position + Vector3.new(0, pot.Size.X / 2, 0) -- cylindre couché : X = hauteur
end

-- Direction la plus dégagée autour du pot, pour la caméra.
local function openDirection(model: Model, center: Vector3): Vector3
	local params = RaycastParams.new()
	params.FilterDescendantsInstances = { model }
	local best, bestDistance = Vector3.zAxis, -1
	for i = 0, 7 do
		local a = i * math.pi / 4
		local dir = Vector3.new(math.cos(a), 0, math.sin(a))
		local hit = workspace:Raycast(center + Vector3.new(0, 2.5, 0), dir * 9, params)
		local distance = if hit then hit.Distance else 9
		if distance > bestDistance + 0.01 then
			best, bestDistance = dir, distance
		end
	end
	return best
end

local plants: Kind = {
	taskId = PLANTS,
	ready = function(player)
		return equippedCan(player) ~= nil
	end,
	step = function(model, payload, player)
		local can = equippedCan(player)
		local zones = soilStates[model]
		if not can or not zones then
			return nil
		end
		payload.water = waterLeft(can)
		payload.capacity = CAPACITY
		return Rules.water(zones, function()
			return waterLeft(can)
		end, function(value)
			can:SetAttribute("Water", value)
		end)
	end,
	tag = "OfficePlant",
	action = "Water the plant",
	delay = NumberRange.new(40, 90),
	max = 3,
	holder = function(model)
		return model:FindFirstChild("Pot") :: BasePart?
	end,
	dirty = function(model)
		local center = plantCenter(model)
		local states: { LeafState } = healthy[model] or {}
		if not healthy[model] then
			for _, d in model:GetChildren() do
				if d:IsA("BasePart") and (d.Name == "Leaf" or d.Name == "LeafTip") then
					table.insert(states, { part = d, cf = d.CFrame, color = d.Color })
				end
			end
			healthy[model] = states
		end
		-- feuilles qui tombent vers l'extérieur et jaunissent
		for _, s in states do
			local out = flat(s.cf.Position - center)
			local axis = Vector3.yAxis:Cross(out)
			if axis.Magnitude > 1e-3 then
				local angle = math.rad(random:NextNumber(28, 42))
				s.part.CFrame = CFrame.new(center) * CFrame.fromAxisAngle(axis.Unit, angle) * CFrame.new(-center) * s.cf
			end
			s.part.Color = if s.color.G < 0.42 then DRY_DARK else DRY
		end
		local soil = model:FindFirstChild("Soil") :: BasePart?
		if soil then
			soil.Color = Color3.fromRGB(150, 118, 84)
		end
		local zones: { Rules.Soil } = {}
		local rotation = random:NextNumber(0, math.pi * 2)
		for i = 1, 7 do
			local angle = rotation + i * math.pi / 3
			local point = if i == 7 then Vector2.zero else Vector2.new(math.cos(angle), math.sin(angle)) * 0.62
			local target = random:NextNumber(0.42, 0.7)
			local moisture = if random:NextNumber() < 0.22 then target + 0.04 else random:NextNumber(0.02, 0.26)
			table.insert(zones, { point = point, moisture = moisture, target = target })
		end
		zones[7].moisture = 0.06
		soilStates[model] = zones
		model.WorldPivot = aimPivot(center, openDirection(model, center), 62)
		model:SetAttribute("FocusDistance", 5.3)
	end,
	clean = function(model)
		for _, s in healthy[model] or {} do
			TweenService:Create(
				s.part,
				TweenInfo.new(0.75, Enum.EasingStyle.Quad, Enum.EasingDirection.Out),
				{ CFrame = s.cf, Color = s.color }
			):Play()
		end
		local soil = model:FindFirstChild("Soil") :: BasePart?
		if soil then
			soil.Color = Color3.fromRGB(60, 40, 28)
		end
	end,
	payload = function(model)
		local leaves = {}
		for _, s in healthy[model] or {} do
			table.insert(leaves, { part = s.part, cf = s.cf, color = s.color })
		end
		local soil = model:FindFirstChild("Soil")
		local rim = model:FindFirstChild("Rim")
		local center = plantCenter(model)
		local rimTop = if rim and rim:IsA("BasePart") then rim.Position.Y + rim.Size.X / 2 else center.Y
		local soilTop = if soil and soil:IsA("BasePart") then soil.Position.Y + soil.Size.X / 2 else center.Y
		local top = math.max(center.Y, rimTop, soilTop) + 0.048
		return {
			leaves = leaves,
			zones = soilStates[model],
			compact = true,
			soilCenter = Vector3.new(center.X, top, center.Z),
			soilRadius = if soil and soil:IsA("BasePart") then soil.Size.Z / 2 else 0.8,
		}
	end,
}

----------------------------------------------------------------------------
-- Vitre du bassin
----------------------------------------------------------------------------
local function glassLayout(size: { number }, marks: { { number } })
	local cells: { Rules.GlassCell } = {}
	for column = 0, 13 do
		for row = 0, 13 do
			local point =
				Vector2.new((column + 0.5) * size[1] / 14 - size[1] / 2, (row + 0.5) * size[2] / 14 - size[2] / 2)
			local kind = if random:NextNumber() < 0.15 then 3 else 0
			for index, mark in marks do
				local distance = (point - Vector2.new(mark[1], mark[2])).Magnitude
				if distance <= mark[3] + 0.34 then
					kind = if index % 2 == 0 then 1 else 2
					break
				end
			end
			table.insert(
				cells,
				{
					point = point,
					dirt = if kind == 1 then 2 elseif kind > 0 then 1 else 0,
					wet = false,
					foam = false,
					kind = kind,
				}
			)
		end
	end
	return cells
end

local glassStates: { [Model]: { cells: { Rules.GlassCell }, event: { fired: boolean, threshold: number, point: Vector2 } } } =
	{}

local glass: Kind = {
	taskId = GLASS,
	step = function(model, payload)
		local state = glassStates[model]
		if not state then
			return nil
		end
		return Rules.glass(state.cells, state.event, payload.size[1], payload.size[2])
	end,
	tag = "TankPanel",
	action = "Clean the glass",
	delay = NumberRange.new(60, 140),
	max = 1,
	holder = function(model)
		return model:FindFirstChild("Surface") :: BasePart?
	end,
	dirty = function(model)
		local surface = model:FindFirstChild("Surface") :: BasePart
		local old = model:FindFirstChild("Grime")
		if old then
			old:Destroy()
		end
		local grime = Instance.new("Model")
		grime.Name = "Grime"
		local face = surface.CFrame * CFrame.new(0, 0, -0.06)
		local w, h = surface.Size.X, surface.Size.Y
		part(
			grime,
			"Fog",
			Vector3.new(w - 0.2, h - 0.2, 0.03),
			face,
			Color3.fromRGB(196, 206, 184),
			Enum.Material.SmoothPlastic,
			{ Transparency = 0.45 }
		)
		local marks = {}
		for _ = 1, random:NextInteger(6, 9) do
			local x = random:NextNumber(-w / 2 + 1, w / 2 - 1)
			local y = random:NextNumber(-h / 2 + 1.2, h / 2 - 1)
			local r = random:NextNumber(0.45, 0.8)
			table.insert(marks, { x, y, r })
			local ring = part(
				grime,
				"SuckerMark",
				Vector3.new(0.04, r * 2, r * 2),
				face * CFrame.new(x, y, -0.03) * CFrame.Angles(0, math.rad(90), 0),
				Color3.fromRGB(150, 156, 140),
				Enum.Material.SmoothPlastic,
				{ Shape = Enum.PartType.Cylinder, Transparency = 0.25 }
			)
			part(
				grime,
				"SuckerCore",
				Vector3.new(0.05, r * 1.3, r * 1.3),
				ring.CFrame,
				Color3.fromRGB(196, 206, 184),
				Enum.Material.SmoothPlastic,
				{ Shape = Enum.PartType.Cylinder, Transparency = 0.4 }
			)
		end
		local cells = glassLayout({ w, h }, marks)
		glassStates[model] = {
			cells = cells,
			event = {
				fired = false,
				threshold = 7,
				point = Vector2.new(random:NextNumber(-w * 0.32, w * 0.32), random:NextNumber(-h * 0.32, h * 0.32)),
			},
		}
		grime.Parent = model
	end,
	clean = function(model)
		local grime = model:FindFirstChild("Grime")
		if grime then
			grime:Destroy()
		end
	end,
	payload = function(model)
		local surface = model:FindFirstChild("Surface") :: BasePart
		local state = glassStates[model]
		local pivot = model:GetPivot()
		local distance = model:GetAttribute("FocusDistance")
		local eye = pivot.Position + pivot.LookVector * (if typeof(distance) == "number" then distance else 7)
		return {
			cells = state and state.cells or {},
			size = { surface.Size.X, surface.Size.Y },
			compact = true,
			focusFov = 67,
			camera = CFrame.lookAt(eye, pivot.Position + Vector3.yAxis * 0.68),
			face = surface.CFrame * CFrame.new(0, 0, -surface.Size.Z / 2),
			eventPoint = state and state.event.point,
		}
	end,
}

----------------------------------------------------------------------------
-- Ordinateurs poussiéreux
----------------------------------------------------------------------------
local DUST_COLOR = Color3.fromRGB(150, 140, 120)
local dust: Kind = {
	taskId = DUST,
	step = function()
		return GestureRules.dust()
	end,
	tag = "OfficeComputer",
	action = "Dust the computer",
	delay = NumberRange.new(45, 100),
	max = 2,
	holder = function(model)
		return model:FindFirstChild("Body") :: BasePart?
	end,
	dirty = function(model)
		local screen = model:FindFirstChild("Screen") :: BasePart
		local keyboard = model:FindFirstChild("Keyboard") :: BasePart
		for _, n in { "Dust", "KeyDust" } do
			local old = model:FindFirstChild(n)
			if old then
				old:Destroy()
			end
		end
		part(
			model,
			"Dust",
			Vector3.new(screen.Size.X + 0.06, screen.Size.Y + 0.06, 0.02),
			screen.CFrame * CFrame.new(0, 0, -0.04),
			DUST_COLOR,
			Enum.Material.Sand,
			{ Transparency = 0.1 }
		)
		part(
			model,
			"KeyDust",
			Vector3.new(keyboard.Size.X, 0.03, keyboard.Size.Z),
			keyboard.CFrame * CFrame.new(0, keyboard.Size.Y / 2 + 0.07, 0),
			DUST_COLOR,
			Enum.Material.Sand,
			{ Transparency = 0.15 }
		)
		-- caméra : entre l'écran et le clavier, en légère plongée
		local center = screen.Position:Lerp(keyboard.Position, 0.45)
		model.WorldPivot = aimPivot(center, screen.CFrame.LookVector, 32)
		model:SetAttribute("FocusDistance", 4.6)
	end,
	clean = function(model)
		for _, n in { "Dust", "KeyDust" } do
			local p = model:FindFirstChild(n)
			if p then
				p:Destroy()
			end
		end
	end,
	payload = function()
		return {}
	end,
}

----------------------------------------------------------------------------
-- Mécanique commune
----------------------------------------------------------------------------
local function setup(kind: Kind)
	local definition = TaskCatalog.get(kind.taskId)
	assert(definition, kind.taskId)
	type Entry = { model: Model, prompt: ProximityPrompt, id: number }
	local entries: { Entry } = {}

	local function isDirty(entry: Entry): boolean
		return entry.model:GetAttribute("Dirty") == true
	end

	local function setDirty(entry: Entry, dirty: boolean)
		if dirty then
			kind.dirty(entry.model)
		else
			kind.clean(entry.model)
		end
		entry.model:SetAttribute("Dirty", dirty or nil)
		entry.prompt.Enabled = dirty
	end

	for i, model in CollectionService:GetTagged(kind.tag) do
		if model:IsA("Model") and model:IsDescendantOf(workspace) then
			local holder = kind.holder(model)
			if holder then
				local prompt = Instance.new("ProximityPrompt")
				prompt.Name = "TaskPrompt"
				prompt.ActionText = kind.action
				prompt.ObjectText = `{definition.department} · Rank {definition.minRank}+`
				prompt.KeyboardKeyCode = Enum.KeyCode.E
				prompt.MaxActivationDistance = if kind.tag == "TankPanel" then 11 else 8
				prompt.RequiresLineOfSight = false
				prompt.Enabled = false
				Tasks.markPrompt(prompt, kind.taskId)
				prompt.Parent = holder
				local entry: Entry = { model = model, prompt = prompt, id = i }
				model:SetAttribute("Dirty", nil)
				table.insert(entries, entry)
			end
		end
	end
	if #entries == 0 then
		warn(`[Custodial] No object tagged {kind.tag}`)
		return
	end

	local function open(player: Player, entry: Entry)
		if not isDirty(entry) then
			return
		end
		local origin = entry.model:GetPivot().Position
		if not devBypass[player] then
			local character = player.Character
			local root = character and character:FindFirstChild("HumanoidRootPart")
			if not root or not root:IsA("BasePart") or (root.Position - origin).Magnitude > 14 then
				return
			end
			if not Tasks.canDo(player, kind.taskId) then
				Tasks.deny(player, kind.taskId)
				return
			end
		end
		if kind.ready and not kind.ready(player) then
			-- Il manque l'arrosoir (ou de l'eau) : chemin vers le poste d'entretien.
			local can = wateringCans[player]
			local holder = kind.holder(entry.model)
			if holder then
				pendingPlant[player] = holder
			end
			if can and can.Parent == player:FindFirstChildOfClass("Backpack") then
				Notify.send(player, "denied", "Take your watering can out of your inventory.")
			elseif waterPoint.can then
				Notify.send(player, "denied", "You need a watering can! Follow the path to Maintenance.")
				Guide.show(player, waterPoint.can, "Watering Can", {
					taskId = "facilities.water_plants",
					step = "Grab a watering can at the Maintenance station",
					onCancel = function()
						pendingPlant[player] = nil
					end,
				})
			end
			return
		end
		local holderPart = kind.holder(entry.model)
		if holderPart then
			Guide.clear(player, holderPart)
		end
		local payload = kind.payload(entry.model)
		payload.model = entry.model
		local step = kind.step(entry.model, payload, player)
		if not step then
			return
		end
		Tasks.openGesture(player, {
			taskId = kind.taskId,
			key = `{kind.taskId}:{entry.id}`,
			payload = payload,
			origin = origin,
			maxDistance = 18,
			isCurrent = function()
				return entry.model.Parent ~= nil and isDirty(entry)
			end,
			canContinue = kind.ready,
			step = step,
			onSuccess = function()
				setDirty(entry, false)
			end,
		})
	end
	for _, entry in entries do
		entry.prompt.Triggered:Connect(function(player)
			open(player, entry)
		end)
	end

	local function spawnOne(): Entry?
		local dirtyCount, clean = 0, {}
		for _, entry in entries do
			if isDirty(entry) then
				dirtyCount += 1
			elseif not Tasks.busy(`{kind.taskId}:{entry.id}`) then
				table.insert(clean, entry)
			end
		end
		if dirtyCount >= kind.max or #clean == 0 then
			return nil
		end
		local entry = clean[random:NextInteger(1, #clean)]
		setDirty(entry, true)
		return entry
	end

	task.spawn(function()
		task.wait(random:NextNumber(8, 25))
		spawnOne()
		while true do
			task.wait(random:NextNumber(kind.delay.Min, kind.delay.Max))
			spawnOne()
		end
	end)

	devStarters[kind.taskId] = function(player)
		local target: Entry? = nil
		for _, entry in entries do
			if isDirty(entry) and not Tasks.busy(`{kind.taskId}:{entry.id}`) then
				target = entry
				break
			end
		end
		if not target then
			target = entries[random:NextInteger(1, #entries)]
			setDirty(target :: Entry, true)
		end
		local chosen = target :: Entry
		teleportTo(player, chosen.model)
		task.wait(0.2)
		devBypass[player] = true
		open(player, chosen)
		devBypass[player] = nil
	end
end

-- Dev Tool : fait apparaître la tâche si besoin, téléporte le joueur et ouvre le geste.
function Module.devStart(player: Player, taskId: string): boolean
	local starter = devStarters[taskId]
	if not starter then
		return false
	end
	task.spawn(starter, player)
	return true
end

function Module.start()
	Players.PlayerRemoving:Connect(function(player)
		devBypass[player] = nil
		wateringCans[player] = nil
		pendingPlant[player] = nil
	end)
	setupWaterStation()
	for _, kind in { plants, glass, dust } do
		setup(kind)
	end
end

return Module
