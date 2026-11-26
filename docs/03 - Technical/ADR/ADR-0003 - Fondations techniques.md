---
type: decision
id: "ADR-0003"
statut: "acceptee"
---

# ADR-0003 - Fondations techniques

**Progression** : échelle unique de 70 rangs traversant les départements ; les départements débloqués restent accessibles et le joueur choisit son affectation. Voir [[Progression]].

**Persistance** : ProfileStore installé par Wally pour le verrouillage de session et la protection contre la duplication. Store séparé dans Studio. Voir [[DataStore]].

**Architecture** : un seul Script serveur (`Server`) et un seul LocalScript client (`Client`) démarrent des modules :
- `Server/Services` : PlayerData, Stats, Career, DevTools (Studio), GameEvents ;
- `Server/Features` : fonctionnalités de jeu, chacune dans son thread ;
- `Client/Controllers` : contrôleurs client ;
- `Shared` : Ranks, GameConfig, Signal, Remotes.

Tous les remotes sont déclarés dans `Shared/Remotes.luau` et créés sous `ReplicatedStorage.Remotes`. Les signaux de jeu (`GameEvents`) sont internes au serveur : quêtes, succès et statistiques s'y abonnent sans modifier les émetteurs. Rojo est la source canonique du code ; la carte reste dans le place. Voir [[Architecture technique]].

**Monnaie** : EvilBucks (E$).
