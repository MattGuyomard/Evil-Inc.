--!strict
-- Feed the Specimens, devant le vrai distributeur du terrarium (mode focus 3D de
-- Controllers.Focus). L'écran du distributeur affiche la ration prescrite ;
-- trois gros boutons (Small, Medium, Large) choisissent la portion.
-- Mauvais choix : buzzer et message ; bon choix : les granulés tombent de la
-- goulotte et les spécimens sautillent. Le serveur valide (GestureRules.stationChoice).

local Util = require(script.Parent.Util)

local Module = {}

function Module.start(ctx: any)
	local Kit = require(script.Parent.Parent:WaitForChild("UI"):WaitForChild("Kit")) :: any
	local model: Model = ctx.model
	local options: { string } = ctx.payload.options
	local clue: string = ctx.payload.clue or ""
	local specimens: { Model } = ctx.payload.specimens or {}
	local root = Instance.new("Model")
	root.Name = "LocalFeeder"
	root.Parent = workspace

	ctx.hint(`{clue}: pick the right portion`)
	local locked = false
	local buttons: { GuiObject } = {}
	local colors = { Color3.fromRGB(70, 150, 90), Color3.fromRGB(60, 130, 110), Color3.fromRGB(50, 110, 130) }
	for i, label in options do
		local button = Kit.button(ctx.gui, {
			name = "Portion" .. i, color = colors[(i - 1) % #colors + 1], text = `{label}  {string.rep("●", i)}`, textSize = 24,
			size = UDim2.fromOffset(200, 70), anchor = Vector2.new(0.5, 1),
			position = UDim2.new(0.5, (i - (#options + 1) / 2) * 216, 1, -150),
		})
		button.Activated:Connect(function()
			if locked then return end
			locked = true
			ctx.sound("toggle", 0.5, 1)
			ctx.input(i)
			task.delay(1.3, function() locked = false end)
		end)
		table.insert(buttons, button)
	end

	-- granulés qui tombent de la goulotte vers le terrarium
	local chute = model:FindFirstChild("Chute") :: BasePart?
	local function pour(count: number)
		if not chute then return end
		for k = 1, count do
			task.delay(k * 0.05, function()
				local from = chute.Position + Vector3.new(math.random() - 0.5, -0.2, math.random() - 0.5) * 0.4
				local pellet = Util.ball(root, "Pellet", 0.16, CFrame.new(from), Color3.fromRGB(170, 110, 60), Enum.Material.SmoothPlastic)
				Util.tween(pellet, 0.45, { CFrame = CFrame.new(from - Vector3.yAxis * 1.4 + chute.CFrame.LookVector * -0.6) },
					Enum.EasingStyle.Quad, Enum.EasingDirection.In)
				task.delay(0.6, function() pellet:Destroy() end)
			end)
		end
	end

	-- spécimens : petit saut de joie (pose locale, rendue à l'arrêt)
	local poses: { [Model]: CFrame } = {}
	local function hop()
		for i, specimen in specimens do
			if specimen.Parent then
				local base = poses[specimen] or specimen:GetPivot()
				poses[specimen] = base
				task.delay(i * 0.08, function()
					Util.animate(0.45, function(a)
						if specimen.Parent then
							specimen:PivotTo(base + Vector3.yAxis * math.sin(a * math.pi) * 0.6)
						end
					end)
				end)
			end
		end
	end

	return {
		finishDelay = 1.2,
		sync = function(state: any)
			if typeof(state) ~= "table" or typeof(state.message) ~= "string" then return end
			ctx.sound("denied", 0.5)
			ctx.hint(state.message)
			pour(3)
			local button = buttons[state.choice]
			if button then
				local skin = button:FindFirstChild("Skin") :: ImageLabel?
				if skin then
					local color = skin.ImageColor3
					skin.ImageColor3 = Color3.fromRGB(200, 50, 40)
					task.delay(0.6, function() skin.ImageColor3 = color end)
				end
			end
			task.delay(1.4, function()
				ctx.hint(`{clue}: pick the right portion`)
			end)
		end,
		confirm = function()
			locked = true
			ctx.hint("Ration dispensed!")
			ctx.progress(1)
			ctx.sound("brew", 0.5, 1)
			pour(12)
			hop()
		end,
		stop = function()
			for _, button in buttons do button:Destroy() end
			root:Destroy()
			for specimen, cf in poses do
				if specimen.Parent then specimen:PivotTo(cf) end
			end
		end,
	}
end

return Module
