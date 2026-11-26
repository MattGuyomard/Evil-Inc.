--!strict
-- Carrière : XP, promotions, affectation et titre affiché au-dessus de chaque avatar.
-- Le rang et le département viennent du profil (attributs répliqués par PlayerData).
-- Un joueur affecté à un département inférieur à son rang porte le titre le plus
-- élevé de ce département (ex. rang 15 affecté à Facilities : Head of Facilities).

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local ServerScriptService = game:GetService("ServerScriptService")

local GameConfig = require(ReplicatedStorage.Shared.GameConfig)
local Ranks = require(ReplicatedStorage.Shared.Ranks)
local Remotes = require(ReplicatedStorage.Shared.Remotes)
local GameEvents = require(ServerScriptService.Server.Services.GameEvents)
local Notify = require(ServerScriptService.Server.Services.Notify)
local PlayerData = require(ServerScriptService.Server.Services.PlayerData)

local TITLE_GUI_NAME = "CareerTitle"
local attributes = GameConfig.Attributes

local Career = {}

-- Rang affiché pour un rang réel et un département d'affectation.
function Career.displayedRank(rank: number, departmentId: string?): Ranks.Rank
	local department = departmentId and Ranks.department(departmentId)
	if department and Ranks.isUnlocked(rank, department.id) then
		return Ranks.get(math.min(rank, department.lastRank))
	end
	return Ranks.get(rank)
end

local function currentRank(player: Player): Ranks.Rank?
	local rank = player:GetAttribute(attributes.rank)
	if typeof(rank) ~= "number" then
		return nil
	end
	local department = player:GetAttribute(attributes.department)
	return Career.displayedRank(rank, if typeof(department) == "string" then department else nil)
end

local function makeLabel(name: string, top: number, height: number): TextLabel
	local label = Instance.new("TextLabel")
	label.Name = name
	label.Position = UDim2.fromScale(0, top)
	label.Size = UDim2.fromScale(1, height)
	label.BackgroundTransparency = 1
	label.Font = Enum.Font.GothamMedium
	label.TextTransparency = 0.16
	label.TextScaled = true
	label.TextStrokeColor3 = Color3.fromRGB(24, 22, 19)
	label.TextStrokeTransparency = 0.58
	return label
end

local function apply(player: Player)
	local rank = currentRank(player)
	local character = player.Character
	local head = character and character:FindFirstChild("Head")
	local billboard = head and head:FindFirstChild(TITLE_GUI_NAME)
	if not rank or not billboard then
		return
	end
	local job = billboard:FindFirstChild("Job") :: TextLabel?
	local department = billboard:FindFirstChild("Department") :: TextLabel?
	if job and department then
		job.Text = rank.title
		job.TextColor3 = rank.color
		job:SetAttribute("Department", rank.department.id)
		department.Text = rank.department.name
		department.TextColor3 = rank.department.color
	end
end

local function addTitle(player: Player, character: Model)
	local head = character:WaitForChild("Head", 10)
	if not head or not head:IsA("BasePart") or player.Character ~= character or player.Parent ~= Players then
		return
	end
	if head:FindFirstChild(TITLE_GUI_NAME) then
		return
	end
	local billboard = Instance.new("BillboardGui")
	billboard.Name = TITLE_GUI_NAME
	billboard.Adornee = head
	billboard.Size = UDim2.fromScale(6.6, 0.78)
	billboard.StudsOffsetWorldSpace = Vector3.new(0, 2.45, 0)
	billboard.MaxDistance = 60
	billboard.LightInfluence = 0
	makeLabel("Job", 0, 0.54).Parent = billboard
	makeLabel("Department", 0.54, 0.46).Parent = billboard
	billboard.Parent = head
	apply(player)
end

local function setup(player: Player)
	player:GetAttributeChangedSignal(attributes.rank):Connect(function()
		apply(player)
	end)
	player:GetAttributeChangedSignal(attributes.department):Connect(function()
		apply(player)
	end)
	player.CharacterAdded:Connect(function(character)
		addTitle(player, character)
	end)
	if player.Character then
		task.spawn(addTitle, player, player.Character)
	end
end

-- Ajoute de l'XP et applique les promotions. L'XP restante est reportée.
-- Atteindre le premier rang d'un département envoie une proposition d'affectation.
function Career.applyXP(data: PlayerData.Data, amount: number)
	data.XP += amount
	while data.Rank < Ranks.MAX_RANK and data.XP >= Ranks.xpToNext(data.Rank) do
		data.XP -= Ranks.xpToNext(data.Rank)
		data.Rank += 1
	end
	if data.Rank >= Ranks.MAX_RANK then
		data.XP = 0
	end
end

function Career.notifyXP(player: Player, oldRank: number, newRank: number, xp: number, amount: number, reason: string)
	GameEvents.XPChanged:Fire(player, xp, amount, reason)
	if newRank ~= oldRank then
		GameEvents.RankChanged:Fire(player, newRank, oldRank)
		local data = PlayerData.get(player)
		local shown = Career.displayedRank(newRank, data and data.Department)
		Notify.send(player, "rank", `Promotion! Rank {newRank} — {shown.title}`)
		for rank = oldRank + 1, newRank do
			local unlocked = Ranks.departmentStartingAt(rank)
			if unlocked then
				Remotes.event("PromotionOffer"):FireClient(player, unlocked.id)
			end
		end
	end
end

function Career.addXP(player: Player, amount: number, reason: string): boolean
	amount = math.floor(amount)
	local data = PlayerData.get(player)
	if amount <= 0 or not data then
		return false
	end
	local oldRank = data.Rank
	local ok = PlayerData.update(player, function(profile)
		Career.applyXP(profile, amount)
	end)
	if ok then
		Career.notifyXP(player, oldRank, data.Rank, data.XP, amount, reason)
	end
	return ok
end

-- Change le département d'affectation s'il est débloqué.
function Career.setDepartment(player: Player, departmentId: string): boolean
	local data = PlayerData.get(player)
	if not data or not Ranks.isUnlocked(data.Rank, departmentId) or data.Department == departmentId then
		return false
	end
	local old = data.Department
	PlayerData.update(player, function(profile)
		profile.Department = departmentId
	end)
	GameEvents.DepartmentChanged:Fire(player, departmentId, old)
	return true
end

function Career.start()
	Players.PlayerAdded:Connect(setup)
	for _, player in Players:GetPlayers() do
		setup(player)
	end

	local lastRequest: { [Player]: number } = {}
	Players.PlayerRemoving:Connect(function(player)
		lastRequest[player] = nil
	end)
	Remotes.func("ChangeDepartment").OnServerInvoke = function(player: Player, departmentId: unknown)
		local now = os.clock()
		if typeof(departmentId) ~= "string" or #departmentId > 32 or now - (lastRequest[player] or -math.huge) < 0.5 then
			return false
		end
		lastRequest[player] = now
		local changed = Career.setDepartment(player, departmentId)
		if changed then
			local department = Ranks.department(departmentId)
			Notify.send(player, "info", `Affectation : {if department then department.name else departmentId}`)
		end
		return changed
	end
end

return Career
