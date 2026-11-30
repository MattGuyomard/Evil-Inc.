---
name: roblox-security
description: "Durcit les entrées client, RemoteEvents et interactions Roblox quand la demande concerne l’autorité serveur, la prévention de la triche, la limitation de débit ou l’intégrité de l’économie."
---

# roblox-security

- Traite toute donnée client comme non fiable. Utilise le `Player` fourni par `OnServerEvent`, valide forme, taille, types, nombres finis, plages, permissions et état métier à partir de données serveur.
- Réduis les requêtes à des intentions. Résous côté serveur le catalogue, le prix, le solde, les récompenses et les objets autorisés. Fais respecter la distance et l’état pour les interactions, en tenant compte de l’autorité physique.
- Limite le débit par joueur et par action avant le travail coûteux. Ajuste le seuil au comportement attendu, borne la mémoire et libère les compteurs au départ. Journalise les rejets avec des données minimales.
- Blink 0.18.9 est préparé (`net/Network.blink`, `lune run blink`) sans migration : les remotes de `src/shared/Remotes.luau` restent la référence. Les bornes d’un contrat Blink (`string(1..64)`, `u8`…) filtrent la forme ; le serveur valide toujours permissions et état métier.
- Sérialise ou rends idempotentes les mutations économiques sensibles. Vérifie les refus au niveau des validateurs avec des entrées fictives et contrôle que l’état reste identique.

```luau
--!strict
local function isValidQuantity(value: unknown): boolean
    return type(value) == "number" and value >= 1 and value <= 20 and value % 1 == 0
end
```

## Références

- [Frontière client-serveur](https://create.roblox.com/docs/scripting/security/client-server-boundary)
- [RemoteEvent](https://create.roblox.com/docs/reference/engine/classes/RemoteEvent)
