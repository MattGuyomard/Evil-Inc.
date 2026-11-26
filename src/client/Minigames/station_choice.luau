--!strict
-- Choix sur une console (Feed the Specimens, Sort the Pneumatic Mail), en
-- panneau 2D façon Among Us : écran d'indication ambre et gros boutons.
-- Mauvais choix : buzzer, secousse et message ; le serveur valide (stationChoice).

local TweenService = game:GetService("TweenService")

local TaskPanel = require(script.Parent.Parent:WaitForChild("UI"):WaitForChild("TaskPanel")) :: any

local Module = {}
Module.mode = "panel"

local W, H = 600, 520
local AMBER = Color3.fromRGB(255, 190, 70)

function Module.start(ctx: any)
	local options: { string } = ctx.payload.options
	local title: string = ctx.payload.title or "CONSOLE"
	local mail = string.find(title, "MAIL") ~= nil
	local caption = TaskPanel.zoneName(ctx.model) or (if mail then "Supplies" else "Creature Care")
	local panel = TaskPanel.open({ width = W, height = H, caption = caption, screen = Color3.fromRGB(52, 58, 56) })
	panel.onClose(ctx.close)
	local content = panel.content

	local base = TaskPanel.box(content, { pos = Vector2.new(W / 2, H / 2), size = Vector2.new(W, H), color = Color3.fromRGB(60, 68, 66), z = 1 })
	TaskPanel.gradient(base, Color3.fromRGB(76, 86, 82), Color3.fromRGB(44, 50, 48))
	TaskPanel.text(content, title, Vector2.new(W / 2, 34), Vector2.new(W - 40, 36), 28, Color3.fromRGB(230, 236, 230), 5)
	-- écran d'indication
	local lcd = TaskPanel.box(content, { pos = Vector2.new(W / 2, 140), size = Vector2.new(W - 80, 120), color = Color3.fromRGB(30, 22, 10), stroke = 4, radius = 12, z = 3 })
	TaskPanel.gradient(lcd, Color3.fromRGB(46, 32, 14), Color3.fromRGB(22, 16, 8))
	local clue = TaskPanel.text(lcd, ctx.payload.clue or "", Vector2.new((W - 80) / 2, 60), Vector2.new(W - 120, 90), 30, AMBER, 4)
	clue.TextWrapped = true
	clue.TextStrokeTransparency = 1
	-- illustration : capsule pneumatique ou gamelle
	if mail then
		local capsule = TaskPanel.box(content, { pos = Vector2.new(W / 2, 250), size = Vector2.new(200, 56), color = Color3.fromRGB(120, 176, 166), stroke = 4, radius = -1, z = 4 })
		TaskPanel.box(capsule, { pos = Vector2.new(100, 28), size = Vector2.new(90, 30), color = Color3.fromRGB(250, 244, 220), stroke = 2, radius = 4, z = 5 })
	else
		for k = -1, 1 do
			TaskPanel.circle(content, Vector2.new(W / 2 + k * 80, 252), 60, Color3.fromRGB(70, 140, 90), 3, 4)
			TaskPanel.circle(content, Vector2.new(W / 2 + k * 80 - 12, 244), 14, Color3.fromRGB(255, 220, 80), 2, 5)
			TaskPanel.circle(content, Vector2.new(W / 2 + k * 80 + 12, 244), 14, Color3.fromRGB(255, 220, 80), 2, 5)
		end
	end

	local buttons: { TextButton } = {}
	local locked = false
	local count = #options
	local bw = math.min(170, (W - 60) / count - 16)
	for i, name in options do
		local b = Instance.new("TextButton")
		b.AnchorPoint = Vector2.new(0.5, 0.5)
		b.Position = UDim2.fromOffset(W / 2 + (i - (count + 1) / 2) * (bw + 18), 400)
		b.Size = UDim2.fromOffset(bw, 130)
		b.BackgroundColor3 = if mail then Color3.fromRGB(176, 132, 64) else Color3.fromRGB(80, 150, 100)
		b.Text = name
		b.TextWrapped = true
		b.FontFace = TaskPanel.FONT
		b.TextSize = 26
		b.TextColor3 = Color3.new(1, 1, 1)
		b.TextStrokeTransparency = 0
		b.AutoButtonColor = false
		b.ZIndex = 10
		b.Parent = content
		local corner = Instance.new("UICorner"); corner.CornerRadius = UDim.new(0, 16); corner.Parent = b
		TaskPanel.stroke(b, 4)
		if not mail then
			-- portion de nourriture qui grossit
			for k = 1, i * 2 do
				local pellet = TaskPanel.circle(b, Vector2.new(bw / 2 + (k - i - 0.5) * 12, 104 - (k % 2) * 8), 16, Color3.fromRGB(170, 110, 60), 2, 11)
				pellet.Active = false
			end
		end
		local scale = Instance.new("UIScale"); scale.Parent = b
		b.MouseEnter:Connect(function() TweenService:Create(scale, TweenInfo.new(0.08), { Scale = 1.06 }):Play() end)
		b.MouseLeave:Connect(function() TweenService:Create(scale, TweenInfo.new(0.08), { Scale = 1 }):Play() end)
		b.Activated:Connect(function()
			if locked then
				return
			end
			locked = true
			TweenService:Create(scale, TweenInfo.new(0.06), { Scale = 0.94 }):Play()
			ctx.sound("toggle", 0.5, 1)
			ctx.input(i)
			task.delay(1.3, function()
				locked = false
				TweenService:Create(scale, TweenInfo.new(0.08), { Scale = 1 }):Play()
			end)
		end)
		buttons[i] = b
	end

	return {
		finishDelay = 1.2,
		sync = function(state: any)
			if typeof(state) ~= "table" then
				return
			end
			if typeof(state.message) == "string" then
				ctx.sound("denied", 0.5)
				panel.shake(8)
				clue.Text = state.message
				clue.TextColor3 = Color3.fromRGB(255, 90, 70)
				local b = buttons[state.choice]
				if b then
					local color = b.BackgroundColor3
					b.BackgroundColor3 = Color3.fromRGB(200, 50, 40)
					task.delay(0.6, function() b.BackgroundColor3 = color end)
				end
				task.delay(1.3, function()
					clue.Text = ctx.payload.clue or ""
					clue.TextColor3 = AMBER
				end)
			end
		end,
		confirm = function()
			locked = true
			clue.Text = if mail then "CAPSULE SENT" else "RATION DISPENSED"
			clue.TextColor3 = Color3.fromRGB(120, 255, 140)
			ctx.sound(if mail then "door" else "brew", 0.5, 1)
			panel.stamp("DONE!")
		end,
		stop = function()
			panel.close()
		end,
	}
end

return Module
