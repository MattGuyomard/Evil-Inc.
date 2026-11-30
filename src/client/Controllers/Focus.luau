--!strict
-- Mode focus des tâches : la caméra glisse jusqu'à l'objet, l'avatar disparaît,
-- le joueur manipule l'objet 3D (mini-jeu de Client/Minigames). Une carte de
-- consigne s'affiche centrée en bas de l'écran. Q ou « Quitter » pour sortir.
-- Le serveur valide le résultat (TaskAction) puis répond « done ».

local Layers = require(script.Parent.Parent.UI.Theme).Layers
local Motion = require(script.Parent.Parent.UI.Motion)
local ContextActionService = game:GetService("ContextActionService")
local Players = game:GetService("Players")
local ProximityPromptService = game:GetService("ProximityPromptService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local TweenService = game:GetService("TweenService")

local Assets = require(ReplicatedStorage.Shared.Assets)
local Remotes = require(ReplicatedStorage.Shared.Remotes)
local TaskCatalog = require(ReplicatedStorage.Shared.TaskCatalog)
local TaskPerformance = require(ReplicatedStorage.Shared.TaskPerformance)

local player = Players.LocalPlayer
local EXIT_ACTION = "FocusExit"
local CAMERA_TWEEN = TweenInfo.new(0.45, Enum.EasingStyle.Quad, Enum.EasingDirection.Out)
local GLOW_OPEN = Color3.fromRGB(255, 205, 110)
local GLOW_DONE = Color3.fromRGB(120, 255, 160)
local MISTAKE_RED = Color3.fromRGB(235, 64, 52)


export type Context = {
	model: Model,
	payload: { [string]: any },
	camera: Camera,
	gui: ScreenGui,
	hint: (text: string) -> (),
	progress: (value: number) -> (),
	submit: (result: any) -> (),
	input: (value: any) -> (),
	sample: (value: any) -> (),
	sound: (role: string, volume: number?, pitch: number?, length: number?) -> Sound?,
	close: () -> (),
	reframe: (cf: CFrame, fov: number?) -> (),
}
export type Minigame = { stop: () -> (), confirm: ((stage: boolean?) -> ())?, sync: ((any) -> ())?, finishDelay: number? }

type Active = {
	key: string,
	taskId: string,
	minigame: Minigame?,
	confirmed: boolean?,
	panel: boolean, -- panneau 2D (pas de caméra ni de carte de consigne)
	inputs: { any },
	sample: any,
	cameraType: Enum.CameraType,
	cameraCFrame: CFrame,
	fov: number,
	hidden: { [BasePart]: number },
	titles: { [BillboardGui]: boolean },
	clearView: ((eye: Vector3) -> ())?,
	-- chrono et erreurs de l'occurrence (étapes précédentes comprises)
	openClock: number,
	baseElapsed: number,
	par: number?,
	mistakes: number,
	model: Model,
	view: { cf: CFrame, fov: number }?,
}

-- Contour lumineux sur l'objet de la tâche, qui s'estompe.
local function glow(model: Model, color: Color3, duration: number, fill: number)
	if not model.Parent then
		return
	end
	local highlight = Instance.new("Highlight")
	highlight.Name = "TaskGlow"
	highlight.Adornee = model
	highlight.DepthMode = Enum.HighlightDepthMode.Occluded
	highlight.FillColor = color
	highlight.OutlineColor = color
	highlight.FillTransparency = fill
	highlight.OutlineTransparency = 0
	highlight.Parent = model
	TweenService:Create(highlight, TweenInfo.new(duration, Enum.EasingStyle.Quad, Enum.EasingDirection.In), {
		FillTransparency = 1,
		OutlineTransparency = 1,
	}):Play()
	task.delay(duration + 0.05, function()
		highlight:Destroy()
	end)
end

local Module = {}

function Module.start()
	local prompt = Remotes.event("TaskPrompt")
	local action = Remotes.event("TaskAction")
	local minigames = script.Parent.Parent:WaitForChild("Minigames")

	-- Carte de consigne
	local gui = Instance.new("ScreenGui")
	gui.Name = "Focus"
	gui.ResetOnSpawn = false
	-- au-dessus des panneaux (TaskPanel, 40) pour garder la puce du chrono lisible
	gui.DisplayOrder = Layers.focus
	gui.Enabled = false
	gui.Parent = player:WaitForChild("PlayerGui")

	local TaskBar = require(script.Parent.Parent:WaitForChild("UI"):WaitForChild("TaskBar")) :: any
	local Util = require(minigames:WaitForChild("Util")) :: any
	local taskBar = TaskBar.build(gui)
	local quit: TextButton = taskBar.quit

	-- vignette rouge des erreurs (cadre épais qui déborde jusqu'aux bords)
	local vignette = Instance.new("Frame")
	vignette.Name = "MistakeVignette"
	vignette.AnchorPoint = Vector2.new(0.5, 0.5)
	vignette.Position = UDim2.fromScale(0.5, 0.5)
	vignette.Size = UDim2.new(1, -56, 1, -56)
	vignette.BackgroundTransparency = 1
	vignette.Active = false
	vignette.ZIndex = 0
	vignette.Parent = gui
	local vignetteCorner = Instance.new("UICorner")
	vignetteCorner.CornerRadius = UDim.new(0, 48)
	vignetteCorner.Parent = vignette
	local vignetteStroke = Instance.new("UIStroke")
	vignetteStroke.Color = MISTAKE_RED
	vignetteStroke.Thickness = 30
	vignetteStroke.Transparency = 1
	vignetteStroke.Parent = vignette

	-- secousse de caméra (mode 3D) : appliquée par la boucle de cadrage
	local shakeUntil, shakeStrength = 0, 0

	local active: Active? = nil

	local function onMistake(state: Active)
		state.mistakes += 1
		taskBar.mistakes(state.mistakes)
		vignetteStroke.Transparency = 0.35
		TweenService:Create(vignetteStroke, TweenInfo.new(0.55, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), { Transparency = 1 }):Play()
		if not state.panel and not Motion.reduced() then
			shakeUntil, shakeStrength = os.clock() + 0.28, 0.6
		end
		if not state.panel then
			glow(state.model, MISTAKE_RED, 0.5, 0.6)
		end
	end
	-- Immobilise le personnage pendant le focus (vitesse et saut à zéro).
	local frozen: { humanoid: Humanoid, walk: number, jump: number, jumpHeight: number }? = nil
	local function freeze(on: boolean)
		local character = player.Character
		local humanoid = character and character:FindFirstChildOfClass("Humanoid")
		if on and humanoid and not frozen then
			frozen = { humanoid = humanoid, walk = humanoid.WalkSpeed, jump = humanoid.JumpPower, jumpHeight = humanoid.JumpHeight }
			humanoid.WalkSpeed = 0
			humanoid.JumpPower = 0
			humanoid.JumpHeight = 0
		elseif not on and frozen then
			local saved = frozen
			frozen = nil
			if saved.humanoid.Parent then
				saved.humanoid.WalkSpeed = saved.walk
				saved.humanoid.JumpPower = saved.jump
				saved.humanoid.JumpHeight = saved.jumpHeight
			end
		end
	end

	local function setAvatarHidden(state: Active, hidden: boolean)
		local character = player.Character
		if hidden and character then
			for _, part in character:GetDescendants() do
				if part:IsA("BasePart") then
					state.hidden[part] = part.LocalTransparencyModifier
					part.LocalTransparencyModifier = 1
				elseif part:IsA("BillboardGui") then
					state.titles[part] = part.Enabled
					part.Enabled = false
				end
			end
		elseif not hidden then
			for part, value in state.hidden do
				if part.Parent then
					part.LocalTransparencyModifier = value
				end
			end
			for billboard, enabled in state.titles do
				if billboard.Parent then
					billboard.Enabled = enabled
				end
			end
		end
	end

	local function leave(state: Active, delay: number?)
		if active ~= state then
			return
		end
		active = nil
		ContextActionService:UnbindAction(EXIT_ACTION)
		local function finish()
			if state.minigame then
				state.minigame.stop()
			end
			gui.Enabled = false
			if state.panel then
				if active == nil then
					ProximityPromptService.Enabled = true
					freeze(false)
				end
				return
			end
			local camera = workspace.CurrentCamera
			local back = TweenService:Create(camera, CAMERA_TWEEN, { CFrame = state.cameraCFrame, FieldOfView = state.fov })
			back:Play()
			back.Completed:Wait()
			if active == nil then
				camera.CameraType = state.cameraType
				setAvatarHidden(state, false)
				ProximityPromptService.Enabled = true
				freeze(false)
			end
			Assets.play("focusOut", nil, 0.3)
		end
		if delay then
			task.delay(delay, finish)
		else
			task.spawn(finish)
		end
	end

	local function cancel()
		local state = active
		if state then
			action:FireServer(state.key, "cancel")
			leave(state)
		end
	end

	quit.Activated:Connect(cancel)

	local sinceSend = 0
	local sinceClock = 0
	RunService.Heartbeat:Connect(function(dt)
		sinceSend += dt
		sinceClock += dt
		local state = active
		if state and not state.confirmed and sinceClock >= 0.2 then
			sinceClock = 0
			taskBar.clock(state.baseElapsed + os.clock() - state.openClock, state.par)
		end
		if not state or state.confirmed or sinceSend < 0.05 then
			return
		end
		sinceSend = 0
		local inputs = state.inputs
		if #inputs > 0 then
			state.inputs = {}
			state.sample = nil
			action:FireServer(state.key, inputs)
		elseif state.sample ~= nil then
			action:FireServer(state.key, { state.sample })
			state.sample = nil
		end
	end)

	prompt.OnClientEvent:Connect(function(kind: string, key: string, gesture: string?, taskId: string?, payload: any)
		local state = active
		if kind == "close" then
			if state and state.key == key then
				leave(state)
			end
			return
		elseif kind == "state" then
			if state and state.key == key and not state.confirmed and TaskPerformance.isMistake(payload) then
				onMistake(state)
			end
			local sync = state and state.key == key and not state.confirmed and state.minigame and state.minigame.sync
			if sync then
				sync(payload)
			end
			return
		elseif kind == "stageDone" then
			if state and state.key == key then
				state.confirmed = true
				local minigame = state.minigame
				if minigame and minigame.confirm then
					task.spawn(minigame.confirm, true)
				end
				leave(state, if minigame and state.panel then minigame.finishDelay or 0.9 else nil)
			end
			return
		elseif kind == "done" then
			if state and state.key == key and not state.confirmed then
				state.confirmed = true
				local minigame = state.minigame
				if minigame and minigame.confirm then
					task.spawn(minigame.confirm)
				end
				if not state.panel then
					taskBar.done()
					Assets.play("success", nil, 0.5)
					Assets.play("stageDone", nil, 0.35, 1.1)
					-- réussite visible sur l'objet : contour vert, étincelles, léger zoom
					glow(state.model, GLOW_DONE, 1.1, 0.35)
					local box = state.model:GetBoundingBox()
					local ok = pcall(Util.sparkle, box.Position + Vector3.new(0, 0.5, 0), GLOW_DONE:Lerp(Color3.new(1, 1, 1), 0.3), 45)
					if not ok then
						Util.burst(box.Position, GLOW_DONE, 12)
					end
					local view = state.view
					if view then
						view.fov = math.max(20, view.fov - 5)
					end
				end
				leave(state, if minigame then minigame.finishDelay or 0.9 else 0.9)
			end
			return
		end
		if kind ~= "open" or typeof(gesture) ~= "string" or typeof(taskId) ~= "string" or typeof(payload) ~= "table" then
			return
		end
		local model = payload.model
		local module = minigames:FindFirstChild(gesture)
		local definition = TaskCatalog.get(taskId)
		if typeof(model) ~= "Instance" or not model:IsA("Model") or not module or not module:IsA("ModuleScript") or not definition then
			return
		end
		if state then
			leave(state)
		end

		local camera = workspace.CurrentCamera
		local okModule, loaded = pcall(require, module)
		if not okModule then
			warn("[Focus] Minigame failed to load:", gesture, loaded)
			return
		end
		local panelMode = (loaded :: any).mode == "panel"
		local perf = if typeof(payload.perf) == "table" then payload.perf else {}
		local newState: Active = {
			key = key,
			taskId = taskId,
			panel = panelMode,
			minigame = nil,
			inputs = {},
			sample = nil,
			cameraType = camera.CameraType,
			cameraCFrame = camera.CFrame,
			fov = camera.FieldOfView,
			hidden = {},
			titles = {},
			openClock = os.clock(),
			baseElapsed = if typeof(perf.elapsed) == "number" then math.max(0, perf.elapsed) else 0,
			par = if typeof(perf.par) == "number" then perf.par else nil,
			mistakes = if typeof(perf.mistakes) == "number" then perf.mistakes else 0,
			model = model,
			view = nil,
		}
		active = newState
		ProximityPromptService.Enabled = false
		freeze(true)
		if not panelMode then
			setAvatarHidden(newState, true)
		end

		-- cadrage courant (le mini-jeu peut le changer avec ctx.reframe)
		local view = { cf = camera.CFrame, fov = camera.FieldOfView }
		if not panelMode then
			-- Caméra face à l'objet (LookVector du pivot), à la distance FocusDistance.
			-- Objet mural (pivot à l'horizontale : cadre, horloge, tableau) : la caméra
			-- recule si besoin pour qu'il tienne dans la bande libre de l'écran (≈ 60 %
			-- de la hauteur, entre le bandeau du haut et la consigne). Un objet vu en
			-- plongée (plante, ordinateur) garde sa distance réglée.
			local pivot = model:GetPivot()
			local distance = model:GetAttribute("FocusDistance")
			local lift = if typeof(payload.cameraLift) == "number" then payload.cameraLift else 0
			local focusFov = if typeof(payload.focusFov) == "number" then payload.focusFov else 50
			local boxFrame, boxSize = model:GetBoundingBox()
			local local_ = pivot:VectorToObjectSpace(boxFrame:VectorToWorldSpace(boxSize))
			local halfW, halfH = math.abs(local_.X) / 2 + 0.6, math.abs(local_.Y) / 2 + 0.6
			local tanHalf = math.tan(math.rad(focusFov) / 2)
			local aspect = camera.ViewportSize.X / math.max(camera.ViewportSize.Y, 1)
			local wall = math.abs(pivot.LookVector.Y) < 0.3
			local fit = if wall then math.max(halfH / (0.6 * tanHalf), halfW / (0.8 * tanHalf * aspect)) else 0
			local center = if wall then pivot:PointToWorldSpace(Vector3.new(pivot:PointToObjectSpace(boxFrame.Position).X,
				pivot:PointToObjectSpace(boxFrame.Position).Y, 0)) else pivot.Position
			local eye = center + pivot.LookVector * math.max(if typeof(distance) == "number" then distance else 7, fit)
				+ Vector3.yAxis * lift
			local target = if typeof(payload.camera) == "CFrame" then payload.camera else CFrame.lookAt(eye, center)
			-- lampe locale : l'objet reste lisible même dans un coin sombre de la carte
			local lamp = Instance.new("Part")
			lamp.Name = "FocusLamp"
			lamp.Anchored, lamp.CanCollide, lamp.CanQuery, lamp.CanTouch = true, false, false, false
			lamp.Transparency = 1
			lamp.Size = Vector3.one * 0.2
			lamp.CFrame = CFrame.new(target.Position:Lerp(center, 0.55))
			local light = Instance.new("PointLight")
			local reach = (target.Position - center).Magnitude
			light.Range = math.clamp(reach * 0.8 + 6, 8, 30)
			light.Brightness = math.clamp(reach / 4, 0.8, 3) -- proche : moins fort, sinon l'objet est éblouissant
			light.Color = Color3.fromRGB(255, 240, 220)
			light.Shadows = false
			light.Parent = lamp
			lamp.Parent = workspace
			-- Décor entre la caméra et l'objet (plante, chaise…) : translucide le temps
			-- de la tâche. Rayons vers le centre et les coins de l'objet ; recalculé
			-- quand le cadrage change (ctx.reframe).
			local faded: { [BasePart]: number } = {}
			local function clearView(eyeAt: Vector3)
				for part, value in faded do
					if part.Parent then part.LocalTransparencyModifier = value end
				end
				table.clear(faded)
				local params = RaycastParams.new()
				params.FilterType = Enum.RaycastFilterType.Exclude
				local ignore: { Instance } = { model, lamp }
				if player.Character then table.insert(ignore, player.Character) end
				params.FilterDescendantsInstances = ignore
				local cf, size = model:GetBoundingBox()
				for _, corner in { Vector3.zero, Vector3.new(0.4, 0.4, 0), Vector3.new(-0.4, 0.4, 0), Vector3.new(0.4, -0.4, 0),
					Vector3.new(-0.4, -0.4, 0), Vector3.new(0, 0.45, 0.4), Vector3.new(0, -0.45, -0.4) } do
					local goal = cf:PointToWorldSpace(size * corner)
					local origin = eyeAt
					for _ = 1, 4 do
						local result = workspace:Raycast(origin, goal - origin, params)
						if not result then break end
						local hit = result.Instance
						-- pas le sol ni le support de l'objet (touchés tout près du but),
						-- ni les grandes pièces (murs, sols, plafonds)
						local nearGoal = (result.Position - goal).Magnitude < 1.2
						local huge = hit:IsA("BasePart") and (hit.Size.X > 30 or hit.Size.Y > 30 or hit.Size.Z > 30)
						if hit:IsA("BasePart") and not nearGoal and not huge and faded[hit] == nil and hit.Transparency < 0.9 then
							faded[hit] = hit.LocalTransparencyModifier
							hit.LocalTransparencyModifier = 0.8
						end
						origin = result.Position + (goal - origin).Unit * 0.05
					end
				end
			end
			newState.clearView = clearView
			clearView(target.Position)
			-- le chemin du guide (points et anneau jaune pulsant) gêne la vue rapprochée :
			-- masqué localement pendant la tâche
			local guideHidden: { [BasePart]: boolean } = {}
			local function hideGuide()
				local path = workspace:FindFirstChild("GuidePath")
				if not path then return end
				for _, part in path:GetDescendants() do
					if part:IsA("BasePart") then
						guideHidden[part] = true
						part.LocalTransparencyModifier = 1
					end
				end
			end
			task.spawn(function()
				while active == newState do
					hideGuide()
					task.wait(0.2)
				end
				for part in guideHidden do
					if part.Parent then part.LocalTransparencyModifier = 0 end
				end
				lamp:Destroy()
				for part, value in faded do
					if part.Parent then part.LocalTransparencyModifier = value end
				end
			end)
			view.cf, view.fov = target, focusFov
			camera.CameraType = Enum.CameraType.Scriptable
			TweenService:Create(camera, CAMERA_TWEEN, { CFrame = target, FieldOfView = focusFov }):Play()
			-- Une téléportation ou le script de caméra par défaut peuvent reprendre la main :
			-- après la transition, le cadrage est maintenu tant que le focus est actif.
			task.delay(CAMERA_TWEEN.Time, function()
				local dt = 0
				while active == newState do
					if camera.CameraType ~= Enum.CameraType.Scriptable then
						camera.CameraType = Enum.CameraType.Scriptable
					end
					local blend = math.min(1, dt * 8)
					local shake = CFrame.identity
					if os.clock() < shakeUntil then
						local s = math.rad(shakeStrength)
						shake = CFrame.Angles((math.random() - 0.5) * s, (math.random() - 0.5) * s, (math.random() - 0.5) * s)
					end
					camera.CFrame = camera.CFrame:Lerp(view.cf, blend) * shake
					camera.FieldOfView += (view.fov - camera.FieldOfView) * blend
					dt = RunService.RenderStepped:Wait()
				end
			end)
			Assets.play("focusIn", nil, 0.3)
			-- l'objet de la tâche s'illumine brièvement à l'arrivée de la caméra
			task.delay(CAMERA_TWEEN.Time * 0.6, function()
				if active == newState then
					glow(model, GLOW_OPEN, 0.9, 0.75)
				end
			end)
		end
		newState.view = view

		taskBar.card.Position = UDim2.new(0.5, 0, 1, if payload.compact then -10 else -56)
		taskBar.set(definition.name, Assets.image(Assets.Icons[definition.icon] or ""), definition.description)
		taskBar.compact(panelMode)
		taskBar.clock(newState.baseElapsed, newState.par)
		taskBar.mistakes(newState.mistakes)
		gui.Enabled = true
		ContextActionService:BindActionAtPriority(EXIT_ACTION, function(_, inputState)
			if inputState == Enum.UserInputState.Begin then
				cancel()
			end
			return Enum.ContextActionResult.Sink
		end, false, Enum.ContextActionPriority.High.Value, Enum.KeyCode.Q, Enum.KeyCode.ButtonB)

		local context: Context = {
			model = model,
			payload = payload,
			camera = camera,
			gui = gui,
			hint = taskBar.hint,
			progress = taskBar.progress,
			submit = function(result)
				if active == newState then
					action:FireServer(key, result)
				end
			end,
			input = function(value)
				if active == newState and not newState.confirmed then
					local inputs = newState.inputs
					inputs[math.min(#inputs + 1, 16)] = value
				end
			end,
			sample = function(value)
				if active == newState and not newState.confirmed then
					newState.sample = value
				end
			end,
			sound = function(role, volume, pitch, length)
				return Assets.play(role, nil, volume or 0.5, pitch, length)
			end,
			close = function()
				if active == newState then
					cancel()
				end
			end,
			-- recadre la caméra (glissement doux) ; mode 3D uniquement
			reframe = function(cf: CFrame, fov: number?)
				if active == newState and not panelMode then
					view.cf = cf
					view.fov = fov or view.fov
					if newState.clearView then
						newState.clearView(cf.Position)
					end
				end
			end,
		}
		task.delay(if panelMode then 0 else CAMERA_TWEEN.Time, function()
			if active == newState then
				local ok, result = pcall(function()
					return (loaded :: any).start(context)
				end)
				if ok then
					newState.minigame = result
				else
					warn("[Focus] Minigame failed to start:", gesture, result)
					cancel()
				end
			end
		end)
	end)

	player.CharacterAdded:Connect(function()
		if active then
			cancel()
		end
	end)
end

return Module
