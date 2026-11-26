---
type: systeme
etat: "en_conception"
---

# Économie

Monnaie : **EvilBucks (E$)**, champ `EvilBucks` du profil, entier positif arbitré par le serveur (voir [[DataStore]]). Sources, dépenses et équilibrage : [[TASK-0009 - Monnaie et gains par tâche]] et [[TASK-0012 - Équilibrage économique]].

Sources actuelles : récompense de chaque tâche (`reward` dans le catalogue, 2 à 7 E$), créditée par `Economy.add` côté serveur. Aucune dépense pour l'instant ; `Economy.spend` est prêt pour la boutique. Voir [[Système de tâches]].
