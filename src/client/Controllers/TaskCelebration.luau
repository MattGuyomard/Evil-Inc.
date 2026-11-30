--!strict
-- Carte de récompense d'une tâche créditée (remote TaskResult, envoyé par
-- Server.Services.Tasks), affichée dans le fil commun sous le bandeau de
-- carrière : la note S/A/B/C s'écrase sur la carte, l'XP et les EvilBucks
-- défilent puis grimpent à chaque bonus (note, série, missions), le record
-- personnel tombe en bandeau et des confettis saluent les grandes réussites.
-- Chaque ligne porte un symbole en plus de sa couleur.
-- Affichage seul : tous les montants viennent du serveur.

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Assets = require(ReplicatedStorage.Shared.Assets)
local GameConfig = require(ReplicatedStorage.Shared.GameConfig)
local Remotes = require(ReplicatedStorage.Shared.Remotes)
local TaskPerformance = require(ReplicatedStorage.Shared.TaskPerformance)
local UI = script.Parent.Parent.UI
local Confetti = require(UI.Confetti)
local Feed = require(UI.Feed)
local Motion = require(UI.Motion)
local Theme = require(UI.Theme)

local C = Theme.Colors
local F = Theme.Fonts
local G = Theme.Glyphs

local W = 470
local HEADER = 132
local LINE = 28

type Line = { text: string, value: string, color: Color3, xp: number, pay: number }

local Module = {}

local function corner(parent: Instance, radius: UDim)
	local c = Instance.new("UICorner")
	c.CornerRadius = radius
	c.Parent = parent
end

local function stroke(parent: Instance, thickness: number, color: Color3): UIStroke
	local s = Instance.new("UIStroke")
	s.Thickness = thickness
	s.Color = color
	s.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
	s.Parent = parent
	return s
end

local function text(parent: Instance, value: string, font: Font, size: number, color: Color3, pos: UDim2, extent: UDim2, align: Enum.TextXAlignment?): TextLabel
	local t = Instance.new("TextLabel")
	t.BackgroundTransparency = 1
	t.Position = pos
	t.Size = extent
	t.FontFace = font
	t.TextSize = size
	t.TextColor3 = color
	t.TextXAlignment = align or Enum.TextXAlignment.Left
	t.TextTruncate = Enum.TextTruncate.AtEnd
	t.Text = value
	t.ZIndex = 3
	t.Parent = parent
	return t
end

local function money(value: number): string
	return GameConfig.Currency.symbol .. tostring(math.floor(value + 0.5))
end

local function buildLines(result: TaskPerformance.Result): { Line }
	local lines: { Line } = {}
	local grade = result.grade
	if grade and result.gradeXp > 0 then
		local info = TaskPerformance.GradeInfo[grade]
		table.insert(lines, { text = `{G.xp}  {info.label} work`, value = `+{result.gradeXp} XP`, color = info.color,
			xp = result.gradeXp, pay = 0 })
	end
	if result.bonusPay > 0 then
		table.insert(lines, { text = `{G.money}  Flawless pay`, value = `+{money(result.bonusPay)}`, color = C.gold, xp = 0,
			pay = result.bonusPay })
	end
	if result.streakXp > 0 then
		table.insert(lines, { text = `{G.streak}  Work streak ×{result.streak}`, value = `+{result.streakXp} XP`,
			color = C.streak, xp = result.streakXp, pay = 0 })
	end
	for _, mission in result.missions do
		table.insert(lines, { text = `{G.task}  Mission: {mission.title}`, value = `+{money(mission.pay)}`, color = C.success,
			xp = 0, pay = mission.pay })
	end
	return lines
end

local function meta(result: TaskPerformance.Result): string
	local parts = {}
	if result.elapsed then
		table.insert(parts, if result.par
			then `{G.timer} {TaskPerformance.formatTime(result.elapsed)} / par {TaskPerformance.formatTime(result.par)}`
			else `{G.timer} {TaskPerformance.formatTime(result.elapsed)}`)
	end
	if result.grade then
		table.insert(parts, if result.mistakes == 0 then "no mistakes"
			elseif result.mistakes == 1 then "1 mistake" else `{result.mistakes} mistakes`)
	end
	if result.best and result.record == nil then
		table.insert(parts, `best {TaskPerformance.formatTime(result.best)}`)
	end
	return table.concat(parts, "  ·  ")
end

local function show(result: TaskPerformance.Result, hurry: () -> boolean)
	local lines = buildLines(result)
	local height = HEADER + #lines * LINE + (if #lines > 0 then 14 else 0)
	local grade = result.grade
	local info = if grade then TaskPerformance.GradeInfo[grade] else nil
	local accent = if info then info.color else C.success
	local reduced = Motion.reduced()

	local card = Instance.new("CanvasGroup")
	card.Name = "RewardCard"
	card.BackgroundTransparency = 1
	card.BorderSizePixel = 0
	corner(card, UDim.new(0, 16))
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
	cardFillCorner.CornerRadius = UDim.new(0, 16)
	cardFillCorner.Parent = cardFill
	local background = Instance.new("UIGradient")
	background.Rotation = 90
	background.Color = ColorSequence.new(C.wood, C.woodDark)
	background.Parent = cardFill
	-- liseré cuivre intérieur et bandeau de couleur de la note
	local rim = Instance.new("Frame")
	rim.BackgroundTransparency = 1
	rim.Position = UDim2.fromOffset(3, 3)
	rim.Size = UDim2.new(1, -6, 1, -6)
	rim.ZIndex = 2
	rim.Parent = card
	corner(rim, UDim.new(0, 13))
	stroke(rim, 2, C.copper)
	local band = Instance.new("Frame")
	band.BackgroundColor3 = accent
	band.BorderSizePixel = 0
	band.Size = UDim2.new(1, 0, 0, 6)
	band.ZIndex = 3
	band.Parent = card

	-- médaillon de la note
	local medal = Instance.new("Frame")
	medal.Name = "Grade"
	medal.AnchorPoint = Vector2.new(0.5, 0.5)
	medal.Position = UDim2.fromOffset(72, 68)
	medal.Size = UDim2.fromOffset(100, 100)
	medal.BackgroundColor3 = Color3.new(1, 1, 1)
	medal.ZIndex = 5
	medal.Parent = card
	corner(medal, UDim.new(1, 0))
	stroke(medal, 4, C.goldRim)
	local medalGradient = Instance.new("UIGradient")
	medalGradient.Rotation = 90
	medalGradient.Color = ColorSequence.new(accent:Lerp(Color3.new(1, 1, 1), 0.3), accent:Lerp(Color3.new(0, 0, 0), 0.3))
	medalGradient.Parent = medal
	local letter = text(medal, if grade then grade else G.success, F.title, if grade then 62 else 44, Color3.new(1, 1, 1),
		UDim2.fromScale(0, 0), UDim2.fromScale(1, 1), Enum.TextXAlignment.Center)
	letter.ZIndex = 6
	letter.TextStrokeColor3 = C.ink
	letter.TextStrokeTransparency = 0
	local medalScale = Instance.new("UIScale")
	medalScale.Scale = if reduced then 1 else 0
	medalScale.Parent = medal
	-- éclair blanc à l'impact (même forme que le médaillon)
	local glint = Instance.new("Frame")
	glint.BackgroundColor3 = Color3.new(1, 1, 1)
	glint.BackgroundTransparency = 1
	glint.BorderSizePixel = 0
	glint.Size = UDim2.fromScale(1, 1)
	glint.ZIndex = 7
	glint.Parent = medal
	corner(glint, UDim.new(1, 0))
	-- rayons derrière les grandes notes
	local rays: { Frame } = {}
	if (grade == "S" or grade == "A") and not reduced then
		for i = 0, 5 do
			local ray = Instance.new("Frame")
			ray.AnchorPoint = Vector2.new(0.5, 0.5)
			ray.Position = UDim2.fromOffset(72, 68)
			ray.Size = UDim2.fromOffset(190, 16)
			ray.Rotation = i * 30
			ray.BackgroundColor3 = accent
			ray.BackgroundTransparency = 1
			ray.BorderSizePixel = 0
			ray.ZIndex = 4
			ray.Parent = card
			corner(ray, UDim.new(1, 0))
			table.insert(rays, ray)
		end
	end
	-- série
	local flame: TextLabel? = nil
	if result.streak >= 2 then
		local badge = Instance.new("TextLabel")
		badge.Name = "Streak"
		badge.AnchorPoint = Vector2.new(0.5, 0.5)
		badge.Position = UDim2.fromOffset(112, 108)
		badge.Size = UDim2.fromOffset(64, 26)
		badge.BackgroundColor3 = C.streak
		badge.FontFace = F.title
		badge.TextSize = 17
		badge.TextColor3 = Color3.new(1, 1, 1)
		badge.TextStrokeColor3 = C.ink
		badge.TextStrokeTransparency = 0
		badge.Text = `{G.streak}×{result.streak}`
		badge.ZIndex = 8
		badge.Parent = card
		corner(badge, UDim.new(1, 0))
		stroke(badge, 2, C.ink)
		flame = badge
	end

	-- en-tête
	local right = 138
	local headline = text(card, if grade == "S" then "FLAWLESS!" elseif grade == "A" then "GREAT WORK!" else "TASK COMPLETE",
		F.label, 15, accent, UDim2.fromOffset(right, 14), UDim2.fromOffset(W - right - 16, 18))
	headline.TextTransparency = 1
	text(card, result.name, F.title, 25, C.cream, UDim2.fromOffset(right, 32), UDim2.fromOffset(W - right - 16, 30))
	local detail = text(card, meta(result), F.label, 15, C.creamDim, UDim2.fromOffset(right, 62), UDim2.fromOffset(W - right - 16, 18))
	detail.TextTransparency = 1

	-- pastilles des gains
	local function pill(x: number, color: Color3): TextLabel
		local p = Instance.new("TextLabel")
		p.Position = UDim2.fromOffset(x, 88)
		p.Size = UDim2.fromOffset(150, 32)
		p.BackgroundColor3 = color:Lerp(Color3.new(0, 0, 0), 0.6)
		p.FontFace = F.title
		p.TextSize = 22
		p.TextColor3 = color
		p.TextStrokeColor3 = C.ink
		p.TextStrokeTransparency = 0.3
		p.Text = ""
		p.ZIndex = 4
		p.Parent = card
		corner(p, UDim.new(1, 0))
		stroke(p, 2, color)
		return p
	end
	local xpPill = pill(right, C.xp)
	local payPill = pill(right + 160, C.gold)
	local xpShown, payShown = 0, 0
	local function xpText(v: number): string
		return `{G.xp} +{math.floor(v + 0.5)} XP`
	end
	local function payText(v: number): string
		return `{G.money} +{money(v)}`
	end
	xpPill.Text = xpText(0)
	payPill.Text = payText(0)

	-- lignes de bonus (apparaissent une à une)
	local rows: { Frame } = {}
	for i, line in lines do
		local row = Instance.new("Frame")
		row.BackgroundColor3 = Color3.new(1, 1, 1)
		row.BackgroundTransparency = 0.94
		row.BorderSizePixel = 0
		row.Position = UDim2.fromOffset(if reduced then 16 else W + 10, HEADER + (i - 1) * LINE)
		row.Size = UDim2.fromOffset(W - 32, LINE - 4)
		row.ZIndex = 3
		row.Parent = card
		corner(row, UDim.new(0, 8))
		text(row, line.text, F.label, 16, line.color, UDim2.fromOffset(12, 0), UDim2.new(1, -110, 1, 0))
		text(row, line.value, F.title, 18, line.color, UDim2.new(1, -104, 0, 0), UDim2.fromOffset(94, LINE - 4), Enum.TextXAlignment.Right)
		rows[i] = row
	end

	-- 1. la carte entre dans le fil
	local dismiss = Feed.add(card, Vector2.new(W, height), "card")
	Assets.play("panelOpen", nil, 0.25, 1.25)
	task.wait(if reduced then 0 else 0.22)

	-- 2. la note s'écrase
	if not reduced then
		medalScale.Scale = 2.4
		medal.Rotation = -28
	end
	Motion.tween(medalScale, 0.28, { Scale = 1 }, Enum.EasingStyle.Back)
	Motion.tween(medal, 0.28, { Rotation = -6 }, Enum.EasingStyle.Back)
	if not reduced then
		glint.BackgroundTransparency = 0.1
		Motion.tween(glint, 0.45, { BackgroundTransparency = 1 })
	end
	for _, ray in rays do
		Motion.tween(ray, 0.3, { BackgroundTransparency = 0.7 })
		Motion.tween(ray, 4, { Rotation = ray.Rotation + 120 }, Enum.EasingStyle.Linear)
	end
	Motion.tween(headline, 0.2, { TextTransparency = 0 })
	Motion.tween(detail, 0.3, { TextTransparency = 0 })
	if grade == "S" then
		Assets.play("powerUp", nil, 0.45, 1.1)
		Assets.play("stageDone", nil, 0.4, 1.25)
	elseif grade == "A" then
		Assets.play("stageDone", nil, 0.45, 1.1)
	else
		Assets.play("snap", nil, 0.5, 0.9)
	end
	task.wait(if reduced then 0.1 else 0.3)

	-- 3. gains de base
	Motion.countUp(xpPill, xpText, 0, result.xp, 0.45)
	Motion.countUp(payPill, payText, 0, result.pay, 0.45)
	xpShown, payShown = result.xp, result.pay
	Assets.play("cash", nil, 0.4)
	Motion.pop(xpPill, 0.12)
	Motion.pop(payPill, 0.12)
	if flame then
		Motion.pop(flame, 0.3)
	end
	task.wait(if hurry() then 0.25 else 0.55)

	-- 4. bonus, un par un : les pastilles grimpent
	for i, line in lines do
		local row = rows[i]
		Motion.tween(row, Theme.Motion.medium, { Position = UDim2.fromOffset(16, HEADER + (i - 1) * LINE) })
		Assets.play("keyTap", nil, 0.4, 1 + i * 0.12)
		if line.xp > 0 then
			Motion.countUp(xpPill, xpText, xpShown, xpShown + line.xp, 0.3)
			xpShown += line.xp
			Motion.pop(xpPill, 0.15)
		end
		if line.pay > 0 then
			Motion.countUp(payPill, payText, payShown, payShown + line.pay, 0.3)
			payShown += line.pay
			Motion.pop(payPill, 0.15)
			Assets.play("cash", nil, 0.3, 1.1 + i * 0.05)
		end
		task.wait(if hurry() then 0.12 else 0.28)
	end

	-- 5. record personnel
	if result.record then
		local isNew = result.record == "new"
		local ribbon = Instance.new("TextLabel")
		ribbon.Name = "Record"
		ribbon.AnchorPoint = Vector2.new(0.5, 0.5)
		ribbon.Position = UDim2.new(1, -62, 0, 26)
		ribbon.Size = UDim2.fromOffset(180, 30)
		ribbon.Rotation = 18
		ribbon.BackgroundColor3 = if isNew then Color3.fromRGB(200, 50, 60) else Color3.fromRGB(70, 120, 200)
		ribbon.FontFace = F.title
		ribbon.TextSize = 17
		ribbon.TextColor3 = Color3.new(1, 1, 1)
		ribbon.TextStrokeColor3 = C.ink
		ribbon.TextStrokeTransparency = 0
		ribbon.Text = if isNew then `{G.trophy} NEW RECORD!` else `{G.party} FIRST CLEAR`
		ribbon.ZIndex = 9
		ribbon.Parent = card
		stroke(ribbon, 2, C.ink)
		local ribbonScale = Instance.new("UIScale")
		ribbonScale.Scale = if reduced then 1 else 2.2
		ribbonScale.Parent = ribbon
		Motion.tween(ribbonScale, Theme.Motion.medium, { Scale = 1 }, Enum.EasingStyle.Back)
		if isNew and result.best then
			detail.Text = `{G.timer} {TaskPerformance.formatTime(result.best)}  ·  new personal best`
			detail.TextColor3 = Color3.fromRGB(255, 170, 170)
		end
		Assets.play("stageDone", nil, 0.45, if isNew then 1.4 else 1.2)
	end

	-- 6. confettis pour les grandes réussites
	if grade == "S" or result.record == "new" then
		local screen = card:FindFirstAncestorOfClass("ScreenGui")
		if screen then
			local origin = card.AbsolutePosition + Vector2.new(card.AbsoluteSize.X / 2, card.AbsoluteSize.Y * 0.4)
			Confetti.burst(screen, origin, { accent, C.gold, C.cream, C.xp, C.streak }, if grade == "S" then 60 else 40)
		end
	end

	-- 7. pause de lecture, puis la carte quitte le fil
	local hold = os.clock() + 2.4
	while os.clock() < hold and not hurry() do
		task.wait(0.1)
	end
	if hurry() then
		task.wait(0.35)
	end
	dismiss()
	task.wait(Theme.Motion.medium)
end

function Module.start()
	local queue: { TaskPerformance.Result } = {}
	local running = false
	local function hurry(): boolean
		return #queue > 0
	end
	local function run()
		running = true
		while #queue > 0 do
			local result = table.remove(queue, 1) :: TaskPerformance.Result
			local ok, err = pcall(show, result, hurry)
			if not ok then
				warn("[TaskCelebration] Reward card failed:", err)
			end
		end
		running = false
	end

	Remotes.event("TaskResult").OnClientEvent:Connect(function(result: any)
		if typeof(result) ~= "table" or typeof(result.name) ~= "string" or typeof(result.xp) ~= "number"
			or typeof(result.pay) ~= "number" then
			return
		end
		result.missions = if typeof(result.missions) == "table" then result.missions else {}
		result.gradeXp = if typeof(result.gradeXp) == "number" then result.gradeXp else 0
		result.streakXp = if typeof(result.streakXp) == "number" then result.streakXp else 0
		result.bonusPay = if typeof(result.bonusPay) == "number" then result.bonusPay else 0
		result.mistakes = if typeof(result.mistakes) == "number" then result.mistakes else 0
		result.streak = if typeof(result.streak) == "number" then result.streak else 1
		table.insert(queue, result :: TaskPerformance.Result)
		if not running then
			task.spawn(run)
		end
	end)
end

return Module
