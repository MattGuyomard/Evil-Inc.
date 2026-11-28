---
type: fonctionnalite
id: "FEAT-0013"
statut: "livree"
---

# FEAT-0013 - Journée de bureau et quotas

La partie suit des journées de bureau partagées par tout le serveur. Une minute de bureau dure 1,5 seconde réelle ; bureau fermé, le temps passe 5 fois plus vite. Le bandeau du haut affiche le jour de la semaine, le numéro du jour, l'heure et OPEN / CLOSED ; les horloges murales suivent la même heure.

Le jour 1 n'a pas de réunion : le serveur démarre à 7:55 AM en Normal Day et ouvre à 8:00 AM. À partir du jour 2 :

| Heure | Étape |
| --- | --- |
| 7:00 AM | L'entreprise ouvre : pop-up « Morning meeting », JOIN (+E$25, téléportation dans la salle de réunion) ou SKIP |
| 7:15 AM | Vote des participants sur l'horaire du jour ; on peut changer son vote, la carte surlignée est celle que le serveur a retenue |
| 7:30 AM | Fin du vote : le menu se ferme, le résultat arrive en notification. Majorité, égalité tirée au sort ; sans aucun vote, l'horaire de la veille est gardé |
| 8:00 AM | Arrivée des clients : les tâches sont permises, les quotas du jour sont fixés |
| Fermeture | Bilan des quotas, les clients présents s'en vont, nuit accélérée jusqu'à 7:00 AM |

| Horaire | Heures | Paie des tâches | Énergie par tâche | Récupération | Durée réelle |
| --- | --- | --- | --- | --- | --- |
| Normal Day (jour 1 et défaut) | 8:00 AM – 5:00 PM | normale | normale | normale | ≈ 13 min 30 |
| Short Day | 8:00 AM – 2:00 PM | −15 % | −25 % | +25 % | ≈ 9 min |
| Long Day | 8:00 AM – 8:00 PM | +25 % | +25 % | −25 % | ≈ 18 min |
| 24-Hour Day | 8:00 AM – 6:40 AM | +50 % | +50 % | −50 % | ≈ 34 min |

Bureau fermé, aucune tâche ne peut commencer (« The office is closed. It opens at 8:00 AM. ») et aucun client n'arrive ; une tâche commencée avant la fermeture peut se terminer.

## Quotas du jour

Chaque département a un objectif de tâches partagé par le serveur, fixé à l'ouverture : 5 (normal), 3 (court), 6 (long) ou 10 (24 h) tâches par joueur présent qui a accès au département (rang ≥ premier rang du département). Si aucun profil n’est prêt à l’ouverture, le premier profil chargé déclenche le calcul. Un département sans joueur éligible n'a pas de quota. Atteint, le quota paie 40 E$ à chaque joueur qui y a contribué ce jour-là. L’onglet Quota montre les travaux comptés et les affectations accessibles qui peuvent aider à le remplir. Staff → Activity affiche les dernières contributions, le déficit à la fermeture, les arrivées et les départs, avec l’heure du bureau. Chaque entrée a un type (`gain`, `loss`, `join`, `leave`). `DailyQuotas.record(text, kind)` permettra au futur système d’étoiles d’y inscrire ses pertes de points. Une pénalité d’étoiles est envisagée dans [[Idées]].

Sur mobile, Quota, Staff et Event s’ouvrent dans un volet compact à côté des onglets de droite. Voir [[Interface et paramètres]].

Code : `Shared/OfficeDay.luau` (horaires, horloge), `Features/DayCycle.luau` (journée, réunion, vote), `Features/DailyQuotas.luau`, `Controllers/OfficeDayHud.luau` (pop-up, vote), `Controllers/OfficeHub.luau` (quotas et activité), `Features/OfficeLife.luau` (clients). Voir [[ADR-0008 - Journée de bureau]], [[Système de tâches]], [[FEAT-0012 - Énergie]].
