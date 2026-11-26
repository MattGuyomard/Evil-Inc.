--!strict
-- Clean the Floor, en panneau 2D (vue de dessus) façon Among Us.
-- Le balai suit le pointeur ; maintenir le clic frotte la tache (cellules du
-- serveur). Le balai s'encrasse : on le rince en le maintenant dans le seau.
-- Le serveur (CustodialRules.floor) décide de chaque cellule nettoyée.

local RunService = game:GetService("RunService")
local TweenService = game:GetService("TweenService")
local Finishes = require(game:GetService("ReplicatedStorage").Shared.BroomFinishes)

local Pointer = require(script.Parent.Pointer)
local TaskPanel = require(script.Parent.Parent:WaitForChild("UI"):WaitForChild("TaskPanel")) :: any

local Module = {}
Module.mode = "panel"

local W, H = 560, 560
local S = 82
local C = Vector2.new(W / 2, H / 2)
local BRISTLE_DIRTY = Color3.fromRGB(96, 66, 42)

function Module.start(ctx: any)
	local finish = Finishes.byId[ctx.payload.finishId] or Finishes.default
	local caption = TaskPanel.zoneName(ctx.model) or "Office floor"
	local panel = TaskPanel.open({ width = W, height = H, caption = caption, screen = Color3.fromRGB(110, 36, 48) })
	panel.onClose(ctx.close)
	local content = panel.content
	local function toPx(p: Vector2): Vector2 return C + p * S end
	local function toItem(px: Vector2): Vector2 return (px - C) / S end

	-- Moquette à motifs
	local carpet = TaskPanel.box(content, { pos = C, size = Vector2.new(W, H), color = Color3.fromRGB(120, 40, 54), z = 1 })
	TaskPanel.gradient(carpet, Color3.fromRGB(132, 46, 60), Color3.fromRGB(104, 34, 48), 45)
	for i = 0, 63 do
		local x, y = (i % 8) * 70 + 35, math.floor(i / 8) * 70 + 35
		local motif = TaskPanel.box(content, { pos = Vector2.new(x, y), size = Vector2.new(14, 14), color = Color3.fromRGB(150, 62, 74), rotation = 45, z = 1 })
		motif.Active = false
	end

	-- Seau d'eau de rinçage
	local bucketAt = toPx(ctx.payload.bucket)
	local bucket = TaskPanel.circle(content, bucketAt, 104, Color3.fromRGB(88, 120, 112), 4, 3)
	local water = TaskPanel.circle(content, bucketAt, 82, Color3.fromRGB(96, 160, 176), 3, 4)
	local ripple = TaskPanel.box(content, { pos = bucketAt, size = Vector2.new(40, 40), color = Color3.new(1, 1, 1), transparency = 1, radius = -1, z = 5 })
	local rippleStroke = TaskPanel.stroke(ripple, 3, Color3.fromRGB(220, 240, 250))
	rippleStroke.Transparency = 1
	local handleBar = TaskPanel.box(content, { pos = bucketAt + Vector2.new(0, -52), size = Vector2.new(70, 8), color = Color3.fromRGB(160, 166, 170), stroke = 2, radius = -1, z = 5 })
	local _ = bucket
	local _2 = handleBar

	-- Tache : une pastille par cellule du serveur
	local blots: { Frame } = {}
	local strengths: { number } = {}
	local dried = ctx.payload.dried == true
	-- Clean Suspicious Residue : même geste, résidu vert fluo qui bulle
	local residue = ctx.payload.residue == true
	local GOO = Color3.fromRGB(110, 230, 70)
	for i, cell in ctx.payload.cells do
		local p = toPx(cell.point)
		local size = 34 + (i * 7) % 12
		local color = if residue then GOO elseif dried then Color3.fromRGB(86, 56, 38) else Color3.fromRGB(70, 38, 24)
		local blot = TaskPanel.box(content, { pos = p, size = Vector2.new(size, size), color = color, radius = -1, z = 6, transparency = 0.05 })
		if residue then
			TaskPanel.stroke(blot, 2, Color3.fromRGB(40, 120, 30))
		elseif dried then
			TaskPanel.stroke(blot, 2, Color3.fromRGB(120, 84, 56))
		end
		blots[i] = blot
		strengths[i] = cell.strength
	end
	-- reflet de café frais
	if not dried and not residue and #blots > 0 then
		local first = blots[1]
		TaskPanel.box(first, { pos = Vector2.new(12, 12), size = Vector2.new(10, 6), color = Color3.fromRGB(150, 110, 80), radius = -1, rotation = -30, z = 7 })
	end

	-- Balai vu de dessus : manche, tête, poils
	local broom = Instance.new("Frame")
	broom.Name = "Broom"
	broom.BackgroundTransparency = 1
	broom.AnchorPoint = Vector2.new(0.5, 0.5)
	broom.Size = UDim2.fromOffset(1, 1)
	broom.ZIndex = 30
	broom.Parent = content
	local handle = TaskPanel.box(broom, { pos = Vector2.new(60, -150), size = Vector2.new(18, 320), color = finish.handle, stroke = 3, radius = -1, rotation = 22, z = 30 })
	local head = TaskPanel.box(broom, { pos = Vector2.new(0, -10), size = Vector2.new(116, 22), color = finish.head, stroke = 3, radius = 6, z = 32 })
	local bristles = TaskPanel.box(broom, { pos = Vector2.new(0, 14), size = Vector2.new(108, 28), color = finish.bristles, stroke = 3, radius = 4, z = 31 })
	for k = -4, 4 do
		local line = TaskPanel.box(bristles, { pos = Vector2.new(54 + k * 11, 14), size = Vector2.new(2, 22), color = Color3.fromRGB(150, 110, 60), z = 32 })
		line.Active = false
	end
	local _3 = handle
	local _4 = head

	local hint = TaskPanel.text(content, if residue then "Suspicious residue: scrub hard, it fights back!"
		elseif dried then "Dried coffee: scrub over it several times!" else "Scrub the stain with the broom", Vector2.new(W / 2, 30), Vector2.new(W - 40, 36), 26, nil, 50)
	local wear = if typeof(ctx.payload.wear) == "number" then ctx.payload.wear else 0
	local function paintWear()
		bristles.BackgroundColor3 = finish.bristles:Lerp(BRISTLE_DIRTY, math.clamp(wear, 0, 1))
		if wear >= 1 then
			hint.Text = "Broom too dirty! Rinse it in the bucket"
			hint.TextColor3 = Color3.fromRGB(255, 210, 90)
		end
	end
	paintWear()

	local pressed = false
	local position = C + Vector2.new(0, 160)
	local last = position
	local lastSound, lastTrail = 0, 0
	local function place(px: Vector2)
		broom.Position = UDim2.fromOffset(px.X, px.Y)
		local overBucket = (px - bucketAt).Magnitude < 0.53 * S
		local s = if pressed and not overBucket then 0.95 else 1.05
		broom.Rotation = math.clamp((px.X - last.X) * 0.4, -12, 12)
		head.Size = UDim2.fromOffset(116 * s, 22)
	end
	place(position)

	local function trail(px: Vector2)
		local streak = TaskPanel.box(content, { pos = px + Vector2.new(0, 14), size = Vector2.new(104, 22), color = Color3.fromRGB(180, 150, 150), transparency = 0.75, radius = 6, z = 5 })
		TweenService:Create(streak, TweenInfo.new(0.9), { BackgroundTransparency = 1 }):Play()
		task.delay(1, function() streak:Destroy() end)
	end

	local stop = Pointer.listen({
		down = function(screen)
			pressed = true
			position = panel.toLocal(screen)
			place(position)
		end,
		move = function(screen)
			local px = panel.toLocal(screen)
			px = Vector2.new(math.clamp(px.X, 0, W), math.clamp(px.Y, 0, H))
			last = position
			position = px
			place(px)
			if pressed then
				local overBucket = (px - bucketAt).Magnitude < 0.53 * S
				if not overBucket and (px - last).Magnitude > 3 then
					if os.clock() - lastSound > 0.3 then
						lastSound = os.clock()
						ctx.sound("wipe", 0.3, 0.9 + math.random() * 0.3, 0.45)
					end
					if os.clock() - lastTrail > 0.08 and wear < 1 then
						lastTrail = os.clock()
						trail(px)
					end
				end
			end
		end,
		up = function()
			pressed = false
			place(position)
			ctx.input(false)
		end,
	})

	-- Rinçage : clapotis tant que le balai trempe dans le seau
	local splashing = 0
	-- bulles du résidu : une bulle verte monte d'une pastille restante et éclate
	local bubbleClock = 0
	local function bubble()
		local alive = {}
		for i, blot in blots do
			if (strengths[i] or 0) > 0 then table.insert(alive, blot) end
		end
		if #alive == 0 then return end
		local from = alive[math.random(1, #alive)]
		local start = Vector2.new(from.Position.X.Offset, from.Position.Y.Offset)
		local b = TaskPanel.circle(content, start, 10, Color3.fromRGB(170, 255, 130), 2, 7)
		b.BackgroundTransparency = 0.2
		TweenService:Create(b, TweenInfo.new(0.7), { Position = UDim2.fromOffset(start.X + math.random(-12, 12), start.Y - 40),
			Size = UDim2.fromOffset(24, 24), BackgroundTransparency = 1 }):Play()
		task.delay(0.72, function() b:Destroy() end)
		if math.random() < 0.35 then
			ctx.sound("creatureGlop", 0.15, 1.2 + math.random() * 0.4, 0.4)
		end
	end
	local step = RunService.RenderStepped:Connect(function(dt)
		if residue then
			bubbleClock += dt
			if bubbleClock > 0.35 then
				bubbleClock = 0
				bubble()
			end
		end
		-- position envoyée à chaque image tant que le clic est maintenu (le rinçage
		-- demande de rester 0,4 s dans le seau)
		if pressed then
			ctx.sample(toItem(position))
		end
		local over = pressed and (position - bucketAt).Magnitude < 0.53 * S
		if over then
			splashing += dt
			if splashing > 0.25 then
				splashing = 0
				ripple.Size = UDim2.fromOffset(30, 30)
				rippleStroke.Transparency = 0
				TweenService:Create(ripple, TweenInfo.new(0.4), { Size = UDim2.fromOffset(90, 90) }):Play()
				TweenService:Create(rippleStroke, TweenInfo.new(0.4), { Transparency = 1 }):Play()
				ctx.sound("splash", 0.25, 1.2 + math.random() * 0.2, 0.4)
			end
		end
		local _ = water
	end)

	return {
		finishDelay = 1.1,
		sync = function(state: any)
			if typeof(state) ~= "table" then
				return
			end
			if typeof(state.strength) == "table" then
				for i, value in state.strength do
					local blot = blots[i]
					if blot and value ~= strengths[i] then
						strengths[i] = value
						if value <= 0 then
							TweenService:Create(blot, TweenInfo.new(0.2), { BackgroundTransparency = 1, Size = UDim2.fromOffset(6, 6) }):Play()
							local stroke = blot:FindFirstChildOfClass("UIStroke")
							if stroke then stroke.Transparency = 1 end
						else
							blot.BackgroundTransparency = if value == 1 then 0.4 else 0.05
						end
					end
				end
			end
			if typeof(state.wear) == "number" then
				wear = state.wear
				paintWear()
			end
			if state.rinsed then
				wear = 0
				paintWear()
				hint.Text = "Broom rinsed, keep going!"
				hint.TextColor3 = Color3.new(1, 1, 1)
				ctx.sound("splash", 0.6, 1)
				panel.flash(Color3.fromRGB(160, 220, 255))
			end
		end,
		confirm = function()
			hint.Text = ""
			for _, blot in blots do
				blot.BackgroundTransparency = 1
			end
			panel.flash(Color3.fromRGB(255, 255, 255))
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
