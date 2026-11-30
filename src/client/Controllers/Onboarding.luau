--!strict
-- Accueil des nouveaux employés (premières minutes de jeu).
-- * Écran de bienvenue au premier passage : ce que fait le joueur, ce qu'il gagne,
--   comment il progresse. « Skip tutorial » passe tout.
-- * Liste « Orientation » : premier travail, trois travaux, rang 2. Le bouton
--   « Find me a job » trace le chemin vers une affectation (remote OfficeMail).
-- * HUD dévoilé progressivement : portefeuille après le 1er travail, Quota/Staff
--   après le 2e, menus (volet latéral ou grille Menu) après le 3e. Chaque
--   apparition s'accompagne d'une astuce dans le fil.
-- Les attributs locaux TutorialHide* masquent ces éléments ; ils sont levés à la
-- fin, au passage du tutoriel ou en cas d'erreur, pour ne jamais bloquer le HUD.
-- L'état « terminé » est enregistré dans les paramètres (Settings.TutorialDone).

local GuiService = game:GetService("GuiService")
local HttpService = game:GetService("HttpService")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local UserInputService = game:GetService("UserInputService")

local Assets = require(ReplicatedStorage.Shared.Assets)
local GameConfig = require(ReplicatedStorage.Shared.GameConfig)
local Remotes = require(ReplicatedStorage.Shared.Remotes)
local TaskCatalog = require(ReplicatedStorage.Shared.TaskCatalog)
local Journal = require(ReplicatedStorage.Shared.WorkJournal)
local UI = script.Parent.Parent.UI
local ClientSettings = require(UI.ClientSettings)
local CopperKit = require(UI.CopperKit)
local Feed = require(UI.Feed)
local Kit = require(UI.Kit)
local Motion = require(UI.Motion)
local Theme = require(UI.Theme)

local player = Players.LocalPlayer
local C = Theme.Colors
local F = Theme.Fonts
local G = Theme.Glyphs

local HIDE = { wallet = "TutorialHideWallet", hub = "TutorialHideHub", menus = "TutorialHideMenus" }
local JOBS_TO_FINISH = 3
local RANK_TO_FINISH = 2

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

local function setHidden(element: string, hidden: boolean)
	player:SetAttribute(HIDE[element], if hidden then true else nil)
end

local function revealAll()
	for element in HIDE do
		setHidden(element, false)
	end
end

local function jobsDone(): number
	local raw = player:GetAttribute(Journal.attribute)
	if typeof(raw) ~= "string" then
		return 0
	end
	local ok, decoded = pcall(HttpService.JSONDecode, HttpService, raw)
	if ok and typeof(decoded) == "table" and typeof(decoded.jobs) == "number" then
		return decoded.jobs
	end
	return 0
end

local function rank(): number
	local value = player:GetAttribute(GameConfig.Attributes.rank)
	return if typeof(value) == "number" then value else 1
end

local function usesGamepad(): boolean
	local preferred = UserInputService.PreferredInput
	return preferred == Enum.PreferredInput.Gamepad or preferred == Enum.PreferredInput.MicroGamepad
end

-- Astuce dans le fil de notifications (titre + texte, symbole en tête).
local function tip(title: string, body: string, hold: number?)
	local width = 440
	local card = Instance.new("CanvasGroup")
	card.Name = "Tip"
	card.BackgroundTransparency = 1
	card.BorderSizePixel = 0
	corner(card, 12)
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
	cardFillCorner.CornerRadius = UDim.new(0, 12)
	cardFillCorner.Parent = cardFill
	local gradient = Instance.new("UIGradient")
	gradient.Rotation = 90
	gradient.Color = ColorSequence.new(C.panelTop, C.panelBottom)
	gradient.Parent = cardFill
	stroke(card, C.goldRim, 2)
	text(card, title, F.title, 21, C.gold, {
		Position = UDim2.fromOffset(16, 8),
		Size = UDim2.new(1, -32, 0, 26),
		TextTruncate = Enum.TextTruncate.AtEnd,
	})
	text(card, body, F.label, 17, C.cream, {
		Position = UDim2.fromOffset(16, 36),
		Size = UDim2.new(1, -32, 0, 44),
		TextWrapped = true,
		TextYAlignment = Enum.TextYAlignment.Top,
	})
	local dismiss = Feed.add(card, Vector2.new(width, 88), "card")
	Assets.play("stageDone", nil, 0.3, 1.3)
	task.delay(hold or 6.5, dismiss)
end

-- Trace le chemin vers une affectation disponible (même service que Quota → Track).
local function findJob()
	local mail = Remotes.func("OfficeMail")
	local ok, ids = pcall(mail.InvokeServer, mail, nil)
	if not ok or typeof(ids) ~= "table" then
		tip(`{G.info} Look around`, "Glowing prompts mark jobs you can do. Walk up to one and press E.")
		return
	end
	local current = rank()
	local candidates = {}
	for _, id in ids do
		local definition = typeof(id) == "string" and TaskCatalog.get(id)
		if definition and definition.minRank <= current then
			table.insert(candidates, id)
		end
	end
	if #candidates == 0 then
		tip(`{G.timer} Nothing open right now`, "New jobs pop up every minute or so. Meanwhile, look for glowing prompts.")
		return
	end
	local okTrack, tracked, message = pcall(mail.InvokeServer, mail, candidates[math.random(#candidates)])
	if okTrack and tracked == true then
		Assets.play("toggle", nil, 0.4, 1.2)
	elseif okTrack and typeof(message) == "string" then
		tip(`{G.warning} Not now`, message, 4)
	end
end

----------------------------------------------------------------------
-- Écran de bienvenue
----------------------------------------------------------------------

local function welcome(onStart: () -> (), onSkip: () -> ())
	local SIZE = Vector2.new(580, 380)
	local gui = Instance.new("ScreenGui")
	gui.Name = "Welcome"
	gui.ResetOnSpawn = false
	gui.IgnoreGuiInset = true
	gui.DisplayOrder = Theme.Layers.welcome
	gui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
	gui.Parent = player:WaitForChild("PlayerGui")
	local scrim = Instance.new("Frame")
	scrim.BackgroundColor3 = C.scrim
	scrim.BackgroundTransparency = 1
	scrim.BorderSizePixel = 0
	scrim.Size = UDim2.fromScale(1, 1)
	scrim.Active = true
	scrim.Parent = gui
	Motion.tween(scrim, Theme.Motion.medium, { BackgroundTransparency = 0.4 })

	local root = Instance.new("Frame")
	root.Name = "Card"
	root.AnchorPoint = Vector2.new(0.5, 0.5)
	root.Position = UDim2.fromScale(0.5, 0.5)
	root.Size = UDim2.fromOffset(SIZE.X, SIZE.Y)
	root.BackgroundTransparency = 1
	root.Parent = gui
	local fit = Instance.new("UIScale")
	fit.Parent = root
	local function layout()
		local viewport = gui.AbsoluteSize
		if viewport.X > 0 then
			fit.Scale = math.clamp(math.min(viewport.X * 0.92 / SIZE.X, viewport.Y * 0.86 / (SIZE.Y + 30)), 0.45, 1.25)
		end
	end
	gui:GetPropertyChangedSignal("AbsoluteSize"):Connect(layout)
	layout()
	local body = Instance.new("Frame")
	body.BackgroundTransparency = 1
	body.Size = UDim2.fromScale(1, 1)
	body.Parent = root
	local entrance = Instance.new("UIScale")
	entrance.Scale = if Motion.reduced() then 1 else 0.7
	entrance.Parent = body
	Motion.tween(entrance, Theme.Motion.slow, { Scale = 1 }, Enum.EasingStyle.Back)

	CopperKit.board(body, SIZE, 18)
	local ribbon = CopperKit.octagon(body, "Ribbon", Vector2.new(SIZE.X / 2 - 180, -22), Vector2.new(360, 52), 8, C.gold, 6,
		{ C.goldRim, C.goldDeep })
	text(ribbon, "WELCOME TO EVIL INC.", F.title, 28, C.brownInk, {
		Size = UDim2.fromScale(1, 1),
		TextXAlignment = Enum.TextXAlignment.Center,
		ZIndex = 8,
	})
	text(body, "Day one at the world's most respectable villain company.", F.heading, 22, C.cream, {
		Position = UDim2.fromOffset(32, 46),
		Size = UDim2.fromOffset(SIZE.X - 64, 30),
		TextXAlignment = Enum.TextXAlignment.Center,
		TextWrapped = true,
		ZIndex = 6,
	})
	local lines = {
		{ G.task, "Do jobs around the office: sweep, water, fix, file." },
		{ G.money, "Every job pays XP and EvilBucks. Fast, flawless work pays extra." },
		{ G.rank, "Fill your XP bar to get promoted: 70 ranks across 7 departments." },
		{ G.energy, "Jobs use Energy. Sit down or grab a coffee to recover." },
	}
	local list = CopperKit.cell(body, "Briefing", Vector2.new(32, 88), Vector2.new(SIZE.X - 64, 184), C.panel, 10)
	for i, line in lines do
		local y = 10 + (i - 1) * 42
		text(list, line[1], F.label, 22, C.cream, {
			Position = UDim2.fromOffset(12, y),
			Size = UDim2.fromOffset(32, 36),
			TextXAlignment = Enum.TextXAlignment.Center,
			ZIndex = 6,
		})
		text(list, line[2], F.label, 18, C.cream, {
			Position = UDim2.fromOffset(52, y),
			Size = UDim2.new(1, -64, 0, 36),
			TextWrapped = true,
			ZIndex = 6,
		})
	end

	local start = Kit.button(body, {
		name = "Start",
		text = "Start my first shift",
		color = Kit.Colors.green,
		textSize = 23,
		size = UDim2.fromOffset(300, 58),
		position = UDim2.fromOffset(32, SIZE.Y - 84),
	})
	local skip = Kit.button(body, {
		name = "Skip",
		text = "Skip tutorial",
		color = Kit.Colors.tabIdle,
		textSize = 20,
		size = UDim2.fromOffset(200, 58),
		position = UDim2.fromOffset(SIZE.X - 232, SIZE.Y - 84),
	})
	start.ZIndex, skip.ZIndex = 7, 7
	start.NextSelectionRight, skip.NextSelectionLeft = skip, start
	if usesGamepad() then
		GuiService.SelectedObject = start
	end

	local closed = false
	local function close(callback: () -> ())
		if closed then
			return
		end
		closed = true
		if GuiService.SelectedObject and GuiService.SelectedObject:IsDescendantOf(gui) then
			GuiService.SelectedObject = nil
		end
		Motion.tween(scrim, Theme.Motion.fast, { BackgroundTransparency = 1 })
		local out = Motion.tween(entrance, Theme.Motion.fast, { Scale = 0.85 }, Enum.EasingStyle.Quad, Enum.EasingDirection.In)
		out.Completed:Once(function()
			gui:Destroy()
		end)
		callback()
	end
	start.Activated:Connect(function()
		close(onStart)
	end)
	skip.Activated:Connect(function()
		close(onSkip)
	end)
	Assets.play("panelOpen", nil, 0.4)
end

----------------------------------------------------------------------
-- Liste « Orientation »
----------------------------------------------------------------------

type Checklist = { update: (jobs: number, rank: number) -> (), destroy: () -> () }

local function checklist(onSkip: () -> ()): Checklist
	local WIDTH, HEIGHT = 300, 246
	local gui = Instance.new("ScreenGui")
	gui.Name = "Orientation"
	gui.ResetOnSpawn = false
	gui.DisplayOrder = Theme.Layers.coach
	gui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
	gui.Parent = player:WaitForChild("PlayerGui")
	local root = Instance.new("CanvasGroup")
	root.Name = "Checklist"
	root.Size = UDim2.fromOffset(WIDTH, HEIGHT)
	root.BackgroundTransparency = 1
	root.BorderSizePixel = 0
	root.Parent = gui
	corner(root, 12)
	-- A UIGradient parented to a CanvasGroup tints the whole group, text included,
	-- so the gradient lives on a background frame beneath the content.
	local rootFill = Instance.new("Frame")
	rootFill.Name = "Fill"
	rootFill.BackgroundColor3 = Color3.new(1, 1, 1)
	rootFill.BorderSizePixel = 0
	rootFill.Size = UDim2.fromScale(1, 1)
	rootFill.ZIndex = 0
	rootFill.Parent = root
	local rootFillCorner = Instance.new("UICorner")
	rootFillCorner.CornerRadius = UDim.new(0, 12)
	rootFillCorner.Parent = rootFill
	local gradient = Instance.new("UIGradient")
	gradient.Rotation = 90
	gradient.Color = ColorSequence.new(C.wood, C.woodDark)
	gradient.Parent = rootFill
	stroke(root, C.copper, 2)
	local scale = Instance.new("UIScale")
	scale.Parent = root

	text(root, `{G.task}  ORIENTATION`, F.title, 22, C.gold, {
		Position = UDim2.fromOffset(14, 8),
		Size = UDim2.fromOffset(200, 28),
	})
	local counter = text(root, "", F.title, 20, C.cream, {
		Position = UDim2.fromOffset(WIDTH - 74, 8),
		Size = UDim2.fromOffset(60, 28),
		TextXAlignment = Enum.TextXAlignment.Right,
	})
	local track = Instance.new("Frame")
	track.Position = UDim2.fromOffset(14, 40)
	track.Size = UDim2.fromOffset(WIDTH - 28, 6)
	track.BackgroundColor3 = C.panel
	track.BorderSizePixel = 0
	track.Parent = root
	corner(track, 3)
	local fill = Instance.new("Frame")
	fill.Size = UDim2.fromScale(0, 1)
	fill.BackgroundColor3 = C.mint
	fill.BorderSizePixel = 0
	fill.Parent = track
	corner(fill, 3)

	type Step = { mark: TextLabel, title: TextLabel, detail: TextLabel, done: boolean }
	local steps: { Step } = {}
	local definitions = {
		{ "Finish your first job", "Walk up to a glowing prompt and press E." },
		{ "Finish 3 jobs", "" },
		{ "Reach Rank 2", "Fill the XP bar at the top of the screen." },
	}
	for i, definition in definitions do
		local y = 54 + (i - 1) * 46
		local mark = text(root, G.lock, F.label, 18, C.cream, {
			Position = UDim2.fromOffset(12, y),
			Size = UDim2.fromOffset(26, 24),
			TextXAlignment = Enum.TextXAlignment.Center,
		})
		local title = text(root, definition[1], F.label, 18, C.cream, {
			Position = UDim2.fromOffset(44, y),
			Size = UDim2.fromOffset(WIDTH - 56, 22),
			TextTruncate = Enum.TextTruncate.AtEnd,
		})
		local detail = text(root, definition[2], F.body, 15, C.creamDim, {
			Position = UDim2.fromOffset(44, y + 21),
			Size = UDim2.fromOffset(WIDTH - 56, 18),
			TextTruncate = Enum.TextTruncate.AtEnd,
		})
		steps[i] = { mark = mark, title = title, detail = detail, done = false }
	end

	local find = Kit.button(root, {
		name = "FindJob",
		text = `Find me a job`,
		color = Kit.Colors.green,
		textSize = 19,
		size = UDim2.fromOffset(176, 44),
		position = UDim2.fromOffset(12, HEIGHT - 54),
	})
	local skip = Kit.button(root, {
		name = "Skip",
		text = "Skip",
		color = Kit.Colors.tabIdle,
		textSize = 18,
		size = UDim2.fromOffset(92, 44),
		position = UDim2.fromOffset(WIDTH - 104, HEIGHT - 54),
	})
	find.NextSelectionRight, skip.NextSelectionLeft = skip, find
	local busy = false
	find.Activated:Connect(function()
		if busy then
			return
		end
		busy = true
		findJob()
		task.delay(1, function()
			busy = false
		end)
	end)
	skip.Activated:Connect(onSkip)

	local function layout()
		local viewport = gui.AbsoluteSize
		if viewport.X <= 0 then
			return
		end
		local settings = ClientSettings.get()
		local touch = CopperKit.touchLayout(viewport)
		if touch then
			scale.Scale = math.clamp(0.62 * CopperKit.touchFactor(viewport), 0.5, 1) * settings.UiScale
			root.AnchorPoint = Vector2.new(1, 0.5)
			root.Position = UDim2.new(1, -12, 0.5, 0)
		else
			scale.Scale = CopperKit.desktopScale(viewport) * settings.UiScale
			root.AnchorPoint = Vector2.new(0, 0)
			root.Position = UDim2.new(0, 16, 0.16, 0)
		end
		root.Visible = not settings.HideHud
	end
	gui:GetPropertyChangedSignal("AbsoluteSize"):Connect(layout)
	local settingsConnection = ClientSettings.Changed:Connect(layout)
	local inputConnection = UserInputService:GetPropertyChangedSignal("PreferredInput"):Connect(layout)
	layout()
	root.GroupTransparency = 1
	Motion.tween(root, Theme.Motion.medium, { GroupTransparency = 0 })

	local function setStep(i: number, done: boolean, detail: string?)
		local step = steps[i]
		if detail then
			step.detail.Text = detail
		end
		if done == step.done then
			return
		end
		step.done = done
		step.mark.Text = if done then G.success else G.lock
		step.title.TextColor3 = if done then C.mint else C.cream
		if done then
			Motion.pop(step.mark, 0.6)
			Assets.play("snap", nil, 0.45, 1.2 + i * 0.1)
		end
	end

	return {
		update = function(jobs: number, current: number)
			setStep(1, jobs >= 1)
			setStep(2, jobs >= JOBS_TO_FINISH, `Jobs done: {math.min(jobs, JOBS_TO_FINISH)} of {JOBS_TO_FINISH}`)
			setStep(3, current >= RANK_TO_FINISH)
			local count = 0
			for _, step in steps do
				if step.done then
					count += 1
				end
			end
			counter.Text = `{count}/{#steps}`
			Motion.tween(fill, Theme.Motion.medium, { Size = UDim2.fromScale(count / #steps, 1) })
		end,
		destroy = function()
			settingsConnection:Disconnect()
			inputConnection:Disconnect()
			if GuiService.SelectedObject and GuiService.SelectedObject:IsDescendantOf(gui) then
				GuiService.SelectedObject = nil
			end
			local out = Motion.tween(root, Theme.Motion.medium, { GroupTransparency = 1 })
			out.Completed:Once(function()
				gui:Destroy()
			end)
		end,
	}
end

----------------------------------------------------------------------
-- Déroulé
----------------------------------------------------------------------

local function run()
	-- masqué d'emblée pour éviter l'apparition puis la disparition du HUD
	for element in HIDE do
		setHidden(element, true)
	end
	local deadline = os.clock() + 30
	while player:GetAttribute(GameConfig.Attributes.dataLoaded) ~= true and os.clock() < deadline do
		task.wait(0.2)
	end
	if player:GetAttribute(GameConfig.Attributes.dataLoaded) ~= true or not ClientSettings.waitReady(20) then
		revealAll()
		return
	end
	local settings = ClientSettings.get()
	local jobs = jobsDone()
	if settings.TutorialDone or jobs >= JOBS_TO_FINISH or rank() >= RANK_TO_FINISH + 1 then
		revealAll()
		if not settings.TutorialDone then
			ClientSettings.store("TutorialDone", true)
		end
		return
	end

	local finished = false
	local list: Checklist? = nil
	local connections: { RBXScriptConnection } = {}
	local revealed = { wallet = false, hub = false, menus = false }

	local function finish(skipped: boolean)
		if finished then
			return
		end
		finished = true
		for _, connection in connections do
			connection:Disconnect()
		end
		revealAll()
		ClientSettings.store("TutorialDone", true)
		if list then
			list.destroy()
		end
		if not skipped then
			tip(`{G.party} Orientation complete!`, "You're officially on the payroll. Promotions unlock new jobs and departments.", 7)
			Assets.play("taskDone", nil, 0.5)
		end
	end

	-- dévoile un élément du HUD avec son astuce (une seule fois)
	local function reveal(element: string, silent: boolean)
		if revealed[element] then
			return
		end
		revealed[element] = true
		setHidden(element, false)
		if silent then
			return
		end
		local touch = CopperKit.touchLayout((workspace.CurrentCamera :: Camera).ViewportSize)
		if element == "wallet" then
			tip(`{G.money} Payday!`, `Your wallet just appeared. {G.energy} Each job costs 10 Energy: sit down or grab a coffee to recover.`)
		elseif element == "hub" then
			tip(`{G.department} Quota & Staff`, "Top right: today's team quotas. Press Track on an assignment to get guided there.")
		elseif element == "menus" then
			tip(`{G.task} Your menus`, if touch
				then "Tap Menu for Missions, your Profile and every Department. Missions pay bonus EvilBucks."
				else "The arrow on the left opens Missions, your Profile and every Department. Missions pay bonus EvilBucks.")
		end
	end

	local function refresh(silent: boolean)
		if finished then
			return
		end
		local count, current = jobsDone(), rank()
		if count >= 1 then
			reveal("wallet", silent)
		end
		if count >= 2 then
			reveal("hub", silent)
		end
		if count >= JOBS_TO_FINISH then
			reveal("menus", silent)
		end
		if list then
			list.update(count, current)
		end
		if count >= JOBS_TO_FINISH and current >= RANK_TO_FINISH then
			-- laisse la carte de récompense et l'écran de promotion passer d'abord
			task.delay(4, function()
				finish(false)
			end)
		end
	end

	local function begin()
		if finished then
			return
		end
		list = checklist(function()
			finish(true)
		end)
		-- une erreur dans le suivi ne doit jamais laisser le HUD masqué
		local function safeRefresh()
			local ok, err = pcall(refresh, false)
			if not ok then
				warn("[Onboarding] Tutorial step failed, showing the full HUD:", err)
				finish(true)
			end
		end
		table.insert(connections, player:GetAttributeChangedSignal(Journal.attribute):Connect(safeRefresh))
		table.insert(connections, player:GetAttributeChangedSignal(GameConfig.Attributes.rank):Connect(safeRefresh))
		refresh(true)
		if jobsDone() == 0 then
			tip(`{G.info} First job`, "Press Find me a job, or walk up to any glowing prompt and press E.", 7)
		end
	end

	if jobs == 0 then
		welcome(begin, function()
			finish(true)
		end)
	else
		begin()
	end
end

function Module.start()
	local ok, err = pcall(run)
	if not ok then
		warn("[Onboarding] Tutorial failed, showing the full HUD:", err)
		revealAll()
	end
end

return Module
