--!strict
-- Update the Product Catalog (application Catalog du terminal), écran vert rétro.
-- Le mémo liste 3 changements de prix ; ajuster les lignes avec − / + (pas de
-- 100 E$), puis PUBLISH. Le serveur vérifie les prix (GestureRules.catalog).

local Pointer = require(script.Parent.Pointer)
local TaskPanel = require(script.Parent.Parent:WaitForChild("UI"):WaitForChild("TaskPanel")) :: any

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
	local buttons: { { at: Vector2, row: number, sign: string } } = {}
	for i, name in products do
		local y = 50 + i * 72
		local row = TaskPanel.box(content, { pos = Vector2.new(ROW_X, y), size = Vector2.new(440, 58), color = Color3.fromRGB(16, 44, 26), stroke = 2, radius = 6, z = 3 })
		rowBoxes[i] = row
		local label = TaskPanel.text(row, name, Vector2.new(110, 29), Vector2.new(200, 30), 18, GREEN, 4)
		label.TextXAlignment = Enum.TextXAlignment.Left
		label.TextStrokeTransparency = 1
		priceLabels[i] = TaskPanel.text(row, money(prices[i]), Vector2.new(290, 29), Vector2.new(130, 30), 20, Color3.new(1, 1, 1), 4)
		for k, sign in { "-", "+" } do
			local at = Vector2.new(ROW_X + 140 + (k - 1) * 48, y)
			local b = TaskPanel.box(content, { pos = at, size = Vector2.new(40, 40), color = if sign == "+" then Color3.fromRGB(40, 140, 70) else Color3.fromRGB(150, 50, 40), stroke = 2, radius = 8, z = 5 })
			TaskPanel.text(b, sign, Vector2.new(20, 19), Vector2.new(36, 36), 26, nil, 6)
			table.insert(buttons, { at = at, row = i, sign = sign })
		end
	end

	-- mémo des changements
	local memo = TaskPanel.box(content, { pos = Vector2.new(600, 200), size = Vector2.new(200, 260), color = Color3.fromRGB(250, 246, 232), stroke = 3, rotation = 3, z = 3 })
	TaskPanel.text(memo, ctx.payload.memoTitle or "PRICE CHANGES", Vector2.new(100, 24), Vector2.new(190, 24), 17, Color3.fromRGB(180, 30, 30), 4).TextStrokeTransparency = 1
	for k, change in changes do
		local line = TaskPanel.text(memo, `{products[change.row]}\n{money(change.from)} → {money(change.to)}`, Vector2.new(100, 30 + k * 66),
			Vector2.new(190, 56), 15, Color3.fromRGB(40, 30, 20), 4)
		line.TextWrapped = true
		line.TextStrokeTransparency = 1
	end
	local publish = TaskPanel.box(content, { pos = Vector2.new(600, 430), size = Vector2.new(180, 64), color = Color3.fromRGB(40, 150, 80), stroke = 4, radius = 12, z = 3 })
	TaskPanel.text(publish, "PUBLISH", Vector2.new(90, 32), Vector2.new(170, 50), 26, nil, 4)
	local hint = TaskPanel.text(content, if ctx.payload.heading then "Apply the memo's changes, then publish" else "Apply the memo's price changes, then publish", Vector2.new(W / 2, H - 22), Vector2.new(W - 40, 26), 20, nil, 50)

	local done = false
	local stop = Pointer.listen({
		down = function(point)
			if done then return end
			local p = panel.toLocal(point)
			for _, b in buttons do
				if math.abs(p.X - b.at.X) < 22 and math.abs(p.Y - b.at.Y) < 22 then
					ctx.sound("keyTap", 0.35, if b.sign == "+" then 1.1 else 0.9)
					prices[b.row] = math.max(0, prices[b.row] + (if b.sign == "+" then 100 else -100))
					priceLabels[b.row].Text = money(prices[b.row])
					ctx.input(`adj:{b.row}:{b.sign}`)
				end
			end
			if math.abs(p.X - 600) < 90 and math.abs(p.Y - 430) < 32 then
				ctx.sound("snap", 0.4, 1)
				ctx.input("publish")
			end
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
				rowBoxes[i].BackgroundColor3 = Color3.fromRGB(16, 44, 26)
			end
		end
		if typeof(state.wrong) == "number" then
			ctx.sound("denied", 0.5)
			panel.shake(6)
			rowBoxes[state.wrong].BackgroundColor3 = Color3.fromRGB(90, 24, 20)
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
