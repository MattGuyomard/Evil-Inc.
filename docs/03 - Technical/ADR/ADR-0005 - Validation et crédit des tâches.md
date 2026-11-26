---
type: decision
id: "ADR-0005"
statut: "acceptee"
---

# ADR-0005 - Validation et crédit des tâches

Le serveur possède l’état du geste et sa condition de réussite pour la chaudière et les quatre tâches Custodial. Il calcule le résultat à partir d’entrées bornées et du temps serveur. Le client pilote la caméra et les animations, affiche la progression et lance la finition après confirmation.

Une occurrence de focus conserve le même jeton serveur après annulation et réouverture de l’interface. Chaque ouverture a en plus un identifiant distinct pour isoler les anciennes entrées. Pour Clean the Floor, le serveur associe un jeton à l’instance de chaque tache. Ces incidents vivent dans le serveur qui les a créés et sont recréés au démarrage.

Le crédit applique EvilBucks, XP, rang éventuel et statistiques dans un seul rappel synchrone `PlayerData.update`. Le profil doit être actif pour accepter la réussite. `TaskCompleted` est émis après la mutation. Le classement peut être retardé si l’écriture dans son propre OrderedDataStore échoue. La durabilité du profil dépend du cycle de sauvegarde ProfileStore.

Voir [[Système de tâches]], [[DataStore]] et [[Sécurité]].
