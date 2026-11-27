--!strict
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local GameConfig = require(ReplicatedStorage.Shared.GameConfig)
local OfficeDay = require(ReplicatedStorage.Shared.OfficeDay)
local Notify = require(script.Parent.Notify)
local config = GameConfig.Energy
local attribute = GameConfig.Attributes.energy

export type Drink = "water" | "coffee"
type State = {
	value: number,
	updatedAt: number,
	readyAt: { [Drink]: number },
}

local states: { [Player]: State } = {}
local Energy = {}

-- Course détectée côté serveur par la vitesse réelle au sol (la marche plafonne à
-- Movement.walkSpeed) : pas de récupération et perte de sprintPerSecond.
local RUN_THRESHOLD = GameConfig.Movement.walkSpeed + 1.5

local function isRunning(humanoid: Humanoid): boolean
	local root = humanoid.RootPart
	if not root or humanoid.FloorMaterial == Enum.Material.Air then
		return false
	end
	local velocity = root.AssemblyLinearVelocity
	return Vector2.new(velocity.X, velocity.Z).Magnitude > RUN_THRESHOLD
end

local function recover(player: Player, state: State, now: number)
	local elapsed = now - state.updatedAt
	state.updatedAt = now
	local character = player.Character
	local humanoid = character and character:FindFirstChildOfClass("Humanoid")
	if not humanoid or humanoid.Health <= 0 then return end
	if isRunning(humanoid) then
		state.value = math.max(0, state.value - config.sprintPerSecond * elapsed)
		return
	end
	if state.value >= config.max then return end
	local seat = humanoid.SeatPart
	local seated = seat and seat:IsA("Seat") and seat.Occupant == humanoid
	-- récupération modulée par l'horaire du jour (journée longue ou 24 h : plus lente)
	local rate = (if seated then config.seatedPerSecond else config.standingPerSecond) * OfficeDay.schedule().recovery
	state.value = math.min(config.max, state.value + rate * elapsed)
end

local function publish(player: Player, state: State)
	local value = math.floor(state.value)
	if player:GetAttribute(attribute) ~= value then
		player:SetAttribute(attribute, value)
	end
end

function Energy.completeTask(player: Player)
	local state = states[player]
	if not state then return end
	recover(player, state, os.clock())
	state.value = math.max(0, state.value - config.taskCost * OfficeDay.schedule().energyCost)
	publish(player, state)
end

function Energy.drink(player: Player, kind: Drink)
	local state = states[player]
	if not state then return end
	local now = os.clock()
	local remaining = state.readyAt[kind] - now
	local name = if kind == "water" then "Water" else "Coffee"
	if remaining > 0 then
		Notify.send(player, "denied", `{name} available in {math.ceil(remaining)}s.`)
		return
	end
	recover(player, state, now)
	if state.value >= config.max then
		publish(player, state)
		Notify.send(player, "info", "Your energy is full.")
		return
	end
	local previous = math.floor(state.value)
	state.value = math.min(config.max, state.value + config[kind])
	state.readyAt[kind] = now + config.drinkCooldown
	publish(player, state)
	Notify.send(player, "reward", `{name}  +{math.floor(state.value) - previous} Energy`)
end

function Energy.start()
	local function add(player: Player)
		states[player] = { value = config.max, updatedAt = os.clock(), readyAt = { water = 0, coffee = 0 } }
		player:SetAttribute(attribute, config.max)
	end
	Players.PlayerAdded:Connect(add)
	Players.PlayerRemoving:Connect(function(player)
		states[player] = nil
	end)
	for _, player in Players:GetPlayers() do add(player) end
	task.spawn(function()
		while true do
			task.wait(0.2)
			local now = os.clock()
			for player, state in states do
				recover(player, state, now)
				publish(player, state)
			end
		end
	end)
end

return Energy
