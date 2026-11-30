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
| Version de schéma | 5 |

## Champs du profil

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
| `Stats.BestTimes` | table id de tâche → meilleur temps en secondes, au dixième (v5) | vide |
| `Stats.BestStreak` | plus longue série de travail (v5) | 0 |
| `Settings` | paramètres (v2) : volumes musique/effets/ambiance, muet, repères, titres, taille d'interface, HUD, animations réduites et accueil terminé (`ReduceMotion`, `TutorialDone`, ajoutés le 30 novembre 2026 sans migration : `Settings.sanitize` complète les profils existants) | voir `Shared/Settings.luau` |
| `OwnedBroomFinishes` | dictionnaire des finitions achetées (v3) | vide |
| `BroomFinish` | identifiant de la finition sélectionnée (v3) | `standard` |
| `WorkJournal` | période quotidienne et hebdomadaire courante, avec compteur ou types validés (v4) | vide |
| `FirstJoin`, `LastJoin` | horodatage Unix | 0 |

## Cycle de session

`StartSessionAsync` avec annulation si le joueur part ; échec de chargement → le joueur est expulsé avec un message plutôt que de jouer sans sauvegarde. Le profil est réconcilié avec le modèle, migré (`MIGRATIONS[n]`, à ne jamais modifier une fois publiée), puis assaini (bornes, département débloqué). Session ouverte ailleurs → expulsion. Départ du joueur → `EndSession`.

Les autres services lisent avec `PlayerData.get` et écrivent avec `PlayerData.update`, qui réplique ensuite les attributs du joueur.

Les profils v2 obtiennent les champs de finition à la réconciliation et passent en v3 à la migration. La finition standard est toujours disponible. Une sélection inconnue ou non possédée revient à la finition standard. Voir [[FEAT-0008 - Finitions de balai]].

La v4 ajoute le registre de missions aux profils existants. L’état de mission et la prime sont enregistrés ensemble avec le crédit de tâche. La progression des jalons Career provient des champs historiques.

La v5 ajoute les records personnels (`Stats.BestTimes`) et la meilleure série (`Stats.BestStreak`). Ils sont écrits dans la même mutation que le crédit de tâche. Voir [[ADR-0011 - Performance des tâches et série de travail]]. Non testé en Studio : la migration d’un profil v4 réel. Voir [[FEAT-0009 - Registre des missions]].

## Tests

Pour un Play économique jetable, définir l’attribut booléen `UseMockProfiles` de `ServerStorage` à vrai avant le lancement. En Studio, les profils de cette session utilisent alors `ProfileStore.Mock`. Retirer l’attribut après l’essai pour retrouver le store Studio habituel. Le jeu publié utilise toujours le store du jeu. Voir [[ADR-0007 - Quota local de succursale]].

Le 26 novembre 2026 en Studio : chargement, mise à jour des statistiques par `TaskCompleted`, persistance de la monnaie, du rang et des statistiques après relance, refus d'un département verrouillé. Outil Studio : `ServerStorage.DevTools` (absent en jeu publié). Non testé : concurrence entre deux serveurs, arrêt du serveur pendant une sauvegarde.

Les gains de tâche sont appliqués au profil en une mutation : EvilBucks, XP, rang et statistiques. Aucune migration n’est nécessaire. Le classement Facilities reste une projection du signal de réussite dans l’OrderedDataStore `DepartmentJobsV1` en jeu publié. Sa disponibilité est indépendante de la mise à jour du profil. Voir [[ADR-0005 - Validation et crédit des tâches]].
