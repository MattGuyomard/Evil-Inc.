--!strict
local Layers = require(script.Parent.Theme).Layers
local Kit = require(script.Parent.Kit)
local CopperKit = require(script.Parent.CopperKit)

local MENU_WIDTH = 76
local CELL = Vector2.new(80, 46)
local GAP = 4
local PAD = 7
local GRID = Vector2.new(3 * CELL.X + 2 * GAP + 2 * PAD, 3 * CELL.Y + 2 * GAP + 2 * PAD)

local MobileLauncher = {}

function MobileLauncher.mount(parent: Instance)
	local gui = Instance.new("ScreenGui")
	gui.Name = "MobileLauncher"
	gui.DisplayOrder = Layers.launcher
	gui.ResetOnSpawn = false
	gui.Enabled = false
	gui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
	gui.Parent = parent

	local toggle, _, caption = Kit.button(gui, {
		name = "Menu",
		text = "Menu",
		color = Kit.Colors.tealHeader,
		textSize = 19,
		size = UDim2.fromOffset(MENU_WIDTH, 42),
	})
	assert(caption)
	local panel = Kit.panel(gui, "EI_PanelWood", {
		Name = "Shortcuts",
		Size = UDim2.fromOffset(GRID.X, GRID.Y),
		Visible = false,
		Active = true,
	})
	local scale = Instance.new("UIScale")
	scale.Parent = panel
	local buttons: { [string]: ImageButton } = {}
	for index, entry in
		{
			{ "Branch", "Branch", "🏢" },
			{ "Missions", "Missions", "📋" },
			{ "Profile", "Profile", "👤" },
			{ "Departments", "Departments", "🗂" },
			{ "Skills", "Skills · Soon", "🎓" },
			{ "Invite", "Invite", "👥" },
			{ "Rewards", "Daily Rewards", "📅" },
			{ "Notes", "Patch Notes", "▤" },
		}
	do
		local key, label, icon = entry[1], entry[2], entry[3]
		local available = key ~= "Skills"
		local button, skin = Kit.button(panel, {
			name = key,
			size = UDim2.fromOffset(CELL.X, CELL.Y),
			position = UDim2.fromOffset(
				PAD + (index - 1) % 3 * (CELL.X + GAP),
				PAD + (index - 1) // 3 * (CELL.Y + GAP)
			),
			color = if available then Kit.Colors.tealHeader else Kit.Colors.tabIdle,
			sound = if index >= 6 then "silent" else "menu",
		})
		button.Interactable, button.Selectable = available, false
		local color = if available then Kit.Colors.cream else Kit.Colors.creamDim
		Kit.text(skin, icon, 20, {
			Position = UDim2.fromOffset(0, 2),
			Size = UDim2.new(1, 0, 0, 23),
			TextColor3 = color,
			TextXAlignment = Enum.TextXAlignment.Center,
		})
		Kit.text(skin, label, 14, {
			Position = UDim2.fromOffset(0, 23),
			Size = UDim2.new(1, 0, 0, 21),
			TextColor3 = color,
			TextXAlignment = Enum.TextXAlignment.Center,
		})
		buttons[key] = button
	end
	local function setOpen(open: boolean)
		panel.Visible = open
		caption.Text = if open then "Close" else "Menu"
	end
	toggle.Activated:Connect(function()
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
		local x = origin.X + MENU_WIDTH + 7
		-- Le bandeau de carrière et les commandes de déplacement occupent le bas.
		local bottomMargin = math.ceil(90 * CopperKit.touchFactor(viewport))
		local bottom = viewport.Y - bottomMargin
		scale.Scale = math.clamp(math.min(desired, (viewport.X - x - 8) / GRID.X, (bottom - y) / GRID.Y), 0.68, 1.5)
		toggle.Position = UDim2.fromOffset(origin.X, y)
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
