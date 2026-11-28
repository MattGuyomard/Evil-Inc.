--!strict
local Kit = require(script.Parent.Kit)
local CopperKit = require(script.Parent.CopperKit)
local LauncherIcons = require(script.Parent.LauncherIcons)

local MENU_WIDTH = 76
local CELL = Vector2.new(88, 56)
local GAP = 3
local PAD = 7
local GRID = Vector2.new(3 * CELL.X + 2 * GAP + 2 * PAD, 3 * CELL.Y + 2 * GAP + 2 * PAD)
local C = Kit.Colors
local GREEN_TOP = Color3.fromHex("29493F")
local GREEN_BOTTOM = Color3.fromHex("132921")
local DISABLED_TOP = Color3.fromHex("39332F")
local DISABLED_BOTTOM = Color3.fromHex("211C19")

local MobileLauncher = {}

local function paintTile(frame: GuiObject, available: boolean)
	frame.BackgroundColor3 = Color3.new(1, 1, 1)
	frame.BackgroundTransparency = 0
	local corner = Instance.new("UICorner")
	corner.CornerRadius = UDim.new(0, 4)
	corner.Parent = frame
	local gradient = Instance.new("UIGradient")
	gradient.Rotation = 90
	gradient.Color = if available
		then ColorSequence.new(GREEN_TOP, GREEN_BOTTOM)
		else ColorSequence.new(DISABLED_TOP, DISABLED_BOTTOM)
	gradient.Parent = frame
	local border = Instance.new("UIStroke")
	border.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
	border.Color = if available then Color3.fromHex("A88761") else Color3.fromHex("695B4D")
	border.Thickness = 1.25
	border.Parent = frame
end

function MobileLauncher.mount(parent: Instance)
	local gui = Instance.new("ScreenGui")
	gui.Name = "MobileLauncher"
	gui.DisplayOrder = 19
	gui.ResetOnSpawn = false
	gui.Enabled = false
	gui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
	gui.Parent = parent

	local toggle = Instance.new("TextButton")
	toggle.Name = "Menu"
	toggle.Size = UDim2.fromOffset(MENU_WIDTH, 39)
	toggle.BorderSizePixel = 0
	toggle.Text = ""
	toggle.Selectable = false
	toggle.Parent = gui
	paintTile(toggle, true)
	local caption = Kit.text(toggle, "Menu", 19, {
		Name = "Label",
		Size = UDim2.fromScale(1, 1),
		TextXAlignment = Enum.TextXAlignment.Center,
	})
	local panel = Kit.panel(gui, "EI_PanelWood", {
		Name = "Shortcuts",
		Size = UDim2.fromOffset(GRID.X, GRID.Y),
		Visible = false,
		Active = true,
		SliceScale = 0.33,
	})
	local scale = Instance.new("UIScale")
	scale.Parent = panel
	local buttons: { [string]: ImageButton } = {}
	for index, entry in
		{
			{ "Branch", "Branch" },
			{ "Missions", "Missions" },
			{ "Profile", "Profile" },
			{ "Departments", "Departments" },
			{ "Skills", "Skills" },
			{ "Invite", "Invite" },
			{ "Rewards", "Daily Rewards" },
			{ "Notes", "Patch Notes" },
		}
	do
		local key, label = entry[1], entry[2]
		local available = key ~= "Skills"
		local button = Instance.new("ImageButton")
		button.Name = key
		button.Size = UDim2.fromOffset(CELL.X, CELL.Y)
		button.Position =
			UDim2.fromOffset(PAD + (index - 1) % 3 * (CELL.X + GAP), PAD + (index - 1) // 3 * (CELL.Y + GAP))
		button.BorderSizePixel = 0
		button.ImageTransparency = 1
		button.Interactable, button.Selectable = available, false
		button.Parent = panel
		paintTile(button, available)
		LauncherIcons.draw(button, key, UDim2.new(0.5, 0, 0, 5), Vector2.new(0.5, 0), true)
		Kit.text(button, label, 16, {
			Name = "Label",
			Position = UDim2.fromOffset(0, 34),
			Size = UDim2.new(1, 0, 0, 21),
			TextColor3 = if available then C.cream else C.creamDim,
			TextXAlignment = Enum.TextXAlignment.Center,
		})
		if index < 5 then
			button.Activated:Connect(Kit.menuClick)
		end
		buttons[key] = button
	end
	local function setOpen(open: boolean)
		panel.Visible = open
		caption.Text = if open then "Close" else "Menu"
	end
	toggle.Activated:Connect(function()
		Kit.menuClick()
		setOpen(not panel.Visible)
	end)

	local function layout(uiScale: number, visible: boolean)
		gui.Enabled = visible
		if not visible then
			setOpen(false)
			return
		end
		local viewport = gui.AbsoluteSize
		local origin = CopperKit.TouchWalletOrigin
		local desired = CopperKit.touchFactor(viewport) * uiScale
		local y = origin.Y + math.ceil(CopperKit.WalletSize.Y * CopperKit.TouchWalletScale * desired) + 6
		local walletWidth = CopperKit.WalletSize.X * CopperKit.TouchWalletScale * desired
		local toggleX = origin.X + math.max(0, math.floor(walletWidth) - MENU_WIDTH)
		local x = toggleX + MENU_WIDTH + 8
		-- Leave the career bar and touch controls clear below the launcher.
		local bottomMargin = math.ceil(90 * CopperKit.touchFactor(viewport))
		local bottom = viewport.Y - bottomMargin
		scale.Scale = math.clamp(math.min(desired, (viewport.X - x - 8) / GRID.X, (bottom - y) / GRID.Y), 0.58, 1.5)
		toggle.Position = UDim2.fromOffset(toggleX, y)
		panel.Position = UDim2.fromOffset(x, math.max(8, math.min(y, bottom - GRID.Y * scale.Scale)))
	end

	return {
		gui = gui,
		buttons = buttons,
		layout = layout,
		close = function()
			setOpen(false)
		end,
	}
end

return MobileLauncher
