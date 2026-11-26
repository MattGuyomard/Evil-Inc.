---
type: technique
---

# Architecture technique

| Source | Cible |
| --- | --- |
| `src/shared` | `ReplicatedStorage.Shared` |
| `src/server` | `ServerScriptService.Server` |
| `src/client` | `StarterPlayer.StarterPlayerScripts.Client` |
| `ServerPackages` (Wally) | `ServerScriptService.ServerPackages` |

Structure et règles : [[ADR-0003 - Fondations techniques]]. Après un clone du dépôt, lancer `wally install` avant `rojo serve`.

Conserver les règles métier et la persistance côté serveur. Vérifier les frontières décrites dans [[Sécurité]] et les décisions dans [[Décisions architecturales]].

Les coordonnées, propriétés de collision et seuils proposés figurent dans [[Audit initial de la carte]]. La map est sous `Workspace.Office.Map`, les sols de zone dans les dossiers directs de `Workspace.Office` et le décor extérieur sous `Workspace.Backdrop`. Les objets de gameplay sont repérés par tags. Voir [[ADR-0004 - Reconstruction de la map (plan de référence)]].

Les taches de Clean the Floor sont contrôlées par le serveur. Le RemoteEvent `CleanFloorStroke` transmet les positions échantillonnées ; le serveur valide balai, distance, visibilité, appartenance et cadence, puis émet `GameEvents.TaskCompleted`. Le menu Departments lit le classement par `GetDepartmentBoard`. Voir [[FEAT-0001 - Clean the Floor]] et [[FEAT-0002 - Departments]].

Tâches : [[Système de tâches]]. Remotes ajoutés : `TaskPrompt`, `TaskAction`, `Notify`, `PromotionOffer`, `ChangeDepartment`.
