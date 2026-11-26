--!strict
-- Les trois échantillons utilisent le même catalogue que les balais délivrés.
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local ServerScriptService = game:GetService("ServerScriptService")

local Finishes = require(ReplicatedStorage.Shared.BroomFinishes)
local services = ServerScriptService.Server.Services
local Equipment = require(services.CustodialEquipment)
local GameEvents = require(services.GameEvents)
local Notify = require(services.Notify)
local PlayerData = require(services.PlayerData)

local function selectFinish(player: Player, finish: Finishes.Finish)
	local profile = PlayerData.get(player)
	if not profile then return end
	if profile.BroomFinish == finish.id then
		Notify.send(player, "info", finish.name .. " is already equipped.")
		return
	end
	local owned = finish.price == 0 or profile.OwnedBroomFinishes[finish.id] == true
	local charge = if owned then 0 else finish.price
	if profile.EvilBucks < charge then
		Notify.send(player, "denied", `You need E${charge - profile.EvilBucks} more for {finish.name}.`)
		return
	end
	-- Débit, propriété et équipement forment une seule mutation sans suspension.
	local ok = PlayerData.update(player, function(data)
		data.EvilBucks -= charge
		if charge > 0 then data.OwnedBroomFinishes[finish.id] = true end
		data.BroomFinish = finish.id
	end)
	if ok then
		if charge > 0 then
			GameEvents.CurrencyChanged:Fire(player, profile.EvilBucks, -charge, "broom_finish." .. finish.id)
		end
		Notify.send(player, "info", if charge > 0 then `{finish.name} issued for E${charge} and equipped.`
			else `{finish.name} equipped.`)
	end
end

local function makeSample(parent: Folder, cf: CFrame, finish: Finishes.Finish): (ProximityPrompt, BasePart)
	local block = Equipment.part(parent, finish.id, Vector3.new(3.25, 0.92, 1.25), cf, Color3.fromHex("293832"))
	local head = Equipment.part(block, "Head", Vector3.new(1.8, 0.28, 0.46), cf * CFrame.new(0, 0.85, 0), finish.head)
	Equipment.part(block, "Bristles", Vector3.new(1.68, 0.22, 0.43), head.CFrame * CFrame.new(0, -0.23, 0), finish.bristles)
	Equipment.part(block, "Handle", Vector3.new(0.18, 1.05, 0.18), cf * CFrame.new(0, 1.49, 0), finish.handle)
	local surface = Instance.new("SurfaceGui")
	surface.CanvasSize = Vector2.new(325, 92)
	surface.SizingMode = Enum.SurfaceGuiSizingMode.FixedSize
	surface.Face = Enum.NormalId.Front
	surface.LightInfluence = 0
	surface.MaxDistance = 50
	local label = Instance.new("TextLabel")
	label.BackgroundTransparency = 1
	label.Size = UDim2.fromScale(1, 1)
	label.Font = Enum.Font.Oswald
	label.TextColor3 = Color3.fromHex("EADBC0")
	label.TextSize = 29
	label.Text = string.upper(finish.name) .. "\n" .. (if finish.price == 0 then "ISSUED" else `E${finish.price}`)
	label.Parent = surface
	surface.Parent = block
	local prompt = Equipment.prompt(block, if finish.price == 0 then "Equip" else `Buy or equip · E${finish.price}`, finish.name)
	prompt.Name = "ChooseBroomFinish"
	prompt.HoldDuration = 0.55
	prompt.MaxActivationDistance = 6
	prompt:SetAttribute("FinishId", finish.id)
	return prompt, block
end

local FinishCounter = {}
function FinishCounter.start()
	local office = workspace:FindFirstChild("Office")
	local map = office and office:FindFirstChild("Map")
	local facilities = map and map:FindFirstChild("Facilities")
	local room = facilities and facilities:FindFirstChild("Maintenance")
	local bench = room and room:FindFirstChild("BenchTop")
	if not bench or not bench:IsA("BasePart") then
		warn("[FinishCounter] Maintenance workbench missing.")
		return
	end
	local counter = Instance.new("Folder")
	counter.Name = "BroomFinishes"
	local last: { [Player]: number } = {}
	for i, finish in Finishes.all do
		local cf = bench.CFrame * CFrame.new((i - 2) * 3.6, bench.Size.Y / 2 + 0.46, -0.92)
		local prompt, block = makeSample(counter, cf, finish)
		prompt.Triggered:Connect(function(player)
			local now = os.clock()
			if now - (last[player] or -math.huge) < 0.4 or not Equipment.near(player, block.Position, 6.5) then return end
			last[player] = now
			selectFinish(player, finish)
		end)
	end
	counter.Parent = room
	Players.PlayerRemoving:Connect(function(player) last[player] = nil end)
end
return FinishCounter
