--!strict
-- Journée de bureau côté joueur : pop-up de la réunion de 7:00 (rejoindre ou
-- non, à partir du jour 2), menu de vote de l'horaire (7:15 à 7:30,
-- participants seulement).
-- Tout est arbitré par le serveur (Features.DayCycle, Features.DailyQuotas) ;
-- ce contrôleur n'envoie que MeetingJoin et MeetingVote.

local Layers = require(script.Parent.Parent.UI.Theme).Layers
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")

local OfficeDay = require(ReplicatedStorage.Shared.OfficeDay)
local Remotes = require(ReplicatedStorage.Shared.Remotes)

local Module = {}

local POPUP = Vector2.new(560, 250)
local VOTE = Vector2.new(900, 424)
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
	gui.DisplayOrder = Layers.officeDay
	gui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
	gui.Parent = player:WaitForChild("PlayerGui")

	local function holder(name: string, size: Vector2, anchor: Vector2, position: UDim2): (Frame, UIScale)
		local frame = Kit.frame(
			gui,
			{
				Name = name,
				AnchorPoint = anchor,
				Position = position,
				Size = UDim2.fromOffset(size.X, size.Y),
				Visible = false,
			}
		)
		local scale = Instance.new("UIScale")
		scale.Parent = frame
		return frame, scale
	end

	local function text(
		parent: Instance,
		value: string,
		size: number,
		position: Vector2,
		width: number,
		height: number,
		color: Color3?,
		align: Enum.TextXAlignment?
	): TextLabel
		local t =
			CopperKit.label(parent, value, size, position, width, height, title, 8, align or Enum.TextXAlignment.Center)
		if color then
			t.TextColor3 = color
		end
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
		name = "Join",
		color = Color3.fromRGB(40, 150, 80),
		text = `JOIN  +E${OfficeDay.MEETING_PAY}`,
		textSize = 26,
		size = UDim2.fromOffset(230, 60),
		position = UDim2.fromOffset(44, 168),
	})
	joinButton.ZIndex = 9
	local skipButton = Kit.button(popup, {
		name = "Skip",
		color = Color3.fromRGB(150, 50, 40),
		text = "SKIP",
		textSize = 26,
		size = UDim2.fromOffset(230, 60),
		position = UDim2.fromOffset(POPUP.X - 274, 168),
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
	local CARD = Vector2.new(201, 286)
	local function pct(multiplier: number): string
		local value = math.floor((multiplier - 1) * 100 + 0.5)
		return if value == 0 then "normal" elseif value > 0 then `+{value}%` else `{value}%`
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
			{
				`Pay {pct(schedule.pay)}`,
				if schedule.pay == 1 then K.cream elseif schedule.pay > 1 then MINT else Color3.fromRGB(255, 150, 130),
			},
			{
				`Task energy {pct(schedule.energyCost)}`,
				if schedule.energyCost == 1
					then K.cream
					elseif schedule.energyCost < 1 then MINT
					else Color3.fromRGB(255, 150, 130),
			},
			{
				`Energy recovery {pct(schedule.recovery)}`,
				if schedule.recovery == 1
					then K.cream
					elseif schedule.recovery > 1 then MINT
					else Color3.fromRGB(255, 150, 130),
			},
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
			if OfficeDay.phase() ~= "vote" then
				return
			end
			Kit.menuClick()
			Remotes.event("MeetingVote"):FireServer(id)
		end)
		table.insert(cards, { id = id, outer = outer, stroke = stroke, votes = votes })
	end
	text(
		voteFrame,
		`Tap a card to vote. You can change your vote until {OfficeDay.formatHour(OfficeDay.RESULT)}.`,
		18,
		Vector2.new(0, VOTE.Y - 30),
		VOTE.X,
		22,
		K.copperLight
	)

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
		if now < nextUpdate or not OfficeDay.running() then
			return
		end
		nextUpdate = now + 0.2
		local phase = OfficeDay.phase()
		local day = OfficeDay.day()
		local minutes = OfficeDay.minutes()
		if day ~= nil and (phase == "call" or phase == "vote") and not answered[day] and not attending() then
			callBody.Text =
				`The daily meeting starts at {OfficeDay.formatHour(OfficeDay.VOTE)} in the Meeting room. Join it to vote on today's opening hours.`
			local seconds = math.max(0, math.ceil((OfficeDay.VOTE - minutes) * OfficeDay.SECONDS_PER_MINUTE))
			callTimer.Text = if phase == "call" then `Starts in {seconds}s` else "The vote is under way"
			popup.Visible = true
		else
			popup.Visible = false
		end
		-- le menu disparaît dès la fin du vote (le résultat arrive en notification)
		local showVote = attending() and phase == "vote"
		voteFrame.Visible = showVote
		if showVote then
			local seconds = math.max(0, math.ceil((OfficeDay.RESULT - minutes) * OfficeDay.SECONDS_PER_MINUTE))
			voteStatus.Text = `Vote closes in {seconds}s`
			local confirmed = player:GetAttribute("MeetingVote")
			for _, card in cards do
				local count = workspace:GetAttribute("Votes_" .. card.id)
				local n = if typeof(count) == "number" then count else 0
				card.votes.Text = if n == 1 then "1 vote" else `{n} votes`
				card.stroke.Transparency = if card.id == confirmed then 0 else 1
			end
		end
	end)

	gui:GetPropertyChangedSignal("AbsoluteSize"):Connect(layout)
	UserInputService:GetPropertyChangedSignal("PreferredInput"):Connect(layout)
	ClientSettings.Changed:Connect(function()
		layout()
	end)
	layout()
end

return Module
