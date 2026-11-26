--!strict
-- Mise à l'échelle des BillboardGui (bulles de tâches, repère de guidage,
-- « Your desk », titres au-dessus des têtes…) selon la taille de l'écran.
-- Ces bulles sont dimensionnées en pixels fixes : sur un petit écran de
-- téléphone, elles occupaient une grande partie de la vue. Facteur = petit côté
-- de l'écran / 720, borné entre 0,55 et 1 (PC et tablettes inchangés).
-- Chaque billboard garde sa taille d'origine (attribut BaseSize) ; un UIScale
-- réduit son contenu. Un billboard peut s'exclure avec l'attribut NoAutoScale.

local Players = game:GetService("Players")

local Module = {}

local MIN_FACTOR, MAX_FACTOR = 0.55, 1
local REFERENCE = 720

local tracked: { [BillboardGui]: boolean } = {}

local function factor(): number
	local camera = workspace.CurrentCamera
	local viewport = if camera then camera.ViewportSize else Vector2.new(1280, 720)
	return math.clamp(math.min(viewport.X, viewport.Y) / REFERENCE, MIN_FACTOR, MAX_FACTOR)
end

local function apply(billboard: BillboardGui, f: number)
	if billboard:GetAttribute("NoAutoScale") then
		return
	end
	local base = billboard:GetAttribute("BaseSize")
	if typeof(base) ~= "UDim2" then
		base = billboard.Size
		billboard:SetAttribute("BaseSize", base)
	end
	local size = base :: UDim2
	billboard.Size = UDim2.new(size.X.Scale, size.X.Offset * f, size.Y.Scale, size.Y.Offset * f)
	local scale = billboard:FindFirstChild("AutoScale")
	if not scale then
		local created = Instance.new("UIScale")
		created.Name = "AutoScale"
		created.Parent = billboard
		scale = created
	end
	(scale :: UIScale).Scale = f
end

local function track(item: Instance)
	if item:IsA("BillboardGui") and not tracked[item] then
		tracked[item] = true
		-- laisse le créateur finir de remplir le billboard avant de lire sa taille
		task.defer(function()
			if item.Parent then
				apply(item, factor())
			end
		end)
		item.Destroying:Once(function()
			tracked[item] = nil
		end)
	end
end

function Module.start()
	local playerGui = Players.LocalPlayer:WaitForChild("PlayerGui")
	for _, root in { playerGui, workspace } do
		for _, item in root:GetDescendants() do
			track(item)
		end
		root.DescendantAdded:Connect(track)
	end
	-- bulles de discussion (Roblox bubble chat, utilisées par les PNJ)
	local TextChatService = game:GetService("TextChatService")
	local bubble = TextChatService:FindFirstChildOfClass("BubbleChatConfiguration")
	local bubbleBase = if bubble then bubble.TextSize else 16
	local function scaleBubbles(f: number)
		if bubble then
			bubble.TextSize = math.max(10, math.floor(bubbleBase * f + 0.5))
		end
	end
	scaleBubbles(factor())

	local last = factor()
	local function refresh()
		local f = factor()
		if math.abs(f - last) < 0.01 then
			return
		end
		last = f
		scaleBubbles(f)
		for billboard in tracked do
			if billboard.Parent then
				apply(billboard, f)
			end
		end
	end
	local function watchCamera()
		local camera = workspace.CurrentCamera
		if camera then
			camera:GetPropertyChangedSignal("ViewportSize"):Connect(refresh)
		end
		refresh()
	end
	workspace:GetPropertyChangedSignal("CurrentCamera"):Connect(watchCamera)
	watchCamera()
end

return Module
