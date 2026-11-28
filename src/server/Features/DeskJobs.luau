--!strict
-- Tâches de bureau (Sales, rangs 21+) : elles se font sur le terminal du poste
-- attribué au joueur (FEAT-0010). Le serveur confie une tâche à la fois
-- (attribut « DeskTask »), prévient le joueur et le guide vers son bureau. Le
-- client ouvre l'application correspondante (remote DeskTask) ; le serveur vérifie
-- la tâche en attente et la présence au poste, puis ouvre le panneau validé par
-- GestureRules comme les autres tâches.

local CollectionService = game:GetService("CollectionService")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Services = script.Parent.Parent.Services
local GestureRules = require(Services.GestureRules)
local Guide = require(Services.Guide)
local Notify = require(Services.Notify)
local SalesCases = require(Services.SalesCases)
local AccountsCases = require(Services.AccountsCases)
local LegalCases = require(Services.LegalCases)
local HRCases = require(Services.HRCases)
local ManagementCases = require(Services.ManagementCases)
local Tasks = require(Services.Tasks)
local GameConfig = require(ReplicatedStorage.Shared.GameConfig)
local Remotes = require(ReplicatedStorage.Shared.Remotes)
local TaskCatalog = require(ReplicatedStorage.Shared.TaskCatalog)
local WorkstationConfig = require(ReplicatedStorage.Shared.WorkstationConfig)

local ATTRIBUTE = "DeskTask"
local random = Random.new()

type Builder = () -> ({ [string]: any }, (any, number) -> (boolean, any?))

-- Contenus des panneaux (le client affiche, le serveur connaît les réponses).
local MAILS = {
	{ from = "Dr. Malvora", subject = "Re: 400 more death ray batteries", folder = 1 },
	{ from = "Baron Von Doom", subject = "Bulk order: volcano lair kit", folder = 1 },
	{ from = "Prince of Nigeria", subject = "URGENT: you won 1,000,000 E$", folder = 2 },
	{ from = "Cheap Minions Ltd", subject = "Henchmen 50% off THIS WEEK", folder = 2 },
	{ from = "Hero Legal Dept.", subject = "Cease and desist (again)", folder = 3 },
	{ from = "City Council", subject = "Complaint: giant robot parked on Main St.", folder = 3 },
	{ from = "Madame Venom", subject = "Quote request: 12 shark tanks", folder = 1 },
	{ from = "Free Lasers 4U", subject = "Click here for free lasers", folder = 2 },
	{ from = "Captain Justice", subject = "We know where your lair is", folder = 3 },
}
local PRODUCTS = { "Death Ray (Mk II)", "Volcano Lair Kit", "Shark Tank (XL)", "Henchman Uniform", "Doomsday Clock" }

local jobs: { [string]: Builder } = {
	["sales.sort_inbox"] = function()
		local pool = table.clone(MAILS)
		for i = #pool, 2, -1 do
			local j = random:NextInteger(1, i)
			pool[i], pool[j] = pool[j], pool[i]
		end
		local mails, folders = {}, {}
		for i = 1, 6 do
			mails[i] = { from = pool[i].from, subject = pool[i].subject }
			folders[i] = pool[i].folder
		end
		return { mails = mails }, GestureRules.inbox(folders)
	end,
	["sales.update_catalog"] = function()
		local start, target, changes = {}, {}, {}
		for i, name in PRODUCTS do
			start[i] = random:NextInteger(5, 60) * 100
			target[i] = start[i]
		end
		local rows = { 1, 2, 3, 4, 5 }
		for i = #rows, 2, -1 do
			local j = random:NextInteger(1, i)
			rows[i], rows[j] = rows[j], rows[i]
		end
		for k = 1, 3 do
			local row = rows[k]
			local delta = random:NextInteger(1, 5) * 100 * (if random:NextNumber() < 0.5 then -1 else 1)
			target[row] = math.max(100, start[row] + delta)
			table.insert(changes, { row = row, from = start[row], to = target[row] })
		end
		return { products = PRODUCTS, prices = start, changes = changes }, GestureRules.catalog(start, target)
	end,
	["sales.sales_quote"] = function()
		local lines, total = {}, 0
		for _, name in { "Death Ray Battery", "Henchman Uniform", "Shark Food (crate)" } do
			local qty, unit = random:NextInteger(1, 6), random:NextInteger(2, 30) * 10
			table.insert(lines, { name = name, qty = qty, unit = unit })
			total += qty * unit
		end
		local discount = ({ 0, 10, 20, 25 })[random:NextInteger(1, 4)]
		local final = math.floor(total * (100 - discount) / 100 + 0.5)
		return { lines = lines, discount = discount }, GestureRules.count(final)
	end,
}
for taskId, build in SalesCases do
	jobs[taskId] = build
end
for taskId, build in AccountsCases do
	jobs[taskId] = build
end
for taskId, build in LegalCases do
	jobs[taskId] = build
end
for taskId, build in HRCases do
	jobs[taskId] = build
end
for taskId, build in ManagementCases do
	jobs[taskId] = build
end

local DeskJobs = {}
local pending: { [Player]: string } = {}
local nextAt: { [Player]: number } = {}
local lastOpen: { [Player]: number } = {}

function DeskJobs.handles(taskId: string): boolean
	return jobs[taskId] ~= nil
end

-- Écran du poste attribué au joueur.
local function deskScreen(player: Player): BasePart?
	local name = player:GetAttribute(WorkstationConfig.assignmentAttribute)
	if typeof(name) ~= "string" then
		return nil
	end
	for _, computer in CollectionService:GetTagged(WorkstationConfig.computerTag) do
		local model = computer.Parent
		if model and model.Name == name then
			local screen = computer:FindFirstChild("Screen")
			if screen and screen:IsA("BasePart") then
				return screen
			end
		end
	end
	return nil
end

function DeskJobs.mailTarget(player: Player): (string?, BasePart?)
	return pending[player], deskScreen(player)
end

local function setPending(player: Player, taskId: string?)
	if taskId then
		pending[player] = taskId
	else
		pending[player] = nil
	end
	player:SetAttribute(ATTRIBUTE, taskId)
	local screen = deskScreen(player)
	if taskId and screen then
		local definition = assert(TaskCatalog.get(taskId))
		local app = assert(definition.deskApp)
		Notify.send(player, "info", `New task at your desk: {definition.name}.`)
		Guide.show(
			player,
			screen,
			"Your desk",
			{
				taskId = taskId,
				step = `Use your computer and open {if #app <= 2
					then string.upper(app)
					else string.upper(string.sub(app, 1, 1)) .. string.sub(app, 2)}`,
			}
		)
	elseif screen then
		Guide.clear(player, screen)
	end
end

local function eligible(player: Player): { string }
	local list = {}
	for taskId in jobs do
		if Tasks.canDo(player, taskId) then
			local definition = TaskCatalog.get(taskId)
			-- les comptes développeurs passent outre le rang, mais seuls les joueurs
			-- de rang suffisant reçoivent des tâches automatiquement
			local rank = player:GetAttribute(GameConfig.Attributes.rank)
			if definition and typeof(rank) == "number" and rank >= definition.minRank then
				table.insert(list, taskId)
			end
		end
	end
	return list
end

local function open(player: Player, app: unknown)
	if typeof(app) ~= "string" then
		return
	end
	local now = os.clock()
	if now - (lastOpen[player] or 0) < 0.5 then
		return
	end
	lastOpen[player] = now
	local taskId = pending[player]
	if not taskId then
		Notify.send(player, "info", "Nothing new in this app.")
		return
	end
	local definition = TaskCatalog.get(taskId)
	if not definition or definition.deskApp ~= app then
		Notify.send(player, "info", "Nothing new in this app.")
		return
	end
	local screen = deskScreen(player)
	local character = player.Character
	local root = character and character:FindFirstChild("HumanoidRootPart")
	if
		not screen
		or not root
		or not root:IsA("BasePart")
		or (root.Position - screen.Position).Magnitude > WorkstationConfig.useDistance + 4
	then
		Notify.send(player, "denied", "Use the computer at your own desk.")
		return
	end
	if not Tasks.canDo(player, taskId) then
		Tasks.deny(player, taskId)
		return
	end
	local payload, step = jobs[taskId]()
	payload.title = definition.name
	payload.model = screen.Parent
	payload.desk = true -- s'ouvre dans le terminal
	Guide.clear(player, screen)
	Tasks.openGesture(player, {
		taskId = taskId,
		key = "desk:" .. player.UserId,
		payload = payload,
		step = step,
		origin = screen.Position,
		maxDistance = WorkstationConfig.useDistance + 6,
		isCurrent = function()
			return pending[player] == taskId
		end,
		onSuccess = function()
			setPending(player, nil)
			nextAt[player] = os.clock() + random:NextNumber(45, 90)
		end,
	})
end

function DeskJobs.devStart(player: Player, taskId: string): boolean
	if not jobs[taskId] or not deskScreen(player) then
		return false
	end
	setPending(player, taskId)
	return true
end

function DeskJobs.start()
	Remotes.event(ATTRIBUTE).OnServerEvent:Connect(open)
	Players.PlayerRemoving:Connect(function(player)
		pending[player], nextAt[player], lastOpen[player] = nil, nil, nil
	end)
	task.spawn(function()
		while true do
			task.wait(10)
			local now = os.clock()
			for _, player in Players:GetPlayers() do
				if not pending[player] and now >= (nextAt[player] or 30) and deskScreen(player) then
					local list = eligible(player)
					if #list > 0 then
						setPending(player, list[random:NextInteger(1, #list)])
					end
				end
			end
		end
	end)
end

return DeskJobs
