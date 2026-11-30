---
type: fonctionnalite
id: "FEAT-0016"
statut: "en_cours"
---

# FEAT-0016 - Accueil des nouveaux employés

Proposé le 30 novembre 2026, codé hors Studio, non testé. Source : `src/client/Controllers/Onboarding.luau`. Voir [[ADR-0012 - Système d'interface commun]].

## Parcours

1. **Bienvenue.** Au premier passage, sans aucun travail réalisé, un écran présente le rôle (« Day one at the world's most respectable villain company »), les travaux, les gains, les promotions et l'énergie. Deux choix : « Start my first shift » ou « Skip tutorial ».
2. **Orientation.** Une liste à gauche sur ordinateur, à droite en tactile, compte trois étapes :
   - « Finish your first job » ;
   - « Finish 3 jobs » ;
   - « Reach Rank 2 ».

   « Find me a job » trace le chemin vers une affectation du rang du joueur, par le même service que Quota → Track. « Skip » termine l'accueil.
3. **HUD dévoilé progressivement**, chaque fois avec une astuce dans le fil de notifications :

| Travaux réalisés | Élément dévoilé | Astuce |
| --- | --- | --- |
| 0 | carrière, heure, barre du haut | « First job » |
| 1 | portefeuille et énergie | « Payday! » (EvilBucks, énergie, chaise, café) |
| 2 | Quota / Staff | « Quota & Staff » (Track) |
| 3 | volet latéral ou grille Menu | « Your menus » (Missions, Profile, Departments) |

4. **Fin.** À trois travaux et au rang 2, l'astuce « Orientation complete! » s'affiche après la carte de récompense et l'écran de promotion.

## Règles

- Le joueur est concerné s'il n'a pas terminé l'accueil, a fait moins de trois travaux et n'a pas dépassé le rang 2. Un employé expérimenté est marqué comme ayant terminé, sans rien voir.
- `Settings.TutorialDone` est enregistré dans le profil par `SaveSettings`. Le bouton Reset des paramètres ne le remet pas à faux.
- Les attributs locaux `TutorialHideWallet`, `TutorialHideHub` et `TutorialHideMenus` masquent les éléments. Ils sont levés à la fin, au passage du tutoriel, si le profil ne se charge pas, ou en cas d'erreur, pour ne jamais laisser le HUD masqué.

## À vérifier

- Premier lancement avec un profil vierge (`UseMockProfiles`) sur PC et sur mobile.
- Lisibilité de la liste face au volet latéral et au guidage.
- Rejoindre une seconde fois après avoir passé l'accueil.
- Navigation à la manette dans l'écran de bienvenue.
