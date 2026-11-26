---
type: fonctionnalite
id: "FEAT-0002"
statut: "livree"
---

# FEAT-0002 - Departments

La flèche à gauche fait coulisser le panneau. Departments ouvre le registre des sept départements (Facilities à Management). La sélection change les travaux et le classement affichés. Elle ne modifie pas le rang ou l’affectation du joueur.

Facilities liste Clean the Floor, disponible dans la version actuelle. Le filtre des travaux ne présente pas les intitulés de rang comme des tâches. Les autres départements restent vides jusqu’à livraison de leurs activités.

Le classement présente jusqu’à cinq joueurs ayant terminé des tâches. Clean the Floor crédite exactement une réussite pour la tache effacée côté serveur. En jeu publié, Facilities utilise un OrderedDataStore et un cache de lecture. Studio utilise les résultats de la session sans écrire dans les données publiées. En cas d’indisponibilité, l’interface peut afficher le dernier classement ou la session, avec son périmètre indiqué.

Sources : `src/client/Controllers/Departments.luau`, `src/server/Features/Departments.luau`, abonné à `GameEvents.TaskCompleted`. Voir [[Progression]] et [[FEAT-0001 - Clean the Floor]].
