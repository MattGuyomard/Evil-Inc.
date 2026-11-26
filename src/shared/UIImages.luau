--!strict
-- Images d'interface Evil Inc. (ReplicatedStorage.UI_Folder, préfixe EI_).
-- Roblox réduit les images importées à 1024 px de côté au maximum : les zones
-- utiles (bbox) et les marges 9-slice sont donc exprimées dans la taille
-- d'origine puis converties à la taille réellement stockée.

local ReplicatedStorage = game:GetService("ReplicatedStorage")

type Spec = { size: Vector2, bbox: Rect, slice: number? }

local SPECS: { [string]: Spec } = {
	EI_Btn = { size = Vector2.new(2172, 724), bbox = Rect.new(16, 29, 2156, 683), slice = 70 },
	EI_Tab = { size = Vector2.new(2172, 724), bbox = Rect.new(21, 31, 2149, 693), slice = 70 },
	EI_PanelDark = { size = Vector2.new(1774, 887), bbox = Rect.new(0, 0, 1773, 885), slice = 60 },
	EI_PanelWood = { size = Vector2.new(1672, 941), bbox = Rect.new(21, 43, 1651, 897), slice = 50 },
	EI_CRT = { size = Vector2.new(1536, 1024), bbox = Rect.new(79, 66, 1455, 968) },
	EI_Emblem = { size = Vector2.new(1484, 1060), bbox = Rect.new(76, 59, 1406, 1000) },
	EI_Logo = { size = Vector2.new(1774, 887), bbox = Rect.new(147, 82, 1615, 811) },
	EI_IconAudio = { size = Vector2.new(1536, 1024), bbox = Rect.new(434, 254, 1098, 842) },
	EI_IconGamepad = { size = Vector2.new(1536, 1024), bbox = Rect.new(237, 217, 1292, 842) },
	EI_IconKeyboard = { size = Vector2.new(1774, 887), bbox = Rect.new(210, 163, 1563, 723) },
	EI_IconMonitor = { size = Vector2.new(1536, 1024), bbox = Rect.new(221, 103, 1314, 929) },
	EI_IconMusic = { size = Vector2.new(1328, 1184), bbox = Rect.new(193, 183, 1075, 1070) },
	EI_IconWave = { size = Vector2.new(612, 408), bbox = Rect.new(121, 69, 490, 343) },
}

export type Image = {
	image: string,
	rectOffset: Vector2,
	rectSize: Vector2,
	slice: Rect?,
	aspect: number,
}

local UIImages = {}

function UIImages.get(name: string): Image?
	local folder = ReplicatedStorage:FindFirstChild("UI_Folder")
	local decal = folder and folder:FindFirstChild(name)
	local spec = SPECS[name]
	if not decal or not decal:IsA("Decal") or not spec then
		return nil
	end
	local scale = math.min(1, 1024 / math.max(spec.size.X, spec.size.Y))
	local offset = Vector2.new(spec.bbox.Min.X, spec.bbox.Min.Y) * scale
	local size = (Vector2.new(spec.bbox.Max.X, spec.bbox.Max.Y) - Vector2.new(spec.bbox.Min.X, spec.bbox.Min.Y)) * scale
	offset = Vector2.new(math.floor(offset.X), math.floor(offset.Y))
	size = Vector2.new(math.floor(size.X), math.floor(size.Y))
	local slice: Rect? = nil
	if spec.slice then
		local margin = math.floor(spec.slice * scale)
		slice = Rect.new(margin, margin, size.X - margin, size.Y - margin)
	end
	return {
		image = decal.Texture,
		rectOffset = offset,
		rectSize = size,
		slice = slice,
		aspect = size.X / math.max(size.Y, 1),
	}
end

return UIImages
