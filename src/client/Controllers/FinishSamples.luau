--!strict
-- Chaque salarié voit le prix ou l'état de son propre équipement sur le présentoir.
local Players = game:GetService("Players")
local Prompts = game:GetService("ProximityPromptService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Finishes = require(ReplicatedStorage.Shared.BroomFinishes)

local FinishSamples = {}
function FinishSamples.start()
	local player = Players.LocalPlayer
	local visible: { [ProximityPrompt]: Finishes.Finish } = {}
	local function refresh()
		for prompt, finish in visible do
			prompt.ActionText = if player:GetAttribute(Finishes.equippedAttribute) == finish.id then "Equipped"
				elseif player:GetAttribute(Finishes.ownedAttribute(finish.id)) then "Equip finish"
				else `Buy & equip · E${finish.price}`
		end
	end
	Prompts.PromptShown:Connect(function(prompt)
		local id = prompt:GetAttribute("FinishId")
		if prompt.Name == "ChooseBroomFinish" and typeof(id) == "string" and Finishes.byId[id] then
			visible[prompt] = Finishes.byId[id]
			refresh()
		end
	end)
	Prompts.PromptHidden:Connect(function(prompt) visible[prompt] = nil end)
	player:GetAttributeChangedSignal(Finishes.equippedAttribute):Connect(refresh)
	for _, finish in Finishes.all do
		player:GetAttributeChangedSignal(Finishes.ownedAttribute(finish.id)):Connect(refresh)
	end
end
return FinishSamples
