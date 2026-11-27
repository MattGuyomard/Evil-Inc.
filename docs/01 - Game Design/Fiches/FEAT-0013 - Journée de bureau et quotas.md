---
type: fonctionnalite
id: "FEAT-0013"
statut: "livree"
---

# FEAT-0013 - Journée de bureau et quotas

La partie suit des journées de bureau partagées par tout le serveur. Une minute de bureau dure 1,5 seconde réelle ; bureau fermé, le temps passe 5 fois plus vite. Le serveur démarre le jour 1 à 8:55 AM. Le bandeau du haut affiche le jour de la semaine, le numéro du jour, l'heure et OPEN / CLOSED.

| Heure | Étape |
| --- | --- |
| 9:00 AM | Pop-up « Morning meeting » : JOIN (+E$25, téléportation dans la salle de réunion) ou SKIP |
| 9:15 AM | Vote des participants sur l'horaire du jour (on peut changer son vote) |
| 9:30 AM | Résultat : majorité, égalité tirée au sort, aucun vote = Long Day |
| 10:00 AM | Ouverture : les tâches sont permises, les quotas du jour sont fixés |
| Fermeture | Bilan des quotas, nuit accélérée jusqu'à 9:00 AM le lendemain |

| Horaire | Heures | Paie des tâches | Énergie par tâche | Récupération | Durée réelle |
| --- | --- | --- | --- | --- | --- |
| Short Day | 10:00 AM – 4:00 PM | −15 % | −25 % | +25 % | ≈ 9 min |
| Long Day | 10:00 AM – 10:00 PM | +25 % | +25 % | −25 % | ≈ 18 min |
| 24-Hour Day | 10:00 AM – 8:40 AM | +50 % | +50 % | −50 % | ≈ 34 min |

Bureau fermé, aucune tâche ne peut commencer (« The office is closed. It opens at 10:00 AM. ») ; une tâche commencée avant la fermeture peut se terminer.

## Quotas du jour

Chaque département a un objectif de tâches partagé par le serveur, fixé à l'ouverture : 3 (court), 6 (long) ou 10 (24 h) tâches par joueur présent qui a accès au département (rang ≥ premier rang du département). Un département sans joueur éligible n'a pas de quota. Atteint, le quota paie 40 E$ à chaque joueur qui y a contribué ce jour-là. Le panneau « TODAY'S QUOTAS » (à droite) montre la progression. Un quota manqué n'a pas encore de conséquence : il retirera des points d'étoile (voir [[Idées]]).

Code : `Shared/OfficeDay.luau` (horaires, horloge), `Features/DayCycle.luau` (journée, réunion, vote), `Features/DailyQuotas.luau`, `Controllers/OfficeDayHud.luau` (pop-up, vote, quotas). Voir [[ADR-0008 - Journée de bureau]], [[Système de tâches]], [[FEAT-0012 - Énergie]].
