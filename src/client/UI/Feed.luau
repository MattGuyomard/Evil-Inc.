--!strict
-- Fil de notifications en haut au centre : toasts et cartes de récompense
-- partagent une seule colonne, rangée sous le bandeau de carrière sur
-- ordinateur et en haut de l'écran en tactile (le bandeau est alors en bas).
-- Les éléments s'empilent dans l'ordre d'arrivée et repoussent les suivants
-- en douceur ; leur retrait referme l'espace.

local Players = game:GetService("Players")
local UserInputService = game:GetService("UserInputService")

local ClientSettings = require(script.Parent.ClientSettings)
local CopperKit = require(script.Parent.CopperKit)
local Motion = require(script.Parent.Motion)
local Theme = require(script.Parent.Theme)

local WIDTH = 480
local MAX_ITEMS = 6

type Entry = { holder: Frame, kind: string, dismiss: () -> () }

local Feed = {}
Feed.WIDTH = WIDTH

local gui: ScreenGui? = nil
local column: Frame? = nil
local columnScale: UIScale? = nil
local anchor: GuiObject? = nil
local anchorConnections: { RBXScriptConnection } = {}
local entries: { Entry } = {}
local order = 0

local function layout()
	local screen, frame, scale = gui, column, columnScale
	if not screen or not frame or not scale then
		return
	end
	local viewport = screen.AbsoluteSize
	if viewport.X <= 0 then
		return
	end
	local settings = ClientSettings.get()
	local touch = CopperKit.touchLayout(viewport)
	local desired = if touch
		then math.clamp(0.62 * CopperKit.touchFactor(viewport), 0.5, 1.1) * settings.UiScale
		else CopperKit.desktopScale(viewport) * settings.UiScale
	scale.Scale = math.max(0.4, math.min(desired, (viewport.X - 24) / WIDTH))
	local top = 10
	local hud = anchor
	-- bandeau de carrière en haut (ordinateur) : la colonne commence dessous
	if hud and hud.Parent and hud.Visible and hud.AnchorPoint.Y == 0 then
		top = hud.AbsolutePosition.Y + hud.AbsoluteSize.Y + 8
	end
	frame.Position = UDim2.new(0.5, 0, 0, math.max(6, top))
end

local function ensure(): Frame
	if column then
		return column
	end
	local screen = Instance.new("ScreenGui")
	screen.Name = "Feed"
	screen.ResetOnSpawn = false
	screen.IgnoreGuiInset = false
	screen.DisplayOrder = Theme.Layers.feed
	screen.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
	screen.Parent = Players.LocalPlayer:WaitForChild("PlayerGui")
	local frame = Instance.new("Frame")
	frame.Name = "Column"
	frame.AnchorPoint = Vector2.new(0.5, 0)
	frame.BackgroundTransparency = 1
	frame.Size = UDim2.fromOffset(WIDTH, 0)
	frame.AutomaticSize = Enum.AutomaticSize.Y
	frame.Parent = screen
	local list = Instance.new("UIListLayout")
	list.Padding = UDim.new(0, Theme.Space.s)
	list.HorizontalAlignment = Enum.HorizontalAlignment.Center
	list.SortOrder = Enum.SortOrder.LayoutOrder
	list.Parent = frame
	local scale = Instance.new("UIScale")
	scale.Parent = frame
	gui, column, columnScale = screen, frame, scale
	screen:GetPropertyChangedSignal("AbsoluteSize"):Connect(layout)
	ClientSettings.Changed:Connect(layout)
	UserInputService:GetPropertyChangedSignal("PreferredInput"):Connect(layout)
	layout()
	return frame
end

-- Bandeau sous lequel la colonne se range (CareerHud).
function Feed.setAnchor(hud: GuiObject)
	for _, connection in anchorConnections do
		connection:Disconnect()
	end
	anchor = hud
	anchorConnections = {
		hud:GetPropertyChangedSignal("AbsolutePosition"):Connect(layout),
		hud:GetPropertyChangedSignal("AbsoluteSize"):Connect(layout),
		hud:GetPropertyChangedSignal("Visible"):Connect(layout),
	}
	ensure()
	layout()
end

-- Ajoute `content` (taille de référence `size`) en bas de la colonne. `kind`
-- distingue les toasts des cartes : au-delà de MAX_ITEMS, le plus ancien
-- toast part en premier. Renvoie la fonction de retrait.
function Feed.add(content: GuiObject, size: Vector2, kind: string?): () -> ()
	local frame = ensure()
	order += 1
	local holder = Instance.new("Frame")
	holder.Name = "Slot"
	holder.BackgroundTransparency = 1
	holder.LayoutOrder = order
	holder.Size = UDim2.fromOffset(size.X, 0)
	holder.Parent = frame
	content.AnchorPoint = Vector2.new(0.5, 0)
	content.Position = UDim2.new(0.5, 0, 0, -14)
	content.Size = UDim2.fromOffset(size.X, size.Y)
	content.Parent = holder
	if content:IsA("CanvasGroup") then
		content.GroupTransparency = 1
		Motion.tween(content, Theme.Motion.fast, { GroupTransparency = 0 })
	end
	Motion.tween(holder, Theme.Motion.fast, { Size = UDim2.fromOffset(size.X, size.Y) })
	Motion.tween(content, Theme.Motion.medium, { Position = UDim2.new(0.5, 0, 0, 0) }, Enum.EasingStyle.Back)

	local gone = false
	local entry: Entry
	local function dismiss()
		if gone then
			return
		end
		gone = true
		local index = table.find(entries, entry)
		if index then
			table.remove(entries, index)
		end
		if content:IsA("CanvasGroup") then
			Motion.tween(content, Theme.Motion.fast, { GroupTransparency = 1 })
		end
		Motion.tween(content, Theme.Motion.fast, { Position = UDim2.new(0.5, 0, 0, -10) }, Enum.EasingStyle.Quad, Enum.EasingDirection.In)
		local collapse = Motion.tween(holder, Theme.Motion.medium, { Size = UDim2.fromOffset(size.X, 0) })
		collapse.Completed:Once(function()
			holder:Destroy()
		end)
	end
	entry = { holder = holder, kind = kind or "toast", dismiss = dismiss }
	table.insert(entries, entry)
	if #entries > MAX_ITEMS then
		for _, other in entries do
			if other.kind == "toast" and other ~= entry then
				other.dismiss()
				break
			end
		end
	end
	return dismiss
end

-- Nombre de cartes de récompense affichées (les toasts peuvent patienter).
function Feed.count(kind: string): number
	local count = 0
	for _, entry in entries do
		if entry.kind == kind then
			count += 1
		end
	end
	return count
end

return Feed
