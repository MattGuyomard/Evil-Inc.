--!strict
-- Clean the Tank Glass, en panneau 2D façon Among Us.
-- Vitre vue de face (grille du serveur), eau et créature derrière. Trois outils :
-- pulvérisateur (mousse sur la saleté), éponge (frotte la mousse), raclette
-- (sèche les traces mouillées). À mi-parcours, la créature crache sur la vitre.
-- Validation serveur (CustodialRules.glass).

local RunService = game:GetService("RunService")
local TweenService = game:GetService("TweenService")

local Pointer = require(script.Parent.Pointer)
local TaskPanel = require(script.Parent.Parent:WaitForChild("UI"):WaitForChild("TaskPanel")) :: any

local Module = {}
Module.mode = "panel"

local W, H = 640, 580
local S = 48
local C = Vector2.new(262, 290)
local COLORS = {
	[1] = { Color3.fromRGB(104, 116, 70), 0.12 }, -- crasse épaisse
	[2] = { Color3.fromRGB(150, 160, 140), 0.2 }, -- ventouse
	[3] = { Color3.fromRGB(196, 206, 192), 0.35 }, -- buée
	[4] = { Color3.fromRGB(248, 250, 252), 0.08 }, -- mousse
	[5] = { Color3.fromRGB(176, 220, 240), 0.5 }, -- mouillé
}
local TOOLS = { "spray", "sponge", "blade" }
local LABELS = { spray = "Spray", sponge = "Sponge", blade = "Squeegee" }
local TOOL_COLORS = { spray = Color3.fromRGB(70, 140, 220), sponge = Color3.fromRGB(230, 196, 50), blade = Color3.fromRGB(60, 60, 66) }

function Module.start(ctx: any)
	local caption = TaskPanel.zoneName(ctx.model) or "Creature Care"
	local panel = TaskPanel.open({ width = W, height = H, caption = caption, screen = Color3.fromRGB(26, 40, 46) })
	panel.onClose(ctx.close)
	local content = panel.content
	local size = ctx.payload.size
	local gw, gh = size[1], size[2]
	local function toPx(p: Vector2): Vector2 return Vector2.new(C.X + p.X * S, C.Y - p.Y * S) end
	local function toItem(px: Vector2): Vector2 return Vector2.new((px.X - C.X) / S, (C.Y - px.Y) / S) end

	-- eau et créature derrière la vitre
	local water = TaskPanel.box(content, { pos = C, size = Vector2.new(gw * S, gh * S), color = Color3.fromRGB(24, 86, 110), z = 1 })
	TaskPanel.gradient(water, Color3.fromRGB(40, 120, 146), Color3.fromRGB(14, 48, 66))
	for i = 1, 6 do
		local weed = TaskPanel.box(content, { pos = Vector2.new(C.X - gw * S / 2 + i * 70, C.Y + gh * S / 2 - 40), size = Vector2.new(16, 110 + (i % 3) * 30), color = Color3.fromRGB(40, 110, 70), radius = -1, rotation = (i % 2) * 10 - 5, z = 2 })
		weed.Active = false
	end
	local creature = Instance.new("Frame")
	creature.BackgroundTransparency = 1
	creature.Size = UDim2.fromOffset(1, 1)
	creature.Position = UDim2.fromOffset(C.X + 60, C.Y - 20)
	creature.ZIndex = 3
	creature.Parent = content
	TaskPanel.circle(creature, Vector2.zero, 170, Color3.fromRGB(16, 30, 36), 0, 3)
	for k = 0, 4 do
		local tentacle = TaskPanel.box(creature, { pos = Vector2.new(-60 + k * 30, 100), size = Vector2.new(24, 120), color = Color3.fromRGB(16, 30, 36), radius = -1, rotation = -20 + k * 10, z = 3 })
		tentacle.Active = false
	end
	local eyeL = TaskPanel.circle(creature, Vector2.new(-30, -10), 30, Color3.fromRGB(255, 214, 70), 0, 4)
	local eyeR = TaskPanel.circle(creature, Vector2.new(30, -10), 30, Color3.fromRGB(255, 214, 70), 0, 4)
	local _ = eyeL
	local _2 = eyeR

	-- grille de saleté
	local cells: { Frame } = {}
	local cellW, cellH = gw / 14 * S, gh / 14 * S
	local states: { number } = {}
	local appliers: { (number) -> () } = {}
	for i, cell in ctx.payload.cells do
		local state = if cell.dirt > 0 then (if cell.foam then 4 else cell.kind) elseif cell.wet then 5 else 0
		-- taches rondes qui se chevauchent : rendu plus organique qu'une grille
		local blob = 1.35 + ((i * 37) % 10) / 40
		local frame = TaskPanel.box(content, { pos = toPx(cell.point), size = Vector2.new(cellW * blob, cellH * blob), color = Color3.new(1, 1, 1), transparency = 1, radius = -1, z = 10 })
		cells[i] = frame
		states[i] = -1
		local function apply(value: number)
			states[i] = value
			local style = COLORS[value]
			if style then
				frame.BackgroundColor3 = style[1]
				frame.BackgroundTransparency = style[2]
			else
				frame.BackgroundTransparency = 1
			end
			local ring = frame:FindFirstChild("Ring")
			if value == 2 and not ring then
				local r = TaskPanel.box(frame, { pos = Vector2.new(cellW / 2, cellH / 2), size = Vector2.new(cellW * 0.8, cellW * 0.8), color = Color3.new(), transparency = 1, radius = -1, z = 11, name = "Ring" })
				TaskPanel.stroke(r, 3, Color3.fromRGB(90, 96, 84))
			elseif value ~= 2 and ring then
				ring:Destroy()
			end
		end
		appliers[i] = apply
		apply(state)
	end
	local function setState(i: number, value: number)
		if states[i] ~= value and appliers[i] then
			appliers[i](value)
		end
	end
	-- cadre de la vitre et montants
	TaskPanel.box(content, { pos = C, size = Vector2.new(gw * S + 14, gh * S + 14), color = Color3.new(), transparency = 1, stroke = 6, radius = 8, z = 20 })

	-- barre d'outils
	local tool = "spray"
	local buttons: { [string]: TextButton } = {}
	for k, name in TOOLS do
		local b = Instance.new("TextButton")
		b.AnchorPoint = Vector2.new(0.5, 0.5)
		b.Position = UDim2.fromOffset(W - 62, 140 + (k - 1) * 120)
		b.Size = UDim2.fromOffset(96, 96)
		b.BackgroundColor3 = TOOL_COLORS[name]
		b.Text = LABELS[name]
		b.FontFace = TaskPanel.FONT
		b.TextSize = 20
		b.TextColor3 = Color3.new(1, 1, 1)
		b.TextStrokeTransparency = 0
		b.ZIndex = 30
		b.Parent = content
		local c = Instance.new("UICorner"); c.CornerRadius = UDim.new(0, 14); c.Parent = b
		TaskPanel.stroke(b, 4)
		buttons[name] = b
		b.Activated:Connect(function()
			tool = name
			ctx.sound("snap", 0.4, 0.9 + k * 0.1)
			for n, other in buttons do
				local st = other:FindFirstChildOfClass("UIStroke")
				if st then st.Color = if n == name then Color3.fromRGB(255, 220, 80) else TaskPanel.OUTLINE end
			end
		end)
	end
	local first = buttons.spray:FindFirstChildOfClass("UIStroke")
	if first then first.Color = Color3.fromRGB(255, 220, 80) end

	-- curseurs d'outil
	local cursor = Instance.new("Frame")
	cursor.BackgroundTransparency = 1
	cursor.Size = UDim2.fromOffset(1, 1)
	cursor.ZIndex = 40
	cursor.Parent = content
	local sprayCursor = TaskPanel.box(cursor, { pos = Vector2.new(20, 30), size = Vector2.new(34, 60), color = TOOL_COLORS.spray, stroke = 3, radius = 8, z = 41 })
	TaskPanel.box(sprayCursor, { pos = Vector2.new(4, -8), size = Vector2.new(30, 14), color = Color3.fromRGB(230, 230, 236), stroke = 3, radius = 4, z = 42 })
	local spongeCursor = TaskPanel.box(cursor, { pos = Vector2.zero, size = Vector2.new(80, 52), color = TOOL_COLORS.sponge, stroke = 3, radius = 12, z = 41 })
	local bladeCursor = TaskPanel.box(cursor, { pos = Vector2.zero, size = Vector2.new(2.9 * S, 16), color = Color3.fromRGB(30, 30, 34), stroke = 3, radius = 6, z = 41 })
	TaskPanel.box(bladeCursor, { pos = Vector2.new(1.45 * S, 50), size = Vector2.new(16, 80), color = Color3.fromRGB(230, 190, 40), stroke = 3, radius = -1, z = 40 })

	local hint = TaskPanel.text(content, "Spray the grime", Vector2.new(C.X, 26), Vector2.new(gw * S, 36), 24, nil, 50)
	local pressed = false
	local position = C
	local lastSound = 0
	local function puff(px: Vector2)
		for _ = 1, 3 do
			local d = TaskPanel.circle(content, px + Vector2.new(math.random(-10, 10), math.random(-10, 10)), 14, Color3.fromRGB(230, 244, 255), 0, 35)
			d.BackgroundTransparency = 0.3
			TweenService:Create(d, TweenInfo.new(0.35), { Size = UDim2.fromOffset(46, 46), BackgroundTransparency = 1 }):Play()
			task.delay(0.4, function() d:Destroy() end)
		end
	end
	local stop = Pointer.listen({
		down = function(screen)
			pressed = true
			position = panel.toLocal(screen)
			if tool == "spray" then
				ctx.sound("sprayBottle", 0.5, 1)
				puff(position)
			end
		end,
		move = function(screen)
			position = panel.toLocal(screen)
		end,
		up = function()
			pressed = false
			ctx.input(false)
		end,
	})
	local step = RunService.RenderStepped:Connect(function()
		cursor.Position = UDim2.fromOffset(position.X, position.Y)
		sprayCursor.Visible = tool == "spray"
		spongeCursor.Visible = tool == "sponge"
		bladeCursor.Visible = tool == "blade"
		local p = toItem(position)
		if pressed and math.abs(p.X) <= gw / 2 and math.abs(p.Y) <= gh / 2 then
			ctx.sample({ tool = tool, point = p })
			if tool ~= "spray" and os.clock() - lastSound > 0.3 then
				lastSound = os.clock()
				ctx.sound(if tool == "blade" then "squeak" else "wipe", 0.3, 0.9 + math.random() * 0.3, 0.45)
			elseif tool == "spray" and os.clock() - lastSound > 0.45 then
				lastSound = os.clock()
				ctx.sound("sprayBottle", 0.4, 1 + math.random() * 0.1)
				puff(position)
			end
		end
		creature.Position = UDim2.fromOffset(C.X + 60 + math.sin(os.clock() * 0.7) * 40, C.Y - 20 + math.sin(os.clock() * 1.1) * 18)
	end)

	return {
		finishDelay = 1.2,
		sync = function(state: any)
			if typeof(state) ~= "table" then
				return
			end
			if typeof(state.grid) == "table" then
				for i, value in state.grid do
					setState(i, value)
				end
			end
			if state.reaction then
				-- la créature crache sur la vitre
				ctx.sound("creatureGlop", 0.7, 1)
				ctx.sound("creatureGrowl", 0.4, 1.1)
				panel.shake(10)
				local point = ctx.payload.eventPoint
				if typeof(point) == "Vector2" then
					local splat = TaskPanel.circle(content, toPx(point), 30, Color3.fromRGB(120, 200, 90), 3, 15)
					TweenService:Create(splat, TweenInfo.new(0.2, Enum.EasingStyle.Back), { Size = UDim2.fromOffset(150, 150) }):Play()
					TweenService:Create(splat, TweenInfo.new(1.2), { BackgroundTransparency = 1 }):Play()
					task.delay(1.3, function() splat:Destroy() end)
				end
				hint.Text = "Yuck! The creature spat on the glass!"
				return
			end
			if typeof(state.needsSpray) == "number" then
				hint.Text = if state.needsSpray > 0 then "Spray the grime"
					elseif (state.needsScrub or 0) > 0 then "Scrub the foam with the sponge"
					else "Dry the streaks with the squeegee"
			end
		end,
		confirm = function()
			hint.Text = ""
			for i in states do
				setState(i, 0)
			end
			-- l'œil de la créature vient se coller à la vitre
			local eye = TaskPanel.circle(content, C, 40, Color3.fromRGB(230, 206, 120), 4, 25)
			local pupil = TaskPanel.box(eye, { pos = Vector2.new(20, 20), size = Vector2.new(8, 30), color = Color3.fromRGB(14, 14, 16), radius = -1, z = 26 })
			TweenService:Create(eye, TweenInfo.new(0.5, Enum.EasingStyle.Back), { Size = UDim2.fromOffset(240, 240) }):Play()
			TweenService:Create(pupil, TweenInfo.new(0.5, Enum.EasingStyle.Back), { Size = UDim2.fromOffset(46, 170), Position = UDim2.fromOffset(120, 120) }):Play()
			ctx.sound("creatureGlop", 0.5, 0.8)
			task.wait(0.6)
			panel.stamp("DONE!")
		end,
		stop = function()
			stop()
			step:Disconnect()
			panel.close()
		end,
	}
end

return Module
