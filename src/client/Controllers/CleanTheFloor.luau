--!strict
-- Facilities : Clean the Floor côté client (vue rapprochée, frottement, balai visible).
local Module = {}

function Module.start()
	local ContextActionService = game:GetService("ContextActionService")
	local Players = game:GetService("Players")
	local ReplicatedStorage = game:GetService("ReplicatedStorage")
	local Remotes = require(ReplicatedStorage.Shared.Remotes)
	local RunService = game:GetService("RunService")
	local TweenService = game:GetService("TweenService")
	local UserInputService = game:GetService("UserInputService")

	local player = Players.LocalPlayer
	local event = Remotes.event("CleanFloorStroke")

	local SAMPLE_INTERVAL = 0.085
	local ZOOM = TweenInfo.new(0.38, Enum.EasingStyle.Quad, Enum.EasingDirection.Out)
	local params = RaycastParams.new()
	params.FilterType = Enum.RaycastFilterType.Exclude

	type CleaningView = {
		stain: Model,
		target: BasePart,
		camera: Camera,
		originalType: Enum.CameraType,
		originalCFrame: CFrame,
		originalFov: number,
		prompt: ProximityPrompt?,
		tween: Tween,
		ready: boolean,
		avatar: Model,
		hidden: { [BasePart]: number },
		hiddenTitles: { [BillboardGui]: boolean },
		brush: Model,
		brushHead: BasePart,
		bristles: BasePart,
		handle: BasePart,
		brushPoint: Vector3,
		brushDirection: Vector3,
	}
	local view: CleaningView? = nil
	local returning: Tween? = nil
	local touch: InputObject? = nil
	local mouseHeld = false
	local mousePosition = Vector2.zero
	local lastSent = -math.huge
	local lastPoint: Vector3? = nil

	local gui = Instance.new("ScreenGui")
	gui.Name = "CleaningInstructions"
	gui.Enabled = false
	gui.ResetOnSpawn = false
	gui.Parent = player:WaitForChild("PlayerGui")
	gui.DisplayOrder = 9
	local Assets = require(ReplicatedStorage.Shared.Assets)
	local TaskCatalog = require(ReplicatedStorage.Shared.TaskCatalog)
	local TaskBar = require(script.Parent.Parent:WaitForChild("UI"):WaitForChild("TaskBar")) :: any
	local taskBar = TaskBar.build(gui)
	local close: TextButton = taskBar.quit
	local definition = TaskCatalog.get("facilities.clean_floor")
	local HINT = if UserInputService.TouchEnabled
		then "Glisse le doigt sur la tache pour la frotter."
		else "Maintiens le clic et frotte la tache avec le balai."
	local progressConnection: RBXScriptConnection? = nil

	local function hideAvatar(current: CleaningView)
		for _, item in current.avatar:GetDescendants() do
			if item:IsA("BasePart") then
				if current.hidden[item] == nil then
					current.hidden[item] = item.LocalTransparencyModifier
				end
				item.LocalTransparencyModifier = 1
			elseif item:IsA("BillboardGui") and item.Name == "CareerTitle" then
				if current.hiddenTitles[item] == nil then
					current.hiddenTitles[item] = item.Enabled
				end
				item.Enabled = false
			end
		end
	end

	local function restoreAvatar(current: CleaningView)
		for part, transparency in current.hidden do
			part.LocalTransparencyModifier = transparency
		end
		for title, enabled in current.hiddenTitles do
			title.Enabled = enabled
		end
	end

	local function brushPart(model: Model, tool: Tool, name: string): BasePart
		local original = tool:FindFirstChild(name) :: BasePart
		local part = Instance.new("Part")
		part.Name = name
		part.Size = original.Size
		part.Color = original.Color
		part.Material = original.Material
		part.Anchored = true
		part.CanCollide = false
		part.CanQuery = false
		part.CanTouch = false
		part.CastShadow = false
		part.Parent = model
		return part
	end

	local function poseBrush(current: CleaningView)
		local point = current.brushPoint
		local direction = current.brushDirection
		local bristlesHeight = current.bristles.Size.Y
		local headHeight = current.brushHead.Size.Y
		local bristlesCenter = point + Vector3.new(0, bristlesHeight / 2 + 0.025, 0)
		local headCenter = point + Vector3.new(0, bristlesHeight + headHeight / 2 + 0.025, 0)
		current.bristles.CFrame = CFrame.lookAt(bristlesCenter, bristlesCenter + direction)
		current.brushHead.CFrame = CFrame.lookAt(headCenter, headCenter + direction)

		local base = headCenter + Vector3.new(0, headHeight / 2, 0)
		local tilt = (Vector3.yAxis * 0.48 - direction * 0.87).Unit
		local center = base + tilt * (current.handle.Size.Y / 2)
		current.handle.CFrame = CFrame.lookAt(center, center + tilt) * CFrame.Angles(math.pi / 2, 0, 0)
	end

	local function finish(restoreInstantly: boolean?)
		local current = view
		if not current then
			return
		end
		view = nil
		current.tween:Cancel()
		current.brush:Destroy()
		if progressConnection then
			progressConnection:Disconnect()
			progressConnection = nil
		end
		if current.stain.Parent == nil and not restoreInstantly then
			-- La tache a disparu : nettoyage validé par le serveur.
			taskBar.done()
			task.delay(0.9, function()
				if view == nil then
					gui.Enabled = false
				end
			end)
		else
			gui.Enabled = false
		end
		touch = nil
		mouseHeld = false
		lastPoint = nil
		if current.prompt and current.prompt.Parent then
			current.prompt.Enabled = true
		end
		event:FireServer()
		local camera = current.camera
		if workspace.CurrentCamera ~= camera or restoreInstantly then
			restoreAvatar(current)
			camera.FieldOfView = current.originalFov
			camera.CameraType = current.originalType
			return
		end
		local transition = TweenService:Create(camera, ZOOM, {
			CFrame = current.originalCFrame,
			FieldOfView = current.originalFov,
		})
		returning = transition
		transition.Completed:Once(function()
			if returning == transition then
				restoreAvatar(current)
				camera.CameraType = current.originalType
				returning = nil
			end
		end)
		transition:Play()
	end

	close.Activated:Connect(function()
		finish()
	end)
	player.CharacterRemoving:Connect(function()
		finish(true)
	end)

	event.OnClientEvent:Connect(function(stain: Model)
		local camera = workspace.CurrentCamera
		local character = player.Character
		local root = character and character:FindFirstChild("HumanoidRootPart")
		local target = stain:FindFirstChild("ScrubTarget")
		local tool = character and character:FindFirstChild("Broom")
		if view or returning or not camera or not character or not root or not root:IsA("BasePart")
			or not target or not target:IsA("BasePart") or not tool or not tool:IsA("Tool") then
			return
		end
		local focus = target.Position
		local away = Vector3.new(root.Position.X - focus.X, 0, root.Position.Z - focus.Z)
		away = if away.Magnitude > 0.2 then away.Unit else Vector3.zAxis
		local eye = focus + Vector3.new(0, 8.2, 0) + away * 3.6
		params.FilterDescendantsInstances = { character, stain }
		local obstruction = workspace:Raycast(focus, eye - focus, params)
		if obstruction then
			eye = obstruction.Position - (eye - focus).Unit * 0.25
		end
		local prompt = target:FindFirstChildWhichIsA("ProximityPrompt", true)
		local tween = TweenService:Create(camera, ZOOM, {
			CFrame = CFrame.lookAt(eye, focus),
			FieldOfView = 47,
		})
		local brush = Instance.new("Model")
		brush.Name = "LocalScrubBroom"
		local brushHead = brushPart(brush, tool, "BroomHead")
		local bristles = brushPart(brush, tool, "Bristles")
		local handle = brushPart(brush, tool, "Handle")
		local nextView: CleaningView = {
			stain = stain, target = target, camera = camera, originalType = camera.CameraType,
			originalCFrame = camera.CFrame, originalFov = camera.FieldOfView, prompt = prompt,
			tween = tween, ready = false, avatar = character, hidden = {}, hiddenTitles = {},
			brush = brush, brushHead = brushHead, bristles = bristles, handle = handle,
			brushPoint = focus + away * 1.85 - Vector3.new(0, 0.14, 0), brushDirection = -away,
		}
		view = nextView
		hideAvatar(nextView)
		poseBrush(nextView)
		brush.Parent = camera
		if prompt then
			prompt.Enabled = false
		end
		camera.CameraType = Enum.CameraType.Scriptable
		taskBar.set(
			if definition then definition.name else "Clean the Floor",
			Assets.image(Assets.Icons[if definition then definition.icon else "clean"] or ""),
			HINT
		)
		local function updateProgress()
			local value = stain:GetAttribute("ScrubProgress")
			taskBar.progress(if typeof(value) == "number" then value else 0)
		end
		updateProgress()
		progressConnection = stain:GetAttributeChangedSignal("ScrubProgress"):Connect(updateProgress)
		gui.Enabled = true
		tween.Completed:Once(function(state)
			if view == nextView and state == Enum.PlaybackState.Completed then
				nextView.ready = true
			end
		end)
		tween:Play()
	end)

	local function sample(position: Vector2)
		local current = view
		local character = player.Character
		if not current or not current.ready or not character then
			return
		end
		params.FilterDescendantsInstances = { character }
		local ray = current.camera:ViewportPointToRay(position.X, position.Y)
		local hit = workspace:Raycast(ray.Origin, ray.Direction * 50, params)
		if not hit or hit.Instance ~= current.target then
			return
		end
		current.brushPoint = Vector3.new(hit.Position.X, current.target.Position.Y - 0.14, hit.Position.Z)
		poseBrush(current)
		local now = os.clock()
		if now - lastSent < SAMPLE_INTERVAL or (lastPoint and (hit.Position - lastPoint).Magnitude < 0.09) then
			return
		end
		lastPoint = hit.Position
		lastSent = now
		event:FireServer(current.stain, hit.Position)
	end

	UserInputService.InputBegan:Connect(function(input, processed)
		if processed or not view then
			return
		end
		if input.KeyCode == Enum.KeyCode.Q then
			finish()
		elseif input.UserInputType == Enum.UserInputType.MouseButton1 then
			mouseHeld = true
			mousePosition = Vector2.new(input.Position.X, input.Position.Y)
			lastPoint = nil
		end
	end)
	UserInputService.InputChanged:Connect(function(input)
		if input.UserInputType == Enum.UserInputType.MouseMovement then
			mousePosition = Vector2.new(input.Position.X, input.Position.Y)
		end
	end)
	UserInputService.InputEnded:Connect(function(input)
		if input.UserInputType == Enum.UserInputType.MouseButton1 then
			mouseHeld = false
		end
	end)

	ContextActionService:BindActionAtPriority("ScrubCoffeeStain", function(_, state, input)
		if state == Enum.UserInputState.Begin and view and not touch then
			if close.AbsolutePosition.X <= input.Position.X and close.AbsolutePosition.Y <= input.Position.Y
				and input.Position.X <= close.AbsolutePosition.X + close.AbsoluteSize.X
				and input.Position.Y <= close.AbsolutePosition.Y + close.AbsoluteSize.Y then
				return Enum.ContextActionResult.Pass
			end
			touch = input
			lastPoint = nil
		end
		if touch ~= input then
			return Enum.ContextActionResult.Pass
		end
		if state == Enum.UserInputState.End or state == Enum.UserInputState.Cancel then
			touch = nil
		end
		return Enum.ContextActionResult.Sink
	end, false, Enum.ContextActionPriority.High.Value, Enum.UserInputType.Touch)

	RunService.RenderStepped:Connect(function()
		local current = view
		if not current then
			return
		end
		local character = player.Character
		local root = character and character:FindFirstChild("HumanoidRootPart")
		if not current.stain.Parent or not character or not character:FindFirstChild("Broom")
			or not root or not root:IsA("BasePart") or (root.Position - current.target.Position).Magnitude > 8.5 then
			finish()
			return
		end
		hideAvatar(current)
		if touch then
			sample(Vector2.new(touch.Position.X, touch.Position.Y))
		elseif mouseHeld then
			sample(mousePosition)
		end
	end)
end

return Module
