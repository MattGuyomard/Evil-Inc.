--!strict
-- Dossier ou conversation du terminal Sales. Le serveur fournit chaque page
-- après validation du choix précédent et confirme la clôture du dossier.
local GuiService = game:GetService("GuiService")
local TaskPanel = require(script.Parent.Parent.UI.TaskPanel)

local SalesCase = { mode = "panel" }
local W, H = 600, 450
local PAPER = Color3.fromRGB(225, 238, 220)
local GREEN = Color3.fromRGB(140, 224, 164)

function SalesCase.start(ctx: any)
	local panel = TaskPanel.open({
		width = W, height = H, caption = ctx.payload.title, window = ctx.payload.desk == true,
		screen = Color3.fromRGB(16, 35, 27),
	})
	panel.onClose(ctx.close)
	local function label(y: number, height: number, size: number, color: Color3): TextLabel
		local line = TaskPanel.text(panel.content, "", Vector2.new(W / 2, y), Vector2.new(W - 48, height), size, color, 3)
		line.TextXAlignment = Enum.TextXAlignment.Left
		line.TextWrapped = true
		line.TextStrokeTransparency = 1
		return line
	end
	local source = label(24, 32, 21, GREEN)
	local message = label(99, 110, 22, PAPER)
	local feedback = label(411, 66, 18, Color3.fromRGB(255, 211, 133))
	local buttons: { TextButton } = {}
	local stage = 0
	local previous = GuiService.SelectedObject
	for i = 1, 3 do
		local button = Instance.new("TextButton")
		button.Name = "Choice" .. i
		button.Size = UDim2.fromOffset(W - 48, 60)
		button.Position = UDim2.fromOffset(24, 166 + (i - 1) * 69)
		button.BackgroundColor3 = Color3.fromRGB(47, 86, 68)
		button.BorderSizePixel = 0
		button.FontFace = TaskPanel.FONT
		button.TextColor3 = PAPER
		button.TextSize = 21
		button.TextWrapped = true
		button.ZIndex = 4
		button.Parent = panel.content
		button.Activated:Connect(function()
			if stage > 0 then
				ctx.input({ stage = stage, choice = i })
			end
		end)
		buttons[i] = button
	end

	local locked = 0
	local function sync(state: any)
		if typeof(state) ~= "table" then return end
		if state.stage then
			stage = state.stage
			source.Text = `{state.source}   ·   {stage}/{state.total}`
			message.Text = state.message
			for i, button in buttons do
				button.Text = state.options[i]
			end
		end
		feedback.Text = state.feedback or ""
		if state.feedback then
			-- mauvais choix : blocage visible (le serveur ignore les clics pendant ce temps)
			ctx.sound("denied", 0.4)
			panel.shake(6)
			locked += 1
			local myLock = locked
			for _, button in buttons do
				button.AutoButtonColor = false
				button.BackgroundColor3 = Color3.fromRGB(70, 40, 36)
			end
			task.delay(state.locked or 1.5, function()
				if locked ~= myLock then return end
				for _, button in buttons do
					button.AutoButtonColor = true
					button.BackgroundColor3 = Color3.fromRGB(47, 86, 68)
				end
			end)
		elseif stage > 1 then
			ctx.sound("keyTap", 0.4, 1.2)
		end
	end
	sync(ctx.payload.page)
	if previous then GuiService.SelectedObject = buttons[1] end
	return {
		sync = sync,
		confirm = function()
			stage = 0
			panel.stamp("FILED")
		end,
		stop = function()
			local selected = GuiService.SelectedObject
			if selected and selected:IsDescendantOf(panel.holder) then
				GuiService.SelectedObject = if previous and previous.Parent then previous else nil
			end
			panel.close()
		end,
	}
end

return SalesCase
