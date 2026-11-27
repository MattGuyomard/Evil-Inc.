--!strict
-- Journée de bureau côté joueur : pop-up de la réunion de 9:00 (rejoindre ou
-- non), menu de vote de l'horaire (9:15 à 9:30, participants seulement, puis
-- résultat jusqu'à l'ouverture) et panneau des quotas du jour.
-- Tout est arbitré par le serveur (Features.DayCycle, Features.DailyQuotas) ;
-- ce contrôleur n'envoie que MeetingJoin et MeetingVote.

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")

local OfficeDay = require(ReplicatedStorage.Shared.OfficeDay)
local Ranks = require(ReplicatedStorage.Shared.Ranks)
local Remotes = require(ReplicatedStorage.Shared.Remotes)

local Module = {}

local POPUP = Vector2.new(560, 250)
local VOTE = Vector2.new(780, 424)
local QUOTA_W = 300
local GOLD = Color3.fromRGB(255, 200, 70)
local MINT = Color3.fromRGB(126, 228, 176)

function Module.start()
	local UI = script.Parent.Parent:WaitForChild("UI")
	local Kit = require(UI:WaitForChild("Kit")) :: any
	local CopperKit = require(UI:WaitForChild("CopperKit")) :: any
	local ClientSettings = require(UI:WaitForChild("ClientSettings")) :: any
	local K = CopperKit.Colors
	local title = Kit.titleFont()
	local player = Players.LocalPlayer

	local gui = Instance.new("ScreenGui")
	gui.Name = "OfficeDayHud"
	gui.ResetOnSpawn = false
	gui.DisplayOrder = 15
	gui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
	gui.Parent = player:WaitForChild("PlayerGui")

	local function holder(name: string, size: Vector2, anchor: Vector2, position: UDim2): (Frame, UIScale)
		local frame = Kit.frame(gui, { Name = name, AnchorPoint = anchor, Position = position, Size = UDim2.fromOffset(size.X, size.Y), Visible = false })
		local scale = Instance.new("UIScale")
		scale.Parent = frame
		return frame, scale
	end

	local function text(parent: Instance, value: string, size: number, position: Vector2, width: number, height: number,
		color: Color3?, align: Enum.TextXAlignment?): TextLabel
		local t = CopperKit.label(parent, value, size, position, width, height, title, 8, align or Enum.TextXAlignment.Center)
		if color then t.TextColor3 = color end
		return t
	end

	----------------------------------------------------------------------
	-- Pop-up de la réunion
	----------------------------------------------------------------------
	local popup, popupScale = holder("MeetingCall", POPUP, Vector2.new(0.5, 0.5), UDim2.fromScale(0.5, 0.42))
	CopperKit.board(popup, POPUP, 18)
	text(popup, "MORNING MEETING", 34, Vector2.new(0, 18), POPUP.X, 40, GOLD)
	local callBody = text(popup, "", 22, Vector2.new(40, 64), POPUP.X - 80, 70)
	callBody.TextWrapped = true
	local callTimer = text(popup, "", 19, Vector2.new(0, 132), POPUP.X, 24, K.copperLight)
	local joinButton = Kit.button(popup, {
		name = "Join", color = Color3.fromRGB(40, 150, 80), text = `JOIN  +E${OfficeDay.MEETING_PAY}`, textSize = 26,
		size = UDim2.fromOffset(230, 60), position = UDim2.fromOffset(44, 168),
	})
	joinButton.ZIndex = 9
	local skipButton = Kit.button(popup, {
		name = "Skip", color = Color3.fromRGB(150, 50, 40), text = "SKIP", textSize = 26,
		size = UDim2.fromOffset(230, 60), position = UDim2.fromOffset(POPUP.X - 274, 168),
	})
	skipButton.ZIndex = 9

	----------------------------------------------------------------------
	-- Vote de l'horaire
	----------------------------------------------------------------------
	local voteFrame, voteScale = holder("ScheduleVote", VOTE, Vector2.new(0.5, 0.5), UDim2.fromScale(0.5, 0.5))
	CopperKit.board(voteFrame, VOTE, 18)
	text(voteFrame, "OPENING HOURS VOTE", 34, Vector2.new(0, 16), VOTE.X, 40, GOLD)
	local voteStatus = text(voteFrame, "", 20, Vector2.new(0, 56), VOTE.X, 26, K.copperLight)
	type Card = { id: OfficeDay.ScheduleId, outer: Frame, stroke: UIStroke, votes: TextLabel }
	local cards: { Card } = {}
	local myVote: OfficeDay.ScheduleId? = nil
	local CARD = Vector2.new(232, 286)
	local function pct(multiplier: number): string
		local value = math.floor((multiplier - 1) * 100 + 0.5)
		return if value >= 0 then `+{value}%` else `{value}%`
	end
	for index, id in OfficeDay.ORDER do
		local schedule = OfficeDay.SCHEDULES[id]
		local x = 26 + (index - 1) * (CARD.X + 12)
		local inner = CopperKit.cell(voteFrame, "Card_" .. id, Vector2.new(x, 94), CARD, K.white, 12)
		CopperKit.gradient(inner, K.greenTop, K.greenBottom)
		local outer = inner.Parent :: Frame
		local stroke = CopperKit.stroke(outer, GOLD, 3, 1)
		local w = CARD.X - 6
		text(inner, string.upper(schedule.name), 26, Vector2.new(0, 10), w, 32, GOLD)
		text(inner, OfficeDay.hours(schedule), 19, Vector2.new(0, 44), w, 24)
		local lines = {
			{ `Pay {pct(schedule.pay)}`, if schedule.pay >= 1 then MINT else Color3.fromRGB(255, 150, 130) },
			{ `Task energy {pct(schedule.energyCost)}`, if schedule.energyCost <= 1 then MINT else Color3.fromRGB(255, 150, 130) },
			{ `Energy recovery {pct(schedule.recovery)}`, if schedule.recovery >= 1 then MINT else Color3.fromRGB(255, 150, 130) },
		}
		for row, line in lines do
			text(inner, line[1], 19, Vector2.new(0, 84 + (row - 1) * 30), w, 26, line[2])
		end
		local votes = text(inner, "0 votes", 24, Vector2.new(0, 196), w, 30, K.cream)
		local pick = Instance.new("TextButton")
		pick.Name = "Pick"
		pick.Text = ""
		pick.BackgroundTransparency = 1
		pick.Size = UDim2.fromScale(1, 1)
		pick.ZIndex = 12
		pick.Parent = outer
		pick.Activated:Connect(function()
			if OfficeDay.phase() ~= "vote" then return end
			myVote = id
			Kit.menuClick()
			Remotes.event("MeetingVote"):FireServer(id)
		end)
		table.insert(cards, { id = id, outer = outer, stroke = stroke, votes = votes })
	end
	text(voteFrame, "Tap a card to vote. You can change your vote until 9:30 AM.", 18, Vector2.new(0, VOTE.Y - 30), VOTE.X, 22, K.copperLight)

	----------------------------------------------------------------------
	-- Quotas du jour
	----------------------------------------------------------------------
	local departments = Ranks.departments()
	local quotaFrame, quotaScale = holder("DailyQuotas", Vector2.new(QUOTA_W, 60), Vector2.new(1, 0.5), UDim2.new(1, -12, 0.5, 0))
	local quotaBack = CopperKit.round(quotaFrame, "Back", Vector2.zero, Vector2.new(QUOTA_W, 60), K.woodDark, 12, 1)
	quotaBack.BackgroundTransparency = 0.12
	CopperKit.stroke(quotaBack, K.copper, 2, 0.2)
	text(quotaFrame, "TODAY'S QUOTAS", 24, Vector2.new(14, 6), QUOTA_W - 28, 28, GOLD, Enum.TextXAlignment.Left)
	type Row = { frame: Frame, count: TextLabel, fill: Frame }
	local rows: { [string]: Row } = {}
	for _, department in departments do
		local row = Kit.frame(quotaFrame, { Name = department.id, Size = UDim2.fromOffset(QUOTA_W - 28, 42), Visible = false })
		local name = text(row, department.name, 21, Vector2.new(0, 0), 170, 22, department.color, Enum.TextXAlignment.Left)
		name.TextTruncate = Enum.TextTruncate.AtEnd
		local count = text(row, "0/0", 21, Vector2.new(QUOTA_W - 28 - 100, 0), 100, 22, K.cream, Enum.TextXAlignment.Right)
		local rail = CopperKit.round(row, "Rail", Vector2.new(0, 26), Vector2.new(QUOTA_W - 28, 11), Color3.fromRGB(70, 58, 48), 5, 6)
		CopperKit.stroke(rail, Color3.fromRGB(16, 12, 8), 1, 0.3)
		local fill = CopperKit.round(rail, "Fill", Vector2.zero, Vector2.new(0, 11), department.color, 5, 7)
		rows[department.id] = { frame = row, count = count, fill = fill }
	end
	local quotaFolder = ReplicatedStorage:WaitForChild("DailyQuotas", 30)

	local function refreshQuotas()
		if not quotaFolder then return end
		local y = 42
		for _, department in departments do
			local row = rows[department.id]
			local done = quotaFolder:GetAttribute(department.id .. "Done")
			local target = quotaFolder:GetAttribute(department.id .. "Target")
			local active = typeof(target) == "number" and target > 0
			row.frame.Visible = active
			if active then
				local count = if typeof(done) == "number" then done else 0
				row.frame.Position = UDim2.fromOffset(14, y)
				y += 46
				local met = count >= (target :: number)
				row.count.Text = if met then `✓ {count}/{target}` else `{count}/{target}`
				row.count.TextColor3 = if met then MINT else K.cream
				row.fill.Size = UDim2.fromOffset(math.floor((QUOTA_W - 28) * math.clamp(count / (target :: number), 0, 1)), 11)
			end
		end
		local height = y + 2
		quotaFrame.Size = UDim2.fromOffset(QUOTA_W, height)
		quotaBack.Size = UDim2.fromOffset(QUOTA_W, height)
		quotaFrame.Visible = y > 42 and not ClientSettings.get().HideHud and player:GetAttribute("HideHud") ~= true
	end
	if quotaFolder then
		quotaFolder.AttributeChanged:Connect(refreshQuotas)
	end

	----------------------------------------------------------------------
	-- Mise en page et état
	----------------------------------------------------------------------
	local function layout()
		local viewport = gui.AbsoluteSize
		local settings = ClientSettings.get()
		local touch = CopperKit.touchLayout(viewport)
		local base = if touch then 0.62 * CopperKit.touchFactor(viewport) else CopperKit.desktopScale(viewport)
		local function fit(design: Vector2): number
			return math.min(base * settings.UiScale, (viewport.X - 20) / design.X, (viewport.Y - 20) / design.Y)
		end
		popupScale.Scale = fit(POPUP)
		voteScale.Scale = fit(VOTE)
		quotaScale.Scale = base * settings.UiScale * (if touch then 0.85 else 1)
	end

	local answered: { [number]: boolean } = {}
	local function attending(): boolean
		return player:GetAttribute("MeetingDay") == OfficeDay.day()
	end

	joinButton.Activated:Connect(function()
		answered[OfficeDay.day()] = true
		popup.Visible = false
		Remotes.event("MeetingJoin"):FireServer()
	end)
	skipButton.Activated:Connect(function()
		answered[OfficeDay.day()] = true
		popup.Visible = false
	end)

	local nextUpdate = 0
	RunService.Heartbeat:Connect(function()
		local now = os.clock()
		if now < nextUpdate or not OfficeDay.running() then return end
		nextUpdate = now + 0.2
		local phase = OfficeDay.phase()
		local day = OfficeDay.day()
		local minutes = OfficeDay.minutes()
		if day ~= nil and (phase == "call" or phase == "vote") and not answered[day] and not attending() then
			callBody.Text = "The daily meeting starts at 9:15 AM in the Meeting room. Join it to vote on today's opening hours."
			local seconds = math.max(0, math.ceil((OfficeDay.VOTE - minutes) * OfficeDay.SECONDS_PER_MINUTE))
			callTimer.Text = if phase == "call" then `Starts in {seconds}s` else "The vote is under way"
			popup.Visible = true
		else
			popup.Visible = false
		end
		local showVote = attending() and (phase == "vote" or phase == "result")
		voteFrame.Visible = showVote
		if showVote then
			local winner = if phase == "result" then OfficeDay.schedule().id else nil
			if phase == "vote" then
				local seconds = math.max(0, math.ceil((OfficeDay.RESULT - minutes) * OfficeDay.SECONDS_PER_MINUTE))
				voteStatus.Text = `Vote closes in {seconds}s`
			else
				local schedule = OfficeDay.schedule()
				voteStatus.Text = `Today: {schedule.name}, {OfficeDay.hours(schedule)}`
			end
			for _, card in cards do
				local count = workspace:GetAttribute("Votes_" .. card.id)
				local n = if typeof(count) == "number" then count else 0
				card.votes.Text = if n == 1 then "1 vote" else `{n} votes`
				local highlighted = if winner then card.id == winner else card.id == myVote
				card.stroke.Transparency = if highlighted then 0 else 1
				card.stroke.Color = if winner then MINT else GOLD
			end
		elseif phase ~= "vote" and phase ~= "result" then
			myVote = nil
		end
	end)

	gui:GetPropertyChangedSignal("AbsoluteSize"):Connect(layout)
	UserInputService:GetPropertyChangedSignal("PreferredInput"):Connect(layout)
	ClientSettings.Changed:Connect(function()
		layout()
		refreshQuotas()
	end)
	player:GetAttributeChangedSignal("HideHud"):Connect(refreshQuotas)
	layout()
	refreshQuotas()
end

return Module
