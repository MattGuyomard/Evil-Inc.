--!strict
-- Retours du bureau :
-- * bandeau de carrière et portefeuille (HUD) ;
-- * toasts du serveur (remote Notify) dans le fil commun, avec symbole d'état ;
-- * écran de promotion à chaque montée de rang : nouveau rang et titre, tâches
--   qui s'ouvrent, et proposition d'affectation quand un département se débloque
--   (remote PromotionOffer). Le changement d'affectation reste validé par le serveur.

local GuiService = game:GetService("GuiService")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local UserInputService = game:GetService("UserInputService")
local Workspace = game:GetService("Workspace")

local Assets = require(ReplicatedStorage.Shared.Assets)
local GameConfig = require(ReplicatedStorage.Shared.GameConfig)
local Ranks = require(ReplicatedStorage.Shared.Ranks)
local Remotes = require(ReplicatedStorage.Shared.Remotes)
local TaskCatalog = require(ReplicatedStorage.Shared.TaskCatalog)
local UI = script.Parent.Parent.UI
local CareerHud = require(UI.CareerHud)
local Confetti = require(UI.Confetti)
local CopperKit = require(UI.CopperKit)
local Feed = require(UI.Feed)
local Kit = require(UI.Kit)
local Motion = require(UI.Motion)
local Theme = require(UI.Theme)
local WalletHud = require(UI.WalletHud)

local player = Players.LocalPlayer
local C = Theme.Colors
local F = Theme.Fonts
local TOAST_WIDTH = 430

local Module = {}

local function corner(parent: Instance, radius: number)
	local c = Instance.new("UICorner")
	c.CornerRadius = UDim.new(0, radius)
	c.Parent = parent
end

local function stroke(parent: Instance, color: Color3, thickness: number): UIStroke
	local s = Instance.new("UIStroke")
	s.Color = color
	s.Thickness = thickness
	s.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
	s.Parent = parent
	return s
end

local function text(parent: Instance, value: string, font: Font, size: number, color: Color3, props: { [string]: any }?): TextLabel
	local t = Instance.new("TextLabel")
	t.BackgroundTransparency = 1
	t.FontFace = font
	t.TextSize = size
	t.TextColor3 = color
	t.Text = value
	t.TextXAlignment = Enum.TextXAlignment.Left
	if props then
		for key, v in props do
			(t :: any)[key] = v
		end
	end
	t.Parent = parent
	return t
end

----------------------------------------------------------------------
-- Toasts
----------------------------------------------------------------------

local function toast(kind: string, message: string)
	local status = Theme.status(kind)
	local long = #message > 46
	local height = if long then 62 else 44
	local card = Instance.new("CanvasGroup")
	card.Name = "Toast"
	card.BackgroundTransparency = 1
	card.BorderSizePixel = 0
	corner(card, 10)
	-- A UIGradient parented to a CanvasGroup tints the whole group, text included,
	-- so the gradient lives on a background frame beneath the content.
	local cardFill = Instance.new("Frame")
	cardFill.Name = "Fill"
	cardFill.BackgroundColor3 = Color3.new(1, 1, 1)
	cardFill.BorderSizePixel = 0
	cardFill.Size = UDim2.fromScale(1, 1)
	cardFill.ZIndex = 0
	cardFill.Parent = card
	local cardFillCorner = Instance.new("UICorner")
	cardFillCorner.CornerRadius = UDim.new(0, 10)
	cardFillCorner.Parent = cardFill
	local gradient = Instance.new("UIGradient")
	gradient.Rotation = 90
	gradient.Color = ColorSequence.new(C.wood, C.woodDark)
	gradient.Parent = cardFill
	stroke(card, C.copperDark, 1.5)
	-- bandeau d'état à gauche + pastille à symbole (la couleur n'est jamais seule)
	local accent = Instance.new("Frame")
	accent.BorderSizePixel = 0
	accent.BackgroundColor3 = status.color
	accent.Size = UDim2.new(0, 5, 1, 0)
	accent.Parent = card
	local badge = Instance.new("Frame")
	badge.AnchorPoint = Vector2.new(0, 0.5)
	badge.Position = UDim2.new(0, 14, 0.5, 0)
	badge.Size = UDim2.fromOffset(30, 30)
	badge.BackgroundColor3 = status.color:Lerp(Color3.new(0, 0, 0), 0.6)
	badge.Parent = card
	corner(badge, 15)
	stroke(badge, status.color, 1.5)
	text(badge, status.glyph, F.label, 16, C.cream, {
		Size = UDim2.fromScale(1, 1),
		TextXAlignment = Enum.TextXAlignment.Center,
	})
	text(card, message, F.label, 18, if kind == "denied" then Color3.fromRGB(255, 214, 200) else C.cream, {
		Position = UDim2.fromOffset(54, 0),
		Size = UDim2.new(1, -66, 1, 0),
		TextWrapped = true,
		TextTruncate = Enum.TextTruncate.AtEnd,
	})
	local dismiss = Feed.add(card, Vector2.new(TOAST_WIDTH, height), "toast")
	task.delay(if kind == "denied" then 4 else Theme.Motion.toastHold, dismiss)
end

----------------------------------------------------------------------
-- Écran de promotion
----------------------------------------------------------------------

local function displayedTitle(rank: number): string
	local dept = player:GetAttribute(GameConfig.Attributes.department)
	local assigned = if typeof(dept) == "string" then Ranks.department(dept) else nil
	local shown = Ranks.get(if assigned and rank >= assigned.firstRank then math.min(rank, assigned.lastRank) else rank)
	return shown.title
end

-- Tâches qui s'ouvrent entre deux rangs (exclus, inclus), au plus `limit`.
local function unlockedTasks(fromRank: number, toRank: number, limit: number): ({ string }, number)
	local names, total = {}, 0
	for _, definition in TaskCatalog.all() do
		if definition.minRank > fromRank and definition.minRank <= toRank then
			total += 1
			if #names < limit then
				table.insert(names, definition.name)
			end
		end
	end
	return names, total
end

local function nextTaskRank(rank: number): number?
	local best: number? = nil
	for _, definition in TaskCatalog.all() do
		if definition.minRank > rank and (best == nil or definition.minRank < best) then
			best = definition.minRank
		end
	end
	return best
end

local SIZE = Vector2.new(620, 430)

local function buildPromotion()
	local changeDepartment = Remotes.func("ChangeDepartment")
	local gui = Instance.new("ScreenGui")
	gui.Name = "Promotion"
	gui.ResetOnSpawn = false
	gui.IgnoreGuiInset = true
	gui.DisplayOrder = Theme.Layers.promotion
	gui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
	gui.Enabled = false
	gui.Parent = player:WaitForChild("PlayerGui")

	local scrim = Instance.new("TextButton")
	scrim.Name = "Scrim"
	scrim.Text = ""
	scrim.AutoButtonColor = false
	scrim.Selectable = false
	scrim.BorderSizePixel = 0
	scrim.BackgroundColor3 = C.scrim
	scrim.BackgroundTransparency = 1
	scrim.Size = UDim2.fromScale(1, 1)
	scrim.Parent = gui

	local root = Instance.new("Frame")
	root.Name = "Card"
	root.AnchorPoint = Vector2.new(0.5, 0.5)
	root.Position = UDim2.fromScale(0.5, 0.5)
	root.Size = UDim2.fromOffset(SIZE.X, SIZE.Y)
	root.BackgroundTransparency = 1
	root.Active = true
	root.ZIndex = 2
	root.Parent = gui
	local fit = Instance.new("UIScale")
	fit.Parent = root
	local pop = Instance.new("UIScale")
	pop.Name = "Entrance"
	local popHolder = Instance.new("Frame")
	popHolder.Name = "Body"
	popHolder.BackgroundTransparency = 1
	popHolder.Size = UDim2.fromScale(1, 1)
	popHolder.Parent = root
	pop.Parent = popHolder

	-- rayons derrière le cadre
	local rays: { Frame } = {}
	for i = 0, 7 do
		local ray = Instance.new("Frame")
		ray.Name = "Ray"
		ray.AnchorPoint = Vector2.new(0.5, 0.5)
		ray.Position = UDim2.fromOffset(SIZE.X / 2, 120)
		ray.Size = UDim2.fromOffset(900, 34)
		ray.Rotation = i * 22.5
		ray.BackgroundColor3 = C.gold
		ray.BackgroundTransparency = 1
		ray.BorderSizePixel = 0
		ray.ZIndex = 1
		ray.Parent = popHolder
		corner(ray, 17)
		table.insert(rays, ray)
	end

	CopperKit.board(popHolder, SIZE, 18)

	-- ruban « PROMOTION! »
	local ribbon = CopperKit.octagon(popHolder, "Ribbon", Vector2.new(SIZE.X / 2 - 150, -22), Vector2.new(300, 52), 8, C.gold, 6,
		{ C.goldRim, C.goldDeep })
	text(ribbon, `{Theme.Glyphs.rank}  PROMOTION!`, F.title, 30, C.brownInk, {
		Size = UDim2.fromScale(1, 1),
		TextXAlignment = Enum.TextXAlignment.Center,
		ZIndex = 8,
	})

	-- médaillon du rang
	local medal = Instance.new("Frame")
	medal.Name = "Rank"
	medal.AnchorPoint = Vector2.new(0.5, 0.5)
	medal.Position = UDim2.fromOffset(SIZE.X / 2, 112)
	medal.Size = UDim2.fromOffset(112, 112)
	medal.BackgroundColor3 = Color3.new(1, 1, 1)
	medal.ZIndex = 6
	medal.Parent = popHolder
	corner(medal, 56)
	local medalStroke = stroke(medal, C.goldRim, 4)
	local medalGradient = Instance.new("UIGradient")
	medalGradient.Rotation = 90
	medalGradient.Parent = medal
	text(medal, "RANK", F.label, 16, C.cream, {
		Position = UDim2.fromOffset(0, 14),
		Size = UDim2.new(1, 0, 0, 18),
		TextXAlignment = Enum.TextXAlignment.Center,
		ZIndex = 7,
	})
	local rankNumber = text(medal, "", F.title, 52, Color3.new(1, 1, 1), {
		Position = UDim2.fromOffset(0, 30),
		Size = UDim2.new(1, 0, 0, 62),
		TextXAlignment = Enum.TextXAlignment.Center,
		TextStrokeColor3 = C.ink,
		TextStrokeTransparency = 0.2,
		ZIndex = 7,
	})
	local medalScale = Instance.new("UIScale")
	medalScale.Parent = medal

	local title = text(popHolder, "", F.title, 36, C.cream, {
		Position = UDim2.fromOffset(30, 176),
		Size = UDim2.fromOffset(SIZE.X - 60, 44),
		TextXAlignment = Enum.TextXAlignment.Center,
		TextTruncate = Enum.TextTruncate.AtEnd,
		ZIndex = 6,
	})
	local subtitle = text(popHolder, "", F.label, 18, C.creamDim, {
		Position = UDim2.fromOffset(30, 220),
		Size = UDim2.fromOffset(SIZE.X - 60, 22),
		TextXAlignment = Enum.TextXAlignment.Center,
		ZIndex = 6,
	})

	-- nouveautés
	local news = CopperKit.cell(popHolder, "News", Vector2.new(34, 252), Vector2.new(SIZE.X - 68, 88), C.panel, 10)
	local newsTitle = text(news, "", F.label, 17, C.gold, {
		Position = UDim2.fromOffset(14, 6),
		Size = UDim2.new(1, -28, 0, 22),
		ZIndex = 6,
	})
	local newsBody = text(news, "", F.body, 17, C.cream, {
		Position = UDim2.fromOffset(14, 30),
		Size = UDim2.new(1, -28, 1, -36),
		TextWrapped = true,
		TextYAlignment = Enum.TextYAlignment.Top,
		ZIndex = 6,
	})

	-- boutons
	local primary, _, primaryLabel = Kit.button(popHolder, {
		name = "Primary",
		text = "Continue",
		color = Kit.Colors.green,
		textSize = 24,
		size = UDim2.fromOffset(250, 56),
		position = UDim2.fromOffset(SIZE.X / 2 - 125, SIZE.Y - 78),
	})
	local primaryText = primaryLabel :: TextLabel
	local secondary = Kit.button(popHolder, {
		name = "Later",
		text = "Later",
		color = Kit.Colors.tabIdle,
		textSize = 22,
		size = UDim2.fromOffset(170, 56),
		position = UDim2.fromOffset(SIZE.X / 2 + 20, SIZE.Y - 78),
	})
	primary.ZIndex, secondary.ZIndex = 7, 7
	primary.NextSelectionRight, secondary.NextSelectionLeft = secondary, primary

	local function layout()
		local viewport = gui.AbsoluteSize
		if viewport.X > 0 then
			fit.Scale = math.clamp(math.min(viewport.X * 0.92 / SIZE.X, viewport.Y * 0.86 / (SIZE.Y + 30)), 0.45, 1.25)
		end
	end
	gui:GetPropertyChangedSignal("AbsoluteSize"):Connect(layout)
	layout()

	local queue: { string } = {} -- départements proposés
	local offer: string? = nil
	local open = false
	local previousSelection: GuiObject? = nil

	local function setOffer(departmentId: string?)
		offer = departmentId
		local department = departmentId and Ranks.department(departmentId)
		if department then
			newsTitle.Text = `{Theme.Glyphs.unlock}  NEW DEPARTMENT UNLOCKED`
			newsBody.Text = `{department.name} · {department.subtitle}. Join now to take on its jobs, or switch later from the Departments menu.`
			primaryText.Text = `Join {department.name}`
			primary.Position = UDim2.fromOffset(SIZE.X / 2 - 270, SIZE.Y - 78)
			primary.Size = UDim2.fromOffset(270, 56)
			secondary.Visible = true
		else
			primaryText.Text = "Continue"
			primary.Position = UDim2.fromOffset(SIZE.X / 2 - 125, SIZE.Y - 78)
			primary.Size = UDim2.fromOffset(250, 56)
			secondary.Visible = false
		end
	end

	local function focusPrimary()
		local preferred = UserInputService.PreferredInput
		if preferred == Enum.PreferredInput.Gamepad or preferred == Enum.PreferredInput.MicroGamepad then
			previousSelection = GuiService.SelectedObject
			GuiService.SelectedObject = primary
		end
	end

	local function close()
		if not open then
			return
		end
		-- une autre proposition attend : elle remplace la précédente
		local nextOffer = table.remove(queue, 1)
		if nextOffer then
			setOffer(nextOffer)
			Motion.pop(ribbon, 0.1)
			return
		end
		open = false
		if GuiService.SelectedObject and GuiService.SelectedObject:IsDescendantOf(gui) then
			GuiService.SelectedObject = if previousSelection and previousSelection.Parent then previousSelection else nil
		end
		Motion.tween(scrim, Theme.Motion.fast, { BackgroundTransparency = 1 })
		local out = Motion.tween(pop, Theme.Motion.fast, { Scale = 0.85 }, Enum.EasingStyle.Quad, Enum.EasingDirection.In)
		out.Completed:Once(function()
			if not open then
				gui.Enabled = false
			end
		end)
	end

	primary.Activated:Connect(function()
		if offer then
			pcall(changeDepartment.InvokeServer, changeDepartment, offer)
		end
		close()
	end)
	secondary.Activated:Connect(close)
	scrim.Activated:Connect(function()
		if not offer then
			close()
		end
	end)

	-- Attend la fin d'une tâche en cours (panneau ou focus) avant d'afficher.
	local function waitForCalm()
		task.wait(1.4)
		local playerGui = player:FindFirstChildOfClass("PlayerGui")
		local deadline = os.clock() + 8
		while playerGui and os.clock() < deadline do
			local panel = playerGui:FindFirstChild("TaskPanel")
			local focus = playerGui:FindFirstChild("Focus")
			local busy = panel ~= nil or (focus ~= nil and focus:IsA("ScreenGui") and focus.Enabled)
			if not busy then
				break
			end
			task.wait(0.25)
		end
	end

	local function show(fromRank: number, toRank: number)
		local current = Ranks.get(toRank)
		local department = current.department
		medalGradient.Color = ColorSequence.new(department.color:Lerp(Color3.new(1, 1, 1), 0.25), department.color:Lerp(Color3.new(0, 0, 0), 0.35))
		medalStroke.Color = C.goldRim
		title.Text = displayedTitle(toRank)
		subtitle.Text = `{department.name} · {department.subtitle}`
		local names, total = unlockedTasks(fromRank, toRank, 3)
		if #names > 0 then
			newsTitle.Text = `{Theme.Glyphs.task}  NEW ON THE JOB`
			newsBody.Text = table.concat(names, "  ·  ") .. (if total > #names then `  ·  +{total - #names} more` else "")
		else
			local nextRank = nextTaskRank(toRank)
			newsTitle.Text = `{Theme.Glyphs.xp}  KEEP CLIMBING`
			newsBody.Text = if nextRank
				then `New duties open at Rank {nextRank}. Faster, flawless work earns bonus XP.`
				else "You run the place now. Keep the branch on target."
		end
		setOffer(table.remove(queue, 1))

		gui.Enabled = true
		open = true
		scrim.BackgroundTransparency = 1
		Motion.tween(scrim, Theme.Motion.medium, { BackgroundTransparency = 0.35 })
		pop.Scale = if Motion.reduced() then 1 else 0.6
		Motion.tween(pop, Theme.Motion.slow, { Scale = 1 }, Enum.EasingStyle.Back)
		for _, ray in rays do
			ray.BackgroundTransparency = 1
			if not Motion.reduced() then
				Motion.tween(ray, Theme.Motion.slow, { BackgroundTransparency = 0.82 })
				Motion.tween(ray, 6, { Rotation = ray.Rotation + 90 }, Enum.EasingStyle.Linear)
			end
		end
		-- le rang défile de l'ancien au nouveau, puis le médaillon s'écrase
		Motion.countUp(rankNumber, function(v)
			return tostring(math.floor(v + 0.5))
		end, fromRank, toRank, 0.6)
		medalScale.Scale = if Motion.reduced() then 1 else 1.5
		task.delay(0.35, function()
			Motion.tween(medalScale, Theme.Motion.medium, { Scale = 1 }, Enum.EasingStyle.Back)
			Assets.play("powerUp", nil, 0.5)
			Assets.play("taskDone", nil, 0.45, 1.1)
			local camera = Workspace.CurrentCamera
			local width = if camera then camera.ViewportSize.X else 1000
			Confetti.burst(gui, Vector2.new(width / 2, gui.AbsoluteSize.Y * 0.3), { C.gold, department.color, C.cream, C.mint }, 70, 20)
		end)
		focusPrimary()
	end

	local pendingFrom: number? = nil
	local pendingTo: number? = nil
	local scheduled = false
	local function schedule()
		if scheduled then
			return
		end
		scheduled = true
		task.spawn(function()
			waitForCalm()
			scheduled = false
			local fromRank, toRank = pendingFrom, pendingTo
			pendingFrom, pendingTo = nil, nil
			if fromRank and toRank then
				show(fromRank, toRank)
			elseif #queue > 0 and not open then
				local rank = player:GetAttribute(GameConfig.Attributes.rank)
				local value = if typeof(rank) == "number" then rank else 1
				show(value, value)
			end
		end)
	end

	-- montée de rang lue sur l'attribut répliqué par le serveur
	local lastRank: number? = nil
	local function onRank()
		local rank = player:GetAttribute(GameConfig.Attributes.rank)
		if typeof(rank) ~= "number" then
			return
		end
		local previous = lastRank
		lastRank = rank
		if previous and rank > previous then
			pendingFrom = pendingFrom or previous
			pendingTo = rank
			schedule()
		end
	end
	player:GetAttributeChangedSignal(GameConfig.Attributes.rank):Connect(onRank)
	onRank()

	Remotes.event("PromotionOffer").OnClientEvent:Connect(function(departmentId: string)
		if typeof(departmentId) ~= "string" or not Ranks.department(departmentId) then
			return
		end
		if open and offer == nil then
			setOffer(departmentId)
			Motion.pop(ribbon, 0.1)
			focusPrimary()
		else
			table.insert(queue, departmentId)
			if not open then
				schedule()
			end
		end
	end)
end

function Module.start()
	local gui = Instance.new("ScreenGui")
	gui.Name = "Feedback"
	gui.ResetOnSpawn = false
	gui.DisplayOrder = Theme.Layers.hud
	gui.IgnoreGuiInset = false
	gui.Parent = player:WaitForChild("PlayerGui")
	local career = CareerHud.mount(gui)
	WalletHud.mount(gui)
	Feed.setAnchor(career)
	Remotes.event("Notify").OnClientEvent:Connect(function(kind: string, message: string)
		if typeof(kind) ~= "string" or typeof(message) ~= "string" then
			return
		end
		-- la promotion a son propre écran
		if kind == "rank" then
			return
		end
		toast(kind, message)
	end)
	buildPromotion()
end

return Module
