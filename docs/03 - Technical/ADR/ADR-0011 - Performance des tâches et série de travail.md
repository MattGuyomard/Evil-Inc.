---
type: decision
id: "ADR-0011"
statut: "proposee"
---

# ADR-0011 - Performance des tâches et série de travail

## Contexte

Les 97 tâches donnaient une récompense fixe, annoncée par une simple notification, quelle que soit la manière de jouer. Rien ne récompensait la maîtrise, la vitesse ou l'enchaînement. Les 73 tâches de bureau (rangs 21 à 70) partagent quatre mini-jeux et deviennent vite répétitives. Voir [[Système de tâches]] et [[Économie]].

## Options examinées

- Note calculée par le client : rejetée, car le client n'est pas fiable ([[Sécurité]]).
- Bonus en EvilBucks proportionnels à la note : rejeté, trop d'impact sur l'économie et les [[FEAT-0008 - Finitions de balai]].
- Mesure côté serveur (temps de l'occurrence, erreurs lues dans les instantanés des règles), bonus surtout en XP et petite prime E$ pour la note S : retenue.

## Choix et conséquences

- `Shared/TaskPerformance` regroupe les temps de référence par geste, la note S/A/B/C, les bonus et la série. Les tâches de bureau calculent leur temps de référence d'après leur contenu (pages, e-mails, prix).
- `Tasks.openGesture` chronomètre chaque occurrence de sa première ouverture à la réussite finale, étapes comprises. Un abandon remet le chrono à zéro. Les erreurs sont comptées à partir des instantanés des règles serveur (`wrong`, `torn`, `slipped`, `burst`, `feedback`, réponse d'aiguillage).
- `Tasks.complete` accepte une mesure facultative. Les trajets de livraison transmettent leur durée. Les crédits sans mesure (Dev Tool) comptent pour la série mais ne sont pas notés.
- Bonus : S +25 % d'XP et +20 % de la paie (au moins 1 E$), A +10 % d'XP. Série : +5 % d'XP par tâche enchaînée en moins de 150 s, plafonnée à +25 %.
- Le remote `TaskResult` (serveur → client) remplace la notification de gain. Les attributs `WorkStreak` et `WorkStreakEnds` alimentent la jauge du portefeuille.
- Le profil passe en version 5 avec `Stats.BestTimes` (record par tâche) et `Stats.BestStreak`. Voir [[DataStore]].

## Conditions de révision

Calibrage des temps de référence en playtest, mesure de l'effet des bonus sur la progression ([[TASK-0012 - Équilibrage économique]]), ou abus constaté (par exemple, abandonner pour remettre les erreurs à zéro).
