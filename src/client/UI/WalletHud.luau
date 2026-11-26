--!strict
-- Tableau de bord économique (bas gauche). Les valeurs affichées viennent du serveur.
-- Rendu dessiné en Frames (aucune image) d'après la maquette : cadre cuivre
-- octogonal sur fond bois, trois lignes cerclées de cuivre (Wallet, Company funds,
-- Energy), badge doré « $ » et pastille dorée octogonale pour le solde.
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local UserInputService = game:GetService("UserInputService")

local GameConfig = require(ReplicatedStorage.Shared.GameConfig)
local ClientSettings = require(script.Parent.ClientSettings)
local Kit = require(script.Parent.Kit)
local CopperKit = require(script.Parent.CopperKit)

local WIDTH, HEIGHT = CopperKit.WalletSize.X, CopperKit.WalletSize.Y

local K = CopperKit.Colors
local COPPER_DARK = K.copperDark
local ROW = K.row
local ROW_WALLET_TOP = K.greenTop
local ROW_WALLET_BOTTOM = K.greenBottom
local GOLD_LIGHT = K.goldLight
local GOLD = K.gold
local GOLD_RIM = K.goldRim
local BROWN_INK = K.brownInk
local ORANGE = K.orange
local MINT = K.mint
local LOW = Color3.fromRGB(241, 126, 88)
local MID = Color3.fromRGB(245, 208, 128)

local WalletHud = {}

local function formatAmount(value: number): string
	local digits = string.format("%.0f", value):reverse():gsub("(%d%d%d)", "%1,")
	return GameConfig.Currency.symbol .. digits:reverse():gsub("^,", "")
end

local plain = CopperKit.plain
local octagon = CopperKit.octagon
local round = CopperKit.round
local label = CopperKit.label

-- Ligne cerclée de cuivre sur toute la largeur du panneau
local function row(parent: Instance, name: string, y: number, height: number, fill: Color3): Frame
	return CopperKit.cell(parent, name, Vector2.new(14, y), Vector2.new(WIDTH - 28, height), fill, 9)
end

function WalletHud.mount(gui: ScreenGui, missions: GuiObject)
	local player = Players.LocalPlayer
	local currencyAttribute = GameConfig.Attributes.currency
	local root = Kit.frame(gui, { Name = "WalletHud", Visible = false })
	local scale = Instance.new("UIScale")
	scale.Parent = root
	local titleFont = Kit.titleFont()
	local labelFont = Kit.labelFont()

	-- Cadre cuivre en relief puis fond bois
	CopperKit.board(root, Vector2.new(WIDTH, HEIGHT), 12)

	-- Wallet
	local wallet = row(root, "Wallet", 17, 45, Color3.new(1, 1, 1))
	local walletGradient = Instance.new("UIGradient")
	walletGradient.Rotation = 90
	walletGradient.Color = ColorSequence.new(ROW_WALLET_TOP, ROW_WALLET_BOTTOM)
	walletGradient.Parent = wallet
	local glint = plain(wallet, "Glint", Vector2.new(6, 1), Vector2.new(WIDTH - 46, 1), Color3.fromRGB(110, 210, 150), 5)
	glint.BackgroundTransparency = 0.35
	CopperKit.stripes(wallet, Vector2.new(150, 0), 39, 5)
	-- badge doré « $ » (pancarte avec pointe)
	local badge = octagon(wallet, "Badge", Vector2.new(9, 6), Vector2.new(28, 24), 4, GOLD_LIGHT, 6, { GOLD_RIM, GOLD_LIGHT })
	local tip = plain(badge, "Tip", Vector2.new(14, 24), Vector2.new(7, 7), GOLD_LIGHT, 6)
	tip.AnchorPoint = Vector2.new(0.5, 0.5)
	tip.Rotation = 45
	local dollar = label(badge, "$", 22, Vector2.new(0, -1), 28, 26, Font.new(Kit.labelFont().Family, Enum.FontWeight.Heavy), 7,
		Enum.TextXAlignment.Center)
	dollar.TextColor3 = ORANGE
	local dollarStroke = dollar:FindFirstChildOfClass("UIStroke")
	if dollarStroke then dollarStroke:Destroy() end
	label(wallet, "Wallet", 29, Vector2.new(44, 0), 100, 39, titleFont, 6)
	-- pastille dorée octogonale du solde
	local pill = octagon(wallet, "Amount", Vector2.new(WIDTH - 34 - 76, 5), Vector2.new(70, 29), 6, GOLD_RIM, 6)
	octagon(pill, "Face", Vector2.new(2, 2), Vector2.new(66, 25), 5, GOLD, 7, { GOLD_LIGHT, GOLD })
	local amount = label(pill, "", 22, Vector2.new(2, 1), 66, 27, titleFont, 8, Enum.TextXAlignment.Center)
	amount.Name = "EvilBucks"
	amount.TextScaled = true
	local amountStroke = amount:FindFirstChildOfClass("UIStroke") :: UIStroke
	amountStroke.Color = BROWN_INK
	amountStroke.Thickness = 1.5
	amountStroke.Transparency = 0
	local amountSize = Instance.new("UITextSizeConstraint")
	amountSize.MinTextSize = 10
	amountSize.MaxTextSize = 27
	amountSize.Parent = amount
	local padding = Instance.new("UIPadding")
	padding.PaddingLeft = UDim.new(0, 3)
	padding.PaddingRight = UDim.new(0, 3)
	padding.Parent = amount

	-- Company funds
	local company = row(root, "CompanyFunds", 67, 30, ROW)
	label(company, "Company funds", 21, Vector2.new(10, 0), 150, 24, labelFont, 6)
	label(company, "Soon", 21, Vector2.new(WIDTH - 34 - 70, 0), 60, 24, labelFont, 6, Enum.TextXAlignment.Right)

	-- Energy : 10 segments
	local energy = row(root, "Energy", 102, 30, ROW)
	label(energy, "Energy", 21, Vector2.new(10, 0), 70, 24, labelFont, 6)
	local trackRim = round(energy, "TrackRim", Vector2.new(82, 4), Vector2.new(WIDTH - 34 - 90, 16), COPPER_DARK, 5, 6)
	local track = round(trackRim, "Track", Vector2.new(1, 1), Vector2.new(WIDTH - 34 - 92, 14), Color3.fromRGB(20, 26, 20), 4, 7)
	local segments: { Frame } = {}
	local segmentWidth = (track.Size.X.Offset - 4 - 9 * 2) / 10
	for index = 0, 9 do
		local slot = plain(track, "Slot", Vector2.new(2 + index * (segmentWidth + 2), 2), Vector2.new(segmentWidth, 10),
			Color3.fromRGB(50, 58, 50), 8)
		segments[index + 1] = plain(slot, "Fill", Vector2.zero, Vector2.new(segmentWidth, 10), MINT, 9)
		local shine = Instance.new("UIGradient")
		shine.Rotation = 90
		shine.Color = ColorSequence.new(Color3.new(1, 1, 1), Color3.fromRGB(200, 200, 200))
		shine.Parent = segments[index + 1]
	end
	local function layout()
		local settings = ClientSettings.get()
		-- En tactile, le stick et le saut occupent le bas : portefeuille en haut à
		-- gauche, réduit ; le bouton Missions se place dessous (CareerHud).
		local viewport = gui.AbsoluteSize
		local touch = CopperKit.touchLayout(viewport)
		scale.Scale = if touch then CopperKit.TouchWalletScale * CopperKit.touchFactor(viewport) * settings.UiScale
			else math.min(CopperKit.desktopScale(viewport) * settings.UiScale, math.max(0.1, (viewport.X - 30) / WIDTH))
		root.Size = UDim2.fromOffset(WIDTH, HEIGHT)
		root.AnchorPoint = Vector2.new(0, if touch then 0 else 1)
		root.Position = if touch then UDim2.fromOffset(12, 8) else UDim2.new(0, 18, 1, -20)
		root.Visible = not settings.HideHud and typeof(player:GetAttribute(currencyAttribute)) == "number"
	end

	local function refreshBalance()
		local balance = player:GetAttribute(currencyAttribute)
		amount.Text = if typeof(balance) == "number" then formatAmount(balance) else ""
		layout()
	end

	local function refreshEnergy()
		local value = player:GetAttribute(GameConfig.Attributes.energy)
		local fraction = if typeof(value) == "number" then math.clamp(value / GameConfig.Energy.max, 0, 1) else 0
		local color = if fraction <= 0.2 then LOW elseif fraction <= 0.45 then MID else MINT
		for index, fill in segments do
			fill.BackgroundColor3 = color
			fill.Size = UDim2.fromOffset(segmentWidth * math.clamp(fraction * #segments - index + 1, 0, 1), 10)
		end
	end

	player:GetAttributeChangedSignal(currencyAttribute):Connect(refreshBalance)
	player:GetAttributeChangedSignal(GameConfig.Attributes.energy):Connect(refreshEnergy)
	UserInputService:GetPropertyChangedSignal("PreferredInput"):Connect(layout)
	gui:GetPropertyChangedSignal("AbsoluteSize"):Connect(layout)
	local _ = missions
	ClientSettings.Changed:Connect(layout)
	refreshBalance()
	refreshEnergy()
end

return WalletHud
