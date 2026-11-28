--!strict
local GuiService = game:GetService("GuiService")
local UserInputService = game:GetService("UserInputService")
local Kit = require(script.Parent.Kit)
local CopperKit = require(script.Parent.CopperKit)

local MobileMenu = {}
local C = Kit.Colors

function MobileMenu.mount(parent: GuiBase2d, window: GuiObject, name: string, onLayout: (() -> ())?)
	local page = Instance.new("TextButton")
	page.Name = "MobilePage"
	page.AutoButtonColor = false
	page.Text = ""
	page.Selectable = false
	page.Size = UDim2.fromScale(1, 1)
	page.BackgroundColor3 = Color3.fromHex("181E19")
	page.BorderSizePixel = 0
	page.ZIndex = 3
	page.Visible = false
	page.Parent = parent
	local header = Kit.frame(page, {
		Name = "Header",
		BackgroundTransparency = 0,
		BackgroundColor3 = Color3.fromHex("243D34"),
		Size = UDim2.new(1, 0, 0, 58),
	})
	Kit.frame(header, {
		Position = UDim2.new(0, 0, 1, -2),
		Size = UDim2.new(1, 0, 0, 2),
		BackgroundColor3 = C.brass,
		BackgroundTransparency = 0,
	})
	local back = Kit.button(header, {
		name = "Back",
		text = "< Back",
		textSize = 18,
		color = C.tabIdle,
		sound = "silent",
		size = UDim2.fromOffset(91, 43),
	})
	local title = Kit.text(
		header,
		name,
		25,
		{ Name = "Title", FontFace = Kit.titleFont(), TextTruncate = Enum.TextTruncate.AtEnd }
	)
	local body = Kit.frame(page, { Name = "Body", Position = UDim2.fromOffset(0, 58), Size = UDim2.new(1, 0, 1, -58) })
	local desktopParent = window.Parent
	local mobile = false

	local function bounds(): Vector2
		local size = parent.AbsoluteSize
		return if mobile then Vector2.new(size.X, math.max(1, size.Y - header.Size.Y.Offset)) else size
	end

	local function update()
		local size = parent.AbsoluteSize
		if size.X <= 0 or size.Y <= 0 then
			return
		end
		mobile = CopperKit.touchLayout(size)
		page.Visible = mobile
		window.Parent = if mobile then body else desktopParent
		local x = math.max(
			12,
			GuiService.TopbarInset.Min.X - GuiService:GetInsetArea(Enum.ScreenInsets.DeviceSafeInsets).Min.X + 5
		)
		local secondRow = x + 195 > size.X
		local y = if secondRow then 60 else 7
		if secondRow then
			x = 10
		end
		local height = y + 51
		header.Size = UDim2.new(1, 0, 0, height)
		back.Position = UDim2.fromOffset(x, y)
		title.Position = UDim2.fromOffset(x + 104, y)
		title.Size = UDim2.new(1, -x - 114, 0, 43)
		body.Position = UDim2.fromOffset(0, height)
		body.Size = UDim2.new(1, 0, 1, -height)
		if onLayout then
			task.defer(onLayout)
		end
	end
	parent:GetPropertyChangedSignal("AbsoluteSize"):Connect(update)
	GuiService:GetPropertyChangedSignal("TopbarInset"):Connect(update)
	UserInputService:GetPropertyChangedSignal("PreferredInput"):Connect(update)
	update()
	return {
		back = back,
		title = title,
		bounds = bounds,
		isMobile = function()
			return mobile
		end,
	}
end

return MobileMenu
