--!strict
local GuiService = game:GetService("GuiService")
local UserInputService = game:GetService("UserInputService")
local Kit = require(script.Parent.Kit)
local MobileMenu = require(script.Parent.MobileMenu)
local ClientSettings = require(script.Parent.ClientSettings)
local DailyRewardsView = require(script.Parent.DailyRewardsView)
local Issues = require(script.Parent.PatchIssues)

local C = Kit.Colors
local GOLD = Color3.fromHex("FFD178")
local MINT = Color3.fromHex("A1DBB7")
type Page = "Shop" | "Customize" | "Rewards" | "Notes"
local PAGES: { Page } = { "Shop", "Customize", "Rewards", "Notes" }

local TopBarMenus = { shortcutRequested = Instance.new("BindableEvent") }

local function scroll(parent: Instance, name: string): ScrollingFrame
	local frame = Instance.new("ScrollingFrame")
	frame.Name = name
	frame.BackgroundTransparency = 1
	frame.BorderSizePixel = 0
	frame.ScrollingDirection = Enum.ScrollingDirection.Y
	frame.ScrollBarThickness = 5
	frame.ScrollBarImageColor3 = C.brass
	frame.CanvasSize = UDim2.new()
	frame.AutomaticCanvasSize = Enum.AutomaticSize.Y
	frame.Selectable = true
	frame.Parent = parent
	return frame
end

local function button(
	parent: Instance,
	name: string,
	text: string,
	position: UDim2,
	size: UDim2,
	color: Color3?
): (ImageButton, TextLabel)
	local b, _, label = Kit.button(parent, {
		name = name,
		text = text,
		textSize = 17,
		color = color or C.tabIdle,
		size = size,
		position = position,
	})
	assert(label)
	return b, label
end

local function enabled(b: GuiButton, value: boolean)
	b.Interactable = value
	b.Selectable = value
end

local function layout(parent: Instance, gap: number)
	local list = Instance.new("UIListLayout")
	list.SortOrder = Enum.SortOrder.LayoutOrder
	list.Padding = UDim.new(0, gap)
	list.Parent = parent
end

function TopBarMenus.mount(gui: ScreenGui, onRead: () -> ())
	local overlay = Kit.frame(gui, { Name = "Overlay", Size = UDim2.fromScale(1, 1), Visible = false })
	local window = Kit.panel(overlay, "EI_PanelWood", {
		Name = "Window",
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.fromScale(0.5, 0.5),
		SelectionGroup = true,
		SelectionBehaviorUp = Enum.SelectionBehavior.Stop,
		SelectionBehaviorDown = Enum.SelectionBehavior.Stop,
		SelectionBehaviorLeft = Enum.SelectionBehavior.Stop,
		SelectionBehaviorRight = Enum.SelectionBehavior.Stop,
	})
	local dim = Kit.menuBackdrop(overlay, window)
	local heading = Kit.text(window, "", 28, {
		Name = "Heading",
		FontFace = Kit.titleFont(),
		Position = UDim2.fromOffset(20, 9),
		Size = UDim2.new(1, -80, 0, 38),
	})
	local exit = Kit.button(window, {
		name = "Close",
		text = "X",
		textSize = 21,
		color = C.red,
		sound = "silent",
		size = UDim2.fromOffset(40, 40),
		position = UDim2.new(1, -53, 0, 9),
	})
	local function makePanel(name: Page): Frame
		return Kit.frame(window, {
			Name = name,
			Position = UDim2.fromOffset(15, 55),
			Size = UDim2.new(1, -30, 1, -70),
			Visible = false,
		})
	end
	local panels = {
		Shop = makePanel("Shop"),
		Customize = makePanel("Customize"),
		Rewards = makePanel("Rewards"),
		Notes = makePanel("Notes"),
	}
	local titles = {
		Shop = "SHOP",
		Customize = "CUSTOMIZE",
		Rewards = "DAILY REWARDS",
		Notes = "PATCH NOTES",
	}

	local rewards = DailyRewardsView.mount(panels.Rewards)

	-- Éditions et archive du journal.
	local notes = panels.Notes
	local journalHeader = Kit.panel(notes, "EI_PanelDark", {
		Name = "JournalHeader",
		Size = UDim2.new(1, 0, 0, 48),
		ImageColor3 = MINT,
	})
	local editionLabel = Kit.text(journalHeader, "", 16, {
		Name = "Edition",
		Position = UDim2.fromOffset(11, 0),
		Size = UDim2.new(1, -126, 1, 0),
		TextColor3 = GOLD,
		TextTruncate = Enum.TextTruncate.AtEnd,
	})
	local archive, archiveCaption =
		button(journalHeader, "Archive", "Issues", UDim2.new(1, -105, 0, 5), UDim2.fromOffset(99, 37))
	local paper = Kit.panel(notes, "EI_PanelDark", {
		Name = "ArticlePanel",
		Position = UDim2.fromOffset(0, 55),
		Size = UDim2.new(1, 0, 1, -110),
	})
	local article = scroll(paper, "Article")
	article.Position, article.Size = UDim2.fromOffset(13, 12), UDim2.new(1, -26, 1, -24)
	layout(article, 11)
	local archivePanel = Kit.panel(notes, "EI_PanelDark", {
		Name = "ArchivePanel",
		Position = paper.Position,
		Size = paper.Size,
		Visible = false,
	})
	local archiveList = scroll(archivePanel, "Issues")
	archiveList.Position, archiveList.Size = UDim2.fromOffset(13, 10), UDim2.new(1, -26, 1, -20)
	layout(archiveList, 5)
	local footer = Kit.frame(notes, { Size = UDim2.new(1, 0, 0, 43), Position = UDim2.new(0, 0, 1, -43) })
	local previous = button(footer, "Previous", "< Previous", UDim2.fromOffset(0, 0), UDim2.new(0.24, -4, 1, 0))
	local nextIssue = button(footer, "Next", "Next >", UDim2.fromScale(0.24, 0), UDim2.new(0.21, -4, 1, 0))
	local issueNumber = Kit.text(footer, "", 14, {
		Name = "IssueNumber",
		Position = UDim2.fromScale(0.45, 0),
		Size = UDim2.fromScale(0.2, 1),
		TextXAlignment = Enum.TextXAlignment.Center,
		TextColor3 = C.creamDim,
	})
	local mark, markCaption =
		button(footer, "MarkRead", "Mark as read", UDim2.fromScale(0.65, 0), UDim2.fromScale(0.35, 1), C.tealHeader)
	local issue = #Issues
	local read: { [number]: boolean } = {}
	local rows: { GuiObject } = {}
	local issueButtons: { ImageButton } = {}

	local function showArchive(show: boolean)
		local selection = GuiService.SelectedObject
		if
			selection
			and ((show and selection:IsDescendantOf(paper)) or (not show and selection:IsDescendantOf(archivePanel)))
		then
			GuiService.SelectedObject = archive
		end
		paper.Visible = not show
		archivePanel.Visible = show
		archiveCaption.Text = if show then "Article" else "Issues"
		archive.NextSelectionDown = if show then issueButtons[issue] else article
		exit.NextSelectionDown = archive
	end

	local function showIssue(index: number)
		issue = math.clamp(index, 1, #Issues)
		local data = Issues[issue]
		editionLabel.Text = data.title .. "  ·  " .. data.date
		issueNumber.Text = `{issue} / {#Issues}`
		enabled(previous, issue > 1)
		enabled(nextIssue, issue < #Issues)
		markCaption.Text = if read[issue] then "Read" else "Mark as read"
		enabled(mark, not read[issue])
		for _, row in rows do
			row:Destroy()
		end
		table.clear(rows)
		local function line(value: string, size: number, color: Color3, title: boolean?)
			local label = Kit.text(article, value, size, {
				LayoutOrder = #rows,
				Size = UDim2.new(1, -10, 0, 0),
				AutomaticSize = Enum.AutomaticSize.Y,
				TextWrapped = true,
				TextColor3 = color,
				FontFace = if title then Kit.titleFont() else Kit.labelFont(),
			})
			table.insert(rows, label)
		end
		line(data.title, 27, C.cream, true)
		for _, section in data.sections do
			line(section.title, 18, GOLD, true)
			for _, value in section.lines do
				line("•  " .. value, 17, C.cream)
			end
		end
		article.CanvasPosition = Vector2.zero
		showArchive(false)
	end

	for i, data in Issues do
		local b =
			button(archiveList, "Issue" .. i, data.title .. "  ·  " .. data.date, UDim2.new(), UDim2.new(1, -7, 0, 45))
		b.LayoutOrder = #Issues - i
		b.NextSelectionUp = archive
		b.Activated:Connect(function()
			showIssue(i)
		end)
		issueButtons[i] = b
	end
	archive.Activated:Connect(function()
		showArchive(not archivePanel.Visible)
	end)
	previous.Activated:Connect(function()
		showIssue(issue - 1)
	end)
	nextIssue.Activated:Connect(function()
		showIssue(issue + 1)
	end)
	mark.Activated:Connect(function()
		read[issue] = true
		markCaption.Text = "Read"
		enabled(mark, false)
		if issue == #Issues then
			onRead()
		end
		if GuiService.SelectedObject == mark then
			GuiService.SelectedObject = archive
		end
	end)
	article.NextSelectionUp, article.NextSelectionDown = archive, previous
	previous.NextSelectionUp, nextIssue.NextSelectionUp, mark.NextSelectionUp = article, article, article

	for _, category in { "Shop", "Customize" } :: { "Shop" | "Customize" } do
		local holder = panels[category]
		local card = Kit.panel(holder, "EI_PanelDark", { Size = UDim2.new(1, 0, 0, 155) })
		local isShop = category == "Shop"
		Kit.text(card, if isShop then "BROOM FINISHES" else "WARDROBE & DESK DECOR", 21, {
			Position = UDim2.fromOffset(15, 11),
			Size = UDim2.new(1, -30, 0, 29),
			TextColor3 = GOLD,
			FontFace = Kit.titleFont(),
		})
		Kit.text(
			card,
			if isShop
				then "Find broom finishes at the Maintenance workbench."
				else "Wardrobe and desk customization are coming soon.",
			17,
			{
				Position = UDim2.fromOffset(15, 46),
				Size = UDim2.new(1, -30, 0, 77),
				TextWrapped = true,
				TextYAlignment = Enum.TextYAlignment.Top,
			}
		)
	end

	local current: Page? = nil
	local opener: GuiObject? = nil
	local function close()
		if not current then
			return
		end
		current = nil
		overlay.Visible = false
		local selected = GuiService.SelectedObject
		if selected and selected:IsDescendantOf(overlay) then
			GuiService.SelectedObject = if opener and opener.Visible and opener.Selectable then opener else nil
		end
		opener = nil
	end
	local function dismiss()
		if not current then
			return
		end
		close()
		Kit.menuClick()
	end
	exit.Activated:Connect(dismiss)
	rewards.close.Activated:Connect(dismiss)
	dim.Activated:Connect(dismiss)
	UserInputService.InputBegan:Connect(function(input, processed)
		if not processed and (input.KeyCode == Enum.KeyCode.Escape or input.KeyCode == Enum.KeyCode.ButtonB) then
			dismiss()
		end
	end)

	local resize: () -> ()
	local mobilePage = MobileMenu.mount(overlay, window, "", function()
		resize()
	end)
	mobilePage.back.Activated:Connect(dismiss)
	resize = function()
		local available = mobilePage.bounds()
		local mobile = mobilePage.isMobile()
		local scale = ClientSettings.get().UiScale
		local brief = current == "Shop" or current == "Customize"
		local isRewards = current == "Rewards"
		local width = if mobile
			then available.X
			else math.max(
				1,
				math.min(available.X - 24, (if isRewards then 1230 elseif brief then 510 else 960) * scale)
			)
		local height = if mobile
			then available.Y
			else math.max(
				1,
				math.min(available.Y - 20, (if isRewards then 820 elseif brief then 228 else 650) * scale)
			)
		heading.Visible, exit.Visible = not mobile and not isRewards, not mobile and not isRewards
		window.ImageTransparency = if isRewards then 1 else 0
		for _, name in PAGES do
			local panel = panels[name]
			if name == "Rewards" then
				panel.Position = UDim2.fromOffset(0, 0)
				panel.Size = UDim2.fromScale(1, 1)
				continue
			end
			panel.Position = UDim2.fromOffset(15, if mobile then 8 else 55)
			panel.Size = UDim2.new(1, -30, 1, if mobile then -16 else -70)
		end
		window.Size = UDim2.fromOffset(width, height)
		if isRewards then
			rewards.resize(width, height, mobile)
		end
	end
	ClientSettings.Changed:Connect(resize)
	return {
		close = close,
		show = function(page: Page, from: GuiObject)
			if current == page then
				close()
				return
			end
			current, opener = page, from
			heading.Text = titles[page]
			mobilePage.title.Text = titles[page]
			for _, name in PAGES do
				panels[name].Visible = name == page
			end
			overlay.Visible = true
			exit.NextSelectionDown = if page == "Notes" then archive else exit
			if page == "Notes" then
				showIssue(#Issues)
			end
			resize()
			local input = UserInputService.PreferredInput
			if input == Enum.PreferredInput.Gamepad or input == Enum.PreferredInput.MicroGamepad then
				GuiService.SelectedObject = if page == "Notes"
					then archive
					elseif page == "Rewards" then rewards.close
					else exit
			end
		end,
	}
end

return TopBarMenus
