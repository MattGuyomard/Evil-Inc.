---
name: roblox-architecture
description: "Structure ou refactorise des fonctionnalités Roblox lorsque le placement des scripts, la réplication ou les dépendances entre services et modules doivent être décidés."
---

# roblox-architecture

- Repère la source canonique de chaque composant dans Studio ou dans le mapping Rojo confirmé. Ne crée une couche ou un service que si une responsabilité ou un cycle de vie distinct le justifie.
- Place l’autorité métier dans les modules serveur sous `ServerScriptService`. Garde les ressources privées dans `ServerStorage`. Réserve `ReplicatedStorage` aux contrats, remotes et modules exposables, `StarterPlayerScripts` aux contrôleurs et `StarterGui` aux interfaces.
- Préfère des dépendances explicites et acycliques. Valide les intentions dans un adaptateur réseau mince, applique les règles dans un module métier et publie seulement l’état nécessaire au client.
- Paquets Wally : `[dependencies]` → `Packages/` → `ReplicatedStorage.Packages` (Fusion, code client ou partagé) ; `[server-dependencies]` → `ServerPackages/` → `ServerScriptService.ServerPackages` (ProfileStore). Les deux dossiers sont générés (`wally install`) et ignorés par Git ; versions exactes (`@=`) dans `wally.toml`, verrou dans `wally.lock`. Le code Blink généré irait dans `src/shared/Net/Generated/` lors d’une future migration.
- Vérifie l’arrivée tardive, la réapparition, le départ et le nettoyage des connexions. Les références à des objets du monde côté client doivent tolérer le streaming.

## Références

- [Exécution client-serveur](https://create.roblox.com/docs/projects/client-server)
- [Streaming](https://create.roblox.com/docs/workspace/streaming)
