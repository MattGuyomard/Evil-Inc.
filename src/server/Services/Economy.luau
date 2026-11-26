--!strict
-- EvilBucks : seul point d'entrée pour créditer ou débiter la monnaie.
-- Montants entiers, solde jamais négatif, toujours arbitré par le serveur.

local ServerScriptService = game:GetService("ServerScriptService")

local GameEvents = require(ServerScriptService.Server.Services.GameEvents)
local PlayerData = require(ServerScriptService.Server.Services.PlayerData)

local Economy = {}

function Economy.balance(player: Player): number?
	local data = PlayerData.get(player)
	return data and data.EvilBucks
end

-- Crédite un montant positif. Retourne false si le profil n'est pas actif.
function Economy.add(player: Player, amount: number, reason: string): boolean
	amount = math.floor(amount)
	if amount <= 0 then
		return false
	end
	local balance = 0
	local ok = PlayerData.update(player, function(data)
		data.EvilBucks += amount
		balance = data.EvilBucks
	end)
	if ok then
		GameEvents.CurrencyChanged:Fire(player, balance, amount, reason)
	end
	return ok
end

-- Débite si le solde suffit. Retourne false sinon (rien n'est modifié).
function Economy.spend(player: Player, amount: number, reason: string): boolean
	amount = math.floor(amount)
	local data = PlayerData.get(player)
	if amount <= 0 or not data or data.EvilBucks < amount then
		return false
	end
	local balance = 0
	local ok = PlayerData.update(player, function(profile)
		profile.EvilBucks -= amount
		balance = profile.EvilBucks
	end)
	if ok then
		GameEvents.CurrencyChanged:Fire(player, balance, -amount, reason)
	end
	return ok
end

return Economy
