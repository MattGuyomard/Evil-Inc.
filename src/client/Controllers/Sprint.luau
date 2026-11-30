--!strict
-- Sprint : Shift maintenu (PC), L3 (manette) ou bouton rond à côté du saut
-- (mobile, appui = bascule). Marche 18, course 22 (GameConfig.Movement).
-- Pendant la course en mouvement, le champ de vision s'élargit légèrement et la
-- caméra oscille à peine : sensation de vitesse.
-- La vitesse n'est changée que si elle vaut la marche ou la course : le gel du
-- mode focus (0) et une vitesse imposée par le Dev Tool sont respectés.

local Layers = require(script.Parent.Parent.UI.Theme).Layers
local ContextActionService = game:GetService("ContextActionService")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")

local GameConfig = require(ReplicatedStorage.Shared.GameConfig)
local CopperKit = require(script.Parent.Parent.UI.CopperKit)

local player = Players.LocalPlayer
local movement = GameConfig.Movement

local Module = {}

function Module.start()
	local holding = false -- Shift / L3 maintenu
	local toggled = false -- bouton mobile
	-- la course coûte de l'énergie (serveur) : impossible de courir à 0
	local function wantsSprint(): boolean
		local energy = player:GetAttribute(GameConfig.Attributes.energy)
		local hasEnergy = typeof(energy) ~= "number" or energy > 0
		return (holding or toggled) and hasEnergy
	end

	ContextActionService:BindActionAtPriority("EvilSprint", function(_, state)
		if state == Enum.UserInputState.Begin then
			holding = true
		elseif state == Enum.UserInputState.End or state == Enum.UserInputState.Cancel then
			holding = false
		end
		return Enum.ContextActionResult.Sink
	end, false, Enum.ContextActionPriority.High.Value + 1, Enum.KeyCode.LeftShift, Enum.KeyCode.RightShift, Enum.KeyCode.ButtonL3)

	-- bouton mobile, au-dessus à gauche du bouton de saut
	local gui = Instance.new("ScreenGui")
	gui.Name = "SprintButton"
	gui.ResetOnSpawn = false
	gui.DisplayOrder = Layers.sprint
	gui.Parent = player:WaitForChild("PlayerGui")
	local button = Instance.new("ImageButton")
	button.Name = "Sprint"
	button.AnchorPoint = Vector2.new(0.5, 0.5)
	button.Size = UDim2.fromOffset(50, 50)
	button.BackgroundColor3 = Color3.fromRGB(26, 40, 32)
	button.BackgroundTransparency = 0.25
	button.AutoButtonColor = false
	button.Visible = false
	button.Parent = gui
	local corner = Instance.new("UICorner")
	corner.CornerRadius = UDim.new(1, 0)
	corner.Parent = button
	local ring = CopperKit.stroke(button, CopperKit.Colors.copper, 3)
	local label = Instance.new("TextLabel")
	label.BackgroundTransparency = 1
	label.Size = UDim2.fromScale(1, 1)
	label.Text = "RUN"
	label.FontFace = Font.new("rbxasset://fonts/families/Oswald.json", Enum.FontWeight.Bold)
	label.TextSize = 17
	label.TextColor3 = CopperKit.Colors.cream
	label.Parent = button
	local buttonScale = Instance.new("UIScale")
	buttonScale.Parent = button

	local function paintButton()
		button.BackgroundColor3 = if toggled then Color3.fromRGB(40, 170, 90) else Color3.fromRGB(26, 40, 32)
		ring.Color = if toggled then Color3.fromRGB(150, 255, 180) else CopperKit.Colors.copper
	end
	button.Activated:Connect(function()
		toggled = not toggled
		paintButton()
	end)

	local function placeButton()
		local camera = workspace.CurrentCamera
		local viewport = if camera then camera.ViewportSize else Vector2.new(800, 400)
		local touch = CopperKit.touchLayout(viewport)
		button.Visible = touch
		if not touch then
			toggled = false
			paintButton()
			return
		end
		buttonScale.Scale = CopperKit.touchFactor(viewport)
		-- position relative au bouton de saut Roblox s'il existe
		local touchGui = player.PlayerGui:FindFirstChild("TouchGui")
		local jump = touchGui and touchGui:FindFirstChild("JumpButton", true)
		if jump and jump:IsA("GuiObject") and jump.AbsoluteSize.X > 0 then
			local center = jump.AbsolutePosition + jump.AbsoluteSize / 2
			local inset = game:GetService("GuiService"):GetGuiInset()
			local size = jump.AbsoluteSize
			button.Position = UDim2.fromOffset(center.X - size.X * 0.95, center.Y - inset.Y - size.Y * 0.6)
		else
			button.Position = UDim2.new(1, -150, 1, -150)
		end
	end
	task.delay(1, placeButton)
	task.spawn(function()
		-- le TouchGui de Roblox peut arriver après nous
		local touchGui = player.PlayerGui:WaitForChild("TouchGui", 30)
		if touchGui then
			task.wait(0.5)
			placeButton()
		end
	end)
	UserInputService:GetPropertyChangedSignal("PreferredInput"):Connect(placeButton)
	local function watchCamera()
		local camera = workspace.CurrentCamera
		if camera then
			camera:GetPropertyChangedSignal("ViewportSize"):Connect(function()
				task.defer(placeButton)
			end)
		end
	end
	workspace:GetPropertyChangedSignal("CurrentCamera"):Connect(watchCamera)
	watchCamera()

	-- vitesse et effet caméra
	local baseFov: number? = nil
	local boost = 0
	local bob = 0
	RunService.RenderStepped:Connect(function(dt)
		local character = player.Character
		local humanoid = character and character:FindFirstChildOfClass("Humanoid")
		local camera = workspace.CurrentCamera
		if not humanoid or not camera then
			return
		end
		local managed = humanoid.WalkSpeed == movement.walkSpeed or humanoid.WalkSpeed == movement.sprintSpeed
		local sprinting = wantsSprint() and managed and humanoid.MoveDirection.Magnitude > 0.1
			and humanoid.FloorMaterial ~= Enum.Material.Air
		if managed then
			humanoid.WalkSpeed = if wantsSprint() then movement.sprintSpeed else movement.walkSpeed
		end
		-- champ de vision : seulement avec la caméra de jeu normale
		if camera.CameraType ~= Enum.CameraType.Custom then
			boost = 0
			baseFov = nil
			return
		end
		if not baseFov then
			baseFov = camera.FieldOfView
		end
		local target = if sprinting then movement.sprintFovBoost else 0
		boost += (target - boost) * math.min(1, dt * 6)
		camera.FieldOfView = (baseFov :: number) + boost
		-- légère oscillation verticale proportionnelle à l'effet
		if boost > 0.3 then
			bob += dt * 11
			humanoid.CameraOffset = Vector3.new(0, math.sin(bob) * 0.06 * (boost / movement.sprintFovBoost), 0)
		elseif humanoid.CameraOffset ~= Vector3.zero then
			humanoid.CameraOffset = Vector3.zero
		end
	end)
end

return Module
