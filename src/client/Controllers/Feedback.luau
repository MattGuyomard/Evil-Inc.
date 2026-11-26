--!strict
-- Retour visuel provisoire de la Phase 1 (le kit UI de la Phase 2 le remplacera) :
-- * progression de carrière et accès au registre des missions ;
-- * notifications courtes envoyées par le serveur ;
-- * fenêtre de promotion quand un nouveau département est débloqué.

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local TweenService = game:GetService("TweenService")

local Ranks = require(ReplicatedStorage.Shared.Ranks)
local Remotes = require(ReplicatedStorage.Shared.Remotes)
local CareerHud = require(script.Parent.Parent.UI.CareerHud)
local MissionRegister = require(script.Parent.Parent.UI.MissionRegister)
local WalletHud = require(script.Parent.Parent.UI.WalletHud)

local player = Players.LocalPlayer

local charcoal = Color3.fromHex("1E1A18")
local paper = Color3.fromHex("F3EBD9")
local brass = Color3.fromHex("C9A25E")
local kindColors = {
	reward = Color3.fromHex("7FE8B8"),
	rank = Color3.fromHex("E8C88E"),
	info = Color3.fromHex("F3EBD9"),
	denied = Color3.fromHex("FF8A70"),
}

local Module = {}

local function corner(parent: Instance, radius: number)
	local c = Instance.new("UICorner")
	c.CornerRadius = UDim.new(0, radius)
	c.Parent = parent
end

local function text(parent: Instance, name: string, size: number, color: Color3, font: Enum.Font): TextLabel
	local label = Instance.new("TextLabel")
	label.Name = name
	label.BackgroundTransparency = 1
	label.TextSize = size
	label.TextColor3 = color
	label.Font = font
	label.TextXAlignment = Enum.TextXAlignment.Left
	label.Parent = parent
	return label
end

local function buildToasts(gui: ScreenGui, career: GuiObject)
	local stack = Instance.new("Frame")
	stack.Name = "Toasts"
	stack.BackgroundTransparency = 1
	stack.AnchorPoint = Vector2.new(0.5, 0)
	stack.Size = UDim2.new(1, -24, 0, 200)
	stack.Parent = gui
	local function position()
		local below = if career.Visible then career.Position.Y.Offset + career.AbsoluteSize.Y + 50 else 14
		stack.Position = UDim2.new(0.5, 0, 0, below)
	end
	career:GetPropertyChangedSignal("AbsoluteSize"):Connect(position)
	career:GetPropertyChangedSignal("Visible"):Connect(position)
	position()
	local bounds = Instance.new("UISizeConstraint")
	bounds.MaxSize = Vector2.new(420, 200)
	bounds.Parent = stack
	local layout = Instance.new("UIListLayout")
	layout.Padding = UDim.new(0, 6)
	layout.HorizontalAlignment = Enum.HorizontalAlignment.Center
	layout.SortOrder = Enum.SortOrder.LayoutOrder
	layout.Parent = stack
	local order = 0

	Remotes.event("Notify").OnClientEvent:Connect(function(kind: string, message: string)
		order += 1
		local toast = text(stack, "Toast", 15, kindColors[kind] or paper, Enum.Font.GothamBold)
		toast.LayoutOrder = order
		toast.Text = message
		toast.TextXAlignment = Enum.TextXAlignment.Center
		toast.BackgroundColor3 = charcoal
		toast.BackgroundTransparency = 0.15
		toast.AutomaticSize = Enum.AutomaticSize.Y
		toast.Size = UDim2.new(1, 0, 0, 34)
		toast.TextWrapped = true
		local pad = Instance.new("UIPadding")
		pad.PaddingLeft = UDim.new(0, 14)
		pad.PaddingRight = UDim.new(0, 14)
		pad.Parent = toast
		corner(toast, 8)
		local children = stack:GetChildren()
		local toasts = {}
		for _, child in children do
			if child:IsA("TextLabel") then
				table.insert(toasts, child)
			end
		end
		if #toasts > 4 then
			table.sort(toasts, function(a, b) return a.LayoutOrder < b.LayoutOrder end)
			toasts[1]:Destroy()
		end
		task.delay(3.2, function()
			if toast.Parent then
				local fade = TweenService:Create(toast, TweenInfo.new(0.4), { TextTransparency = 1, BackgroundTransparency = 1 })
				fade:Play()
				fade.Completed:Wait()
				toast:Destroy()
			end
		end)
	end)
end

local function buildPromotion(gui: ScreenGui)
	local changeDepartment = Remotes.func("ChangeDepartment")
	local overlay = Instance.new("Frame")
	overlay.Name = "Promotion"
	overlay.BackgroundColor3 = Color3.new(0, 0, 0)
	overlay.BackgroundTransparency = 0.45
	overlay.Size = UDim2.fromScale(1, 1)
	overlay.Visible = false
	overlay.Active = true
	overlay.ZIndex = 20
	overlay.Parent = gui
	local card = Instance.new("Frame")
	card.Name = "Card"
	card.AnchorPoint = Vector2.new(0.5, 0.5)
	card.Position = UDim2.fromScale(0.5, 0.5)
	card.Size = UDim2.fromOffset(420, 230)
	card.BackgroundColor3 = paper
	card.ZIndex = 21
	card.Parent = overlay
	corner(card, 10)
	local band = Instance.new("Frame")
	band.Size = UDim2.new(1, 0, 0, 8)
	band.ZIndex = 22
	band.Parent = card
	corner(band, 10)
	local heading = text(card, "Heading", 26, charcoal, Enum.Font.Bodoni)
	heading.Position = UDim2.fromOffset(24, 22)
	heading.Size = UDim2.new(1, -48, 0, 34)
	heading.Text = "Congratulations!"
	heading.ZIndex = 22
	local body = text(card, "Body", 16, Color3.fromHex("3A332E"), Enum.Font.GothamMedium)
	body.Position = UDim2.fromOffset(24, 62)
	body.Size = UDim2.new(1, -48, 0, 80)
	body.TextWrapped = true
	body.TextYAlignment = Enum.TextYAlignment.Top
	body.ZIndex = 22
	local function makeButton(label: string, x: number, primary: boolean): TextButton
		local b = Instance.new("TextButton")
		b.Text = label
		b.Font = Enum.Font.GothamBold
		b.TextSize = 15
		b.TextColor3 = if primary then paper else charcoal
		b.BackgroundColor3 = if primary then charcoal else Color3.fromHex("E2D6BE")
		b.Position = UDim2.new(x, if x == 0 then 24 else 6, 1, -62)
		b.Size = UDim2.new(0.5, -30, 0, 42)
		b.ZIndex = 22
		b.Parent = card
		corner(b, 6)
		return b
	end
	local join = makeButton("Join", 0, true)
	join.Name = "Join"
	local later = makeButton("Later", 0.5, false)
	later.Name = "Later"

	local queue: { string } = {}
	local current: string? = nil
	local function showNext()
		current = table.remove(queue, 1)
		local department = current and Ranks.department(current)
		if not department then
			overlay.Visible = false
			return
		end
		band.BackgroundColor3 = department.color
		join.Text = `Join {department.name}`
		body.Text = `You can now become {department.name} ({department.subtitle}).\nYou can also change your assignment later in the Departments menu.`
		overlay.Visible = true
	end
	join.Activated:Connect(function()
		if current then
			pcall(changeDepartment.InvokeServer, changeDepartment, current)
		end
		showNext()
	end)
	later.Activated:Connect(showNext)
	Remotes.event("PromotionOffer").OnClientEvent:Connect(function(departmentId: string)
		if typeof(departmentId) ~= "string" or not Ranks.department(departmentId) then
			return
		end
		table.insert(queue, departmentId)
		if not overlay.Visible then
			showNext()
		end
	end)
end

function Module.start()
	local gui = Instance.new("ScreenGui")
	gui.Name = "Feedback"
	gui.ResetOnSpawn = false
	gui.DisplayOrder = 8
	gui.IgnoreGuiInset = false
	gui.Parent = player:WaitForChild("PlayerGui")
	local career, missions = CareerHud.mount(gui)
	MissionRegister.mount(missions)
	WalletHud.mount(gui, missions)
	buildToasts(gui, career)
	buildPromotion(gui)
end

return Module
