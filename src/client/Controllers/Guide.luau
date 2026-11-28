--!strict
-- Chemin en pointillés vers la prochaine étape d'une tâche (TaskGuide).
-- Le chemin contourne les murs (PathfindingService) ; les points pulsent vers la
-- cible ; un repère (flèche, nom, distance) flotte au-dessus de l'objet visé.
-- Une fiche en haut à droite rappelle la tâche et l'étape en cours ; sa croix
-- abandonne le guidage (TaskGuideCancel), la tâche reste à faire dans le monde.
-- Pendant le guidage, l'attribut local « Guiding » masque les autres repères
-- de tâche (Controllers/Markers).

local PathfindingService = game:GetService("PathfindingService")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local TweenService = game:GetService("TweenService")

local Assets = require(ReplicatedStorage.Shared.Assets)
local Remotes = require(ReplicatedStorage.Shared.Remotes)
local TaskCatalog = require(ReplicatedStorage.Shared.TaskCatalog)
local TaskPanel = require(script.Parent.Parent:WaitForChild("UI"):WaitForChild("TaskPanel")) :: any

local player = Players.LocalPlayer

local SPACING = 1.35
local MAX_DOTS = 160
local YELLOW = Color3.fromRGB(255, 214, 72)
local DARK = Color3.fromRGB(20, 18, 16)

local CARD_WIDTH = 330

local Module = {}

type Card = { show: (taskId: string?, label: string, step: string?) -> (), hide: () -> () }

-- Fiche de la tâche guidée, en haut à droite (style des panneaux Among Us).
local function buildCard(onClose: () -> ()): Card
	local gui = Instance.new("ScreenGui")
	gui.Name = "GuideCard"
	gui.ResetOnSpawn = false
	gui.IgnoreGuiInset = false
	gui.DisplayOrder = 6
	gui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
	gui.Enabled = false
	gui.Parent = player:WaitForChild("PlayerGui")

	-- `slot` reste fixe ; `card` glisse depuis la droite à l'ouverture.
	local slot = Instance.new("Frame")
	slot.Name = "Slot"
	slot.BackgroundTransparency = 1
	slot.AnchorPoint = Vector2.new(1, 0)
	local function position()
		local y = player:GetAttribute("OfficeGuideTop")
		slot.Position = UDim2.new(1, -14, 0, if typeof(y) == "number" then y else 58)
	end
	player:GetAttributeChangedSignal("OfficeGuideTop"):Connect(position)
	position()
	slot.Size = UDim2.new(1, -28, 0, 0)
	local maxWidth = Instance.new("UISizeConstraint")
	maxWidth.MaxSize = Vector2.new(CARD_WIDTH, math.huge)
	maxWidth.Parent = slot
	slot.AutomaticSize = Enum.AutomaticSize.Y
	slot.Parent = gui

	local card = Instance.new("Frame")
	card.Name = "Card"
	card.BackgroundColor3 = Color3.fromRGB(46, 50, 58)
	card.Size = UDim2.new(1, 0, 0, 0)
	card.AutomaticSize = Enum.AutomaticSize.Y
	card.Parent = slot
	local corner = Instance.new("UICorner")
	corner.CornerRadius = UDim.new(0, 14)
	corner.Parent = card
	TaskPanel.stroke(card, 4)
	TaskPanel.gradient(card, Color3.fromRGB(70, 76, 86), Color3.fromRGB(38, 41, 48))
	local padding = Instance.new("UIPadding")
	padding.PaddingTop = UDim.new(0, 12)
	padding.PaddingBottom = UDim.new(0, 14)
	padding.PaddingLeft = UDim.new(0, 12)
	padding.PaddingRight = UDim.new(0, 12)
	padding.Parent = card
	local list = Instance.new("UIListLayout")
	list.SortOrder = Enum.SortOrder.LayoutOrder
	list.Padding = UDim.new(0, 8)
	list.Parent = card

	-- en-tête : icône + nom de la tâche (place laissée à la croix)
	local header = Instance.new("Frame")
	header.Name = "Header"
	header.BackgroundTransparency = 1
	header.Size = UDim2.new(1, 0, 0, 46)
	header.LayoutOrder = 1
	header.Parent = card
	local badge = TaskPanel.box(
		header,
		{ pos = Vector2.new(23, 23), size = Vector2.new(46, 46), color = YELLOW, stroke = 3, radius = 12, z = 2 }
	)
	local icon = Instance.new("ImageLabel")
	icon.BackgroundTransparency = 1
	icon.AnchorPoint = Vector2.new(0.5, 0.5)
	icon.Position = UDim2.fromScale(0.5, 0.5)
	icon.Size = UDim2.fromOffset(32, 32)
	icon.ImageColor3 = DARK
	icon.ZIndex = 3
	icon.Parent = badge
	local kicker = Instance.new("TextLabel")
	kicker.BackgroundTransparency = 1
	kicker.Position = UDim2.fromOffset(58, 0)
	kicker.Size = UDim2.new(1, -100, 0, 18)
	kicker.FontFace = TaskPanel.FONT
	kicker.Text = "CURRENT TASK"
	kicker.TextSize = 14
	kicker.TextColor3 = YELLOW
	kicker.TextXAlignment = Enum.TextXAlignment.Left
	kicker.Parent = header
	local title = kicker:Clone()
	title.Name = "Title"
	title.Position = UDim2.fromOffset(58, 17)
	title.Size = UDim2.new(1, -100, 0, 28)
	title.TextSize = 23
	title.TextColor3 = Color3.new(1, 1, 1)
	title.TextStrokeColor3 = DARK
	title.TextStrokeTransparency = 0
	title.TextTruncate = Enum.TextTruncate.AtEnd
	title.Parent = header

	-- étape : bandeau sombre façon écran, pastille jaune + consigne
	local stepBox = Instance.new("Frame")
	stepBox.Name = "Step"
	stepBox.BackgroundColor3 = Color3.fromRGB(22, 24, 28)
	stepBox.Size = UDim2.new(1, 0, 0, 0)
	stepBox.AutomaticSize = Enum.AutomaticSize.Y
	stepBox.LayoutOrder = 2
	stepBox.Parent = card
	local stepCorner = Instance.new("UICorner")
	stepCorner.CornerRadius = UDim.new(0, 10)
	stepCorner.Parent = stepBox
	TaskPanel.stroke(stepBox, 2, Color3.fromRGB(90, 96, 108))
	local stepPadding = Instance.new("UIPadding")
	stepPadding.PaddingTop = UDim.new(0, 8)
	stepPadding.PaddingBottom = UDim.new(0, 8)
	stepPadding.PaddingLeft = UDim.new(0, 34)
	stepPadding.PaddingRight = UDim.new(0, 10)
	stepPadding.Parent = stepBox
	local dot = TaskPanel.circle(stepBox, Vector2.new(-17, 12), 14, YELLOW, 2, 2)
	local stepText = Instance.new("TextLabel")
	stepText.Name = "Text"
	stepText.BackgroundTransparency = 1
	stepText.Size = UDim2.new(1, 0, 0, 0)
	stepText.AutomaticSize = Enum.AutomaticSize.Y
	stepText.FontFace = TaskPanel.FONT
	stepText.TextSize = 18
	stepText.TextColor3 = Color3.fromRGB(240, 236, 226)
	stepText.TextWrapped = true
	stepText.TextXAlignment = Enum.TextXAlignment.Left
	stepText.Parent = stepBox

	-- croix rouge ronde en haut à droite
	local close = Instance.new("TextButton")
	close.Name = "Close"
	close.AnchorPoint = Vector2.new(0.5, 0.5)
	close.Position = UDim2.new(1, -8, 0, 8)
	close.Size = UDim2.fromOffset(40, 40)
	close.BackgroundColor3 = Color3.fromRGB(214, 52, 46)
	close.AutoButtonColor = false
	close.Text = ""
	close.ZIndex = 5
	close.Parent = slot
	local closeCorner = Instance.new("UICorner")
	closeCorner.CornerRadius = UDim.new(1, 0)
	closeCorner.Parent = close
	TaskPanel.stroke(close, 3)
	for _, angle in { 45, -45 } do
		local bar = TaskPanel.box(
			close,
			{
				pos = Vector2.new(20, 20),
				size = Vector2.new(22, 6),
				color = Color3.new(1, 1, 1),
				radius = -1,
				rotation = angle,
				z = 6,
			}
		)
		bar.Active = false
	end
	local closeScale = Instance.new("UIScale")
	closeScale.Parent = close
	close.MouseEnter:Connect(function()
		TweenService:Create(closeScale, TweenInfo.new(0.08), { Scale = 1.12 }):Play()
	end)
	close.MouseLeave:Connect(function()
		TweenService:Create(closeScale, TweenInfo.new(0.08), { Scale = 1 }):Play()
	end)

	local visible = false
	local function hide()
		if not visible then
			return
		end
		visible = false
		close.Visible = false
		local tween = TweenService:Create(
			card,
			TweenInfo.new(0.18, Enum.EasingStyle.Quad, Enum.EasingDirection.In),
			{ Position = UDim2.fromOffset(CARD_WIDTH + 40, 0) }
		)
		tween:Play()
		tween.Completed:Once(function()
			if not visible then
				gui.Enabled = false
			end
		end)
	end
	close.Activated:Connect(function()
		if not visible then
			return
		end
		Assets.play("panelClose", nil, 0.5)
		hide()
		onClose()
	end)

	local pulse = 0
	RunService.RenderStepped:Connect(function(dt)
		if visible then
			pulse += dt
			dot.BackgroundTransparency = 0.15 + (math.sin(pulse * 5) + 1) * 0.25
		end
	end)

	local function show(taskId: string?, label: string, step: string?)
		local definition = if taskId then TaskCatalog.get(taskId) else nil
		title.Text = if definition then definition.name else label
		icon.Image = if definition then Assets.image(Assets.Icons[definition.icon] or "") else ""
		stepText.Text = step or ("Rends-toi : " .. label)
		local wasVisible = visible
		visible = true
		gui.Enabled = true
		close.Visible = true
		-- ouverture : glisse depuis la droite ; nouvelle étape : petit rebond
		card.Position = if wasVisible then UDim2.fromOffset(-12, 0) else UDim2.fromOffset(CARD_WIDTH + 40, 0)
		TweenService:Create(
			card,
			TweenInfo.new(if wasVisible then 0.25 else 0.3, Enum.EasingStyle.Back),
			{ Position = UDim2.fromOffset(0, 0) }
		):Play()
	end

	return { show = show, hide = hide }
end

local function targetPosition(target: Instance | Vector3): Vector3?
	if typeof(target) == "Vector3" then
		return target
	elseif target:IsA("BasePart") then
		return target.Position
	elseif target:IsA("Model") then
		return target:GetPivot().Position
	elseif target:IsA("Attachment") then
		return target.WorldPosition
	end
	return nil
end

function Module.start()
	local folder = Instance.new("Folder")
	folder.Name = "GuidePath"
	folder.Parent = workspace

	-- Réserve de points (disques plats au sol)
	local dots: { Part } = {}
	for i = 1, MAX_DOTS do
		local dot = Instance.new("Part")
		dot.Name = "Dot"
		dot.Shape = Enum.PartType.Cylinder
		dot.Size = Vector3.new(0.06, 0.5, 0.5)
		dot.Color = YELLOW
		dot.Material = Enum.Material.Neon
		dot.Anchored = true
		dot.CanCollide = false
		dot.CanQuery = false
		dot.CanTouch = false
		dot.CastShadow = false
		dot.Transparency = 1
		dot.Parent = folder
		dots[i] = dot
	end

	-- Anneau au sol + repère flottant
	local ring = Instance.new("Part")
	ring.Name = "TargetRing"
	ring.Shape = Enum.PartType.Cylinder
	ring.Size = Vector3.new(0.08, 4, 4)
	ring.Color = YELLOW
	ring.Material = Enum.Material.Neon
	ring.Anchored = true
	ring.CanCollide = false
	ring.CanQuery = false
	ring.CanTouch = false
	ring.CastShadow = false
	ring.Transparency = 1
	ring.Parent = folder
	local anchor = Instance.new("Part")
	anchor.Name = "TargetAnchor"
	anchor.Size = Vector3.new(0.2, 0.2, 0.2)
	anchor.Transparency = 1
	anchor.Anchored = true
	anchor.CanCollide = false
	anchor.CanQuery = false
	anchor.CanTouch = false
	anchor.Parent = folder

	local billboard = Instance.new("BillboardGui")
	billboard.Name = "GuideMarker"
	billboard.Size = UDim2.fromOffset(260, 110)
	billboard.StudsOffset = Vector3.new(0, 3.2, 0)
	billboard.AlwaysOnTop = true
	billboard.LightInfluence = 0
	billboard.Enabled = false
	billboard.Adornee = anchor
	billboard.Parent = player:WaitForChild("PlayerGui")
	local label = Instance.new("TextLabel")
	label.BackgroundTransparency = 1
	label.Size = UDim2.new(1, 0, 0, 34)
	label.FontFace = Font.fromEnum(Enum.Font.FredokaOne)
	label.TextSize = 26
	label.TextColor3 = Color3.new(1, 1, 1)
	label.TextStrokeColor3 = DARK
	label.TextStrokeTransparency = 0
	label.Parent = billboard
	local distanceLabel = label:Clone()
	distanceLabel.Position = UDim2.fromOffset(0, 30)
	distanceLabel.Size = UDim2.new(1, 0, 0, 22)
	distanceLabel.TextSize = 18
	distanceLabel.TextColor3 = YELLOW
	distanceLabel.Parent = billboard
	-- flèche (deux traits) qui rebondit
	local arrow = Instance.new("Frame")
	arrow.BackgroundTransparency = 1
	arrow.AnchorPoint = Vector2.new(0.5, 0)
	arrow.Position = UDim2.new(0.5, 0, 0, 58)
	arrow.Size = UDim2.fromOffset(44, 40)
	arrow.Parent = billboard
	for _, side in { -1, 1 } do
		local bar = Instance.new("Frame")
		bar.AnchorPoint = Vector2.new(0.5, 0.5)
		bar.Position = UDim2.new(0.5, side * 9, 0.5, 0)
		bar.Size = UDim2.fromOffset(28, 10)
		bar.Rotation = side * -40
		bar.BackgroundColor3 = YELLOW
		bar.BorderSizePixel = 0
		bar.Parent = arrow
		local corner = Instance.new("UICorner")
		corner.CornerRadius = UDim.new(1, 0)
		corner.Parent = bar
		local stroke = Instance.new("UIStroke")
		stroke.Color = DARK
		stroke.Thickness = 3
		stroke.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
		stroke.Parent = bar
	end

	local target: (Instance | Vector3)? = nil
	local points: { Vector3 } = {}
	local lengths: { number } = {}
	local totalLength = 0
	local generation = 0
	local floorParams = RaycastParams.new()
	floorParams.FilterType = Enum.RaycastFilterType.Exclude
	floorParams.RespectCanCollide = true

	local path = PathfindingService:CreatePath({
		AgentRadius = 1.4,
		AgentHeight = 5,
		AgentCanJump = false,
		WaypointSpacing = 2.5,
	})

	local function floorBelow(position: Vector3): Vector3
		local character = player.Character
		floorParams.FilterDescendantsInstances = { folder, character :: Instance }
		local hit = workspace:Raycast(position + Vector3.new(0, 1, 0), Vector3.new(0, -40, 0), floorParams)
		return if hit then hit.Position else position
	end

	local function setPolyline(list: { Vector3 })
		points = list
		lengths = { 0 }
		totalLength = 0
		for i = 2, #list do
			totalLength += (list[i] - list[i - 1]).Magnitude
			lengths[i] = totalLength
		end
	end

	local function recompute(myGeneration: number)
		local character = player.Character
		local root = character and character:FindFirstChild("HumanoidRootPart") :: BasePart?
		local goalInstance = target
		local goalPosition = goalInstance and targetPosition(goalInstance)
		if not root or not goalPosition then
			return
		end
		local goal = floorBelow(goalPosition)
		local start = root.Position - Vector3.new(0, 2.9, 0)
		local ok = pcall(function()
			path:ComputeAsync(start, goal)
		end)
		if myGeneration ~= generation then
			return
		end
		if not ok or path.Status ~= Enum.PathStatus.Success then
			-- cible dans un meuble : on vise un point dégagé un peu avant
			local toward = (start - goal) * Vector3.new(1, 0, 1)
			local retry = goal + (if toward.Magnitude > 0.1 then toward.Unit * 3 else Vector3.zero)
			ok = pcall(function()
				path:ComputeAsync(start, retry)
			end)
			if myGeneration ~= generation then
				return
			end
		end
		local list: { Vector3 } = {}
		if ok and path.Status == Enum.PathStatus.Success then
			for _, waypoint in path:GetWaypoints() do
				table.insert(list, waypoint.Position)
			end
			if (list[#list] - goal).Magnitude > 0.5 then
				table.insert(list, goal)
			end
		else
			list = { start, goal }
		end
		setPolyline(list)
	end

	local card: Card
	local function setTarget(newTarget: (Instance | Vector3)?, text: string?, taskId: string?, step: string?)
		generation += 1
		target = newTarget
		setPolyline({})
		player:SetAttribute("Guiding", newTarget ~= nil)
		if newTarget then
			card.show(taskId, text or "", step)
			label.Text = text or ""
			billboard.Enabled = true
			Assets.play("snap", nil, 0.35, 1.3)
			local myGeneration = generation
			task.spawn(function()
				while generation == myGeneration and target do
					recompute(myGeneration)
					task.wait(0.45)
				end
			end)
		else
			card.hide()
			billboard.Enabled = false
			ring.Transparency = 1
			for _, dot in dots do
				dot.Transparency = 1
			end
		end
	end

	-- abandon : on efface tout de suite côté client, le serveur annule l'étape
	card = buildCard(function()
		setTarget(nil)
		Remotes.event("TaskGuideCancel"):FireServer()
	end)

	local lastTaskId: string?, lastStep: string? = nil, nil
	Remotes.event("TaskGuide").OnClientEvent
		:Connect(function(newTarget: unknown, text: unknown, taskId: unknown, step: unknown, position: unknown)
			local nextTarget = if typeof(position) == "Vector3"
				then position
				elseif typeof(newTarget) == "Instance" then newTarget
				else nil
			if nextTarget then
				lastTaskId = if typeof(taskId) == "string" then taskId else nil
				lastStep = if typeof(step) == "string" then step else nil
				setTarget(nextTarget, if typeof(text) == "string" then text else nil, lastTaskId, lastStep)
			else
				setTarget(nil)
			end
		end)

	local clock = 0
	RunService.RenderStepped:Connect(function(dt)
		clock += dt
		local current = target
		if not current then
			return
		end
		if typeof(current) == "Instance" and not current.Parent then
			setTarget(nil)
			return
		end
		local goalPosition = targetPosition(current)
		local character = player.Character
		local root = character and character:FindFirstChild("HumanoidRootPart") :: BasePart?
		if not goalPosition or not root then
			return
		end
		local floor = floorBelow(goalPosition)
		anchor.Position = goalPosition
		billboard.StudsOffset = Vector3.new(0, 3 + math.abs(math.sin(clock * 4)) * 0.6, 0)
		local distance = (Vector3.new(root.Position.X, 0, root.Position.Z) - Vector3.new(
			goalPosition.X,
			0,
			goalPosition.Z
		)).Magnitude
		distanceLabel.Text = string.format("%d m", math.floor(distance + 0.5))
		ring.CFrame = CFrame.new(floor + Vector3.new(0, 0.06, 0)) * CFrame.Angles(0, 0, math.rad(90))
		local pulse = 3.2 + math.sin(clock * 3) * 0.5
		ring.Size = Vector3.new(0.05, pulse, pulse)
		ring.Transparency = 0.55 + math.sin(clock * 3) * 0.15
		-- points répartis le long du chemin, vague qui avance vers la cible
		local near = distance < 4.5
		local count = 0
		if not near and #points >= 2 then
			local segment = 2
			local along = SPACING * 0.5
			while along < totalLength - 1.2 and count < MAX_DOTS do
				while segment < #points and lengths[segment] < along do
					segment += 1
				end
				local a, b = points[segment - 1], points[segment]
				local span = lengths[segment] - lengths[segment - 1]
				local t = if span > 0 then (along - lengths[segment - 1]) / span else 0
				local position = a:Lerp(b, t)
				count += 1
				local dot = dots[count]
				local fromPlayer = (Vector3.new(position.X, 0, position.Z) - Vector3.new(
					root.Position.X,
					0,
					root.Position.Z
				)).Magnitude
				local wave = (math.sin((along - clock * 7) * 0.9) + 1) / 2
				dot.CFrame = CFrame.new(position + Vector3.new(0, 0.08, 0)) * CFrame.Angles(0, 0, math.rad(90))
				local size = 0.38 + wave * 0.2
				dot.Size = Vector3.new(0.05, size, size)
				dot.Transparency = if fromPlayer < 1.6 then 1 else 0.05 + (1 - wave) * 0.45
				along += SPACING
			end
		end
		for i = count + 1, MAX_DOTS do
			if dots[i].Transparency < 1 then
				dots[i].Transparency = 1
			end
		end
	end)

	player.CharacterAdded:Connect(function()
		if target then
			setTarget(target, label.Text, lastTaskId, lastStep)
		end
	end)
end

return Module
