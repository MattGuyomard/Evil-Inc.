--!strict
-- Les clients interpellent l'horloge serveur. Aucun décompte n'est répliqué par image.
local CollectionService = game:GetService("CollectionService")
local RunService = game:GetService("RunService")

local RED = Color3.fromHex("D95C4B")
local ORANGE = Color3.fromHex("DE9A42")
local GREEN = Color3.fromHex("72C47B")

type Meter = { fill: Frame, timer: TextLabel }
local Controller = {}

local function mount(model: Instance): Meter?
	local head = model:FindFirstChild("Head")
	local identity = head and head:FindFirstChild("Identity")
	if not identity or not identity:IsA("BillboardGui") then return nil end
	local role = identity:FindFirstChild("Role")
	local activity = identity:FindFirstChild("Activity")
	if role and role:IsA("TextLabel") then role.Visible = false end
	if activity and activity:IsA("TextLabel") then activity.Visible = false end

	local track = Instance.new("Frame")
	track.Name = "Patience"
	track.AnchorPoint = Vector2.new(0.5, 0)
	track.Position = UDim2.new(0.5, 0, 0, 28)
	track.Size = UDim2.fromOffset(109, 8)
	track.BorderSizePixel = 0
	track.BackgroundColor3 = Color3.fromHex("281F1D")
	track.Parent = identity
	local border = Instance.new("UIStroke")
	border.Color = Color3.fromHex("DEC795")
	border.Thickness = 1
	border.Parent = track
	local fill = Instance.new("Frame")
	fill.Name = "Fill"
	fill.BorderSizePixel = 0
	fill.Size = UDim2.fromScale(1, 1)
	fill.Parent = track
	local timer = Instance.new("TextLabel")
	timer.Name = "Timer"
	timer.Size = UDim2.new(1, 0, 0, 20)
	timer.Position = UDim2.fromOffset(0, 38)
	timer.BackgroundTransparency = 1
	timer.Text = ""
	timer.TextColor3 = Color3.fromHex("F4E7D1")
	timer.TextStrokeTransparency = 0.2
	timer.Font = Enum.Font.GothamBold
	timer.TextSize = 13
	timer.Parent = identity
	return { fill = fill, timer = timer }
end

function Controller.start()
	local tag = "OfficeVisitor"
	local visitors: { [Instance]: boolean } = {}
	local meters: { [Instance]: Meter } = {}
	local function add(model: Instance) visitors[model] = true end
	CollectionService:GetInstanceAddedSignal(tag):Connect(add)
	CollectionService:GetInstanceRemovedSignal(tag):Connect(function(model)
		visitors[model] = nil
		local meter = meters[model]
		if meter then
			local track = meter.fill.Parent
			if track then track:Destroy() end
			meter.timer:Destroy()
			meters[model] = nil
		end
	end)
	for _, model in CollectionService:GetTagged(tag) do add(model) end

	local elapsed = 0
	RunService.Heartbeat:Connect(function(dt)
		elapsed += dt
		if elapsed < 0.1 then return end
		elapsed = 0
		local now = workspace:GetServerTimeNow()
		for model in visitors do
			local deadline = model:GetAttribute("PatienceDeadline")
			local duration = model:GetAttribute("PatienceDuration")
			if typeof(deadline) ~= "number" or typeof(duration) ~= "number" or duration <= 0 then continue end
			local meter = meters[model]
			if not meter or not meter.timer:IsDescendantOf(model) then
				meter = mount(model)
				meters[model] = meter
			end
			if not meter then continue end
			local remaining = math.max(0, deadline - now)
			local fraction = math.clamp(remaining / duration, 0, 1)
			meter.fill.Size = UDim2.fromScale(fraction, 1)
			meter.fill.BackgroundColor3 = if fraction > 0.5 then ORANGE:Lerp(GREEN, 2 * fraction - 1) else RED:Lerp(ORANGE, 2 * fraction)
			local seconds = math.ceil(remaining)
			meter.timer.Text = ("%d:%02d"):format(math.floor(seconds / 60), seconds % 60)
			meter.timer.TextColor3 = if fraction < 0.26 then RED else Color3.fromHex("F4E7D1")
		end
	end)
end

return Controller
