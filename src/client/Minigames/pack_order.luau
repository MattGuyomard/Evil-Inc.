--!strict
-- Pack an Order, en panneau 2D façon Among Us (réutilisé par Prepare a Secret
-- Shipment). Bon de commande à gauche, 6 objets sur l'étagère : glisser les bons
-- dans le carton (un intrus est renvoyé), puis passer le scotch de gauche à
-- droite sur le carton fermé. Le serveur valide (GestureRules.packOrder).

local RunService = game:GetService("RunService")
local TweenService = game:GetService("TweenService")

local Pointer = require(script.Parent.Pointer)
local TaskPanel = require(script.Parent.Parent:WaitForChild("UI"):WaitForChild("TaskPanel")) :: any

local Module = {}
Module.mode = "panel"

-- même ordre que GestureRules.PackItems
local ITEMS = {
	{ name = "Stapler", color = Color3.fromRGB(200, 50, 40) },
	{ name = "Death Ray Battery", color = Color3.fromRGB(90, 230, 110) },
	{ name = "Paper Ream", color = Color3.fromRGB(245, 245, 240) },
	{ name = "Coffee Mug", color = Color3.fromRGB(130, 80, 50) },
	{ name = "Rubber Duck", color = Color3.fromRGB(255, 214, 60) },
	{ name = "Mind-Control Helmet", color = Color3.fromRGB(150, 80, 200) },
	{ name = "Pen Box", color = Color3.fromRGB(60, 110, 210) },
	{ name = "Floppy Disk", color = Color3.fromRGB(40, 40, 46) },
}

local W, H = 660, 540
local BOX_C = Vector2.new(500, 330)
local BOX = Vector2.new(230, 170)

function Module.start(ctx: any)
	local caption = ctx.caption or TaskPanel.zoneName(ctx.model) or "Stockroom"
	local panel = TaskPanel.open({ width = W, height = H, caption = caption, screen = Color3.fromRGB(80, 64, 48) })
	panel.onClose(ctx.close)
	local content = panel.content
	local shown: { number } = ctx.payload.shown or {}
	local wanted: { number } = ctx.payload.wanted or {}

	local back = TaskPanel.box(content, { pos = Vector2.new(W / 2, H / 2), size = Vector2.new(W, H), color = Color3.fromRGB(120, 92, 64), z = 1 })
	TaskPanel.gradient(back, Color3.fromRGB(140, 108, 76), Color3.fromRGB(96, 72, 50))

	-- bon de commande
	local slip = TaskPanel.box(content, { pos = Vector2.new(110, 150), size = Vector2.new(180, 200), color = Color3.fromRGB(250, 246, 232), stroke = 3, rotation = -3, z = 3 })
	TaskPanel.text(slip, "ORDER #" .. math.random(100, 999), Vector2.new(90, 24), Vector2.new(170, 26), 20, Color3.fromRGB(60, 40, 20), 4).TextStrokeTransparency = 1
	local checks: { [number]: TextLabel } = {}
	for i, item in wanted do
		local line = TaskPanel.text(slip, "☐ " .. ITEMS[item].name, Vector2.new(90, 50 + i * 40), Vector2.new(170, 34), 16, Color3.fromRGB(40, 30, 20), 4)
		line.TextStrokeTransparency = 1
		line.TextWrapped = true
		checks[item] = line
	end

	-- étagère : 6 objets
	TaskPanel.box(content, { pos = Vector2.new(190, 400), size = Vector2.new(360, 14), color = Color3.fromRGB(70, 50, 34), stroke = 3, z = 2 })
	TaskPanel.box(content, { pos = Vector2.new(190, 300), size = Vector2.new(360, 14), color = Color3.fromRGB(70, 50, 34), stroke = 3, z = 2 })
	local tiles: { Frame } = {}
	local homes: { Vector2 } = {}
	for slot, item in shown do
		local home = Vector2.new(70 + ((slot - 1) % 3) * 120, if slot <= 3 then 262 else 362)
		local tile = TaskPanel.box(content, { pos = home, size = Vector2.new(96, 64), color = ITEMS[item].color, stroke = 3, radius = 10, z = 6 })
		local name = TaskPanel.text(tile, ITEMS[item].name, Vector2.new(48, 32), Vector2.new(90, 56), 14, nil, 7)
		name.TextWrapped = true
		tiles[slot] = tile
		homes[slot] = home
	end

	-- carton
	local carton = TaskPanel.box(content, { pos = BOX_C, size = BOX, color = Color3.fromRGB(190, 146, 92), stroke = 4, radius = 8, z = 3 })
	TaskPanel.gradient(carton, Color3.fromRGB(206, 162, 104), Color3.fromRGB(160, 120, 76))
	local hole = TaskPanel.box(carton, { pos = BOX / 2, size = BOX - Vector2.new(30, 30), color = Color3.fromRGB(70, 50, 32), radius = 6, z = 4 })
	local tape = TaskPanel.box(carton, { pos = Vector2.new(0, BOX.Y / 2), anchor = Vector2.new(0, 0.5), size = Vector2.new(0, 30), color = Color3.fromRGB(226, 208, 160), z = 6 })
	local guide = TaskPanel.box(carton, { pos = Vector2.new(BOX.X / 2, BOX.Y / 2), size = Vector2.new(BOX.X, 30), color = Color3.fromRGB(255, 255, 255), transparency = 0.8, z = 5 })
	guide.Visible = false

	local hint = TaskPanel.text(content, "Pack only the items on the order slip", Vector2.new(W / 2, 40), Vector2.new(W - 40, 30), 22, nil, 50)

	local stage = "pack"
	local packed: { [number]: boolean } = {}
	local dragging: number? = nil
	local grabOffset = Vector2.zero
	local pressed = false
	local position = Vector2.zero
	local taped = 0

	local function overBox(p: Vector2): boolean
		return math.abs(p.X - BOX_C.X) < BOX.X / 2 and math.abs(p.Y - BOX_C.Y) < BOX.Y / 2
	end

	local stop = Pointer.listen({
		down = function(screen)
			local p = panel.toLocal(screen)
			pressed, position = true, p
			if stage ~= "pack" then return end
			for slot, tile in tiles do
				local at = Vector2.new(tile.Position.X.Offset, tile.Position.Y.Offset)
				if not packed[slot] and math.abs(p.X - at.X) < 48 and math.abs(p.Y - at.Y) < 32 then
					dragging = slot
					grabOffset = at - p
					tile.ZIndex = 20
					ctx.sound("paperGrab", 0.3, 1.2)
				end
			end
		end,
		move = function(screen)
			position = panel.toLocal(screen)
			if dragging then
				local at = position + grabOffset
				tiles[dragging].Position = UDim2.fromOffset(at.X, at.Y)
			end
		end,
		up = function()
			pressed = false
			local slot = dragging
			dragging = nil
			if not slot then return end
			local tile = tiles[slot]
			tile.ZIndex = 6
			if overBox(position) then
				ctx.input("drop:" .. slot)
			else
				TweenService:Create(tile, TweenInfo.new(0.2), { Position = UDim2.fromOffset(homes[slot].X, homes[slot].Y) }):Play()
			end
		end,
	})

	local step = RunService.RenderStepped:Connect(function()
		if stage == "tape" and pressed then
			local x = (position.X - (BOX_C.X - BOX.X / 2)) / BOX.X
			local y = (position.Y - (BOX_C.Y - BOX.Y / 2)) / BOX.Y
			ctx.sample({ s = "tape", x = x, y = y })
		end
	end)

	local result = {}
	result.finishDelay = 1.2
	function result.sync(state: any)
		if typeof(state) ~= "table" then return end
		if typeof(state.packed) == "number" then
			local slot = state.packed
			packed[slot] = true
			local tile = tiles[slot]
			ctx.sound("paperDrop", 0.4, 1)
			TweenService:Create(tile, TweenInfo.new(0.2), { Position = UDim2.fromOffset(BOX_C.X, BOX_C.Y), Size = UDim2.fromOffset(10, 10) }):Play()
			task.delay(0.22, function() tile.Visible = false end)
			local line = checks[shown[slot]]
			if line then line.Text = "☑ " .. ITEMS[shown[slot]].name line.TextColor3 = Color3.fromRGB(40, 140, 60) end
			if state.left == 0 then
				stage = "tape"
				hole.BackgroundColor3 = Color3.fromRGB(176, 132, 82)
				guide.Visible = true
				hint.Text = "Tape the box shut: drag from left to right"
				ctx.sound("snap", 0.4, 0.9)
			end
		end
		if typeof(state.wrong) == "number" then
			local slot = state.wrong
			ctx.sound("denied", 0.5)
			panel.shake(8)
			hint.Text = "That's not on the order!"
			TweenService:Create(tiles[slot], TweenInfo.new(0.3, Enum.EasingStyle.Back), { Position = UDim2.fromOffset(homes[slot].X, homes[slot].Y) }):Play()
			task.delay(1.2, function() if stage == "pack" then hint.Text = "Pack only the items on the order slip" end end)
		end
		if typeof(state.taped) == "number" then
			if state.taped > taped + 0.02 then ctx.sound("plasticStretch", 0.2, 1.3, 0.25) end
			taped = state.taped
			tape.Size = UDim2.fromOffset(BOX.X * taped, 30)
			if state.slipped then
				ctx.sound("denied", 0.4)
				hint.Text = "Keep the tape straight! Start again from the left"
			end
		end
	end
	function result.confirm()
		stage = "done"
		hint.Text = ""
		tape.Size = UDim2.fromOffset(BOX.X, 30)
		guide.Visible = false
		ctx.sound("plasticRip", 0.4, 1.2)
		panel.stamp("PACKED!")
	end
	function result.stop()
		stop()
		step:Disconnect()
		panel.close()
	end
	return result
end

return Module
