--!strict
-- Affichage des aiguilles d'une horloge murale (modèle taggé « OfficeClock »).
-- Les aiguilles sont construites sur 12:00 ; on les tourne autour de l'axe du
-- pivot (LookVector sortant du cadran) ; une rotation positive autour de Z
-- apparaît dans le sens horaire pour qui regarde le cadran. Côté client uniquement.

local ClockFace = {}

-- Horloges actuellement manipulées par un mini-jeu (le rendu automatique les ignore).
ClockFace.busy = setmetatable({}, { __mode = "k" }) :: { [Model]: boolean }

-- Pose de repos (12:00) de chaque aiguille. Table forte : avec des clés faibles,
-- Luau peut libérer l'entrée alors que l'aiguille existe encore ; la pose serait
-- alors relue sur l'aiguille déjà tournée et le décalage s'accumulerait.
local rest: { [BasePart]: CFrame } = {}

local function restOffset(model: Model, hand: BasePart): CFrame
	local offset = rest[hand]
	if not offset then
		offset = model:GetPivot():ToObjectSpace(hand.CFrame)
		rest[hand] = offset
	end
	return offset
end

-- Mémorise la pose de repos des aiguilles (à appeler avant toute rotation).
function ClockFace.prepare(model: Model)
	for _, name in { "HourHand", "MinuteHand" } do
		local hand = model:FindFirstChild(name)
		if hand and hand:IsA("BasePart") then
			restOffset(model, hand)
		end
	end
end

-- Place les aiguilles sur `minutes` (minutes depuis minuit).
function ClockFace.set(model: Model, minutes: number)
	local pivot = model:GetPivot()
	local hour = model:FindFirstChild("HourHand")
	local minute = model:FindFirstChild("MinuteHand")
	if hour and hour:IsA("BasePart") then
		local angle = ((minutes / 60) % 12) / 12 * 2 * math.pi
		hour.CFrame = pivot * CFrame.Angles(0, 0, angle) * restOffset(model, hour)
	end
	if minute and minute:IsA("BasePart") then
		local angle = (minutes % 60) / 60 * 2 * math.pi
		minute.CFrame = pivot * CFrame.Angles(0, 0, angle) * restOffset(model, minute)
	end
end

-- Angle (degrés, sens horaire vu de face, 0 = midi) d'un point du plan du cadran.
function ClockFace.angleOf(model: Model, point: Vector3): number
	local pivot = model:GetPivot()
	local offset = point - pivot.Position
	local x = offset:Dot(-pivot.RightVector)
	local y = offset:Dot(pivot.UpVector)
	return math.deg(math.atan2(x, y))
end

return ClockFace
