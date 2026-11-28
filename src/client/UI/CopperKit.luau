--!strict
-- Primitives du style « cuivre et bois » des HUD (portefeuille, carrière).
-- Tout est dessiné en Frames : octogones à coins coupés, lignes cerclées de
-- cuivre, textes crème légèrement ombrés.

local CopperKit = {}

CopperKit.Colors = table.freeze({
	copperLight = Color3.fromRGB(236, 178, 140),
	copper = Color3.fromRGB(196, 128, 92),
	copperDark = Color3.fromRGB(120, 66, 42),
	wood = Color3.fromRGB(74, 30, 20),
	woodDark = Color3.fromRGB(52, 20, 14),
	row = Color3.fromRGB(26, 40, 32),
	greenTop = Color3.fromRGB(40, 92, 70),
	greenBottom = Color3.fromRGB(24, 62, 48),
	cream = Color3.fromRGB(240, 226, 192),
	goldLight = Color3.fromRGB(255, 196, 70),
	gold = Color3.fromRGB(226, 138, 22),
	goldRim = Color3.fromRGB(255, 222, 130),
	goldText = Color3.fromRGB(255, 200, 70),
	brownInk = Color3.fromRGB(70, 34, 10),
	orange = Color3.fromRGB(240, 110, 20),
	mint = Color3.fromRGB(126, 228, 176),
	white = Color3.new(1, 1, 1),
})
local C = CopperKit.Colors

-- Portefeuille en tactile : coin haut gauche, réduit. Le menu se place dessous.
CopperKit.WalletSize = Vector2.new(300, 152)
CopperKit.TouchWalletScale = 0.55
CopperKit.TouchWalletOrigin = Vector2.new(12, 8)

-- Disposition tactile (portefeuille en haut, bandeau compact en bas) : appareil
-- tactile ET (entrée tactile active OU écran dont le petit côté < 1050 px).
-- Le critère d'écran évite la bascule PC/mobile quand l'entrée active change
-- (clavier dans l'émulateur, souris branchée sur tablette) ; un PC portable
-- tactile garde la disposition PC tant que la souris est l'entrée principale.
function CopperKit.touchLayout(viewport: Vector2): boolean
	local UserInputService = game:GetService("UserInputService")
	if not UserInputService.TouchEnabled then
		return false
	end
	local preferred = UserInputService.PreferredInput
	if preferred == Enum.PreferredInput.Gamepad or preferred == Enum.PreferredInput.MicroGamepad then
		return false
	end
	return preferred == Enum.PreferredInput.Touch or math.min(viewport.X, viewport.Y) < 1050
end

-- Échelle PC : les HUD sont dessinés pour 1920 × 1080 (taille validée) et suivent
-- la taille réelle de l'écran, pour garder les mêmes proportions sur une
-- fenêtre plus petite ou un portable.
function CopperKit.desktopScale(viewport: Vector2): number
	-- taille de l'écran entier (la zone d'un ScreenGui exclut la barre Roblox)
	local camera = workspace.CurrentCamera
	local screen = if camera then camera.ViewportSize else viewport
	return math.clamp(math.min(screen.X / 1920, screen.Y / 1080), 0.45, 1.5)
end

-- Agrandissement tactile selon la hauteur d'écran : 1 sur téléphone, jusqu'à
-- 1,8 sur grande tablette (les HUD tactiles restent lisibles sur iPad).
function CopperKit.touchFactor(viewport: Vector2): number
	-- plus petit côté : même facteur en portrait et en paysage
	return math.clamp(math.min(viewport.X, viewport.Y) / 400, 1, 1.8)
end

function CopperKit.plain(
	parent: Instance,
	name: string,
	position: Vector2,
	size: Vector2,
	color: Color3,
	z: number
): Frame
	local frame = Instance.new("Frame")
	frame.Name = name
	frame.BorderSizePixel = 0
	frame.BackgroundColor3 = color
	frame.Position = UDim2.fromOffset(position.X, position.Y)
	frame.Size = UDim2.fromOffset(size.X, size.Y)
	frame.ZIndex = z
	frame.Parent = parent
	return frame
end
local plain = CopperKit.plain

-- Octogone (coins coupés à 45°) : deux rectangles en croix + un carré tourné
-- par coin, dont l'arête extérieure forme exactement le chanfrein.
-- `gradient` = { haut, bas } : dégradé vertical continu entre les morceaux.
function CopperKit.octagon(
	parent: Instance,
	name: string,
	position: Vector2,
	size: Vector2,
	chamfer: number,
	color: Color3,
	z: number,
	gradient: { Color3 }?
): Frame
	local holder = Instance.new("Frame")
	holder.Name = name
	holder.BackgroundTransparency = 1
	holder.Position = UDim2.fromOffset(position.X, position.Y)
	holder.Size = UDim2.fromOffset(size.X, size.Y)
	holder.ZIndex = z
	holder.Parent = parent
	local pieces = {
		plain(holder, "H", Vector2.new(0, chamfer), Vector2.new(size.X, size.Y - 2 * chamfer), color, z),
		plain(holder, "V", Vector2.new(chamfer, 0), Vector2.new(size.X - 2 * chamfer, size.Y), color, z),
	}
	local side = chamfer * math.sqrt(2)
	for _, corner in
		{
			Vector2.new(chamfer, chamfer),
			Vector2.new(size.X - chamfer, chamfer),
			Vector2.new(chamfer, size.Y - chamfer),
			Vector2.new(size.X - chamfer, size.Y - chamfer),
		}
	do
		local square = plain(holder, "Corner", corner, Vector2.new(side, side), color, z)
		square.AnchorPoint = Vector2.new(0.5, 0.5)
		square.Rotation = 45
		table.insert(pieces, square)
	end
	if gradient then
		local top, bottom = gradient[1], gradient[2]
		for _, piece in pieces do
			if piece.Rotation == 0 then
				local y0 = piece.Position.Y.Offset / size.Y
				local y1 = (piece.Position.Y.Offset + piece.Size.Y.Offset) / size.Y
				piece.BackgroundColor3 = C.white
				local g = Instance.new("UIGradient")
				g.Rotation = 90
				g.Color = ColorSequence.new(top:Lerp(bottom, y0), top:Lerp(bottom, y1))
				g.Parent = piece
			else
				piece.BackgroundColor3 = top:Lerp(bottom, piece.Position.Y.Offset / size.Y)
			end
		end
	end
	return holder
end
local octagon = CopperKit.octagon

function CopperKit.round(
	parent: Instance,
	name: string,
	position: Vector2,
	size: Vector2,
	color: Color3,
	radius: number,
	z: number
): Frame
	local frame = plain(parent, name, position, size, color, z)
	local corner = Instance.new("UICorner")
	corner.CornerRadius = UDim.new(0, radius)
	corner.Parent = frame
	return frame
end
local round = CopperKit.round

function CopperKit.stroke(frame: GuiObject, color: Color3, thickness: number, transparency: number?): UIStroke
	local s = Instance.new("UIStroke")
	s.Color = color
	s.Thickness = thickness
	s.Transparency = transparency or 0
	s.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
	s.Parent = frame
	return s
end

function CopperKit.gradient(frame: GuiObject, top: Color3, bottom: Color3)
	frame.BackgroundColor3 = C.white
	local g = Instance.new("UIGradient")
	g.Rotation = 90
	g.Color = ColorSequence.new(top, bottom)
	g.Parent = frame
end

function CopperKit.label(
	parent: Instance,
	text: string,
	size: number,
	position: Vector2,
	width: number,
	height: number,
	font: Font,
	z: number,
	alignment: Enum.TextXAlignment?
): TextLabel
	local t = Instance.new("TextLabel")
	t.BackgroundTransparency = 1
	t.Text = text
	t.FontFace = font
	t.TextSize = size
	t.TextColor3 = C.cream
	t.TextXAlignment = alignment or Enum.TextXAlignment.Left
	t.Position = UDim2.fromOffset(position.X, position.Y)
	t.Size = UDim2.fromOffset(width, height)
	t.ZIndex = z
	t.Parent = parent
	local shadow = Instance.new("UIStroke")
	shadow.Color = Color3.fromRGB(16, 12, 8)
	shadow.Thickness = 1
	shadow.Transparency = 0.45
	shadow.Parent = t
	return t
end

-- Grand cadre : ombre portée, liseré cuivre en relief, fond bois.
function CopperKit.board(root: Instance, size: Vector2, chamfer: number)
	local shadow = octagon(root, "Shadow", Vector2.new(2, 3), size, chamfer, Color3.new(0, 0, 0), 1)
	for _, piece in shadow:GetChildren() do
		(piece :: Frame).BackgroundTransparency = 0.55
	end
	octagon(root, "Rim", Vector2.zero, size, chamfer, C.copper, 1, { C.copperLight, C.copperDark })
	octagon(root, "RimInner", Vector2.new(4, 4), size - Vector2.new(8, 8), chamfer - 2, C.copperDark, 2)
	octagon(root, "Wood", Vector2.new(6, 6), size - Vector2.new(12, 12), chamfer - 3, C.wood, 2, { C.wood, C.woodDark })
end

-- Case cerclée de cuivre (bord clair en haut, sombre en bas) ; renvoie l'intérieur.
function CopperKit.cell(
	parent: Instance,
	name: string,
	position: Vector2,
	size: Vector2,
	fill: Color3,
	radius: number,
	rim: { Color3 }?
): Frame
	local outer = round(parent, name, position, size, C.white, radius, 3)
	local colors = rim or { C.copperLight, C.copperDark }
	local g = Instance.new("UIGradient")
	g.Rotation = 90
	g.Color = ColorSequence.new(colors[1], colors[2])
	g.Parent = outer
	local inner = round(outer, "Fill", Vector2.new(3, 3), size - Vector2.new(6, 6), fill, math.max(radius - 2, 2), 4)
	CopperKit.stroke(inner, Color3.fromRGB(12, 16, 12), 1)
	return inner
end

-- Trois rayures diagonales claires (décor des cases vertes)
function CopperKit.stripes(parent: Instance, position: Vector2, height: number, z: number)
	local holder = Instance.new("Frame")
	holder.Name = "Stripes"
	holder.BackgroundTransparency = 1
	holder.ClipsDescendants = true
	holder.Position = UDim2.fromOffset(position.X, position.Y)
	holder.Size = UDim2.fromOffset(60, height)
	holder.ZIndex = z
	holder.Parent = parent
	for i = 0, 2 do
		local bar = plain(
			holder,
			"Stripe",
			Vector2.new(22 + i * 11, height / 2),
			Vector2.new(6, height * 1.8),
			Color3.fromRGB(120, 170, 140),
			z
		)
		bar.AnchorPoint = Vector2.new(0.5, 0.5)
		bar.Rotation = 30
		bar.BackgroundTransparency = 0.6
	end
end

return CopperKit
