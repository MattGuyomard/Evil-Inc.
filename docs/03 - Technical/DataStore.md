---
type: systeme
etat: "valide"
---

# DataStore

Profils joueurs gérés par **ProfileStore 1.0.3** (Wally `lm-loleris/profilestore`, dossier `ServerPackages`), via `src/server/Services/PlayerData.luau`. Seul ce module ouvre et ferme les sessions. Décision : [[ADR-0003 - Fondations techniques]].

| Élément | Valeur |
| --- | --- |
| Store | `PlayerData` en jeu publié, `PlayerData_Studio` dans Studio |
| Clé | `Player_<UserId>`, UserId associé au profil |
| Version de schéma | 2 |

## Schéma v1

| Champ | Type | Défaut |
| --- | --- | --- |
| `SchemaVersion` | number | 1 |
| `Rank` | number, 1 à 70 | 1 |
| `XP` | number ≥ 0 | 0 |
| `Department` | id de département débloqué | `Facilities` |
| `EvilBucks` | entier ≥ 0 | 0 |
| `Stats.TasksCompleted` | number | 0 |
| `Stats.TasksByDepartment` | table id → nombre | vide |
| `Stats.TasksById` | table id de tâche → nombre | vide |
| `Settings` | paramètres (v2) : volumes musique/effets/ambiance, muet, repères, titres, taille d'interface, HUD | voir `Shared/Settings.luau` |
| `FirstJoin`, `LastJoin` | horodatage Unix | 0 |

## Cycle de session

`StartSessionAsync` avec annulation si le joueur part ; échec de chargement → le joueur est expulsé avec un message plutôt que de jouer sans sauvegarde. Le profil est réconcilié avec le modèle, migré (`MIGRATIONS[n]`, à ne jamais modifier une fois publiée), puis assaini (bornes, département débloqué). Session ouverte ailleurs → expulsion. Départ du joueur → `EndSession`.

Les autres services lisent avec `PlayerData.get` et écrivent avec `PlayerData.update`, qui réplique ensuite les attributs du joueur.

## Tests

Le 26 novembre 2026 en Studio : chargement, mise à jour des statistiques par `TaskCompleted`, persistance de la monnaie, du rang et des statistiques après relance, refus d'un département verrouillé. Outil Studio : `ServerStorage.DevTools` (absent en jeu publié). Non testé : concurrence entre deux serveurs, arrêt du serveur pendant une sauvegarde.

Les gains de tâche sont appliqués au profil en une mutation : EvilBucks, XP, rang et statistiques. Aucune migration n’est nécessaire. Le classement Facilities reste une projection du signal de réussite dans l’OrderedDataStore `DepartmentJobsV1` en jeu publié. Sa disponibilité est indépendante de la mise à jour du profil. Voir [[ADR-0005 - Validation et crédit des tâches]].
