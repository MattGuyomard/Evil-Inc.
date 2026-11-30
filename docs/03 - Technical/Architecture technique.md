---
type: technique
---

# Architecture technique

| Source | Cible |
| --- | --- |
| `src/shared` | `ReplicatedStorage.Shared` |
| `src/server` | `ServerScriptService.Server` |
| `src/client` | `StarterPlayer.StarterPlayerScripts.Client` |
| `ServerPackages` (Wally, serveur) | `ServerScriptService.ServerPackages` |
| `Packages` (Wally, partagé) | `ReplicatedStorage.Packages` |

Structure et règles : [[ADR-0003 - Fondations techniques]]. Après un clone du dépôt, lancer `rokit install` puis `lune run setup` (qui exécute `wally install`) avant `rojo serve`. Voir [[Outillage Luau]].

`Workstations` réutilise les ordinateurs taggés `OfficeComputer` sous `Workspace.Office.Map.OpenSpace`. Le serveur tient la liste des postes libres pour la session et contrôle l’ouverture de `UseWorkstation` selon l’attribution, la distance et le côté du CRT. Voir [[FEAT-0010 - Bureau personnel]].

`OfficeLife` et `OfficeActor` pilotent les trajets et les files sous `Workspace.Office.OfficePopulation`. `OfficeStaff` contient les quatre postes réservés, aussi lus par `Workstations`. Le serveur réplique l’heure de fin et la durée de patience. `VisitorPatience` calcule le rendu à partir de l’horloge serveur. Voir [[FEAT-0011 - Employés et visiteurs]].

`OfficeWardrobe` regroupe dix tenues du catalogue et utilise une page de la liste d’amis par joueur dans la session. Les groupes de collision séparent les corps des joueurs et des PNJ, en conservant les contacts avec le décor. `OfficeDialogue` affiche les répliques serveur via `TextChatService:DisplayBubble`.

`Energy` conserve la valeur et les délais des boissons côté serveur et publie la valeur entière via l’attribut `Player.Energy`. `OfficeRefreshments` installe les interactions sur les chaises et fauteuils, les deux fontaines de l’open space et la machine à café existante. Le serveur contrôle la proximité, la santé et l’occupation du siège. Les quatre postes des PNJ gardent leurs sièges réservés. Voir [[FEAT-0012 - Énergie]].

`OfficeBreaks` emprunte des trajets vers la salle de pause, réutilise les sièges installés par `OfficeRefreshments` et joue le geste de café côté serveur avec le modèle de tasse de la bibliothèque. Voir [[FEAT-0011 - Employés et visiteurs]].

Conserver les règles métier et la persistance côté serveur. Vérifier les frontières décrites dans [[Sécurité]] et les décisions dans [[Décisions architecturales]].

Les coordonnées, propriétés de collision et seuils proposés figurent dans [[Audit initial de la carte]]. La map est sous `Workspace.Office.Map`, les sols de zone dans les dossiers directs de `Workspace.Office` et le décor extérieur sous `Workspace.Backdrop`. Les objets de gameplay sont repérés par tags. Voir [[ADR-0004 - Reconstruction de la map (plan de référence)]].

Les taches de Clean the Floor sont contrôlées par le serveur. Le RemoteEvent `CleanFloorStroke` transmet les positions échantillonnées ; le serveur valide balai, distance, visibilité, appartenance et cadence, puis émet `GameEvents.TaskCompleted`. Le menu Departments lit les lignes du classement, leur périmètre et le compteur personnel par `GetDepartmentBoard`. L’affectation passe par la validation de carrière de `ChangeDepartment`. Voir [[FEAT-0001 - Clean the Floor]] et [[FEAT-0002 - Departments]].

Tâches : [[Système de tâches]]. Remotes ajoutés : `TaskPrompt`, `TaskAction`, `Notify`, `PromotionOffer`, `ChangeDepartment`, `TaskResult` (bilan d’une tâche créditée, serveur → client, voir [[ADR-0011 - Performance des tâches et série de travail]]).
