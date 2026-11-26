--!strict
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local TweenService = game:GetService("TweenService")

local Actor = require(script.Parent.OfficeActor)
type Actor = Actor.Actor
export type Room = {
	model: Instance,
	coffeeBusy: boolean,
	coffee: Model?,
	mug: Model?,
}

local OfficeBreaks = {}
local DOOR = Vector3.new(-17, 2.08, 72)
local INSIDE = Vector3.new(-17, 2.08, 63)
-- Ces points d'approche laissent de la place entre les tables.
local CHAIR_APPROACHES = {
	Vector3.new(-13, 2.08, 38),
	Vector3.new(3, 2.08, 43.9),
	Vector3.new(31, 2.08, 42),
}

function OfficeBreaks.setup(room: Instance): Room
	local counter = room:FindFirstChild("Counter")
	local coffee = counter and counter:FindFirstChild("CoffeeMachine")
	local library = ReplicatedStorage:FindFirstChild("AssetLibrary")
	local models = library and library:FindFirstChild("Models")
	local props = models and models:FindFirstChild("Props")
	local mug = props and props:FindFirstChild("CoffeeMug")
	return {
		model = room,
		coffeeBusy = false,
		coffee = if coffee and coffee:IsA("Model") then coffee else nil,
		mug = if mug and mug:IsA("Model") then mug else nil,
	}
end

local function holdMug(npc: Actor, template: Model?): Model?
	local hand = npc.model:FindFirstChild("RightHand")
	if not template or not hand or not hand:IsA("BasePart") then return nil end
	local mug = template:Clone()
	mug.Name = "BreakCoffee"
	mug:PivotTo(hand.CFrame * CFrame.new(0, -0.13, -0.28))
	for _, part in mug:GetDescendants() do
		if part:IsA("BasePart") then
			part.Anchored = false
			part.CanCollide = false
			part.CanTouch = false
			part.CanQuery = false
			part.Massless = true
			part.CollisionGroup = hand.CollisionGroup
			local weld = Instance.new("WeldConstraint")
			weld.Part0 = hand
			weld.Part1 = part
			weld.Parent = part
		end
	end
	mug.Parent = npc.model
	return mug
end

local function coffeeBreak(npc: Actor, room: Room): boolean
	local machine = room.coffee
	if not machine or room.coffeeBusy then return false end
	local box, size = machine:GetBoundingBox()
	local counterPoint = Vector3.new(box.Position.X, INSIDE.Y, box.Position.Z - size.Z / 2 - 3.0)
	room.coffeeBusy = true
	local arrived = Actor.walkTo(npc, counterPoint)
	if arrived and npc.model.Parent then
		Actor.face(npc, box.Position)
		npc.status.Text = "Making coffee"
		task.wait(2)
		if npc.model.Parent then
			local mug = holdMug(npc, room.mug)
			local arm = npc.model:FindFirstChild("RightShoulder", true)
			npc.status.Text = "Drinking coffee"
			if arm and arm:IsA("Motor6D") then
				local original = arm.C0
				TweenService:Create(arm, TweenInfo.new(0.45), { C0 = original * CFrame.Angles(-1.65, 0, -0.2) }):Play()
				task.wait(1.7)
				if arm.Parent then
					TweenService:Create(arm, TweenInfo.new(0.45), { C0 = original }):Play()
				end
				task.wait(0.5)
			else
				task.wait(2.2)
			end
			if mug then mug:Destroy() end
		end
	end
	room.coffeeBusy = false
	return arrived
end

local function findSeat(room: Instance, approach: Vector3): Seat?
	local closest: Seat? = nil
	local limit = 3.8
	for _, instance in room:GetDescendants() do
		if instance:IsA("Seat") and instance.Name == "RestSeat" and not instance.Occupant then
			local flat = Vector3.new(instance.Position.X, approach.Y, instance.Position.Z)
			local distance = (flat - approach).Magnitude
			if distance < limit then
				closest, limit = instance, distance
			end
		end
	end
	return closest
end

function OfficeBreaks.take(npc: Actor, room: Room, prefersCoffee: boolean, index: number): boolean
	npc.status.Text = "Heading to the break room"
	if not Actor.walkTo(npc, DOOR) or not Actor.walkTo(npc, INSIDE) then return false end
	if prefersCoffee and coffeeBreak(npc, room) then return true end
	for offset = 0, #CHAIR_APPROACHES - 1 do
		local approach = CHAIR_APPROACHES[(index + offset - 1) % #CHAIR_APPROACHES + 1]
		local seat = findSeat(room.model, approach)
		if seat and Actor.walkTo(npc, approach) then
			npc.status.Text = "Taking a seated break"
			if Actor.sitAt(npc, seat, 8, false) then return true end
		end
	end
	return not prefersCoffee and coffeeBreak(npc, room)
end

return OfficeBreaks
