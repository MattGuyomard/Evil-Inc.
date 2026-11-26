--!strict
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local TextChatService = game:GetService("TextChatService")
local Remotes = require(ReplicatedStorage.Shared.Remotes)
local Controller = {}

function Controller.start()
	Remotes.event("OfficeDialogue").OnClientEvent:Connect(function(head: BasePart?, line: string)
		if head and head:IsDescendantOf(workspace) then
			TextChatService:DisplayBubble(head, line)
		end
	end)
end

return Controller
