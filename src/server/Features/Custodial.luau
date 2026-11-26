--!strict
-- Tâches d'entretien (Facilities · Custodial), jouées en mode focus :
-- * Empty the Trash : une corbeille déborde (papiers froissés visibles de tous).
-- * Water the Plants : une plante a soif (feuilles tombantes et jaunies).
-- * Clean the Tank Glass : un panneau de la vitre du bassin est sale (buée, ventouses).
-- * Dust a Computer : l'écran et le clavier d'un poste sont couverts de poussière.
-- Les objets sont repérés par tags (TrashBin, OfficePlant, TankPanel, OfficeComputer).
-- Le serveur fait apparaître l'incident, ouvre le geste et valide le résultat ;
-- l'état visible (sale / propre) est toujours décidé ici.

local CollectionService = game:GetService("CollectionService")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local ServerScriptService = game:GetService("ServerScriptService")

local TaskCatalog = require(ReplicatedStorage.Shared.TaskCatalog)
local Tasks = require(ServerScriptService.Server.Services.Tasks)

local TRASH = "facilities.empty_trash"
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
	minElapsed: number,
	holder: (model: Model) -> BasePart?,
	dirty: (model: Model) -> (),
	clean: (model: Model) -> (),
	payload: (model: Model) -> { [string]: any },
}

local Module = {}
local devStarters: { [string]: (Player) -> () } = {}
local devBypass: { [Player]: boolean } = {}

local function part(parent: Instance, name: string, size: Vector3, cf: CFrame, color: Color3, material: Enum.Material, extra: { [string]: any }?): Part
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
-- Corbeilles
----------------------------------------------------------------------------
local PAPER = { Color3.fromRGB(238, 232, 214), Color3.fromRGB(226, 220, 196), Color3.fromRGB(246, 236, 170), Color3.fromRGB(214, 226, 236) }
local trash: Kind = {
	taskId = TRASH,
	tag = "TrashBin",
	action = "Vider la corbeille",
	delay = NumberRange.new(35, 80),
	max = 3,
	minElapsed = 4,
	holder = function(model)
		return model:FindFirstChild("Basket") :: BasePart?
	end,
	dirty = function(model)
		local old = model:FindFirstChild("Overflow")
		if old then
			old:Destroy()
		end
		local overflow = Instance.new("Model")
		overflow.Name = "Overflow"
		local rim = model:FindFirstChild("Rim") :: BasePart?
		local top = if rim then rim.Position else model:GetPivot().Position
		local out = flat(model:GetPivot().LookVector)
		for i = 1, 11 do
			local d = random:NextNumber(0.35, 0.6)
			local a = random:NextNumber(0, math.pi * 2)
			local r = random:NextNumber(0, 0.6)
			local pos = top + Vector3.new(math.cos(a) * r, random:NextNumber(-0.1, 0.5) + (if i > 7 then 0.35 else 0), math.sin(a) * r)
			local ball = part(overflow, "Paper", Vector3.new(d, d, d), CFrame.new(pos) * CFrame.Angles(random:NextNumber(0, 6), random:NextNumber(0, 6), 0), PAPER[random:NextInteger(1, #PAPER)], Enum.Material.SmoothPlastic, { Shape = Enum.PartType.Ball })
			ball:SetAttribute("Inside", true)
		end
		-- quelques papiers tombés à côté
		for _ = 1, 3 do
			local a = random:NextNumber(-1.2, 1.2)
			local dir = CFrame.fromAxisAngle(Vector3.yAxis, a):VectorToWorldSpace(out)
			local pos = top + dir * random:NextNumber(1.1, 1.7) - Vector3.new(0, 2.1 - 0.2, 0)
			part(overflow, "Paper", Vector3.new(0.4, 0.4, 0.4), CFrame.new(pos), PAPER[random:NextInteger(1, #PAPER)], Enum.Material.SmoothPlastic, { Shape = Enum.PartType.Ball })
		end
		overflow.Parent = model
	end,
	clean = function(model)
		local overflow = model:FindFirstChild("Overflow")
		if overflow then
			overflow:Destroy()
		end
	end,
	payload = function()
		return {}
	end,
}

----------------------------------------------------------------------------
-- Plantes
----------------------------------------------------------------------------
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
	tag = "OfficePlant",
	action = "Arroser la plante",
	delay = NumberRange.new(40, 90),
	max = 3,
	minElapsed = 3,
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
		model.WorldPivot = aimPivot(center, openDirection(model, center), 38)
		model:SetAttribute("FocusDistance", 6.5)
	end,
	clean = function(model)
		for _, s in healthy[model] or {} do
			s.part.CFrame = s.cf
			s.part.Color = s.color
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
		return { leaves = leaves, zone = { 0.62, 0.82 } }
	end,
}

----------------------------------------------------------------------------
-- Vitre du bassin
----------------------------------------------------------------------------
local panelMarks: { [Model]: { { number } } } = {}
local glass: Kind = {
	taskId = GLASS,
	tag = "TankPanel",
	action = "Nettoyer la vitre",
	delay = NumberRange.new(60, 140),
	max = 1,
	minElapsed = 4,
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
		part(grime, "Fog", Vector3.new(w - 0.2, h - 0.2, 0.03), face, Color3.fromRGB(196, 206, 184), Enum.Material.SmoothPlastic, { Transparency = 0.45 })
		local marks = {}
		for _ = 1, random:NextInteger(6, 9) do
			local x = random:NextNumber(-w / 2 + 1, w / 2 - 1)
			local y = random:NextNumber(-h / 2 + 1.2, h / 2 - 1)
			local r = random:NextNumber(0.45, 0.8)
			table.insert(marks, { x, y, r })
			local ring = part(grime, "SuckerMark", Vector3.new(0.04, r * 2, r * 2), face * CFrame.new(x, y, -0.03) * CFrame.Angles(0, math.rad(90), 0), Color3.fromRGB(150, 156, 140), Enum.Material.SmoothPlastic, { Shape = Enum.PartType.Cylinder, Transparency = 0.25 })
			part(grime, "SuckerCore", Vector3.new(0.05, r * 1.3, r * 1.3), ring.CFrame, Color3.fromRGB(196, 206, 184), Enum.Material.SmoothPlastic, { Shape = Enum.PartType.Cylinder, Transparency = 0.4 })
		end
		panelMarks[model] = marks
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
		return { marks = panelMarks[model] or {}, size = { surface.Size.X, surface.Size.Y } }
	end,
}

----------------------------------------------------------------------------
-- Ordinateurs poussiéreux
----------------------------------------------------------------------------
local DUST_COLOR = Color3.fromRGB(150, 140, 120)
local dust: Kind = {
	taskId = DUST,
	tag = "OfficeComputer",
	action = "Dépoussiérer l'ordinateur",
	delay = NumberRange.new(45, 100),
	max = 2,
	minElapsed = 3,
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
		part(model, "Dust", Vector3.new(screen.Size.X + 0.06, screen.Size.Y + 0.06, 0.02), screen.CFrame * CFrame.new(0, 0, -0.04), DUST_COLOR, Enum.Material.Sand, { Transparency = 0.1 })
		part(model, "KeyDust", Vector3.new(keyboard.Size.X, 0.03, keyboard.Size.Z), keyboard.CFrame * CFrame.new(0, keyboard.Size.Y / 2 + 0.07, 0), DUST_COLOR, Enum.Material.Sand, { Transparency = 0.15 })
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
				prompt.ObjectText = `{definition.department} · Rang {definition.minRank}+`
				prompt.KeyboardKeyCode = Enum.KeyCode.E
				prompt.MaxActivationDistance = if kind.tag == "TankPanel" then 11 else 8
				prompt.RequiresLineOfSight = false
				prompt.Enabled = false
				prompt:SetAttribute("TaskId", kind.taskId)
				prompt.Parent = holder
				local entry: Entry = { model = model, prompt = prompt, id = i }
				model:SetAttribute("Dirty", nil)
				table.insert(entries, entry)
			end
		end
	end
	if #entries == 0 then
		warn(`[Custodial] Aucun objet tagué {kind.tag}`)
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
		local payload = kind.payload(entry.model)
		payload.model = entry.model
		Tasks.openGesture(player, {
			taskId = kind.taskId,
			key = `{kind.taskId}:{entry.id}`,
			payload = payload,
			origin = origin,
			maxDistance = 18,
			validate = function(_, result, elapsed)
				return result == "done" and elapsed >= kind.minElapsed
			end,
			onSuccess = function(winner)
				if isDirty(entry) then
					setDirty(entry, false)
					Tasks.complete(winner, kind.taskId)
				end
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
	end)
	for _, kind in { trash, plants, glass, dust } do
		setup(kind)
	end
end

return Module
