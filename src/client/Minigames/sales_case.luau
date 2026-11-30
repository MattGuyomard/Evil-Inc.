--!strict
-- Dossier ou conversation du terminal (Sales, Accounts, Legal, HR, Management).
-- Le serveur fournit chaque page après validation du choix précédent et confirme
-- la clôture du dossier (DeskCases.dossier) ; ce module ne fait qu'afficher.
-- Présentation façon messagerie : avatar et nom de l'interlocuteur, « en train
-- d'écrire… », message révélé lettre par lettre, réponses A/B/C (touches 1-3),
-- pastilles d'avancement, validation verte et pénalité visible en cas d'erreur.

local ContextActionService = game:GetService("ContextActionService")
local GuiService = game:GetService("GuiService")
local TweenService = game:GetService("TweenService")
local TaskPanel = require(script.Parent.Parent.UI.TaskPanel)
local Motion = require(script.Parent.Parent.UI.Motion)

local SalesCase = { mode = "panel" }
SalesCase.finishDelay = 1.3

local W, H = 600, 450
local SCREEN = Color3.fromRGB(14, 31, 24)
local PAPER = Color3.fromRGB(225, 238, 220)
local MUTED = Color3.fromRGB(140, 180, 150)
local GREEN = Color3.fromRGB(110, 226, 140)
local BUBBLE = Color3.fromRGB(32, 62, 48)
local CHOICE = Color3.fromRGB(44, 82, 64)
local CHOICE_HOVER = Color3.fromRGB(58, 106, 82)
local CORRECT = Color3.fromRGB(46, 150, 84)
local WRONG = Color3.fromRGB(160, 52, 44)
local LOCKED = Color3.fromRGB(56, 44, 40)
local AMBER = Color3.fromRGB(255, 205, 120)
local AVATARS = {
	Color3.fromRGB(200, 90, 80), Color3.fromRGB(90, 140, 210), Color3.fromRGB(170, 110, 200),
	Color3.fromRGB(220, 160, 60), Color3.fromRGB(70, 170, 150), Color3.fromRGB(210, 110, 150),
}
local CHOICE_Y, CHOICE_H, CHOICE_GAP = 266, 54, 7
local LETTERS = { "A", "B", "C" }

local function initials(source: string): string
	local name = string.match(source, "^([^·]+)") or source
	local letters = ""
	for word in string.gmatch(name, "[%w]+") do
		letters ..= string.upper(string.sub(word, 1, 1))
		if #letters >= 2 then
			break
		end
	end
	return if letters ~= "" then letters else "?"
end

local function avatarColor(source: string): Color3
	local hash = 0
	for i = 1, #source do
		hash = (hash * 31 + string.byte(source, i)) % 997
	end
	return AVATARS[hash % #AVATARS + 1]
end

function SalesCase.start(ctx: any)
	local panel = TaskPanel.open({
		width = W, height = H, caption = ctx.payload.title, window = ctx.payload.desk == true,
		screen = SCREEN,
	})
	panel.onClose(ctx.close)
	local content = panel.content

	-- en-tête : avatar, nom, statut, pastilles d'avancement
	local header = TaskPanel.box(content, { name = "Header", pos = Vector2.new(W / 2, 30), size = Vector2.new(W, 60),
		color = Color3.fromRGB(22, 46, 36), z = 2 })
	header.Active = false
	local avatar = TaskPanel.circle(content, Vector2.new(38, 30), 44, AVATARS[1], 3, 3)
	local avatarText = TaskPanel.text(avatar, "", Vector2.new(22, 22), Vector2.new(44, 44), 20, nil, 4)
	local name = TaskPanel.text(content, "", Vector2.new(74 + 170, 22), Vector2.new(340, 26), 21, PAPER, 3)
	name.TextXAlignment = Enum.TextXAlignment.Left
	name.TextStrokeTransparency = 1
	name.TextTruncate = Enum.TextTruncate.AtEnd
	local status = TaskPanel.text(content, "", Vector2.new(74 + 170 + 14, 44), Vector2.new(340, 18), 14, MUTED, 3)
	status.TextXAlignment = Enum.TextXAlignment.Left
	status.TextStrokeTransparency = 1
	TaskPanel.circle(content, Vector2.new(80, 44), 9, GREEN, 1, 3)
	local pipHolder: { Frame } = {}

	-- bulle du message et indicateur de saisie
	local bubble = TaskPanel.box(content, { name = "Bubble", pos = Vector2.new(24, 72), anchor = Vector2.zero,
		size = Vector2.new(W - 48, 146), color = BUBBLE, stroke = 2, radius = 14, z = 3 })
	local bubbleStroke = bubble:FindFirstChildOfClass("UIStroke")
	if bubbleStroke then bubbleStroke.Color = Color3.fromRGB(70, 120, 92) end
	local tail = TaskPanel.box(content, { name = "Tail", pos = Vector2.new(40, 72), size = Vector2.new(16, 16), color = BUBBLE,
		rotation = 45, z = 2 })
	tail.Active = false
	local message = TaskPanel.text(bubble, "", Vector2.new((W - 48) / 2, 73), Vector2.new(W - 80, 130), 20, PAPER, 4)
	message.TextXAlignment = Enum.TextXAlignment.Left
	message.TextYAlignment = Enum.TextYAlignment.Top
	message.TextWrapped = true
	message.TextTruncate = Enum.TextTruncate.None
	message.TextStrokeTransparency = 1
	local bubbleScale = Instance.new("UIScale")
	bubbleScale.Parent = bubble
	local typing = TaskPanel.box(content, { name = "Typing", pos = Vector2.new(24, 72), anchor = Vector2.zero,
		size = Vector2.new(78, 38), color = BUBBLE, stroke = 2, radius = 14, z = 5 })
	local dots: { Frame } = {}
	for i = 1, 3 do
		dots[i] = TaskPanel.circle(typing, Vector2.new(20 + (i - 1) * 19, 19), 10, MUTED, 0, 6)
	end
	typing.Visible = false

	-- retour (erreur) et jauge de pénalité
	local feedback = TaskPanel.text(content, "", Vector2.new(W / 2, 236), Vector2.new(W - 48, 30), 16, AMBER, 3)
	feedback.TextXAlignment = Enum.TextXAlignment.Left
	feedback.TextWrapped = true
	feedback.TextStrokeTransparency = 1
	local lockTrack = TaskPanel.box(content, { name = "LockTrack", pos = Vector2.new(W / 2, 256), size = Vector2.new(W - 48, 4),
		color = Color3.fromRGB(60, 40, 30), radius = -1, z = 3 })
	local lockFill = TaskPanel.box(lockTrack, { name = "LockFill", pos = Vector2.new(0, 2), anchor = Vector2.new(0, 0.5),
		size = Vector2.new(W - 48, 4), color = AMBER, radius = -1, z = 4 })
	lockTrack.Visible = false

	-- réponses
	type Choice = { button: TextButton, badge: Frame, badgeText: TextLabel, label: TextLabel, home: UDim2 }
	local choices: { Choice } = {}
	local stage = 0
	local pending: number? = nil
	local pendingToken = 0
	local lockedUntil = 0
	local finished = false
	local previous = GuiService.SelectedObject

	local function paint(choice: Choice, color: Color3, badge: Color3?)
		TweenService:Create(choice.button, TweenInfo.new(0.12), { BackgroundColor3 = color }):Play()
		if badge then
			choice.badge.BackgroundColor3 = badge
		end
	end
	local function resetChoices()
		local locked = os.clock() < lockedUntil
		for i, choice in choices do
			choice.badgeText.Text = LETTERS[i]
			choice.button.AutoButtonColor = false
			paint(choice, if locked then LOCKED else CHOICE, Color3.fromRGB(26, 52, 40))
		end
	end

	local function choose(i: number)
		if finished or stage <= 0 or pending or os.clock() < lockedUntil then
			return
		end
		pending = i
		pendingToken += 1
		local token = pendingToken
		local choice = choices[i]
		TaskPanel.pop(choice.button, 0.04)
		paint(choice, CHOICE_HOVER, AMBER)
		ctx.sound("keyTap", 0.45, 1.05)
		ctx.input({ stage = stage, choice = i })
		-- le serveur peut ignorer un clic (cadence) : on rend la main
		task.delay(1.2, function()
			if pending == i and pendingToken == token and not finished then
				pending = nil
				resetChoices()
			end
		end)
	end

	for i = 1, 3 do
		local button = Instance.new("TextButton")
		button.Name = "Choice" .. i
		button.Text = ""
		button.AutoButtonColor = false
		button.Size = UDim2.fromOffset(W - 48, CHOICE_H)
		local home = UDim2.fromOffset(24, CHOICE_Y + (i - 1) * (CHOICE_H + CHOICE_GAP))
		button.Position = home
		button.BackgroundColor3 = CHOICE
		button.BorderSizePixel = 0
		button.ZIndex = 4
		button.Parent = content
		local corner = Instance.new("UICorner")
		corner.CornerRadius = UDim.new(0, 12)
		corner.Parent = button
		TaskPanel.stroke(button, 2)
		local badge = TaskPanel.box(button, { name = "Badge", pos = Vector2.new(27, CHOICE_H / 2), size = Vector2.new(34, 34),
			color = Color3.fromRGB(26, 52, 40), stroke = 2, radius = 9, z = 5 })
		badge.Active = false
		local badgeText = TaskPanel.text(badge, LETTERS[i], Vector2.new(17, 17), Vector2.new(34, 34), 20, nil, 6)
		local label = TaskPanel.text(button, "", Vector2.new(54 + (W - 48 - 66) / 2, CHOICE_H / 2), Vector2.new(W - 48 - 66, CHOICE_H - 6), 19, PAPER, 5)
		label.TextXAlignment = Enum.TextXAlignment.Left
		label.TextWrapped = true
		label.TextScaled = false
		label.TextStrokeTransparency = 1
		local choice: Choice = { button = button, badge = badge, badgeText = badgeText, label = label, home = home }
		choices[i] = choice
		button.MouseEnter:Connect(function()
			if not pending and not finished and os.clock() >= lockedUntil then
				paint(choice, CHOICE_HOVER)
			end
		end)
		button.MouseLeave:Connect(function()
			if pending ~= i and not finished and os.clock() >= lockedUntil then
				paint(choice, CHOICE)
			end
		end)
		button.Activated:Connect(function()
			choose(i)
		end)
	end

	local keys: { [Enum.KeyCode]: number } = { [Enum.KeyCode.One] = 1, [Enum.KeyCode.Two] = 2, [Enum.KeyCode.Three] = 3,
		[Enum.KeyCode.KeypadOne] = 1, [Enum.KeyCode.KeypadTwo] = 2, [Enum.KeyCode.KeypadThree] = 3 }
	-- priorité haute : la touche choisit une réponse au lieu d'équiper un outil de la barre Roblox
	local ACTION = "TaskCaseChoice"
	ContextActionService:BindActionAtPriority(ACTION, function(_, inputState, input)
		local index = keys[input.KeyCode]
		if index and inputState == Enum.UserInputState.Begin then
			choose(index)
		end
		return if index then Enum.ContextActionResult.Sink else Enum.ContextActionResult.Pass
	end, false, Enum.ContextActionPriority.High.Value, Enum.KeyCode.One, Enum.KeyCode.Two, Enum.KeyCode.Three,
		Enum.KeyCode.KeypadOne, Enum.KeyCode.KeypadTwo, Enum.KeyCode.KeypadThree)
	local keyConnection = {
		Disconnect = function()
			ContextActionService:UnbindAction(ACTION)
		end,
	}

	local function setPips(current: number, total: number, allDone: boolean?)
		for _, pip in pipHolder do
			pip:Destroy()
		end
		table.clear(pipHolder)
		for i = 1, total do
			local done = allDone or i < current
			local color = if done then GREEN elseif i == current then AMBER else Color3.fromRGB(50, 80, 64)
			local pip = TaskPanel.circle(content, Vector2.new(W - 24 - (total - i) * 24, 30), if i == current and not allDone then 16 else 13, color, 2, 4)
			table.insert(pipHolder, pip)
			if i == current and not allDone then
				TaskPanel.pop(pip, 0.4)
			end
		end
	end

	-- révèle le message lettre par lettre (rapide : la lecture reste au rythme du joueur)
	local revealToken = 0
	local function reveal(textValue: string)
		revealToken += 1
		local token = revealToken
		message.Text = textValue
		if Motion.reduced() then
			message.MaxVisibleGraphemes = -1
			return
		end
		message.MaxVisibleGraphemes = 0
		local length = utf8.len(textValue) or #textValue
		local duration = math.min(0.9, length / 160)
		local start = os.clock()
		task.spawn(function()
			while token == revealToken do
				local alpha = math.clamp((os.clock() - start) / math.max(duration, 0.01), 0, 1)
				message.MaxVisibleGraphemes = math.floor(length * alpha + 0.5)
				if alpha >= 1 then
					message.MaxVisibleGraphemes = -1
					break
				end
				task.wait()
			end
		end)
	end

	local pageToken = 0
	local function showPage(state: any, delay: number)
		pageToken += 1
		local token = pageToken
		stage = if typeof(state.stage) == "number" then state.stage else 0
		local source: string = if typeof(state.source) == "string" then state.source else "Case file"
		local total: number = if typeof(state.total) == "number" then state.total else 1
		avatar.BackgroundColor3 = avatarColor(source)
		avatarText.Text = initials(source)
		name.Text = source
		status.Text = `Case step {stage} of {total}`
		setPips(stage, total)
		for i, choice in choices do
			choice.label.Text = if typeof(state.options) == "table" and typeof(state.options[i]) == "string" then state.options[i] else ""
		end
		task.spawn(function()
			if delay > 0 then
				task.wait(delay)
			end
			if token ~= pageToken then return end
			-- « en train d'écrire… »
			local reduced = Motion.reduced()
			message.Text = ""
			typing.Visible = not reduced
			local start = os.clock()
			while not reduced and os.clock() - start < 0.32 and token == pageToken do
				local t = os.clock() - start
				for i, dot in dots do
					dot.Position = UDim2.fromOffset(20 + (i - 1) * 19, 19 - math.max(0, math.sin((t * 14) - i)) * 5)
				end
				task.wait()
			end
			typing.Visible = false
			if token ~= pageToken then return end
			bubbleScale.Scale = if reduced then 1 else 0.94
			Motion.tween(bubbleScale, 0.2, { Scale = 1 }, Enum.EasingStyle.Back)
			ctx.sound("toggle", 0.25, 1.5)
			reveal(if typeof(state.message) == "string" then state.message else "")
			-- les réponses glissent en place l'une après l'autre
			for i, choice in choices do
				choice.button.Position = if reduced then choice.home else choice.home + UDim2.fromOffset(40, 0)
				Motion.tween(choice.button, 0.22 + i * 0.05, { Position = choice.home })
			end
		end)
	end

	local function sync(state: any)
		if typeof(state) ~= "table" or finished then return end
		local chosen = pending
		pending = nil
		if typeof(state.feedback) == "string" then
			-- mauvais choix : la réponse vire au rouge, retour à la question précédente
			lockedUntil = os.clock() + (if typeof(state.locked) == "number" then state.locked else 1.5)
			ctx.sound("denied", 0.45)
			panel.shake(7)
			if chosen and choices[chosen] then
				local choice = choices[chosen]
				paint(choice, WRONG, WRONG)
				choice.badgeText.Text = "❌"
				TaskPanel.float(content, "❌", Vector2.new(W - 60, CHOICE_Y + (chosen - 1) * (CHOICE_H + CHOICE_GAP) + CHOICE_H / 2),
					Color3.fromRGB(255, 120, 100), 30)
			end
			feedback.Text = "⚠️  " .. state.feedback
			lockTrack.Visible = true
			lockFill.Size = UDim2.fromOffset(W - 48, 4)
			local lockTime = lockedUntil - os.clock()
			TweenService:Create(lockFill, TweenInfo.new(lockTime, Enum.EasingStyle.Linear), { Size = UDim2.fromOffset(0, 4) }):Play()
			task.delay(0.45, function()
				if not finished and typeof(state.stage) == "number" then
					resetChoices()
					showPage(state, 0)
				end
			end)
			task.delay(lockTime, function()
				if not finished and os.clock() >= lockedUntil then
					lockTrack.Visible = false
					resetChoices()
				end
			end)
			return
		end
		feedback.Text = ""
		lockTrack.Visible = false
		if typeof(state.stage) ~= "number" then return end
		local advanced = state.stage > stage
		if chosen and choices[chosen] and advanced then
			-- bonne réponse : coche verte et note montante
			local choice = choices[chosen]
			paint(choice, CORRECT, GREEN)
			choice.badgeText.Text = "✅"
			ctx.sound("snap", 0.45, 1 + stage * 0.1)
			TaskPanel.float(content, "✅", Vector2.new(W - 60, CHOICE_Y + (chosen - 1) * (CHOICE_H + CHOICE_GAP) + CHOICE_H / 2), GREEN, 30)
			task.delay(0.3, resetChoices)
			showPage(state, 0.3)
		else
			resetChoices()
			showPage(state, 0)
		end
	end

	showPage(ctx.payload.page or {}, 0)
	if previous then GuiService.SelectedObject = choices[1].button end
	return {
		sync = sync,
		finishDelay = SalesCase.finishDelay,
		confirm = function()
			finished = true
			local chosen = pending
			pending = nil
			if chosen and choices[chosen] then
				paint(choices[chosen], CORRECT, GREEN)
				choices[chosen].badgeText.Text = "✅"
			end
			local total = #pipHolder
			setPips(total, total, true)
			status.Text = "Case closed"
			panel.stamp("CASE CLOSED!")
		end,
		stop = function()
			finished = true
			keyConnection:Disconnect()
			local selected = GuiService.SelectedObject
			if selected and selected:IsDescendantOf(panel.holder) then
				GuiService.SelectedObject = if previous and previous.Parent then previous else nil
			end
			panel.close()
		end,
	}
end

return SalesCase
