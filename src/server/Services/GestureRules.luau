--!strict

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local SurfaceWipe = require(ReplicatedStorage.Shared.SurfaceWipe)

local Rules = {}

local function finite(n: number): boolean
	return math.abs(n) < math.huge
end

local function point3(value: any): Vector3?
	return if typeof(value) == "Vector3" and finite(value.X) and finite(value.Y) and finite(value.Z) then value else nil
end

function Rules.gauge(low: number, high: number)
	local pressure, stable = 0.1, 0
	return function(held: any, dt: number): (boolean, any?)
		if typeof(held) ~= "boolean" then
			return false
		end
		pressure = math.clamp(pressure + (if held then 0.42 else -0.3) * dt, 0, 1)
		local burst = pressure >= 0.98
		if burst then
			pressure, stable = 0.3, 0
		elseif pressure >= low and pressure <= high then
			stable += dt
		else
			stable = math.max(0, stable - dt * 0.5)
		end
		return stable >= 2.5, { pressure = pressure, progress = stable / 2.5, burst = burst }
	end
end

function Rules.whiteboard(width: number, height: number)
	local step = SurfaceWipe.new(width, height, SurfaceWipe.Board)
	return function(input: any, dt: number): (boolean, any?)
		local success, progress = step(input, dt)
		return success, if progress then { progress = progress } else nil
	end
end

function Rules.stationChoice(expected: number, responses: {string}, onWrong: ((number) -> ())?)
	local retryAt = 0
	return function(input: any, _: number): (boolean, any?)
		if typeof(input) ~= "number" or not (input >= 1 and input <= #responses and input % 1 == 0) then
			return false
		end
		local now = os.clock()
		if now < retryAt then return false end
		if input == expected then return true end
		retryAt = now + 1.2
		if onWrong then onWrong(input) end
		return false, { message = responses[input], choice = input }
	end
end


-- Clear the Paper Jam : ouvrir la trappe ("hatch"), puis tirer la feuille
-- (nombre 0..1, extraction). Tirer plus vite que TEAR_SPEED déchire la feuille :
-- il reste un morceau à 15 % qu'il faut ressortir doucement.
local TEAR_SPEED = 0.85 -- longueur de feuille par seconde
function Rules.paperJam()
	local hatch, pulled, tears = false, 0, 0
	return function(input: any, dt: number): (boolean, any?)
		if input == "hatch" then
			if hatch then return false end
			hatch = true
			return false, { hatch = true, pulled = pulled }
		end
		if not hatch or typeof(input) ~= "number" or not (input >= 0 and input <= 1) then
			return false
		end
		if input <= pulled then
			return false
		end
		local delta = input - pulled
		local speed = delta / math.max(dt, 1 / 30)
		if speed > TEAR_SPEED or delta > 0.25 then
			tears += 1
			pulled = 0.15
			return false, { torn = true, pulled = pulled, tears = tears }
		end
		pulled = input
		return pulled >= 0.98, { pulled = pulled }
	end
end

-- Replace Fluorescent Tubes : 2 vis à dévisser (3 tours chacune, "s1"/"s2"),
-- quart de tour de l'ancien tube (angle 0 → 90), "remove", "insert" du neuf,
-- quart de tour retour (90 → 0).
function Rules.fluorescent()
	local turns = { 0, 0 }
	local lastTurn = 0
	local stage = "screws" -- screws → twistOut → remove → insert → twistIn
	local angle = 0
	return function(input: any, _: number): (boolean, any?)
		local now = os.clock()
		if stage == "screws" and (input == "s1" or input == "s2") then
			local index = if input == "s1" then 1 else 2
			if turns[index] >= 3 or now - lastTurn < 0.12 then return false end
			lastTurn = now
			turns[index] += 1
			if turns[1] >= 3 and turns[2] >= 3 then
				stage = "twistOut"
			end
			return false, { stage = stage, turns = { turns[1], turns[2] } }
		end
		if typeof(input) == "number" and input >= -5 and input <= 95 then
			if stage == "twistOut" then
				angle = math.max(angle, math.clamp(input, 0, 90))
				if angle >= 85 then
					stage = "remove"
					return false, { stage = stage }
				end
			elseif stage == "twistIn" then
				angle = math.min(angle, math.clamp(input, 0, 90))
				if angle <= 5 then
					return true, { stage = "done" }
				end
			end
			return false
		end
		if input == "remove" and stage == "remove" then
			stage = "insert"
			return false, { stage = stage }
		end
		if input == "insert" and stage == "insert" then
			stage, angle = "twistIn", 90
			return false, { stage = stage }
		end
		return false
	end
end

-- Fix the Security Cameras : l'image part d'un décalage (x, y ∈ [-1, 1]) et
-- d'une inclinaison (a, degrés) tirés par le serveur. Le client envoie l'état
-- courant { x, y, a } ; chaque échantillon ne peut s'écarter que peu du
-- précédent (pas de téléportation). Alignée (|x|,|y| ≤ 0,06, |a| ≤ 2,5°) et
-- tenue 0,8 s : verrouillée.
function Rules.cameraAlign(startX: number, startY: number, startA: number)
	local x, y, a = startX, startY, startA
	local hold, elapsed = 0, 0
	return function(input: any, dt: number): (boolean, any?)
		elapsed += dt
		if typeof(input) ~= "table" then return false end
		local nx, ny, na = input.x, input.y, input.a
		if typeof(nx) ~= "number" or typeof(ny) ~= "number" or typeof(na) ~= "number"
			or not (finite(nx) and finite(ny) and finite(na)) then
			return false
		end
		-- geste rapide : le serveur suit par pas bornés au lieu de renvoyer l'image
		-- à sa position précédente (pas de téléportation pour autant)
		x = math.clamp(x + math.clamp(nx - x, -0.25, 0.25), -1, 1)
		y = math.clamp(y + math.clamp(ny - y, -0.25, 0.25), -1, 1)
		a = math.clamp(a + math.clamp(na - a, -12, 12), -40, 40)
		local aligned = math.abs(x) <= 0.06 and math.abs(y) <= 0.06 and math.abs(a) <= 2.5
		hold = if aligned then hold + dt else 0
		return hold >= 0.8 and elapsed >= 1.5, { hold = math.min(1, hold / 0.8) }
	end
end

-- Repair the Blast Doors : 6 coups de pompe ("pump", au moins 0,22 s d'écart),
-- puis le code de dérogation (4 chiffres tirés par le serveur, "key:N" un par un).
function Rules.blastDoor(code: string)
	local pumps, lastPump = 0, 0
	local typed = ""
	return function(input: any, _: number): (boolean, any?)
		if typeof(input) ~= "string" then return false end
		local now = os.clock()
		if input == "pump" then
			if pumps >= 6 or now - lastPump < 0.22 then return false end
			lastPump = now
			pumps += 1
			return false, { pumps = pumps }
		end
		local digit = string.match(input, "^key:(%d)$")
		if digit and pumps >= 6 then
			typed ..= digit
			if #typed < #code then
				return false, { typed = #typed }
			end
			if typed == code then
				return true, { typed = #typed }
			end
			typed = ""
			return false, { wrong = true, typed = 0 }
		end
		return false
	end
end

-- Calibrate the Backup Generator : 3 aiguilles dont la zone verte dérive (calculée
-- ici, envoyée dans chaque instantané). Le client envoie la position des 3
-- curseurs { 0..1 } ; écart par échantillon borné. Chaque cadran tenu dans le
-- vert (± 0,07) 1,5 s d'affilée se verrouille (sa dérive s'arrête) ; les 3
-- verrouillés : calibré. Jouable avec un seul pointeur.
function Rules.generator(seed: number)
	local random = Random.new(seed)
	local phase = { random:NextNumber(0, 6), random:NextNumber(0, 6), random:NextNumber(0, 6) }
	local speed = { random:NextNumber(0.25, 0.45), random:NextNumber(0.3, 0.5), random:NextNumber(0.2, 0.4) }
	local sliders = { 0.5, 0.5, 0.5 }
	local clock = 0
	local holds = { 0, 0, 0 }
	local locked = { false, false, false }
	local frozen = { 0, 0, 0 }
	local function targets(): { number }
		return {
			0.5 + math.sin(clock * speed[1] + phase[1]) * 0.32,
			0.5 + math.sin(clock * speed[2] + phase[2]) * 0.32,
			0.5 + math.sin(clock * speed[3] + phase[3]) * 0.32,
		}
	end
	return function(input: any, dt: number): (boolean, any?)
		clock += dt
		if typeof(input) ~= "table" then return false end
		for i = 1, 3 do
			local value = input[i]
			if typeof(value) ~= "number" or not finite(value) then return false end
			if math.abs(value - sliders[i]) <= 0.3 then
				sliders[i] = math.clamp(value, 0, 1)
			end
		end
		local t = targets()
		local count = 0
		for i = 1, 3 do
			if locked[i] then
				t[i] = frozen[i]
				count += 1
			elseif math.abs(sliders[i] - t[i]) <= 0.07 then
				holds[i] += dt
				if holds[i] >= 1.5 then
					locked[i] = true
					frozen[i] = t[i]
					count += 1
				end
			else
				holds[i] = 0
			end
		end
		return count == 3, { targets = t, locked = { locked[1], locked[2], locked[3] },
			holds = { math.min(1, holds[1] / 1.5), math.min(1, holds[2] / 1.5), math.min(1, holds[3] / 1.5) } }
	end
end

-- Inspect Suspicious Packages. Coordonnées normalisées dans la face du colis
-- (0..1). Étape « listen » : le stéthoscope { s = "listen", x, y } doit rester
-- 1 s à moins de 0,12 du point de bruit (tiré ici, jamais envoyé) ; l'instantané
-- donne seulement l'intensité. Étape « cut » : { s = "cut", x, y } le long de la
-- bande de scotch (|y - 0,5| ≤ 0,07), de gauche à droite, sans dépasser 1,2/s ;
-- sortir de la bande fait repartir la découpe de zéro.
Rules.PackageContents = { "a very angry hamster", "a ticking clock (just a clock)", "a pigeon with a resume",
	"400 rubber ducks", "a smaller suspicious package", "the CEO's lost lunch" }
function Rules.package(spotX: number, spotY: number, content: number)
	local stage = "listen"
	local hold, cut = 0, 0
	return function(input: any, dt: number): (boolean, any?)
		if typeof(input) ~= "table" then return false end
		local x, y = input.x, input.y
		if typeof(x) ~= "number" or typeof(y) ~= "number" or not (finite(x) and finite(y)) then return false end
		x, y = math.clamp(x, 0, 1), math.clamp(y, 0, 1)
		if stage == "listen" and input.s == "listen" then
			local distance = Vector2.new(x - spotX, y - spotY).Magnitude
			hold = if distance <= 0.12 then hold + dt else 0
			if hold >= 1 then
				stage = "cut"
				return false, { stage = "cut", spot = { spotX, spotY } }
			end
			return false, { intensity = math.clamp(1 - distance / 0.7, 0, 1), hold = hold }
		elseif stage == "cut" and input.s == "cut" then
			if math.abs(y - 0.5) > 0.07 then
				if cut > 0 then
					cut = 0
					return false, { cut = 0, slipped = true }
				end
				return false
			end
			if x > cut and x - cut <= math.max(dt, 1 / 60) * 1.2 + 0.02 then
				cut = x
			end
			if cut >= 0.95 then
				return true, { cut = 1, content = content }
			end
			return false, { cut = cut }
		end
		return false
	end
end

-- Supplies : objets affichés dans Pack an Order (index partagé avec le client).
Rules.PackItems = { "Stapler", "Death Ray Battery", "Paper Ream", "Coffee Mug", "Rubber Duck",
	"Mind-Control Helmet", "Pen Box", "Floppy Disk" }

-- Pack an Order : "drop:N" (N = position 1..#shown) dépose un objet ; un intrus
-- est refusé. Tous les objets demandés posés : scotch de gauche à droite comme le
-- colis suspect ({ s = "tape", x, y }, |y - 0,5| ≤ 0,08).
function Rules.packOrder(shown: { number }, wanted: { number })
	local need: { [number]: boolean } = {}
	for _, item in wanted do need[item] = true end
	local packed, left = {}, #wanted
	local taped = 0
	return function(input: any, dt: number): (boolean, any?)
		if typeof(input) == "string" then
			local slot = tonumber(string.match(input, "^drop:(%d+)$"))
			if not slot or left == 0 or packed[slot] or not shown[slot] then return false end
			if need[shown[slot]] then
				packed[slot] = true
				left -= 1
				return false, { packed = slot, left = left }
			end
			return false, { wrong = slot }
		end
		if left > 0 or typeof(input) ~= "table" or input.s ~= "tape" then return false end
		local x, y = input.x, input.y
		if typeof(x) ~= "number" or typeof(y) ~= "number" or not (finite(x) and finite(y)) then return false end
		if math.abs(y - 0.5) > 0.08 then
			if taped > 0 then taped = 0 return false, { taped = 0, slipped = true } end
			return false
		end
		if x > taped and x - taped <= math.max(dt, 1 / 60) * 1.5 + 0.03 then
			taped = x
		end
		return taped >= 0.95, { taped = taped }
	end
end

-- Weigh Packages : "add:N" / "rem:N" (N ∈ 1, 2, 5) puis "ok". Juste poids : validé.
function Rules.weigh(target: number)
	local counts = { [1] = 0, [2] = 0, [5] = 0 }
	local function total(): number return counts[1] + counts[2] * 2 + counts[5] * 5 end
	return function(input: any, _: number): (boolean, any?)
		if typeof(input) ~= "string" then return false end
		if input == "ok" then
			if total() == target then return true, { total = total() } end
			return false, { wrong = true, total = total() }
		end
		local action, weight = string.match(input, "^(%a+):(%d)$")
		local w = tonumber(weight)
		if not w or counts[w] == nil then return false end
		if action == "add" and total() + w <= 40 then
			counts[w] += 1
		elseif action == "rem" and counts[w] > 0 then
			counts[w] -= 1
		else
			return false
		end
		return false, { total = total(), counts = { counts[1], counts[2], counts[5] } }
	end
end

-- Count the Inventory (et code de l'expédition secrète) : "key:D", "clear",
-- "enter". Bonne valeur : validé ; mauvaise : remise à zéro.
function Rules.count(answer: number)
	local typed = ""
	local expected = tostring(answer)
	return function(input: any, _: number): (boolean, any?)
		if typeof(input) ~= "string" then return false end
		if input == "clear" then typed = "" return false, { typed = "" } end
		if input == "enter" then
			if typed == expected then return true, { typed = typed } end
			typed = ""
			return false, { wrong = true, typed = "" }
		end
		local digit = string.match(input, "^key:(%d)$")
		if digit and #typed < 4 then
			typed ..= digit
			return false, { typed = typed }
		end
		return false
	end
end

-- Prepare a Secret Shipment : emballer, peser puis taper le code, dans l'ordre.
function Rules.secretShipment(shown: { number }, wanted: { number }, weight: number, code: number)
	local phases = { Rules.packOrder(shown, wanted), Rules.weigh(weight), Rules.count(code) }
	local phase = 1
	return function(input: any, dt: number): (boolean, any?)
		local done, snapshot = phases[phase](input, dt)
		if done then
			if phase == #phases then return true, snapshot end
			phase += 1
			return false, { phase = phase }
		end
		if snapshot then snapshot.phase = phase end
		return false, snapshot
	end
end

-- Sort the Inbox : "file:I:F" range l'e-mail I dans le dossier F ; mauvais
-- dossier refusé. Tous rangés : validé.
function Rules.inbox(folders: { number })
	local left = #folders
	local filed: { [number]: boolean } = {}
	return function(input: any, _: number): (boolean, any?)
		if typeof(input) ~= "string" then return false end
		local i, f = string.match(input, "^file:(%d+):(%d+)$")
		local mail, folder = tonumber(i), tonumber(f)
		if not mail or not folder or not folders[mail] or filed[mail] then return false end
		if folders[mail] ~= folder then return false, { wrong = mail } end
		filed[mail] = true
		left -= 1
		return left == 0, { filed = mail, left = left }
	end
end

-- Update the Product Catalog : "adj:R:+" / "adj:R:-" (pas de 100), "publish".
-- Les prix doivent égaler les cibles du mémo.
function Rules.catalog(start: { number }, target: { number })
	local prices = table.clone(start)
	return function(input: any, _: number): (boolean, any?)
		if typeof(input) ~= "string" then return false end
		if input == "publish" then
			for i, price in prices do
				if price ~= target[i] then return false, { wrong = i, prices = table.clone(prices) } end
			end
			return true, { prices = table.clone(prices) }
		end
		local r, sign = string.match(input, "^adj:(%d+):([%+%-])$")
		local row = tonumber(r)
		if not row or not prices[row] then return false end
		prices[row] = math.clamp(prices[row] + (if sign == "+" then 100 else -100), 0, 99900)
		return false, { prices = table.clone(prices) }
	end
end

-- Dépoussiérage en panneau 2D : écran (10 × 8 cellules) et clavier (10 × 3),
-- coordonnées du panneau (unités, origine au centre, Y vers le haut).
Rules.DustLayout = table.freeze({
	screen = { center = Vector2.new(0, 0.55), size = Vector2.new(2.5, 1.85), rows = 8 },
	keyboard = { center = Vector2.new(0, -1.55), size = Vector2.new(3.1, 0.62), rows = 3 },
	radius = 0.5, -- souffle plus large (27 novembre 2026 : tâche jugée trop longue)
})
function Rules.dust()
	local cells = {}
	for _, region in { Rules.DustLayout.screen, Rules.DustLayout.keyboard } do
		for ix = 0, 9 do
			for iy = 0, region.rows - 1 do
				local offset = Vector2.new(region.size.X * ((ix + 0.5) / 10 - 0.5), region.size.Y * ((iy + 0.5) / region.rows - 0.5))
				table.insert(cells, { pos = region.center + offset, amount = 1 })
			end
		end
	end
	local radius = Rules.DustLayout.radius
	local cleared, removed = 0, 0
	return function(input: any, dt: number): (boolean, any?)
		if typeof(input) ~= "Vector2" or math.abs(input.X) > 2.2 or math.abs(input.Y) > 2.2 then
			return false
		end
		local amounts = {}
		for i, cell in cells do
			local distance = (cell.pos - input).Magnitude
			if cell.amount > 0 and distance < radius then
				local before = cell.amount
				cell.amount = math.max(0, cell.amount - dt * 7 * (1 - distance / radius * 0.6))
				removed += before - cell.amount
				if cell.amount == 0 then
					cleared += 1
				end
			end
			amounts[i] = cell.amount
		end
		return cleared / #cells >= 0.88, { progress = removed / #cells, amounts = amounts }
	end
end

return Rules
