--!strict
-- Weigh Packages, en panneau 2D façon Among Us (réutilisé par Prepare a Secret
-- Shipment). Balance à affichage numérique, étiquette du poids voulu, boutons de
-- contrepoids +1 / +2 / +5 (cliquer un poids posé le retire), puis SEAL.
-- Le serveur tient le total et valide (GestureRules.weigh).

local TweenService = game:GetService("TweenService")

local Pointer = require(script.Parent.Pointer)
local TaskPanel = require(script.Parent.Parent:WaitForChild("UI"):WaitForChild("TaskPanel")) :: any

local Module = {}
Module.mode = "panel"

local W, H = 620, 520
local WEIGHTS = { 1, 2, 5 }
local GREEN = Color3.fromRGB(120, 255, 140)

function Module.start(ctx: any)
	local caption = ctx.caption or TaskPanel.zoneName(ctx.model) or "Stockroom"
	local panel = TaskPanel.open({ width = W, height = H, caption = caption, screen = Color3.fromRGB(60, 66, 70) })
	panel.onClose(ctx.close)
	local content = panel.content
	local target: number = ctx.payload.target or 10

	local back = TaskPanel.box(content, { pos = Vector2.new(W / 2, H / 2), size = Vector2.new(W, H), color = Color3.fromRGB(86, 92, 98), z = 1 })
	TaskPanel.gradient(back, Color3.fromRGB(104, 110, 116), Color3.fromRGB(64, 68, 74))

	-- balance
	local platform = TaskPanel.box(content, { pos = Vector2.new(230, 300), size = Vector2.new(300, 24), color = Color3.fromRGB(190, 194, 200), stroke = 4, radius = 6, z = 3 })
	TaskPanel.box(content, { pos = Vector2.new(230, 360), size = Vector2.new(80, 100), color = Color3.fromRGB(120, 124, 130), stroke = 4, z = 2 })
	local screen = TaskPanel.box(content, { pos = Vector2.new(230, 400), size = Vector2.new(180, 60), color = Color3.fromRGB(20, 30, 22), stroke = 4, radius = 8, z = 4 })
	local readout = TaskPanel.text(screen, "0 kg", Vector2.new(90, 30), Vector2.new(170, 50), 34, GREEN, 5)
	readout.TextStrokeTransparency = 1
	local parcel = TaskPanel.box(content, { pos = Vector2.new(180, 250), size = Vector2.new(120, 80), color = Color3.fromRGB(190, 146, 92), stroke = 4, radius = 6, z = 4 })
	local tag = TaskPanel.box(parcel, { pos = Vector2.new(60, 40), size = Vector2.new(84, 44), color = Color3.fromRGB(250, 246, 232), stroke = 2, z = 5 })
	TaskPanel.text(tag, target .. " kg", Vector2.new(42, 22), Vector2.new(80, 40), 22, Color3.fromRGB(180, 40, 30), 6).TextStrokeTransparency = 1
	local tray = Instance.new("Frame")
	tray.BackgroundTransparency = 1
	tray.Position = UDim2.fromOffset(250, 250)
	tray.Size = UDim2.fromOffset(120, 80)
	tray.ZIndex = 4
	tray.Parent = content
	local list = Instance.new("UIGridLayout")
	list.CellSize = UDim2.fromOffset(36, 26)
	list.CellPadding = UDim2.fromOffset(4, 4)
	list.VerticalAlignment = Enum.VerticalAlignment.Bottom
	list.Parent = tray

	-- boutons de contrepoids et SEAL
	local buttons: { [number]: Frame } = {}
	for i, w in WEIGHTS do
		local b = TaskPanel.box(content, { pos = Vector2.new(500, 140 + (i - 1) * 80), size = Vector2.new(130, 62), color = Color3.fromRGB(70, 74, 80), stroke = 4, radius = 12, z = 3 })
		TaskPanel.text(b, "+" .. w .. " kg", Vector2.new(65, 31), Vector2.new(120, 50), 26, nil, 4)
		buttons[w] = b
	end
	local seal = TaskPanel.box(content, { pos = Vector2.new(500, 400), size = Vector2.new(130, 70), color = Color3.fromRGB(40, 150, 80), stroke = 4, radius = 12, z = 3 })
	TaskPanel.text(seal, "SEAL", Vector2.new(65, 35), Vector2.new(120, 56), 30, nil, 4)
	local hint = TaskPanel.text(content, "Match the label: add counterweights, click one to remove it", Vector2.new(W / 2, 40), Vector2.new(W - 40, 30), 20, nil, 50)

	local total = 0
	local placed: { Frame } = {}
	local done = false
	local function redraw(counts: { number })
		for _, f in placed do f:Destroy() end
		table.clear(placed)
		for i, w in WEIGHTS do
			for _ = 1, counts[i] do
				local block = TaskPanel.box(tray, { pos = Vector2.zero, size = Vector2.new(36, 26), color = Color3.fromRGB(120, 124, 130), stroke = 2, radius = 4, z = 5 })
				TaskPanel.text(block, tostring(w), Vector2.new(18, 13), Vector2.new(30, 22), 16, nil, 6)
				block:SetAttribute("Weight", w)
				table.insert(placed, block)
			end
		end
	end
	local function press(frame: Frame)
		local scale = frame:FindFirstChildOfClass("UIScale") or Instance.new("UIScale")
		scale.Parent = frame
		scale.Scale = 0.9
		TweenService:Create(scale, TweenInfo.new(0.12), { Scale = 1 }):Play()
	end

	local stop = Pointer.listen({
		down = function(screenPoint)
			if done then return end
			local p = panel.toLocal(screenPoint)
			for w, b in buttons do
				local at = Vector2.new(b.Position.X.Offset, b.Position.Y.Offset)
				if math.abs(p.X - at.X) < 65 and math.abs(p.Y - at.Y) < 31 then
					press(b)
					ctx.sound("keyTap", 0.4, 0.9 + w * 0.05)
					ctx.input("add:" .. w)
				end
			end
			if math.abs(p.X - 500) < 65 and math.abs(p.Y - 400) < 35 then
				press(seal)
				ctx.sound("snap", 0.4, 1)
				ctx.input("ok")
			end
			for _, block in placed do
				local abs = block.AbsolutePosition
				local size = block.AbsoluteSize
				if screenPoint.X >= abs.X and screenPoint.X <= abs.X + size.X and screenPoint.Y >= abs.Y and screenPoint.Y <= abs.Y + size.Y then
					ctx.sound("clockTick", 0.4, 0.9)
					ctx.input("rem:" .. tostring(block:GetAttribute("Weight")))
					break
				end
			end
		end,
	})

	local result = {}
	result.finishDelay = 1.2
	function result.sync(state: any)
		if typeof(state) ~= "table" then return end
		if typeof(state.total) == "number" then
			total = state.total
			readout.Text = total .. " kg"
			readout.TextColor3 = if total == target then GREEN else Color3.fromRGB(255, 200, 90)
			platform.Position = UDim2.fromOffset(230, 300 + math.clamp(total - target, -8, 8))
		end
		if typeof(state.counts) == "table" then
			redraw(state.counts)
		end
		if state.wrong then
			ctx.sound("denied", 0.5)
			panel.shake(8)
			hint.Text = if total < target then "Too light! Add more weight" else "Too heavy! Remove some weight"
		end
	end
	function result.confirm()
		done = true
		hint.Text = ""
		readout.TextColor3 = GREEN
		ctx.sound("toggle", 0.5, 1)
		panel.stamp("SEALED!")
	end
	function result.stop()
		stop()
		panel.close()
	end
	return result
end

return Module
