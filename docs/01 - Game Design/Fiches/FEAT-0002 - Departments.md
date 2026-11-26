---
type: fonctionnalite
id: "FEAT-0002"
statut: "livree"
---

# FEAT-0002 - Departments

La flèche à gauche déroule l’accès au registre des sept départements (Facilities à Management). Le registre reprend le cadre bois, le CRT, les onglets, le laiton et le voile du menu Settings. Cliquer sur le voile ferme le registre comme la croix. En portrait, les onglets défilent horizontalement et les deux panneaux sont empilés.

Changer d’onglet affiche les tâches de ce département et leurs rangs, d’après le catalogue partagé. Pour un département débloqué, « Open to you » accompagne « Claim Department ». À rang insuffisant, « Rank N required » accompagne « Closed ». Le département en cours affiche « Current department » et « Claimed ». Seule la demande « Claim Department » peut changer l’affectation, après validation du profil côté serveur.

Le classement Facilities présente jusqu’à cinq joueurs, leurs avatars et une ligne « You ». En jeu publié, le classement utilise l’OrderedDataStore existant et son cache. En cas d’indisponibilité, l’interface indique si elle affiche le cache ou la session. « You » reprend le score du classement lorsque le joueur y figure, ou le compteur personnel du profil hors classement. En mode session, dont Studio pour Facilities, la ligne compte uniquement les tâches de la session. Les autres départements affichent le compteur personnel de leur profil, avec un message indiquant que leur classement est indisponible.

Le registre est construit par `src/client/UI/DepartmentsView.luau`, piloté par `src/client/Controllers/Departments.luau` et alimenté par `src/server/Features/Departments.luau`, abonné à `GameEvents.TaskCompleted`. Voir [[Interface et paramètres]], [[Progression]] et [[FEAT-0001 - Clean the Floor]].
