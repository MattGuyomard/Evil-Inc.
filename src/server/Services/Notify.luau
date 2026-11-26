--!strict
-- Envoi de notifications courtes au client (gains, refus, promotions).

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Remotes = require(ReplicatedStorage.Shared.Remotes)

export type Kind = "reward" | "rank" | "info" | "denied"

local Notify = {}

function Notify.send(player: Player, kind: Kind, text: string)
	Remotes.event("Notify"):FireClient(player, kind, text)
end

return Notify
