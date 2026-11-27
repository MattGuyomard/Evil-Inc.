--!strict
-- Applications du terminal de bureau (Workstation) : Mail, Catalog, Quotes.
-- Une pastille rouge « 1 » marque l'application qui a une tâche en attente
-- (attribut DeskTask posé par le serveur). Cliquer une application demande au
-- serveur de l'ouvrir (remote DeskTask) ; le panneau de tâche s'affiche
-- par-dessus le terminal.

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local TweenService = game:GetService("TweenService")

local Remotes = require(ReplicatedStorage.Shared.Remotes)
local TaskCatalog = require(ReplicatedStorage.Shared.TaskCatalog)
local Kit = require(script.Parent.Kit)
local CopperKit = require(script.Parent.CopperKit)

local APPS = {
	{ id = "mail", label = "Mail", glyph = "@", color = Color3.fromRGB(60, 120, 200) },
	{ id = "catalog", label = "Catalog", glyph = "$", color = Color3.fromRGB(200, 150, 40) },
	{ id = "quotes", label = "Quotes", glyph = "%", color = Color3.fromRGB(70, 160, 90) },
	{ id = "ledger", label = "Ledger", glyph = "#", color = Color3.fromRGB(130, 80, 170) },
	{ id = "legal", label = "Legal", glyph = "§", color = Color3.fromRGB(170, 60, 50) },
	{ id = "hr", label = "HR", glyph = "&", color = Color3.fromRGB(217, 117, 168) },
	{ id = "board", label = "Board", glyph = "B", color = Color3.fromRGB(212, 175, 55) },
}

local DeskApps = {}

function DeskApps.mount(desktop: GuiObject)
	local player = Players.LocalPlayer
	local remote = Remotes.event("DeskTask")
	local column = Instance.new("Frame")
	column.Name = "Apps"
	column.BackgroundTransparency = 1
	column.Position = UDim2.fromOffset(18, 18)
	column.Size = UDim2.fromOffset(96, 820)
	column.ZIndex = 5
	column.Parent = desktop
	local list = Instance.new("UIListLayout")
	list.Padding = UDim.new(0, 12)
	list.SortOrder = Enum.SortOrder.LayoutOrder
	list.Parent = column

	local badges: { [string]: Frame } = {}
	for order, app in APPS do
		local button = Instance.new("TextButton")
		button.Name = app.label
		button.LayoutOrder = order
		button.Size = UDim2.fromOffset(96, 98)
		button.BackgroundTransparency = 1
		button.Text = ""
		button.ZIndex = 5
		button.Parent = column
		local tile = CopperKit.round(button, "Tile", Vector2.new(14, 0), Vector2.new(68, 68), app.color, 14, 6)
		CopperKit.stroke(tile, Color3.fromRGB(16, 20, 16), 3)
		local shine = Instance.new("UIGradient")
		shine.Rotation = 90
		shine.Color = ColorSequence.new(Color3.new(1, 1, 1), Color3.fromRGB(170, 170, 170))
		shine.Parent = tile
		local glyph = CopperKit.label(tile, app.glyph, 40, Vector2.zero, 68, 66, Kit.titleFont(), 7, Enum.TextXAlignment.Center)
		glyph.TextColor3 = Color3.new(1, 1, 1)
		local name = CopperKit.label(button, app.label, 18, Vector2.new(0, 70), 96, 24, Kit.titleFont(), 6, Enum.TextXAlignment.Center)
		name.TextColor3 = Color3.fromRGB(230, 240, 220)
		local badge = CopperKit.round(button, "Badge", Vector2.new(62, -6), Vector2.new(26, 26), Color3.fromRGB(220, 40, 30), 13, 8)
		CopperKit.stroke(badge, Color3.new(1, 1, 1), 2)
		CopperKit.label(badge, "1", 18, Vector2.zero, 26, 26, Kit.titleFont(), 9, Enum.TextXAlignment.Center)
		badge.Visible = false
		badges[app.id] = badge
		local scale = Instance.new("UIScale")
		scale.Parent = button
		button.MouseEnter:Connect(function() TweenService:Create(scale, TweenInfo.new(0.08), { Scale = 1.06 }):Play() end)
		button.MouseLeave:Connect(function() TweenService:Create(scale, TweenInfo.new(0.08), { Scale = 1 }):Play() end)
		button.Activated:Connect(function()
			scale.Scale = 0.92
			TweenService:Create(scale, TweenInfo.new(0.12), { Scale = 1 }):Play()
			remote:FireServer(app.id)
		end)
	end

	local pulse: Tween? = nil
	local function refresh()
		local current = player:GetAttribute("DeskTask")
		local definition = if typeof(current) == "string" then TaskCatalog.get(current) else nil
		local app = if definition then definition.deskApp else nil
		for appId, badge in badges do
			badge.Visible = app == appId
		end
		if pulse then pulse:Cancel() end
		local badge = if app then badges[app] else nil
		if badge then
			badge.Size = UDim2.fromOffset(30, 30)
			pulse = TweenService:Create(badge, TweenInfo.new(0.5, Enum.EasingStyle.Sine, Enum.EasingDirection.InOut, -1, true),
				{ Size = UDim2.fromOffset(24, 24) })
			pulse:Play()
		end
	end
	player:GetAttributeChangedSignal("DeskTask"):Connect(refresh)
	refresh()
end

return DeskApps
