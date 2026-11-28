--!strict
-- Incidents Facilities, joués en « mode focus » sur les vrais objets 3D :
-- * Cadres de travers (aléatoire) : centrer la bulle du niveau posé sur le cadre.
-- * Panne de courant (aléatoire, rare) : armoire du réacteur, fils de couleur à
--   rebrancher puis levier. La relance déclenche en chaîne :
--   - remettre chaque horloge à l'heure du bureau (aiguille à tourner) ;
--   - purger la chaudière à espresso (aiguille du manomètre dans la zone verte).
-- Le décor vit dans le place ; ce module gère l'état, les prompts et la validation.

local CollectionService = game:GetService("CollectionService")
local Lighting = game:GetService("Lighting")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local ServerScriptService = game:GetService("ServerScriptService")

local Assets = require(ReplicatedStorage.Shared.Assets)
local OfficeTime = require(ReplicatedStorage.Shared.OfficeTime)
local TaskCatalog = require(ReplicatedStorage.Shared.TaskCatalog)
local Notify = require(ServerScriptService.Server.Services.Notify)
local Tasks = require(ServerScriptService.Server.Services.Tasks)
local GestureRules = require(ServerScriptService.Server.Services.GestureRules)

local FRAME = "facilities.straighten_frame"
local RESTORE = "facilities.restore_power"
local CLOCKS = "facilities.set_clocks"
local ESPRESSO = "facilities.reboot_espresso"

local FRAME_DELAY = NumberRange.new(40, 100)
local OUTAGE_DELAY = NumberRange.new(900, 1500) -- rare : en attendant le système d'événements
local MAX_TILTED_FRAMES = 2
local WIRE_COLORS = { "Red", "Blue", "Yellow", "Green" }
local random = Random.new()

local Module = {}

local function find(path: { string }): Instance?
	local current: Instance? = workspace
	for _, name in path do
		current = current and current:FindFirstChild(name)
	end
	return current
end

local function rangeOf(range: NumberRange): number
	return random:NextNumber(range.Min, range.Max)
end

local function largestPart(model: Model): BasePart?
	local best: BasePart? = nil
	for _, descendant in model:GetDescendants() do
		if descendant:IsA("BasePart") and (not best or descendant.Size.Magnitude > best.Size.Magnitude) then
			best = descendant
		end
	end
	return best
end

-- Prompt de tâche, porté par la plus grande pièce de l'objet.
local function makePrompt(model: Model, taskId: string, action: string, distance: number?): ProximityPrompt
	local definition = TaskCatalog.get(taskId)
	assert(definition, taskId)
	local holder = largestPart(model)
	assert(holder, `No part in {model:GetFullName()}`)
	local prompt = Instance.new("ProximityPrompt")
	prompt.Name = "TaskPrompt"
	prompt.ActionText = action
	prompt.ObjectText = `{definition.department} · Rank {definition.minRank}+`
	prompt.KeyboardKeyCode = Enum.KeyCode.E
	prompt.MaxActivationDistance = distance or 8
	prompt.RequiresLineOfSight = false
	prompt.Enabled = false
	Tasks.markPrompt(prompt, taskId)
	prompt.Parent = holder
	return prompt
end

local function inRange(player: Player, position: Vector3, distance: number): boolean
	local character = player.Character
	local root = character and character:FindFirstChild("HumanoidRootPart")
	return root ~= nil and root:IsA("BasePart") and (root.Position - position).Magnitude <= distance
end

-- Lancement par le Dev Tool : contrôles de distance et de rang ignorés.
local devBypass: { [Player]: boolean } = {}
local devStarters: { [string]: (Player) -> () } = {}

-- Place le joueur debout, face à l'objet.
local function teleportTo(player: Player, model: Model)
	local character = player.Character
	if not character then
		return
	end
	local pivot = model:GetPivot()
	local spot = pivot.Position + pivot.LookVector * 4.5
	local params = RaycastParams.new()
	params.FilterDescendantsInstances = { character }
	local hit = workspace:Raycast(spot + Vector3.new(0, 4, 0), Vector3.new(0, -30, 0), params)
	local floor = if hit then hit.Position.Y else spot.Y - 6
	local stand = Vector3.new(spot.X, floor + 3, spot.Z)
	character:PivotTo(CFrame.lookAt(stand, Vector3.new(pivot.Position.X, stand.Y, pivot.Position.Z)))
end

local function devOpen(player: Player, model: Model, open: () -> ())
	teleportTo(player, model)
	task.wait(0.2)
	devBypass[player] = true
	open()
	devBypass[player] = nil
end

-- Vérifications communes avant d'ouvrir un geste.
local function allowed(player: Player, taskId: string, position: Vector3): boolean
	if devBypass[player] then
		return true
	end
	if not inRange(player, position, 12) then
		return false
	end
	if not Tasks.canDo(player, taskId) then
		Tasks.deny(player, taskId)
		return false
	end
	return true
end

----------------------------------------------------------------------------
-- Cadres de travers
----------------------------------------------------------------------------
local function setupFrames()
	type FrameState = { model: Model, straight: CFrame, tilt: number, prompt: ProximityPrompt }
	local frames: { FrameState } = {}
	for _, model in CollectionService:GetTagged("CrookedFrame") do
		if model:IsA("Model") and model:IsDescendantOf(workspace) then
			local state: FrameState = {
				model = model,
				straight = model:GetPivot(),
				tilt = 0,
				prompt = makePrompt(model, FRAME, "Straighten the frame"),
			}
			table.insert(frames, state)
		end
	end

	local function setTilt(state: FrameState, angle: number)
		state.tilt = angle
		state.model:PivotTo(state.straight * CFrame.Angles(0, 0, math.rad(angle)))
		state.prompt.Enabled = angle ~= 0
		state.model:SetAttribute("Tilt", angle)
	end

	local function openFrame(player: Player, state: FrameState)
		local key = `frame:{state.model:GetFullName()}`
		do
			if state.tilt == 0 or not allowed(player, FRAME, state.straight.Position) then
				return
			end
			Tasks.openGesture(player, {
				taskId = FRAME,
				key = key,
				payload = { model = state.model, angle = state.tilt },
				origin = state.straight.Position,
				maxDistance = 16,
				isCurrent = function()
					return state.tilt ~= 0
				end,
				validate = function(_, result, elapsed)
					return typeof(result) == "number" and math.abs(result) <= 1.5 and elapsed >= 0.8
				end,
				onSuccess = function()
					setTilt(state, 0)
				end,
			})
		end
	end
	for _, state in frames do
		state.prompt.Triggered:Connect(function(player)
			openFrame(player, state)
		end)
	end

	local function tiltRandom()
		local straight, tilted = {}, 0
		for _, state in frames do
			if state.tilt == 0 then
				table.insert(straight, state)
			else
				tilted += 1
			end
		end
		if #straight > 0 and tilted < MAX_TILTED_FRAMES then
			local state = straight[random:NextInteger(1, #straight)]
			setTilt(state, (if random:NextNumber() < 0.5 then -1 else 1) * random:NextNumber(6, 16))
		end
	end

	task.spawn(function()
		while #frames > 0 do
			task.wait(rangeOf(FRAME_DELAY))
			tiltRandom()
		end
	end)
	Module.forceFrame = tiltRandom
	devStarters[FRAME] = function(player)
		local target: FrameState? = nil
		for _, state in frames do
			if state.tilt ~= 0 then
				target = state
			end
		end
		if not target and #frames > 0 then
			target = frames[random:NextInteger(1, #frames)]
			setTilt(target :: FrameState, 12)
		end
		if target then
			local chosen = target :: FrameState
			devOpen(player, chosen.model, function()
				openFrame(player, chosen)
			end)
		end
	end
end

----------------------------------------------------------------------------
-- Panne de courant et conséquences
----------------------------------------------------------------------------
local function setupPower()
	-- Objets repérés par tag (indépendants de la hiérarchie de la map), chemin historique en secours.
	local function tagged(tag: string, fallback: { string }): Instance?
		for _, instance in CollectionService:GetTagged(tag) do
			if instance:IsDescendantOf(workspace) then
				return instance
			end
		end
		return find(fallback)
	end
	local cabinet = tagged("ReactorCabinet", { "Office", "Redesign", "Facilities", "ReactorCabinet" })
	local boiler = tagged("EspressoBoiler", { "Office", "Redesign", "BreakRoom", "Counter", "EspressoBoiler" })
	if not cabinet or not cabinet:IsA("Model") or not boiler or not boiler:IsA("Model") then
		warn("[FacilitiesIncidents] Reactor cabinet or boiler not found")
		return
	end
	local wires = cabinet:FindFirstChild("Wires")
	local statusLamp = cabinet:FindFirstChild("StatusLamp") :: BasePart?

	local outage = false
	local espressoBroken = false
	local socketColors: { string } = {}

	-- Lumières de l'étage, mémorisées pour la restauration.
	local lights: { [Light]: boolean } = {}
	local glows: { [BasePart]: Enum.Material } = {}
	for _, descendant in workspace.Office:GetDescendants() do
		if descendant:IsA("Light") then
			lights[descendant] = descendant.Enabled
		elseif
			descendant:IsA("BasePart")
			and descendant.Material == Enum.Material.Neon
			and (
				descendant.Name == "Diffuser"
				or descendant.Name == "Sconce"
				or descendant.Name == "Shade"
				or descendant.Name == "Seg"
			)
		then
			glows[descendant] = descendant.Material
		end
	end
	local ambient = Lighting.Ambient

	-- Bourdonnement du réacteur (s'arrête pendant la panne).
	local hum: Sound? = nil
	local humTemplate = Assets.sound("reactorHum")
	if humTemplate and statusLamp then
		hum = humTemplate:Clone()
		hum.Looped = true
		hum.Volume = 0.35
		hum.RollOffMaxDistance = 40
		hum.SoundGroup = Assets.groupFor("reactorHum")
		hum.Parent = statusLamp
		hum:Play()
	end

	local function setPower(on: boolean)
		workspace:SetAttribute("PowerOutage", not on)
		for light, enabled in lights do
			light.Enabled = on and enabled
		end
		for part, material in glows do
			part.Material = if on then material else Enum.Material.SmoothPlastic
		end
		Lighting.Ambient = if on then ambient else Color3.fromRGB(40, 8, 8)
		if statusLamp then
			statusLamp.Color = if on then Color3.fromRGB(59, 165, 82) else Color3.fromRGB(217, 52, 43)
		end
		if hum then
			if on then
				hum:Play()
			else
				hum:Stop()
			end
		end
		Assets.play(if on then "powerUp" else "powerDown", nil, 0.6)
	end

	-- Couleurs des bornes, tirées à chaque panne et visibles par tous.
	local palette = {
		Red = Color3.fromRGB(217, 52, 43),
		Blue = Color3.fromRGB(47, 111, 214),
		Yellow = Color3.fromRGB(232, 194, 48),
		Green = Color3.fromRGB(59, 165, 82),
	}
	local function shuffleSockets()
		socketColors = table.clone(WIRE_COLORS)
		for i = #socketColors, 2, -1 do
			local j = random:NextInteger(1, i)
			socketColors[i], socketColors[j] = socketColors[j], socketColors[i]
		end
		for i, color in socketColors do
			local ring = wires and wires:FindFirstChild("SocketRing" .. i)
			if ring and ring:IsA("BasePart") then
				ring.Color = palette[color]
			end
		end
	end
	shuffleSockets()

	-- Horloges : arrêtées pendant la panne, à remettre à l'heure ensuite.
	type ClockState = { model: Model, prompt: ProximityPrompt }
	local clocks: { ClockState } = {}
	for _, model in CollectionService:GetTagged("OfficeClock") do
		if model:IsA("Model") and model:IsDescendantOf(workspace) then
			table.insert(clocks, { model = model, prompt = makePrompt(model, CLOCKS, "Set the time") })
		end
	end

	local cabinetPrompt = makePrompt(cabinet, RESTORE, "Repair the reactor", 9)
	local boilerPrompt = makePrompt(boiler, ESPRESSO, "Purge the boiler", 7)

	local function startOutage()
		if outage then
			return
		end
		outage = true
		shuffleSockets()
		setPower(false)
		for _, clock in clocks do
			clock.model:SetAttribute("Stopped", random:NextInteger(0, 719))
			clock.prompt.Enabled = false
		end
		cabinetPrompt.Enabled = true
		for _, player in Players:GetPlayers() do
			Notify.send(player, "info", "Power outage! The backup reactor needs repairing.")
		end
	end

	local function openReactor(player: Player)
		if not outage or not allowed(player, RESTORE, cabinet:GetPivot().Position) then
			return
		end
		Tasks.openGesture(player, {
			taskId = RESTORE,
			key = "reactor",
			payload = { model = cabinet, sockets = socketColors },
			origin = cabinet:GetPivot().Position,
			maxDistance = 16,
			isCurrent = function()
				return outage
			end,
			validate = function(_, result, elapsed)
				if
					typeof(result) ~= "table"
					or result.lever ~= true
					or typeof(result.connections) ~= "table"
					or elapsed < 3
				then
					return false
				end
				-- Chaque fil (couleur WIRE_COLORS[i]) doit aller sur la borne de même couleur.
				local used: { [number]: boolean } = {}
				for stub = 1, #WIRE_COLORS do
					local socket = result.connections[stub]
					if typeof(socket) ~= "number" or used[socket] or socketColors[socket] ~= WIRE_COLORS[stub] then
						return false
					end
					used[socket] = true
				end
				return true
			end,
			onSuccess = function()
				outage = false
				cabinetPrompt.Enabled = false
				setPower(true)
			end,
		})
	end
	cabinetPrompt.Triggered:Connect(openReactor)

	-- Conséquences de la relance (déclenchées par le catalogue).
	Tasks.onTrigger(CLOCKS, function()
		for _, clock in clocks do
			if clock.model:GetAttribute("Stopped") ~= nil then
				clock.prompt.Enabled = true
			end
		end
	end)
	Tasks.onTrigger(ESPRESSO, function()
		espressoBroken = true
		boilerPrompt.Enabled = true
	end)

	local function openClock(player: Player, clock: ClockState)
		local key = `clock:{clock.model:GetFullName()}`
		do
			if
				clock.model:GetAttribute("Stopped") == nil
				or not allowed(player, CLOCKS, clock.model:GetPivot().Position)
			then
				return
			end
			Tasks.openGesture(player, {
				taskId = CLOCKS,
				key = key,
				payload = { model = clock.model, stopped = clock.model:GetAttribute("Stopped") },
				origin = clock.model:GetPivot().Position,
				maxDistance = 16,
				isCurrent = function()
					return clock.model:GetAttribute("Stopped") ~= nil
				end,
				validate = function(_, result, elapsed)
					return typeof(result) == "number"
						and result >= 0
						and result <= 720
						and elapsed >= 1
						and OfficeTime.dialDifference(result, OfficeTime.minutes()) <= 3
				end,
				onSuccess = function()
					clock.model:SetAttribute("Stopped", nil)
					clock.prompt.Enabled = false
				end,
			})
		end
	end
	for _, clock in clocks do
		clock.prompt.Triggered:Connect(function(player)
			openClock(player, clock)
		end)
	end

	local function openBoiler(player: Player)
		if not espressoBroken or not allowed(player, ESPRESSO, boiler:GetPivot().Position) then
			return
		end
		local low = random:NextNumber(0.45, 0.62)
		Tasks.openGesture(player, {
			taskId = ESPRESSO,
			key = "espresso",
			payload = { model = boiler, zone = { low, low + 0.16 } },
			origin = boiler:GetPivot().Position,
			maxDistance = 14,
			isCurrent = function()
				return espressoBroken
			end,
			step = GestureRules.gauge(low, low + 0.16),
			onSuccess = function()
				espressoBroken = false
				boilerPrompt.Enabled = false
			end,
		})
	end
	boilerPrompt.Triggered:Connect(openBoiler)

	task.spawn(function()
		while cabinet.Parent do
			task.wait(rangeOf(OUTAGE_DELAY))
			startOutage()
		end
	end)
	Module.forceOutage = startOutage

	devStarters[RESTORE] = function(player)
		startOutage()
		devOpen(player, cabinet, function()
			openReactor(player)
		end)
	end
	devStarters[CLOCKS] = function(player)
		local target: ClockState? = nil
		for _, clock in clocks do
			if clock.model:GetAttribute("Stopped") ~= nil and clock.prompt.Enabled then
				target = clock
			end
		end
		if not target and #clocks > 0 then
			target = clocks[random:NextInteger(1, #clocks)]
			local chosen = target :: ClockState
			chosen.model:SetAttribute("Stopped", random:NextInteger(0, 719))
			chosen.prompt.Enabled = true
		end
		if target then
			local chosen = target :: ClockState
			devOpen(player, chosen.model, function()
				openClock(player, chosen)
			end)
		end
	end
	devStarters[ESPRESSO] = function(player)
		espressoBroken = true
		boilerPrompt.Enabled = true
		devOpen(player, boiler, function()
			openBoiler(player)
		end)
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
	OfficeTime.start()
	setupFrames()
	setupPower()
end

return Module
