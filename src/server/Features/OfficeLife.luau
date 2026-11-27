--!strict
-- Ambiance de bureau. Les files et leurs délais appartiennent à la session serveur.
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local ServerScriptService = game:GetService("ServerScriptService")

local services = ServerScriptService.Server.Services
local Actor = require(services.OfficeActor)
local Breaks = require(services.OfficeBreaks)
local Career = require(services.Career)
local Staff = require(services.OfficeStaff)
local Wardrobe = require(services.OfficeWardrobe)
local GameConfig = require(ReplicatedStorage.Shared.GameConfig)
local OfficeDay = require(ReplicatedStorage.Shared.OfficeDay)
local Ranks = require(ReplicatedStorage.Shared.Ranks)

type Actor = Actor.Actor
type Visitor = { npc: Actor, deadline: number, ready: boolean }
type Lane = { front: Vector3, direction: Vector3, queue: { Visitor } }
local random = Random.new()
local LIFE = {}
local PATIENCE = 180
local LANE_CAPACITY = 3
local VISITOR_NAMES = { "Iris Pennwick", "Caleb Moor", "Tess Varnish", "Owen Brindle", "Mae Hawthorn", "Rufus Ashby",
	"June Carver", "Silas Reed", "Edith Merrow", "Otis Bellamy" }
local VISITOR_STYLES: { Actor.Appearance } = {
	{ outfit = "657283", skin = "EAC09B", hair = "654933" },
	{ outfit = "807368", skin = "986854", hair = "28202A" },
	{ outfit = "61536A", skin = "D7A385", hair = "784535" },
	{ outfit = "52646D", skin = "B98268", hair = "332721" },
	{ outfit = "797E76", skin = "C89673", hair = "7A6450" },
}
local WORK_CHAT = {
	{ "Is that the revised work order?", "Yes. I left a copy by the printer." },
	{ "Have you seen the requisition ledger?", "It should be back in Supplies." },
	{ "Did the new toner arrive?", "This morning. Try the lower shelf." },
}
local QUEUE_CHAT = {
	{ "Are you here for an appointment, too?", "I just need to leave a message." },
	{ "Have you been waiting long?", "Only a little. I hope someone comes soon." },
	{ "Is this the line for reception?", "I think both lines go to the front desk." },
}
local COMPLAINTS = { "I've waited long enough. I'll come back another day.", "This is taking too long. I'm leaving.",
	"I can't wait any longer. I'll call instead." }

local function walk(npc: Actor, target: Vector3): boolean
	return Actor.walkTo(npc, target) or (npc.model.Parent ~= nil and Actor.walkTo(npc, target))
end

local function exchange(first: Actor, second: Actor, lines: { string }): boolean
	if os.clock() < second.nextSpeech or not Actor.say(first, lines[1]) then return false end
	task.delay(1.9, function()
		if first.model.Parent and second.model.Parent and (first.root.Position - second.root.Position).Magnitude <= 12 then
			Actor.say(second, lines[2])
		end
	end)
	return true
end

local function chatAmongStaff(workers: { Actor })
	for index, worker in workers do
		for other = index + 1, #workers do
			local partner = workers[other]
			if (worker.root.Position - partner.root.Position).Magnitude <= 12
				and exchange(worker, partner, WORK_CHAT[random:NextInteger(1, #WORK_CHAT)]) then return end
		end
	end
end

local function staffRoutine(npc: Actor, seat: Seat, approach: Vector3, activity: string, route: { Vector3 },
	breakRoom: Breaks.Room?, index: number)
	-- Décale les tournées pour que des collègues travaillent pendant que d'autres circulent.
	task.wait(index * 0.55)
	local stop = index
	local sharedBreak = true
	local prefersCoffee = index % 2 == 1
	while npc.model.Parent do
		npc.status.Text = "Heading to their desk"
		if walk(npc, approach) then
			npc.status.Text = activity
			Actor.sitAt(npc, seat, random:NextNumber(16, 28), true)
		end
		if sharedBreak and breakRoom then
			sharedBreak = false
			if Breaks.take(npc, breakRoom, prefersCoffee, index) then
				prefersCoffee = not prefersCoffee
				continue
			end
		end
		npc.status.Text = "Walking through the office"
		stop = stop % #route + 1
		local destination = if sharedBreak then route[3] + Vector3.new((index - 2.5) * 2.1, 0, 0) else route[stop]
		if walk(npc, destination) then
			npc.status.Text = "Taking a short break"
			task.wait(if sharedBreak then random:NextNumber(12, 17) else random:NextNumber(3, 7))
		else
			task.wait(2)
		end
		sharedBreak = not sharedBreak
	end
end

local function queuePosition(lane: Lane, index: number): Vector3
	return lane.front + lane.direction * ((index - 1) * 3.1)
end

local function visitorRoutine(visitor: Visitor, lane: Lane, exit: Vector3)
	local npc = visitor.npc
	local lastSlot = 0
	local moveFailures = 0
	while npc.model.Parent do
		local now = workspace:GetServerTimeNow()
		if visitor.ready and now >= visitor.deadline then
			break
		end
		-- fermeture : les clients encore présents s'en vont
		if not OfficeDay.isOpen() then
			npc.status.Text = "Leaving: office closed"
			break
		end
		local slot = table.find(lane.queue, visitor)
		if not slot then break end
		if slot ~= lastSlot then
			if walk(npc, queuePosition(lane, slot)) then
				lastSlot = slot
				moveFailures = 0
				local offset = Vector3.new(0, (slot - 1) * 0.4, 0)
				local identity = npc.status.Parent
				if identity and identity:IsA("BillboardGui") then
					identity.StudsOffsetWorldSpace = Vector3.new(0, 1.48, 0) + offset
				end
				Actor.face(npc, lane.front - lane.direction * 3)
				if not visitor.ready then
					visitor.ready = true
					visitor.deadline = workspace:GetServerTimeNow() + PATIENCE
					npc.model:SetAttribute("PatienceDuration", PATIENCE)
					npc.model:SetAttribute("PatienceDeadline", visitor.deadline)
					npc.status.Text = "Waiting at reception"
				end
			else
				moveFailures += 1
				if moveFailures >= 3 then break end
			end
		end
		task.wait(0.3)
	end
	local index = table.find(lane.queue, visitor)
	if index then table.remove(lane.queue, index) end
	if not npc.model.Parent then return end
	if visitor.ready and workspace:GetServerTimeNow() >= visitor.deadline then
		npc.status.Text = "Leaving reception"
		Actor.say(npc, COMPLAINTS[random:NextInteger(1, #COMPLAINTS)], true)
		task.wait(3)
	end
	if npc.model.Parent then
		walk(npc, exit)
		npc.model:Destroy()
	end
end

function LIFE.start()
	local office = workspace:FindFirstChild("Office")
	local map = office and office:FindFirstChild("Map")
	local space = map and map:FindFirstChild("OpenSpace")
	local room = map and map:FindFirstChild("BreakRoom")
	local breakRoom = if room then Breaks.setup(room) else nil
	local reception = map and map:FindFirstChild("Reception")
	local desk = reception and reception:FindFirstChild("ReceptionDesk")
	local counter = desk and desk:FindFirstChild("Counter")
	if not office or not space or not counter or not counter:IsA("BasePart") then
		warn("[OfficeLife] Open space or reception counter not found.")
		return
	end
	Actor.setupCollisions()
	local template = Actor.template()
	if not template then
		warn("[OfficeLife] Could not load the base NPC rig.")
		return
	end
	local outfits: { [string]: Model } = {}
	local pickFriend = Wardrobe.friendPool()
	local function outfit(index: number, appearance: Actor.Appearance, friend: Wardrobe.Friend?): (Model, boolean)
		local key = tostring((index - 1) % Wardrobe.count + 1) .. ":" .. appearance.skin
		local cached = outfits[key]
		if not friend and cached then return cached, false end
		local look, borrowed = Wardrobe.description(index, appearance.skin, friend)
		local dressed = Actor.template(look)
		look:Destroy()
		if dressed and not friend then outfits[key] = dressed end
		return dressed or template, dressed ~= nil and borrowed
	end
	local population = Instance.new("Folder")
	population.Name = "OfficePopulation"
	population.Parent = office
	local employees = Instance.new("Folder")
	employees.Name = "Employees"
	employees.Parent = population
	local visitors = Instance.new("Folder")
	visitors.Name = "Visitors"
	visitors.Parent = population
	population.Destroying:Connect(function()
		template:Destroy()
		for _, dressed in outfits do dressed:Destroy() end
	end)

	local floor = counter.Position.Y - counter.Size.Y / 2 + 0.08
	local route = { Vector3.new(-56, floor, 76), Vector3.new(-56, floor, 90), Vector3.new(-56, floor, 106), Vector3.new(-56, floor, 124) }
	local workers: { Actor } = {}
	local workerIndex = 0
	for _, stationName in { "Workstation1", "Workstation6", "Workstation13", "Workstation22" } do
		local employee = Staff[stationName]
		local station = space:FindFirstChild(stationName, true)
		local chair = station and station:FindFirstChild("Chair")
		local chairTop = chair and chair:FindFirstChild("Seat")
		local computer = station and station:FindFirstChild("Computer")
		local screen = computer and computer:FindFirstChild("Screen")
		if not chairTop or not chairTop:IsA("BasePart") or not screen or not screen:IsA("BasePart") then continue end
		local seat = Instance.new("Seat")
		seat.Name = "EmployeeSeat"
		seat.Size = Vector3.new(1.35, 0.15, 1.25)
		seat.Anchored = true
		seat.CanCollide = false
		seat.CanTouch = false
		seat.CanQuery = false
		seat.Transparency = 1
		local point = chairTop.Position + Vector3.new(0, chairTop.Size.Y / 2 + 0.08, 0)
		seat.CFrame = CFrame.lookAt(point, point - screen.CFrame.LookVector)
		seat.Parent = station
		local approach = chairTop.Position + screen.CFrame.LookVector * 2.5
		approach = Vector3.new(approach.X, floor, approach.Z)
		local spawn = approach + Vector3.new(0, 3, 0)
		workerIndex += 1
		local npc = Actor.spawn(outfit(workerIndex, employee, nil), employees, employee.name, Ranks.get(employee.rank).title,
			CFrame.lookAt(spawn, spawn - screen.CFrame.LookVector), employee, workerIndex)
		npc.model:SetAttribute("AssignedWorkstation", stationName)
		table.insert(workers, npc)
		task.spawn(staffRoutine, npc, seat, approach, employee.activity, route, breakRoom, workerIndex)
	end

	local front = counter.CFrame.LookVector
	local center = Vector3.new(counter.Position.X, floor, counter.Position.Z)
	local lanes: { Lane } = {
		{ front = center + front * 4.7 - counter.CFrame.RightVector * 3.7, direction = front, queue = {} },
		{ front = center + front * 4.7 + counter.CFrame.RightVector * 3.7, direction = front, queue = {} },
	}
	local entry = center + front * 19
	local exit = center + front * 24
	local arrival = 0
	local function admit()
		-- les clients n'arrivent que bureau ouvert (8:00 AM à la fermeture)
		if not OfficeDay.isOpen() then return end
		local lane = if #lanes[1].queue < #lanes[2].queue then lanes[1] elseif #lanes[2].queue < #lanes[1].queue
			then lanes[2] else lanes[arrival % #lanes + 1]
		if #lane.queue >= LANE_CAPACITY or #visitors:GetChildren() >= 8 then return end
		local name: string? = nil
		for offset = 0, #VISITOR_NAMES - 1 do
			local candidate = VISITOR_NAMES[(arrival + offset) % #VISITOR_NAMES + 1]
			if not visitors:FindFirstChild(candidate) then
				name = candidate
				break
			end
		end
		if not name then return end
		arrival += 1
		local at = entry + Vector3.new(0, 3, 0)
		local friend = if random:NextNumber() < 0.30 then pickFriend() else nil
		local friendName: string? = nil
		if friend then
			local display = if typeof(friend.DisplayName) == "string" and friend.DisplayName ~= "" then friend.DisplayName else friend.Username
			if visitors:FindFirstChild(display) then friend = nil else friendName = display end
		end
		local style = VISITOR_STYLES[(arrival - 1) % #VISITOR_STYLES + 1]
		local dressed, borrowed = outfit(arrival + 4, style, friend)
		local npc = Actor.spawn(dressed, visitors, if borrowed and friendName then friendName else name,
			"Visitor", CFrame.lookAt(at, at - front), style, arrival)
		if friend and dressed ~= template then dressed:Destroy() end
		npc.status.Text = "Arriving"
		npc.model:AddTag("OfficeVisitor")
		npc.model:SetAttribute("ReceptionLane", if lane == lanes[1] then 1 else 2)
		local visitor: Visitor = { npc = npc, deadline = 0, ready = false }
		table.insert(lane.queue, visitor)
		task.spawn(visitorRoutine, visitor, lane, exit)
	end

	task.spawn(function()
		task.wait(1)
		for _ = 1, 4 do
			if not population.Parent then return end
			admit()
			task.wait(2.5)
		end
		while population.Parent do
			admit()
			task.wait(random:NextNumber(7, 10))
		end
	end)

	local greeted: { [Player]: number } = {}
	Players.PlayerRemoving:Connect(function(player) greeted[player] = nil end)
	while population.Parent do
		task.wait(random:NextNumber(6, 10))
		for _, worker in workers do
			if random:NextNumber() > 0.53 then continue end
			for _, player in Players:GetPlayers() do
				local character = player.Character
				local root = character and character:FindFirstChild("HumanoidRootPart")
				if root and root:IsA("BasePart") and (root.Position - worker.root.Position).Magnitude <= 10
					and os.clock() >= (greeted[player] or 0) then
					local rank = player:GetAttribute(GameConfig.Attributes.rank)
					local department = player:GetAttribute(GameConfig.Attributes.department)
					local address = if typeof(rank) == "number" and random:NextNumber() < 0.5
						then Career.displayedRank(rank, if typeof(department) == "string" then department else nil).title
						else player.DisplayName
					if Actor.say(worker, ("Good to see you, %s."):format(address)) then greeted[player] = os.clock() + 32 end
					break
				end
			end
		end
		chatAmongStaff(workers)
		for _, lane in lanes do
			local first, second = lane.queue[1], lane.queue[2]
			if first and second and first.ready and second.ready
				and (first.npc.root.Position - second.npc.root.Position).Magnitude <= 8 then
				if exchange(first.npc, second.npc, QUEUE_CHAT[random:NextInteger(1, #QUEUE_CHAT)]) then break end
			end
		end
	end
end

return LIFE
