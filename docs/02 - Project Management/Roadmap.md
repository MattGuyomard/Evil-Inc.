---
type: plan
---

# Roadmap

Ordre établi le 26 novembre 2026, d'après les dépendances entre systèmes : chaque phase s'appuie sur la précédente. Les statuts vivent dans les fiches, le [[Backlog]] et le [[Kanban]].

Des tests mobile et multijoueur sont faits à chaque phase, pas seulement à la fin.

## Prochaines étapes jouables · 26 novembre 2026

| Ordre | Travail et dépendances | Critère de sortie |
| --- | --- | --- |
| 1 · Première prise de poste | Les tâches rémunérées et le HUD sont reliés à [[FEAT-0012 - Énergie]]. [[FEAT-0016 - Accueil des nouveaux employés]] propose un écran de bienvenue, une liste Orientation et un HUD dévoilé au fil des trois premiers travaux (codé le 30 novembre 2026, non testé). | Au rang 1, trouver deux tâches accessibles et utiliser une source de récupération. Observer un débutant sur ce parcours. |
| 2 · Fiabilité et accessibilité | Relais de caisse après départ validé à deux. Pour [[TASK-0007 - Système de tâches générique]] et [[TASK-0010 - Kit UI et HUD]], tester désormais un mini-jeu en focus disputé, la chaîne du réacteur, le glisser tactile et la navigation manette. | L’incident peut être repris après interruption et la récompense correspond à une réussite unique. |
| 3 · Première dépense | [[FEAT-0008 - Finitions de balai]] relie le salaire à un choix personnel au comptoir de Maintenance. [[TASK-0012 - Équilibrage économique]] suit maintenant le coût en travaux. | Chronométrer le premier achat en jeu libre et observer si un nouvel employé trouve le comptoir depuis le râtelier. |
| 4 · Spécialisation et bureau | Étendre les deux parcours Supplies du rang 11 dans [[TASK-0013 - Départements suivants]]. Mesurer les trajets et le coût de la carte sur mobile avant d’ajouter des postes ou des PNJ. | Une nouvelle responsabilité utilise un poste physique et fonctionne aussi sur un serveur solo. |

Le registre de missions persistantes, ses premiers jalons de carrière et les [[FEAT-0011 - Employés et visiteurs]] d’ambiance sont en place. Les compétences, les événements de gestion et les interactions de jeu avec les PNJ restent des jalons ultérieurs. Les phases ci-dessous conservent le découpage du backlog.

## Phase 0 — Fondations

Tous les systèmes suivants écrivent dans le profil ou écoutent les signaux de jeu.

- [[TASK-0004 - Profil joueur persistant]]
- [[TASK-0005 - Architecture services et contrôleurs]]
- [[TASK-0006 - Signaux de jeu centraux]]

## Phase 1 — Boucle de base

À la fin de cette phase, le jeu est jouable : tâches, gains, montée en rang.

- [[TASK-0007 - Système de tâches générique]]
- [[TASK-0008 - XP, rangs et promotion]]
- [[TASK-0009 - Monnaie et gains par tâche]]

## Phase 2 — Interface de base

Chaque système suivant ajoute ses écrans sur ce kit commun.

- [[TASK-0010 - Kit UI et HUD]]

## Phase 3 — Économie

- [[TASK-0011 - Boutique et améliorations]]
- [[TASK-0012 - Équilibrage économique]]

## Phase 4 — Contenu

- [[TASK-0013 - Départements suivants]]

## Phase 5 — Rétention

- [[TASK-0014 - Quêtes journalières et hebdomadaires]]
- [[TASK-0015 - Succès]]
- [[TASK-0016 - Événements d'étage]]

## Phase 6 — Prestige

Seulement une fois l'échelle des rangs complète et l'économie équilibrée.

- [[TASK-0017 - Rebirth]]

## Phase 7 — Coopération

Vision long terme du [[GDD]].

- [[TASK-0018 - Coopération et PNJ]]

## Phase 8 — Lancement

- [[TASK-0019 - Monétisation, analytics et lancement]]

## Décisions des fondations

Les rangs 1 à 70, ProfileStore et les EvilBucks sont en place. Voir [[ADR-0003 - Fondations techniques]]. Le prototype d’objectif partagé est archivé dans [[FEAT-0007 - Dossier de succursale]].

## Historique

Avant cette roadmap : validation du périmètre et de la boucle ([[TASK-0001 - Valider la boucle de jeu]]), contrôle du diff Rojo ([[TASK-0002 - Vérifier le premier diff Rojo]]), stabilisation du blockout ([[TASK-0003 - Stabiliser et valider le blockout]]). La refonte visuelle est documentée dans [[Direction artistique - Bureau]].
