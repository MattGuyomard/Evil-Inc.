--!strict
-- Utilitaire d'animation commun. Respecte le réglage système de Roblox
-- (GuiService.ReducedMotionEnabled) et le réglage du jeu « Reduce motion » :
-- les transitions deviennent instantanées et les effets décoratifs (secousses,
-- confettis, rayons, pulsations) sont ignorés.

local GuiService = game:GetService("GuiService")
local TweenService = game:GetService("TweenService")

local ClientSettings = require(script.Parent.ClientSettings)

local Motion = {}

function Motion.reduced(): boolean
	if GuiService.ReducedMotionEnabled then
		return true
	end
	local settings = ClientSettings.get() :: any
	return settings.ReduceMotion == true
end

-- Tween standard. En mouvement réduit, la valeur finale est atteinte tout de
-- suite (un Tween de durée nulle est renvoyé : Completed se déclenche quand même).
function Motion.tween(
	instance: Instance,
	duration: number,
	props: { [string]: any },
	style: Enum.EasingStyle?,
	direction: Enum.EasingDirection?
): Tween
	local time = if Motion.reduced() then 0 else duration
	local tween = TweenService:Create(
		instance,
		TweenInfo.new(time, style or Enum.EasingStyle.Quad, direction or Enum.EasingDirection.Out),
		props
	)
	tween:Play()
	return tween
end

-- Rebond court d'un élément (appui, dépôt, gain). Utilise un UIScale dédié
-- « PopScale » pour ne pas écraser l'échelle de mise en page.
function Motion.pop(object: GuiObject, amount: number?)
	if Motion.reduced() then
		return
	end
	local existing = object:FindFirstChild("PopScale")
	local scale: UIScale
	if existing and existing:IsA("UIScale") then
		scale = existing
	else
		scale = Instance.new("UIScale")
		scale.Name = "PopScale"
		scale.Parent = object
	end
	scale.Scale = 1 + (amount or 0.12)
	TweenService:Create(scale, TweenInfo.new(0.24, Enum.EasingStyle.Back, Enum.EasingDirection.Out), { Scale = 1 }):Play()
end

-- Fait défiler un nombre affiché de `from` à `to`. Renvoie une fonction d'arrêt.
function Motion.countUp(label: TextLabel, format: (number) -> string, from: number, to: number, duration: number): () -> ()
	if Motion.reduced() or duration <= 0 then
		label.Text = format(to)
		return function() end
	end
	local alive = true
	task.spawn(function()
		local start = os.clock()
		while alive and label.Parent do
			local alpha = math.clamp((os.clock() - start) / duration, 0, 1)
			label.Text = format(from + (to - from) * (1 - (1 - alpha) ^ 3))
			if alpha >= 1 then
				break
			end
			task.wait()
		end
	end)
	return function()
		alive = false
	end
end

-- Secousse brève d'un élément autour de sa position actuelle.
function Motion.shake(object: GuiObject, strength: number?)
	if Motion.reduced() then
		return
	end
	local base = object.Position
	local amount = strength or 6
	task.spawn(function()
		for _ = 1, 6 do
			object.Position = base + UDim2.fromOffset(math.random(-amount, amount), math.random(-amount, amount))
			task.wait(0.03)
		end
		object.Position = base
	end)
end

return table.freeze(Motion)
