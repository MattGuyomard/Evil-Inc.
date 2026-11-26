--!strict
-- Point d'entrée serveur. Ordre de démarrage :
-- 1. Contrat réseau (remotes).
-- 2. Services (données, statistiques, carrière) : ils s'abonnent aux signaux de jeu.
-- 3. Fonctionnalités de jeu : chacune démarre dans son propre thread.

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Remotes = require(ReplicatedStorage.Shared.Remotes)
Remotes.setup()

local services = script.Services
local features = script.Features

local orderedServices = {
	require(services.PlayerData),
	require(services.Career),
	require(services.Energy),
	require(services.Tasks),
	require(services.SettingsService),
	require(services.DevTools), -- Studio uniquement
}
for _, service in orderedServices do
	(service :: any).start()
end

for _, module in features:GetChildren() do
	if module:IsA("ModuleScript") then
		task.spawn(function()
			local feature = require(module) :: any
			feature.start()
		end)
	end
end
