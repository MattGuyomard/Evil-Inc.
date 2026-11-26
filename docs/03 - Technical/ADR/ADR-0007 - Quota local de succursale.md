---
type: decision
id: "ADR-0007"
statut: "remplacee"
---

# ADR-0007 - Quota local de succursale

Le prototype de quota local a été retiré avec le panneau et la prime le 26 novembre 2026. Voir [[FEAT-0007 - Dossier de succursale]].

Un quota commun donne une conséquence collective aux tâches existantes dès le rang 1. La succursale correspond à la session serveur. Un joueur qui rejoint le serveur retrouve le dossier en cours, et un redémarrage ouvre un nouveau dossier. Cette première boucle fonctionne avec un seul salarié.

`BranchShift` garde le numéro de dossier, la progression et les primes restantes en mémoire. Dans `Tasks.complete`, le serveur calcule la prime applicable et l’intègre à la mutation qui crédite déjà monnaie, XP et statistiques. Une fois la mutation acceptée, il avance le dossier avant d’émettre les notifications de réussite. Le HUD lit un attribut répliqué à l’arrivée et à chaque changement. Le tableau est construit sur `ReceptionDesk.TransactionTop` dans la carte V3.

Les paramètres figurent dans `GameConfig.BranchShift`. Sur un cycle minimal de six travaux, trois primes ajoutent au total 3 E$. Une caisse commune persistante nécessiterait d’abord une identité de société et des règles pour les départs, la dépense et les conflits interserveurs. Voir [[ADR-0005 - Validation et crédit des tâches]], [[FEAT-0007 - Dossier de succursale]] et [[DataStore]].
