--!strict
-- Calibrate the Backup Generator, en panneau 2D façon Among Us.
-- Trois cadrans dont la zone verte dérive en permanence ; sous chacun, un curseur
-- vertical à glisser pour garder l'aiguille dans le vert ; tenue 1,5 s, la
-- cadran se verrouille. Les trois verrouillés : calibré. La dérive vient du serveur (GestureRules.generator).

local RunService = game:GetService("RunService")
local TweenService = game:GetService("TweenService")

local Pointer = require(script.Parent.Pointer)
local TaskPanel = require(script.Parent.Parent:WaitForChild("UI"):WaitForChild("TaskPanel")) :: any

local Module = {}
Module.mode = "panel"

local W, H = 660, 540
local COLUMNS = { 130, 330, 530 }
local DIAL_Y = 150
local R = 78
local TRACK_TOP, TRACK_BOTTOM = 270, 440
local BAND = 0.07

local function angleFor(value: number): number
	return -120 + 240 * value
end

function Module.start(ctx: any)
	local caption = TaskPanel.zoneName(ctx.model) or "Facilities"
	local panel = TaskPanel.open({ width = W, height = H, caption = caption, screen = Color3.fromRGB(62, 70, 50) })
	panel.onClose(ctx.close)
	local content = panel.content

	local housing = TaskPanel.box(content, { pos = Vector2.new(W / 2, H / 2), size = Vector2.new(W, H), color = Color3.fromRGB(86, 98, 62), z = 1 })
	TaskPanel.gradient(housing, Color3.fromRGB(104, 118, 76), Color3.fromRGB(62, 72, 44))

	local sliders = { 0.5, 0.5, 0.5 }
	local targets: { number }? = nil
	local locked = { false, false, false }
	local holds = { 0, 0, 0 }
	local needles: { Frame } = {}
	local bands: { { Frame } } = {}
	local knobs: { Frame } = {}
	local lamps: { Frame } = {}
	for i, x in COLUMNS do
		local c = Vector2.new(x, DIAL_Y)
		TaskPanel.circle(content, c, R * 2 + 18, Color3.fromRGB(40, 40, 44), 4, 2)
		TaskPanel.circle(content, c, R * 2, Color3.fromRGB(244, 238, 222), 3, 3)
		-- zone verte : 5 graduations qui suivent la cible
		bands[i] = {}
		for k = 1, 5 do
			local tick = TaskPanel.box(content, { pos = c, size = Vector2.new(8, 26), color = Color3.fromRGB(60, 190, 80), z = 4, transparency = 1 })
			tick.Active = false
			bands[i][k] = tick
		end
		local needle = Instance.new("Frame")
		needle.BackgroundTransparency = 1
		needle.AnchorPoint = Vector2.new(0.5, 0.5)
		needle.Position = UDim2.fromOffset(c.X, c.Y)
		needle.Size = UDim2.fromOffset((R - 10) * 2, (R - 10) * 2)
		needle.ZIndex = 6
		needle.Parent = content
		TaskPanel.box(needle, { pos = Vector2.new(R - 10, R - 10 + 8), anchor = Vector2.new(0.5, 1), size = Vector2.new(7, R - 14), color = Color3.fromRGB(200, 30, 30), stroke = 2, radius = -1, z = 6 })
		needles[i] = needle
		TaskPanel.circle(content, c, 20, Color3.fromRGB(40, 36, 34), 2, 7)
		lamps[i] = TaskPanel.circle(content, c + Vector2.new(0, 46), 16, Color3.fromRGB(90, 30, 26), 2, 7)
		-- rail du curseur
		TaskPanel.box(content, { pos = Vector2.new(x, (TRACK_TOP + TRACK_BOTTOM) / 2), size = Vector2.new(18, TRACK_BOTTOM - TRACK_TOP + 20), color = Color3.fromRGB(30, 32, 30), stroke = 3, radius = -1, z = 2 })
		knobs[i] = TaskPanel.box(content, { pos = Vector2.new(x, TRACK_BOTTOM), size = Vector2.new(70, 30), color = Color3.fromRGB(230, 180, 50), stroke = 3, radius = 8, z = 5 })
	end
	TaskPanel.box(content, { pos = Vector2.new(W / 2, 486), size = Vector2.new(460, 22), color = Color3.fromRGB(20, 22, 20), stroke = 3, radius = -1, z = 2 })
	local progress = TaskPanel.box(content, { pos = Vector2.new(W / 2 - 227, 486), anchor = Vector2.new(0, 0.5), size = Vector2.new(0, 14), color = Color3.fromRGB(90, 220, 110), radius = -1, z = 3 })
	local hint = TaskPanel.text(content, "Hold each needle in the green until its light locks", Vector2.new(W / 2, 516), Vector2.new(W - 40, 26), 20, nil, 50)

	local function valueAt(y: number): number
		return math.clamp((TRACK_BOTTOM - y) / (TRACK_BOTTOM - TRACK_TOP), 0, 1)
	end
	local function render()
		for i, x in COLUMNS do
			knobs[i].Position = UDim2.fromOffset(x, TRACK_BOTTOM - sliders[i] * (TRACK_BOTTOM - TRACK_TOP))
			-- l'aiguille suit le curseur, avec un léger tremblement
			needles[i].Rotation = angleFor(sliders[i]) + math.sin(os.clock() * 23 + i) * 1.5
			if targets then
				local t = targets[i]
				for k, tick in bands[i] do
					local v = t - BAND + (k - 1) * (BAND * 2 / 4)
					local angle = math.rad(angleFor(v))
					local dir = Vector2.new(math.sin(angle), -math.cos(angle))
					local c = Vector2.new(x, DIAL_Y) + dir * (R - 16)
					tick.Position = UDim2.fromOffset(c.X, c.Y)
					tick.Rotation = math.deg(angle)
					tick.BackgroundTransparency = 0
				end
				local inside = math.abs(sliders[i] - t) <= BAND
				lamps[i].BackgroundColor3 = if locked[i] then Color3.fromRGB(90, 230, 110)
					elseif inside then Color3.fromRGB(230, 200, 60) else Color3.fromRGB(90, 30, 26)
				knobs[i].BackgroundColor3 = if locked[i] then Color3.fromRGB(90, 200, 110) else Color3.fromRGB(230, 180, 50)
			end
		end
	end

	local dragging: number? = nil
	local done = false
	local stop = Pointer.listen({
		down = function(screen)
			if done then return end
			local p = panel.toLocal(screen)
			for i, x in COLUMNS do
				if not locked[i] and math.abs(p.X - x) < 50 and p.Y > TRACK_TOP - 30 and p.Y < TRACK_BOTTOM + 30 then
					dragging = i
					sliders[i] = valueAt(p.Y)
					ctx.sound("snap", 0.25, 1.2)
				end
			end
		end,
		move = function(screen)
			if dragging and not locked[dragging] then
				sliders[dragging] = valueAt(panel.toLocal(screen).Y)
			end
		end,
		up = function()
			dragging = nil
		end,
	})

	local hum = ctx.sound("steamHiss", 0.12, 0.5, 30)
	local step = RunService.RenderStepped:Connect(function()
		if not done then
			ctx.sample({ sliders[1], sliders[2], sliders[3] })
		end
		render()
	end)

	return {
		finishDelay = 1.4,
		sync = function(state: any)
			if typeof(state) ~= "table" then return end
			if typeof(state.targets) == "table" then
				targets = state.targets
			end
			if typeof(state.locked) == "table" then
				for i = 1, 3 do
					if state.locked[i] == true and not locked[i] then
						locked[i] = true
						if dragging == i then dragging = nil end
						ctx.sound("snap", 0.5, 1.3)
					end
				end
			end
			if typeof(state.holds) == "table" then
				local total = 0
				for i = 1, 3 do
					holds[i] = if locked[i] then 1 elseif typeof(state.holds[i]) == "number" then state.holds[i] else 0
					total += holds[i]
				end
				progress.Size = UDim2.fromOffset(454 * total / 3, 14)
			end
		end,
		confirm = function()
			done = true
			-- la troisième lumière s'allume aussi (la validation peut arriver avant
			-- l'instantané qui la verrouille)
			locked[1], locked[2], locked[3] = true, true, true
			for i = 1, 3 do holds[i] = 1 end
			hint.Text = ""
			progress.Size = UDim2.fromOffset(454, 14)
			if hum then hum:Stop() end
			ctx.sound("toggle", 0.5, 0.9)
			for _, lamp in lamps do
				TweenService:Create(lamp, TweenInfo.new(0.2), { BackgroundColor3 = Color3.fromRGB(90, 230, 110) }):Play()
			end
			panel.stamp("CALIBRATED!")
		end,
		stop = function()
			stop()
			step:Disconnect()
			if hum then hum:Stop() end
			panel.close()
		end,
	}
end

return Module
