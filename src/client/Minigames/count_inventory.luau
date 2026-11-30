--!strict
-- Count the Inventory, en panneau 2D façon Among Us (réutilisé pour le code de
-- Prepare a Secret Shipment, payload.code).
-- Étagère en désordre : compter les canettes Evil Cola (rouges), pas les tasses,
-- puis taper le total et ENTER. Le serveur compare (GestureRules.count).

local ContextActionService = game:GetService("ContextActionService")
local TweenService = game:GetService("TweenService")

local Pointer = require(script.Parent.Pointer)
local TaskPanel = require(script.Parent.Parent:WaitForChild("UI"):WaitForChild("TaskPanel")) :: any

local Module = {}
Module.mode = "panel"

local W, H = 660, 540
local AMBER = Color3.fromRGB(255, 190, 70)
local PAD = Vector2.new(530, 300)

function Module.start(ctx: any)
	local codeMode = typeof(ctx.payload.code) == "number"
	local quoteMode = typeof(ctx.payload.lines) == "table"
	local sheetMode = typeof(ctx.payload.sheet) == "table"
	local caption = ctx.caption or ctx.payload.title or TaskPanel.zoneName(ctx.model) or "Stockroom"
	local panel = TaskPanel.open({ width = W, height = H, caption = caption, screen = Color3.fromRGB(60, 50, 40), window = ctx.payload.desk == true })
	panel.onClose(ctx.close)
	local content = panel.content

	local back = TaskPanel.box(content, { pos = Vector2.new(W / 2, H / 2), size = Vector2.new(W, H), color = Color3.fromRGB(110, 84, 60), z = 1 })
	TaskPanel.gradient(back, Color3.fromRGB(128, 98, 70), Color3.fromRGB(88, 66, 46))
	-- objets marquables (mode étagère) et compteur de marques
	local tagTargets: { { frame: Frame, at: Vector2 } } = {}
	local tagCounter: TextLabel? = nil

	if codeMode then
		-- mémo confidentiel avec le code d'expédition
		local memo = TaskPanel.box(content, { pos = Vector2.new(220, 270), size = Vector2.new(300, 220), color = Color3.fromRGB(250, 246, 232), stroke = 3, rotation = -4, z = 3 })
		TaskPanel.text(memo, "TOP SECRET", Vector2.new(150, 34), Vector2.new(260, 36), 28, Color3.fromRGB(180, 30, 30), 4).TextStrokeTransparency = 1
		TaskPanel.text(memo, "Shipment code:", Vector2.new(150, 90), Vector2.new(260, 30), 20, Color3.fromRGB(40, 30, 20), 4).TextStrokeTransparency = 1
		TaskPanel.text(memo, tostring(ctx.payload.code), Vector2.new(150, 140), Vector2.new(260, 60), 48, Color3.fromRGB(30, 30, 60), 4).TextStrokeTransparency = 1
		TaskPanel.text(memo, "Burn after reading.", Vector2.new(150, 190), Vector2.new(260, 24), 14, Color3.fromRGB(90, 80, 70), 4).TextStrokeTransparency = 1
	elseif sheetMode then
		-- feuille de calcul (Accounts…) : lignes de texte, résultat à taper
		local data = ctx.payload.sheet
		local sheet = TaskPanel.box(content, { pos = Vector2.new(225, 280), size = Vector2.new(400, 340), color = Color3.fromRGB(246, 244, 230), stroke = 3, z = 3 })
		for k = 0, 9 do
			TaskPanel.box(sheet, { pos = Vector2.new(200, 70 + k * 28), size = Vector2.new(380, 1), color = Color3.fromRGB(180, 200, 220), z = 4 }).Active = false
		end
		TaskPanel.text(sheet, data.title or "LEDGER", Vector2.new(200, 28), Vector2.new(370, 30), 22, Color3.fromRGB(30, 60, 120), 5).TextStrokeTransparency = 1
		for k, row in data.rows or {} do
			local line = TaskPanel.text(sheet, row, Vector2.new(200, 42 + k * 36), Vector2.new(370, 32), 16, Color3.fromRGB(40, 30, 20), 5)
			line.TextXAlignment = Enum.TextXAlignment.Left
			line.TextWrapped = true
			line.TextStrokeTransparency = 1
		end
		local footer = TaskPanel.text(sheet, data.footer or "TOTAL: ____", Vector2.new(200, 308), Vector2.new(370, 30), 18, Color3.fromRGB(150, 30, 30), 5)
		footer.TextStrokeTransparency = 1
	elseif quoteMode then
		-- devis (Prepare a Sales Quote) : lignes quantité × prix, remise, total à taper
		local sheet = TaskPanel.box(content, { pos = Vector2.new(225, 280), size = Vector2.new(390, 330), color = Color3.fromRGB(250, 246, 232), stroke = 3, z = 3 })
		TaskPanel.text(sheet, "SALES QUOTE", Vector2.new(195, 28), Vector2.new(360, 30), 24, Color3.fromRGB(30, 60, 120), 4).TextStrokeTransparency = 1
		for k, line in ctx.payload.lines do
			local text = TaskPanel.text(sheet, `{line.qty} × {line.name}   @ E${line.unit}`, Vector2.new(195, 40 + k * 48),
				Vector2.new(360, 34), 17, Color3.fromRGB(40, 30, 20), 4)
			text.TextXAlignment = Enum.TextXAlignment.Left
			text.TextStrokeTransparency = 1
		end
		local discount = TaskPanel.text(sheet, `Loyal villain discount: {ctx.payload.discount}%`, Vector2.new(195, 232), Vector2.new(360, 30), 18,
			Color3.fromRGB(180, 30, 30), 4)
		discount.TextStrokeTransparency = 1
		TaskPanel.text(sheet, "TOTAL (rounded): E$ ____", Vector2.new(195, 285), Vector2.new(360, 30), 20, Color3.fromRGB(40, 30, 20), 4).TextStrokeTransparency = 1
	else
		-- étagère en désordre : canettes (à compter) et tasses (leurres)
		for row = 0, 2 do
			TaskPanel.box(content, { pos = Vector2.new(210, 200 + row * 110), size = Vector2.new(380, 14), color = Color3.fromRGB(70, 50, 34), stroke = 3, z = 2 })
		end
		local count: number = ctx.payload.count or 10
		local rng = Random.new(ctx.payload.seed or 1)
		local spots = {}
		for row = 0, 2 do
			for col = 0, 8 do
				table.insert(spots, Vector2.new(42 + col * 42, 170 + row * 110))
			end
		end
		for i = #spots, 2, -1 do
			local j = rng:NextInteger(1, i)
			spots[i], spots[j] = spots[j], spots[i]
		end
		for i = 1, math.min(#spots, count + 6) do
			local at = spots[i] + Vector2.new(rng:NextNumber(-6, 6), 0)
			local isCan = i <= count
			local item = TaskPanel.box(content, { pos = at, size = if isCan then Vector2.new(26, 46) else Vector2.new(34, 34),
				color = if isCan then Color3.fromRGB(200, 40, 40) else Color3.fromRGB(240, 236, 226), stroke = 3,
				radius = if isCan then 6 else 8, rotation = rng:NextNumber(-12, 12), z = 3 })
			if isCan then
				TaskPanel.box(item, { pos = Vector2.new(13, 23), size = Vector2.new(26, 10), color = Color3.fromRGB(250, 240, 220), z = 4 }).Active = false
			end
			-- tout objet peut être marqué : le joueur ne sait pas d'avance lesquels sont des canettes
			table.insert(tagTargets, { frame = item, at = at })
		end
		tagCounter = TaskPanel.text(content, "", Vector2.new(210, 120), Vector2.new(380, 24), 18, AMBER, 4)
		TaskPanel.text(content, "Count the red Evil Cola cans only · tap to mark them", Vector2.new(210, 470), Vector2.new(400, 26), 17, nil, 4)
	end

	-- clavier
	TaskPanel.box(content, { pos = PAD, size = Vector2.new(210, 330), color = Color3.fromRGB(36, 38, 42), stroke = 4, radius = 14, z = 2 })
	local display = TaskPanel.box(content, { pos = PAD + Vector2.new(0, -125), size = Vector2.new(170, 50), color = Color3.fromRGB(30, 22, 10), stroke = 3, radius = 8, z = 3 })
	local readout = TaskPanel.text(display, "", Vector2.new(85, 25), Vector2.new(160, 44), 32, AMBER, 4)
	readout.TextStrokeTransparency = 1
	local keys: { [string]: Frame } = {}
	local layout = { "1", "2", "3", "4", "5", "6", "7", "8", "9", "C", "0", "OK" }
	for i, name in layout do
		local col, row = (i - 1) % 3, math.floor((i - 1) / 3)
		local at = PAD + Vector2.new(-58 + col * 58, -60 + row * 52)
		local color = if name == "OK" then Color3.fromRGB(40, 150, 80) elseif name == "C" then Color3.fromRGB(170, 60, 50) else Color3.fromRGB(70, 74, 80)
		local key = TaskPanel.box(content, { pos = at, size = Vector2.new(50, 44), color = color, stroke = 3, radius = 8, z = 4 })
		TaskPanel.text(key, name, Vector2.new(25, 22), Vector2.new(46, 40), 22, nil, 5)
		keys[name] = key
	end
	local hint = TaskPanel.text(content, if codeMode then "Label the crate: type the shipment code"
		elseif sheetMode then "Work it out and enter the result"
		elseif quoteMode then "Work out the total after discount and enter it" else "How many cans are on the shelf?",
		Vector2.new(W / 2, 40), Vector2.new(W - 40, 30), 22, nil, 50)

	local typed = ""
	local done = false
	local tags: { [Frame]: TextLabel } = {}
	local tagCount = 0
	local function toggleTag(target: { frame: Frame, at: Vector2 })
		local existing = tags[target.frame]
		if existing then
			existing:Destroy()
			tags[target.frame] = nil
			tagCount -= 1
			ctx.sound("keyTap", 0.25, 0.8)
		else
			tagCount += 1
			local badge = TaskPanel.text(content, tostring(tagCount), target.at + Vector2.new(0, -30), Vector2.new(30, 24), 18, AMBER, 8)
			tags[target.frame] = badge
			TaskPanel.pop(badge, 0.5)
			ctx.sound("keyTap", 0.3, 1 + math.min(tagCount, 12) * 0.04)
		end
		if tagCounter then
			tagCounter.Text = if tagCount > 0 then `Marked: {tagCount}` else ""
		end
	end
	local function press(name: string)
		if done then return end
		local key = keys[name]
		if not key then return end
		ctx.sound("keyTap", 0.5, 1)
		local color = key.BackgroundColor3
		key.BackgroundColor3 = AMBER
		TaskPanel.pop(key, 0.15)
		task.delay(0.1, function() key.BackgroundColor3 = color end)
		if name == "OK" then
			ctx.input("enter")
		elseif name == "C" then
			typed = ""
			readout.Text = ""
			ctx.input("clear")
		elseif #typed < 4 then
			typed ..= name
			readout.Text = typed
			TaskPanel.pop(readout, 0.12)
			ctx.input("key:" .. name)
		end
	end
	local stop = Pointer.listen({
		down = function(screen)
			if done then return end
			local p = panel.toLocal(screen)
			for name, key in keys do
				local at = Vector2.new(key.Position.X.Offset, key.Position.Y.Offset)
				if math.abs(p.X - at.X) < 25 and math.abs(p.Y - at.Y) < 22 then
					press(name)
					return
				end
			end
			for _, target in tagTargets do
				if math.abs(p.X - target.at.X) < 18 and math.abs(p.Y - target.at.Y) < 24 then
					toggleTag(target)
					return
				end
			end
		end,
	})
	-- clavier physique : chiffres, Retour arrière (effacer), Entrée (valider)
	local KEYPAD: { [Enum.KeyCode]: string } = {
		[Enum.KeyCode.Zero] = "0", [Enum.KeyCode.One] = "1", [Enum.KeyCode.Two] = "2", [Enum.KeyCode.Three] = "3",
		[Enum.KeyCode.Four] = "4", [Enum.KeyCode.Five] = "5", [Enum.KeyCode.Six] = "6", [Enum.KeyCode.Seven] = "7",
		[Enum.KeyCode.Eight] = "8", [Enum.KeyCode.Nine] = "9",
		[Enum.KeyCode.KeypadZero] = "0", [Enum.KeyCode.KeypadOne] = "1", [Enum.KeyCode.KeypadTwo] = "2",
		[Enum.KeyCode.KeypadThree] = "3", [Enum.KeyCode.KeypadFour] = "4", [Enum.KeyCode.KeypadFive] = "5",
		[Enum.KeyCode.KeypadSix] = "6", [Enum.KeyCode.KeypadSeven] = "7", [Enum.KeyCode.KeypadEight] = "8",
		[Enum.KeyCode.KeypadNine] = "9",
		[Enum.KeyCode.Return] = "OK", [Enum.KeyCode.KeypadEnter] = "OK",
		[Enum.KeyCode.Backspace] = "C", [Enum.KeyCode.Delete] = "C",
	}
	local actionName = "TaskKeypad"
	local codes: { Enum.KeyCode } = {}
	for code in KEYPAD do
		table.insert(codes, code)
	end
	ContextActionService:BindActionAtPriority(actionName, function(_, inputState, input)
		local name = KEYPAD[input.KeyCode]
		if name and inputState == Enum.UserInputState.Begin then
			press(name)
		end
		-- la touche est consommée : pas d'équipement d'outil de la barre Roblox
		return if name then Enum.ContextActionResult.Sink else Enum.ContextActionResult.Pass
	end, false, Enum.ContextActionPriority.High.Value, table.unpack(codes))
	local keyboard = {
		Disconnect = function()
			ContextActionService:UnbindAction(actionName)
		end,
	}
	-- curseur clignotant tant que la saisie est ouverte
	task.spawn(function()
		while readout.Parent and not done do
			local blink = (os.clock() % 1) < 0.5
			if readout.Text == "" or readout.Text == "_" then
				readout.Text = if blink then "_" else ""
			end
			task.wait(0.1)
		end
	end)

	local result = {}
	result.finishDelay = 1.2
	function result.sync(state: any)
		if typeof(state) ~= "table" then return end
		if typeof(state.typed) == "string" then
			typed = state.typed
			readout.Text = typed
		end
		if state.wrong then
			ctx.sound("denied", 0.5)
			panel.shake(8)
			readout.Text = "WRONG"
			readout.TextColor3 = Color3.fromRGB(255, 80, 60)
			task.delay(0.8, function()
				readout.Text = ""
				readout.TextColor3 = AMBER
			end)
		end
	end
	function result.confirm()
		done = true
		hint.Text = ""
		readout.TextColor3 = Color3.fromRGB(120, 255, 140)
		ctx.sound("toggle", 0.5, 1)
		TweenService:Create(display, TweenInfo.new(0.2), { BackgroundColor3 = Color3.fromRGB(20, 60, 30) }):Play()
		panel.stamp(if ctx.payload.final then "SHIPPED!" elseif codeMode then "LABELED!" elseif quoteMode then "QUOTE SENT!" elseif sheetMode then "FILED!" else "COUNTED!")
	end
	function result.stop()
		done = true
		keyboard:Disconnect()
		stop()
		panel.close()
	end
	return result
end

return Module
