--!strict
-- Mode focus des tâches : la caméra glisse jusqu'à l'objet, l'avatar disparaît,
-- le joueur manipule l'objet 3D (mini-jeu de Client/Minigames). Une carte de
-- consigne s'affiche centrée en bas de l'écran. Q ou « Quitter » pour sortir.
-- Le serveur valide le résultat (TaskAction) puis répond « done ».

local ContextActionService = game:GetService("ContextActionService")
local Players = game:GetService("Players")
local ProximityPromptService = game:GetService("ProximityPromptService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local TweenService = game:GetService("TweenService")

local Assets = require(ReplicatedStorage.Shared.Assets)
local Remotes = require(ReplicatedStorage.Shared.Remotes)
local TaskCatalog = require(ReplicatedStorage.Shared.TaskCatalog)

local player = Players.LocalPlayer
local EXIT_ACTION = "FocusExit"
local CAMERA_TWEEN = TweenInfo.new(0.45, Enum.EasingStyle.Quad, Enum.EasingDirection.Out)


export type Context = {
	model: Model,
	payload: { [string]: any },
	camera: Camera,
	gui: ScreenGui,
	hint: (text: string) -> (),
	progress: (value: number) -> (),
	submit: (result: any) -> (),
	sound: (role: string, volume: number?, pitch: number?) -> Sound?,
}
export type Minigame = { stop: () -> () }

type Active = {
	key: string,
	taskId: string,
	minigame: Minigame?,
	cameraType: Enum.CameraType,
	cameraCFrame: CFrame,
	fov: number,
	hidden: { [BasePart]: number },
	titles: { [BillboardGui]: boolean },
}

local Module = {}

function Module.start()
	local prompt = Remotes.event("TaskPrompt")
	local action = Remotes.event("TaskAction")
	local minigames = script.Parent.Parent:WaitForChild("Minigames")

	-- Carte de consigne
	local gui = Instance.new("ScreenGui")
	gui.Name = "Focus"
	gui.ResetOnSpawn = false
	gui.DisplayOrder = 9
	gui.Enabled = false
	gui.Parent = player:WaitForChild("PlayerGui")

	local TaskBar = require(script.Parent.Parent:WaitForChild("UI"):WaitForChild("TaskBar")) :: any
	local taskBar = TaskBar.build(gui)
	local quit: TextButton = taskBar.quit

	local active: Active? = nil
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

	prompt.OnClientEvent:Connect(function(kind: string, key: string, gesture: string?, taskId: string?, payload: any)
		local state = active
		if kind == "close" then
			if state and state.key == key then
				leave(state)
			end
			return
		elseif kind == "done" then
			if state and state.key == key then
				taskBar.done()
				Assets.play("success", nil, 0.5)
				leave(state, 0.9)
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
		local newState: Active = {
			key = key,
			taskId = taskId,
			minigame = nil,
			cameraType = camera.CameraType,
			cameraCFrame = camera.CFrame,
			fov = camera.FieldOfView,
			hidden = {},
			titles = {},
		}
		active = newState
		ProximityPromptService.Enabled = false
		freeze(true)
		setAvatarHidden(newState, true)

		-- Caméra face à l'objet, à la distance définie par l'attribut FocusDistance.
		local pivot = model:GetPivot()
		local distance = model:GetAttribute("FocusDistance")
		local eye = pivot.Position + pivot.LookVector * (if typeof(distance) == "number" then distance else 7)
		local target = CFrame.lookAt(eye, pivot.Position)
		camera.CameraType = Enum.CameraType.Scriptable
		TweenService:Create(camera, CAMERA_TWEEN, { CFrame = target, FieldOfView = 50 }):Play()
		-- Une téléportation ou le script de caméra par défaut peuvent reprendre la main :
		-- après la transition, le cadrage est maintenu tant que le focus est actif.
		task.delay(CAMERA_TWEEN.Time, function()
			while active == newState do
				if camera.CameraType ~= Enum.CameraType.Scriptable then
					camera.CameraType = Enum.CameraType.Scriptable
				end
				camera.CFrame = target
				camera.FieldOfView = 50
				RunService.RenderStepped:Wait()
			end
		end)
		Assets.play("focusIn", nil, 0.3)

		taskBar.set(definition.name, Assets.image(Assets.Icons[definition.icon] or ""), definition.description)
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
			sound = function(role, volume, pitch)
				return Assets.play(role, nil, volume or 0.5, pitch)
			end,
		}
		task.delay(CAMERA_TWEEN.Time, function()
			if active == newState then
				local ok, result = pcall(function()
					return (require(module) :: any).start(context)
				end)
				if ok then
					newState.minigame = result
				else
					warn("[Focus] mini-jeu", gesture, result)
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
