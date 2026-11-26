--!strict

local Kit = require(script.Parent.Parent.UI.Kit)
local ToolChoices = {}

function ToolChoices.create(gui: ScreenGui, names: {string}, onChoose: (number) -> ())
	local row = Kit.frame(gui, {
		Name = "CleaningTools", AnchorPoint = Vector2.new(0.5, 0),
		Position = UDim2.fromScale(0.5, 0.012), Size = UDim2.new(0.72, 0, 0, 42),
	})
	local limit = Instance.new("UISizeConstraint")
	limit.MaxSize = Vector2.new(415, 42)
	limit.Parent = row
	local buttons: {ImageLabel} = {}
	local function choose(index: number)
		for i, backdrop in buttons do
			backdrop.ImageColor3 = if i == index then Kit.Colors.brass else Kit.Colors.tealHeader
		end
		onChoose(index)
	end
	for i, name in names do
		local button, backdrop = Kit.button(row, {
			name = name, text = name, color = Kit.Colors.tealHeader, textSize = 17, sound = "gameplay",
			size = UDim2.new(1 / #names, -6, 1, 0),
			position = UDim2.new((i - 1) / #names, 3, 0, 0),
		})
		buttons[i] = backdrop
		button.Activated:Connect(function() choose(i) end)
	end
	choose(1)
	return row
end

return ToolChoices
