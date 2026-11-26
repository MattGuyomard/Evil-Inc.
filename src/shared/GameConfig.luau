--!strict
-- Constantes de jeu partagées entre serveur et client.

-- Seuls ces comptes ont accès au Dev Tool (vérifié par le serveur à chaque action).
local DEV_USER_IDS = table.freeze({
	[223922708] = true,
})

return table.freeze({
	isDev = function(player: Player): boolean
		return DEV_USER_IDS[player.UserId] == true
	end,
	Currency = table.freeze({
		name = "EvilBucks",
		symbol = "E$",
	}),
	Energy = table.freeze({
		max = 100,
		taskCost = 10,
		standingPerSecond = 1,
		seatedPerSecond = 5,
		water = 10,
		coffee = 70,
		drinkCooldown = 30,
	}),
	-- Attributs de Player répliqués par le serveur (lecture seule côté client).
	Attributes = table.freeze({
		dataLoaded = "DataLoaded",
		rank = "CareerRank",
		xp = "XP",
		department = "Department",
		currency = "EvilBucks",
		energy = "Energy",
		isDev = "IsDev",
	}),
})
