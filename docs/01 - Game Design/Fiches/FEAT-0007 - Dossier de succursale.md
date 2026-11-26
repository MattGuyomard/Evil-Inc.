---
type: fonctionnalite
id: "FEAT-0007"
statut: "abandonnee"
---

# FEAT-0007 - Dossier de succursale

Retiré sur demande le 26 novembre 2026. Le comptoir, le HUD et le salaire des tâches ne portent plus ce mémo ni sa prime. La description ci-dessous conserve l’historique du prototype.

Le mémo installé sur le comptoir de l’accueil demande trois interventions comprenant au moins deux types de tâches. Un nouvel employé peut nettoyer un sol, vider une corbeille ou arroser une plante. Deux salariés peuvent se répartir les interventions. Une tâche Supplies débloquée compte aussi. Les repères du département signalent les tâches accessibles au rang du joueur.

| Moment | Ce que voit et gagne le joueur |
| --- | --- |
| Dossier ouvert | Le tableau et le HUD affichent les interventions et les types déjà comptés. Après trois travaux identiques, le tableau invite à changer de tâche. |
| Quota atteint | Le salaire habituel est versé au joueur qui termine le quota. La prime s’ouvre pour les trois interventions suivantes de la succursale. |
| Prime ouverte | Chaque travail validé verse 1 E$ supplémentaire à son auteur. Le reçu indique le total, prime incluse. |
| Troisième prime versée | Le numéro du mémo augmente. Le prochain dossier repart de zéro. |

Le dossier reste ouvert sans compte à rebours. Une annulation ou un départ laisse les contributions acquises au serveur. Un nouveau serveur commence au mémo 001. Le revenu individuel utilise le profil existant. Voir [[Économie]], [[ADR-0007 - Quota local de succursale]] et [[TASK-0018 - Coopération et PNJ]].

Le 26 novembre, deux clients Studio ont vu la prime s’ouvrir puis le compteur repartir à zéro. Le test a compté six tâches, dont une occurrence disputée, pour 15 E$ répartis entre les deux profils en mémoire. Le doseur du terrarium a également payé la dernière prime lors d’un essai solo à la souris. Voir [[Devlog]].
