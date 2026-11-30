---
name: roblox-datastore
description: "Conçoit et fiabilise la persistance Roblox lors de changements DataStore, ProfileStore, sessions de joueur, migrations de schéma, sauvegardes ou récupération des données."
---

# roblox-datastore

- Identifie le propriétaire des écritures, le schéma, les clés et la bibliothèque effectivement installée. Isole les essais de production. Distingue clé absente et échec de lecture. Sur échec, bloque les écritures du profil.
- Pour un accès direct, protège les appels par `pcall`, borne les retries et respecte les budgets. Le callback de `UpdateAsync` peut être rappelé et ne peut pas céder. Garde-le sans effets externes et calcule à partir de la valeur courante.
- ProfileStore 1.0.3 (Apache-2.0) est installé via Wally en `[server-dependencies]` (`ServerScriptService.ServerPackages.ProfileStore`). Seul `src/server/Services/PlayerData.luau` l’ouvre ; ne le place jamais dans `ReplicatedStorage` ni dans un module requis par le client.
- Pour ProfileStore, vérifie la version avant d’intégrer `StartSessionAsync`, `OnSessionEnd`, `Reconcile` et `EndSession`. Arrête les mutations dès la fin de session et ferme celle déjà obtenue si le joueur est parti pendant le chargement.
- Versionne les migrations, préserve les données inconnues selon le contrat, vérifie les anciens profils et les relances. `Reconcile` remplit les champs manquants. Teste départ rapide, concurrence entre serveurs et arrêt pendant sauvegarde.

## Références

- [GlobalDataStore.UpdateAsync](https://create.roblox.com/docs/reference/engine/classes/GlobalDataStore#UpdateAsync)
- [Données joueur et achats](https://create.roblox.com/docs/cloud-services/data-stores/player-data-purchasing)
- [API ProfileStore](https://github.com/MadStudioRoblox/ProfileStore/blob/main/docs/api.md)
