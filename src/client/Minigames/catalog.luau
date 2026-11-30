--!strict
-- Update the Product Catalog (application Catalog du terminal), écran vert rétro.
-- Le mémo liste 3 changements de prix ; ajuster les lignes avec − / + (pas de
-- 100 E$), puis PUBLISH. Le serveur vérifie les prix (GestureRules.catalog).

local Pointer = require(script.Parent.Pointer)
local TaskPanel = require(script.Parent.Parent:WaitForChild("UI"):WaitForChild("TaskPanel")) :: any
local Motion = require(script.Parent.Parent:WaitForChild("UI"):WaitForChild("Motion")) :: any

local Module = {}
Module.mode = "panel"

local W, H = 720, 540
local GREEN = Color3.fromRGB(120, 255, 150)
local ROW_X = 250

local function money(value: number): string
	local digits = tostring(value):reverse():gsub("(%d%d%d)", "%1,"):reverse():gsub("^,", "")
	return "E$" .. digits
end

function Module.start(ctx: any)
	local panel = TaskPanel.open({ width = W, height = H, caption = ctx.payload.title or "Catalog — Evil Inc. Sales", screen = Color3.fromRGB(10, 24, 14), window = ctx.payload.desk == true })
	panel.onClose(ctx.close)
	local content = panel.content
	local products: { string } = ctx.payload.products or {}
	local prices: { number } = table.clone(ctx.payload.prices or {})
	local changes = ctx.payload.changes or {}

	local screen = TaskPanel.box(content, { pos = Vector2.new(W / 2, H / 2), size = Vector2.new(W, H), color = Color3.fromRGB(10, 26, 16), z = 1 })
	TaskPanel.gradient(screen, Color3.fromRGB(16, 40, 24), Color3.fromRGB(6, 16, 10))
	TaskPanel.text(content, ctx.payload.heading or "PRODUCT CATALOG", Vector2.new(ROW_X, 36), Vector2.new(420, 30), 24, GREEN, 3).TextStrokeTransparency = 1

	local priceLabels: { TextLabel } = {}
	local rowBoxes: { Frame } = {}
	local rowMarks: { TextLabel } = {}
	local buttons: { { at: Vector2, row: number, sign: string, frame: Frame } } = {}
	local startPrices = table.clone(prices)
	local targetOf: { [number]: number } = {}
	for _, change in changes do
		targetOf[change.row] = change.to
	end
	for i, name in products do
		local y = 50 + i * 72
		local row = TaskPanel.box(content, { pos = Vector2.new(ROW_X, y), size = Vector2.new(440, 58), color = Color3.fromRGB(16, 44, 26), stroke = 2, radius = 6, z = 3 })
		rowBoxes[i] = row
		local label = TaskPanel.text(row, name, Vector2.new(110, 29), Vector2.new(200, 30), 18, GREEN, 4)
		label.TextXAlignment = Enum.TextXAlignment.Left
		label.TextStrokeTransparency = 1
		priceLabels[i] = TaskPanel.text(row, money(prices[i]), Vector2.new(290, 29), Vector2.new(130, 30), 20, Color3.new(1, 1, 1), 4)
		rowMarks[i] = TaskPanel.text(row, "", Vector2.new(-14, 29), Vector2.new(30, 30), 24, GREEN, 6)
		for k, sign in { "-", "+" } do
			local at = Vector2.new(ROW_X + 140 + (k - 1) * 48, y)
			local b = TaskPanel.box(content, { pos = at, size = Vector2.new(40, 40), color = if sign == "+" then Color3.fromRGB(40, 140, 70) else Color3.fromRGB(150, 50, 40), stroke = 2, radius = 8, z = 5 })
			TaskPanel.text(b, sign, Vector2.new(20, 19), Vector2.new(36, 36), 26, nil, 6)
			table.insert(buttons, { at = at, row = i, sign = sign, frame = b })
		end
	end

	-- mémo des changements
	local memo = TaskPanel.box(content, { pos = Vector2.new(600, 200), size = Vector2.new(200, 260), color = Color3.fromRGB(250, 246, 232), stroke = 3, rotation = 3, z = 3 })
	TaskPanel.text(memo, ctx.payload.memoTitle or "PRICE CHANGES", Vector2.new(100, 24), Vector2.new(190, 24), 17, Color3.fromRGB(180, 30, 30), 4).TextStrokeTransparency = 1
	local memoLines: { [number]: TextLabel } = {}
	for k, change in changes do
		local line = TaskPanel.text(memo, `{products[change.row]}\n{money(change.from)} → {money(change.to)}`, Vector2.new(100, 30 + k * 66),
			Vector2.new(190, 56), 15, Color3.fromRGB(40, 30, 20), 4)
		line.TextWrapped = true
		line.TextStrokeTransparency = 1
		memoLines[change.row] = line
	end
	local publish = TaskPanel.box(content, { pos = Vector2.new(600, 430), size = Vector2.new(180, 64), color = Color3.fromRGB(40, 150, 80), stroke = 4, radius = 12, z = 3 })
	TaskPanel.text(publish, "PUBLISH", Vector2.new(90, 32), Vector2.new(170, 50), 26, nil, 4)
	local publishStroke = publish:FindFirstChildOfClass("UIStroke") :: UIStroke
	local hint = TaskPanel.text(content, if ctx.payload.heading then "Apply the memo's changes, then publish" else "Apply the memo's price changes, then publish", Vector2.new(W / 2, H - 22), Vector2.new(W - 40, 26), 20, nil, 50)

	local ROW_IDLE = Color3.fromRGB(16, 44, 26)
	local ROW_OK = Color3.fromRGB(26, 84, 44)
	local ROW_STRAY = Color3.fromRGB(84, 64, 18)
	local matched: { [number]: boolean } = {}
	local ready = false
	-- état de chaque ligne d'après le mémo : juste (vert), à corriger, ou modifiée à tort (orange)
	local function refresh(i: number, fromPlayer: boolean)
		local target = targetOf[i]
		local row, mark = rowBoxes[i], rowMarks[i]
		if target then
			local ok = prices[i] == target
			row.BackgroundColor3 = if ok then ROW_OK else ROW_IDLE
			mark.Text = if ok then "✅" else ""
			mark.TextColor3 = GREEN
			local line = memoLines[i]
			if line then
				line.TextColor3 = if ok then Color3.fromRGB(150, 150, 140) else Color3.fromRGB(40, 30, 20)
			end
			if ok and not matched[i] and fromPlayer then
				TaskPanel.pop(row, 0.06)
				TaskPanel.float(content, "✅", Vector2.new(ROW_X - 200, row.Position.Y.Offset), Color3.fromRGB(150, 255, 170), 30)
				ctx.sound("snap", 0.4, 1.3)
			end
			matched[i] = ok
		else
			local stray = prices[i] ~= startPrices[i]
			row.BackgroundColor3 = if stray then ROW_STRAY else ROW_IDLE
			mark.Text = if stray then "!" else ""
			mark.TextColor3 = Color3.fromRGB(255, 200, 80)
		end
		local all = true
		for r in pairs(rowBoxes) do
			local want = targetOf[r] or startPrices[r]
			if prices[r] ~= want then
				all = false
				break
			end
		end
		if all and not ready then
			hint.Text = "All prices match. Publish!"
			ctx.sound("toggle", 0.4, 1.4)
		elseif not all and ready then
			hint.Text = if ctx.payload.heading then "Apply the memo's changes, then publish" else "Apply the memo's price changes, then publish"
		end
		ready = all
	end
	-- PUBLISH respire quand tout est prêt
	task.spawn(function()
		while publish.Parent do
			if ready and not Motion.reduced() then
				local pulse = (math.sin(os.clock() * 6) + 1) / 2
				publishStroke.Color = TaskPanel.OUTLINE:Lerp(Color3.fromRGB(255, 240, 150), pulse)
				publishStroke.Thickness = 4 + pulse * 2
			else
				publishStroke.Color = TaskPanel.OUTLINE
				publishStroke.Thickness = 4
			end
			task.wait()
		end
	end)

	local done = false
	local holding: { at: Vector2, row: number, sign: string, frame: Frame }? = nil
	local holdToken = 0
	local function press(b: { at: Vector2, row: number, sign: string, frame: Frame }, first: boolean)
		ctx.sound("keyTap", if first then 0.35 else 0.2, if b.sign == "+" then 1.1 else 0.9)
		TaskPanel.pop(b.frame, 0.15)
		prices[b.row] = math.max(0, prices[b.row] + (if b.sign == "+" then 100 else -100))
		priceLabels[b.row].Text = money(prices[b.row])
		TaskPanel.pop(priceLabels[b.row], 0.12)
		ctx.input(`adj:{b.row}:{b.sign}`)
		refresh(b.row, true)
	end
	local stop = Pointer.listen({
		down = function(point)
			if done then return end
			local p = panel.toLocal(point)
			for _, b in buttons do
				if math.abs(p.X - b.at.X) < 22 and math.abs(p.Y - b.at.Y) < 22 then
					press(b, true)
					-- maintenir : la valeur défile
					holding = b
					holdToken += 1
					local token = holdToken
					task.delay(0.35, function()
						while holding == b and holdToken == token and not done do
							press(b, false)
							task.wait(0.09)
						end
					end)
				end
			end
			if math.abs(p.X - 600) < 90 and math.abs(p.Y - 430) < 32 then
				ctx.sound("snap", 0.4, 1)
				TaskPanel.pop(publish, 0.08)
				ctx.input("publish")
			end
		end,
		up = function()
			holding = nil
		end,
	})

	local result = {}
	result.finishDelay = 1.2
	function result.sync(state: any)
		if typeof(state) ~= "table" then return end
		if typeof(state.prices) == "table" then
			for i, value in state.prices do
				prices[i] = value
				priceLabels[i].Text = money(value)
				refresh(i, false)
			end
		end
		if typeof(state.wrong) == "number" then
			ctx.sound("denied", 0.5)
			panel.shake(6)
			rowBoxes[state.wrong].BackgroundColor3 = Color3.fromRGB(90, 24, 20)
			TaskPanel.float(content, "❌", Vector2.new(ROW_X - 200, rowBoxes[state.wrong].Position.Y.Offset), Color3.fromRGB(255, 110, 90), 30)
			hint.Text = "Some prices don't match the memo"
		end
	end
	function result.confirm()
		done = true
		hint.Text = ""
		ctx.sound("toggle", 0.5, 1)
		panel.stamp(if ctx.payload.heading then "UPDATED!" else "PUBLISHED!")
	end
	function result.stop()
		stop()
		panel.close()
	end
	return result
end

return Module
