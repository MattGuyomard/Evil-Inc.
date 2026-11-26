--!strict
-- Erase the Plan, en panneau 2D façon Among Us : le tableau blanc de la salle de
-- réunion et son « Plan domination » au feutre. La brosse suit le pointeur ;
-- maintenir le clic efface. Même découpage que le serveur (SurfaceWipe.Board),
-- rejoué localement pour un affichage immédiat ; le serveur valide.

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local TweenService = game:GetService("TweenService")

local SurfaceWipe = require(ReplicatedStorage.Shared.SurfaceWipe)
local Pointer = require(script.Parent.Pointer)
local TaskPanel = require(script.Parent.Parent:WaitForChild("UI"):WaitForChild("TaskPanel")) :: any

local Module = {}
Module.mode = "panel"

function Module.start(ctx: any)
	local size: Vector2 = ctx.payload.size
	local ink: SurfaceGui? = ctx.payload.ink
	local source = ink and ink:FindFirstChildOfClass("TextLabel")
	local layout = SurfaceWipe.Board
	local W = 640
	local S = (W - 60) / size.X
	local boardH = size.Y * S
	local H = math.floor(boardH + 150)
	local C = Vector2.new(W / 2, 80 + boardH / 2)
	local caption = TaskPanel.zoneName(ctx.model) or "Meeting"
	local panel = TaskPanel.open({ width = W, height = H, caption = caption, screen = Color3.fromRGB(96, 58, 42) })
	panel.onClose(ctx.close)
	local content = panel.content

	local wall = TaskPanel.box(content, { pos = Vector2.new(W / 2, H / 2), size = Vector2.new(W, H), color = Color3.fromRGB(104, 34, 46), z = 1 })
	TaskPanel.gradient(wall, Color3.fromRGB(120, 42, 56), Color3.fromRGB(88, 28, 40))
	TaskPanel.box(content, { pos = C, size = Vector2.new(size.X * S + 20, boardH + 20), color = Color3.fromRGB(190, 194, 200), stroke = 4, radius = 8, z = 2 })
	local board = TaskPanel.box(content, { pos = C, size = Vector2.new(size.X * S, boardH), color = Color3.fromRGB(250, 250, 248), stroke = 3, z = 3 })
	TaskPanel.box(content, { pos = C + Vector2.new(0, boardH / 2 + 22), size = Vector2.new(size.X * S * 0.7, 14), color = Color3.fromRGB(170, 174, 180), stroke = 3, radius = 4, z = 4 })
	for k, color in { Color3.fromRGB(40, 60, 160), Color3.fromRGB(200, 40, 40), Color3.fromRGB(30, 140, 60) } do
		TaskPanel.box(content, { pos = C + Vector2.new(-120 + k * 50, boardH / 2 + 12), size = Vector2.new(40, 10), color = color, stroke = 2, radius = -1, z = 5 })
	end

	-- texte découpé en cellules (iy = 0 en bas, comme SurfaceWipe)
	local cells: { Frame } = {}
	local cw, ch = size.X * S / layout.columns, boardH / layout.rows
	for ix = 0, layout.columns - 1 do
		for iy = 0, layout.rows - 1 do
			local top = layout.rows - iy - 1
			local cell = Instance.new("Frame")
			cell.BackgroundTransparency = 1
			cell.ClipsDescendants = true
			cell.Position = UDim2.fromOffset(ix * cw, top * ch)
			cell.Size = UDim2.fromOffset(cw + 1, ch + 1)
			cell.ZIndex = 4
			cell.Parent = board
			local text = Instance.new("TextLabel")
			text.BackgroundTransparency = 1
			text.Position = UDim2.fromOffset(-ix * cw, -top * ch)
			text.Size = UDim2.fromOffset(size.X * S, boardH)
			text.Text = if source then source.Text else "DOMINATION PLAN"
			text.Font = if source then source.Font else Enum.Font.PermanentMarker
			text.TextColor3 = if source then source.TextColor3 else Color3.fromRGB(40, 50, 130)
			text.TextScaled = true
			text.ZIndex = 5
			text.Parent = cell
			cells[ix * layout.rows + iy + 1] = cell
		end
	end

	-- brosse effaceuse
	local eraser = Instance.new("Frame")
	eraser.BackgroundTransparency = 1
	eraser.Size = UDim2.fromOffset(1, 1)
	eraser.ZIndex = 30
	eraser.Parent = content
	local felt = TaskPanel.box(eraser, { pos = Vector2.new(0, 8), size = Vector2.new(layout.halfWidth * 2 * S, layout.halfHeight * 2 * S * 0.5), color = Color3.fromRGB(70, 70, 76), stroke = 3, radius = 6, z = 30 })
	TaskPanel.box(eraser, { pos = Vector2.new(0, -12), size = Vector2.new(layout.halfWidth * 2 * S, layout.halfHeight * 2 * S * 0.6), color = Color3.fromRGB(40, 90, 180), stroke = 3, radius = 10, z = 31 })
	local _ = felt
	local hint = TaskPanel.text(content, "Erase the plan before the inspection!", Vector2.new(W / 2, 30), Vector2.new(W - 60, 34), 24, nil, 50)

	local local_ = SurfaceWipe.new(size.X, size.Y, layout)
	local pressed = false
	local lastSound, lastTime = 0, os.clock()
	local function toItem(px: Vector2): Vector2
		return Vector2.new((px.X - C.X) / S, (C.Y - px.Y) / S)
	end
	local function erase(px: Vector2)
		local p = toItem(px)
		if math.abs(p.X) > size.X / 2 or math.abs(p.Y) > size.Y / 2 then
			return
		end
		ctx.input(p)
		local now = os.clock()
		local _, _, changed = local_(p, math.max(now - lastTime, 1 / 60))
		lastTime = now
		for _, index in changed or {} do
			local cell = cells[index]
			if cell then
				local text = cell:FindFirstChildOfClass("TextLabel")
				if text then
					TweenService:Create(text, TweenInfo.new(0.12), { TextTransparency = 1 }):Play()
				end
			end
		end
		if now - lastSound > 0.3 then
			lastSound = now
			ctx.sound("marker", 0.3, 1.3 + math.random() * 0.2, 0.4)
		end
	end
	local stop = Pointer.listen({
		down = function(screen)
			pressed = true
			local px = panel.toLocal(screen)
			eraser.Position = UDim2.fromOffset(px.X, px.Y)
			lastTime = os.clock()
			erase(px)
		end,
		move = function(screen)
			local px = panel.toLocal(screen)
			eraser.Position = UDim2.fromOffset(px.X, px.Y)
			eraser.Rotation = if pressed then math.sin(os.clock() * 20) * 3 else 0
			if pressed then
				erase(px)
			end
		end,
		up = function()
			pressed = false
			ctx.input(false)
			local_(false, 0)
		end,
	})

	return {
		finishDelay = 1.1,
		confirm = function()
			hint.Text = ""
			for _, cell in cells do
				local text = cell:FindFirstChildOfClass("TextLabel")
				if text then text.TextTransparency = 1 end
			end
			panel.stamp("DONE!")
		end,
		stop = function()
			stop()
			panel.close()
		end,
	}
end

return Module
