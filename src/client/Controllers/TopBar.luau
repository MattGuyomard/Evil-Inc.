--!strict
-- Barre du haut Evil Inc. : boutons natifs Roblox (menu, chat ; non modifiables
-- par un jeu) puis notre bouton Paramètres. Les autres éléments natifs sont
-- masqués (le sac à dos reste, le balai en dépend).

local Players = game:GetService("Players")
local StarterGui = game:GetService("StarterGui")

local player = Players.LocalPlayer

local SIZE = 44
local IDLE = Color3.fromRGB(18, 18, 21)
local HOVER = Color3.fromRGB(48, 48, 54)
-- Engrenage fourni avec le client Roblox (contenu local, pas d'asset à importer).
local GEAR = "rbxasset://textures/ui/Settings/MenuBarIcons/GameSettingsTab.png"

local Module = {}

local function setCore(kind: Enum.CoreGuiType, enabled: boolean)
	for _ = 1, 10 do
		local ok = pcall(StarterGui.SetCoreGuiEnabled, StarterGui, kind, enabled)
		if ok then
			return
		end
		task.wait(0.5)
	end
end

function Module.start()
	local UI = script.Parent.Parent:WaitForChild("UI")
	local Kit = require(UI:WaitForChild("Kit")) :: any
	local SettingsMenu = require(script.Parent:WaitForChild("SettingsMenu")) :: any

	setCore(Enum.CoreGuiType.PlayerList, false)
	setCore(Enum.CoreGuiType.EmotesMenu, false)
	setCore(Enum.CoreGuiType.Health, false)

	local gui = Instance.new("ScreenGui")
	gui.Name = "TopBar"
	gui.ResetOnSpawn = false
	gui.DisplayOrder = 15
	gui.ScreenInsets = Enum.ScreenInsets.TopbarSafeInsets
	gui.Parent = player:WaitForChild("PlayerGui")

	local bar = Kit.frame(gui, { Name = "Bar", Size = UDim2.fromScale(1, 1) })
	local layout = Instance.new("UIListLayout")
	layout.FillDirection = Enum.FillDirection.Horizontal
	layout.VerticalAlignment = Enum.VerticalAlignment.Center
	layout.Padding = UDim.new(0, 8)
	layout.Parent = bar
	local padding = Instance.new("UIPadding")
	padding.PaddingLeft = UDim.new(0, 6)
	-- Les boutons natifs (44 px) sont centrés 5 px sous le milieu de la barre (58 px).
	padding.PaddingTop = UDim.new(0, 10)
	padding.Parent = bar

	-- Même gabarit que les boutons natifs : rond sombre de 44 px, icône blanche.
	local function topButton(name: string, image: string, order: number): ImageButton
		local button = Instance.new("ImageButton")
		button.Name = name
		button.LayoutOrder = order
		button.Size = UDim2.fromOffset(SIZE, SIZE)
		button.AutoButtonColor = false
		button.BackgroundColor3 = IDLE
		button.BackgroundTransparency = 0.08
		button.BorderSizePixel = 0
		button.Image = ""
		button.Parent = bar
		local corner = Instance.new("UICorner")
		corner.CornerRadius = UDim.new(1, 0)
		corner.Parent = button
		local icon = Instance.new("ImageLabel")
		icon.Name = "Icon"
		icon.BackgroundTransparency = 1
		icon.AnchorPoint = Vector2.new(0.5, 0.5)
		icon.Position = UDim2.fromScale(0.5, 0.5)
		icon.Size = UDim2.fromOffset(26, 26)
		icon.Image = image
		icon.ImageColor3 = Color3.new(1, 1, 1)
		icon.Parent = button
		button.MouseEnter:Connect(function()
			button.BackgroundColor3 = HOVER
		end)
		button.MouseLeave:Connect(function()
			button.BackgroundColor3 = IDLE
		end)
		return button
	end

	-- Le chat reste le bouton natif de Roblox (CoreGui, non modifiable par un jeu).
	local settingsButton = topButton("Settings", GEAR, 2)
	settingsButton.Activated:Connect(function()
		SettingsMenu.toggle()
	end)
end

return Module
