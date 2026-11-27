---
type: decision
id: "ADR-0009"
statut: "acceptee"
---

# ADR-0009 - Tâches sur l'objet 3D ou en panneau

Décision du 27 novembre 2026, validée par le joueur. Les tâches ne sont plus toutes en panneau 2D façon Among Us. Règle :

- **Objet 3D** (mode focus : la caméra se place face au vrai objet, on agit dessus) quand on touche une surface ou un objet visible dans le décor : frotter, essuyer, tourner, verser.
- **Panneau Among Us** (`Module.mode = "panel"`) quand on ouvre un capot, un écran ou un tableau de commande : l'intérieur d'une machine.

Classement de Facilities :

| Objet 3D | Panneau |
| --- | --- |
| Clean the Floor, Empty the Trash, Water the Plants, Clean the Tank Glass, Dust a Computer, Erase the Plan, Straighten a Crooked Frame, Set the Wall Clocks, Feed the Specimens, Clean Suspicious Residue | Reboot the Espresso Machine, Restore Power, Clear the Paper Jam, Replace Fluorescent Tubes, Fix the Security Cameras, Repair the Blast Doors, Calibrate the Backup Generator |

Pilote livré : Straighten a Crooked Frame et Erase the Plan. Les huit autres tâches « objet 3D » ont suivi le même jour : les dix tâches de la colonne sont en 3D. Feed the Specimens utilise un module à part (`feeder`) : `station_choice` reste le panneau de Sort the Pneumatic Mail (Supplies).

Base commune : `Controllers/Focus` (mode non-panneau) cadre l'objet d'après sa boîte englobante dans la bande libre de l'écran (≈ 60 % de la hauteur, entre le bandeau du haut et la carte de consigne), avec `FocusDistance` comme distance minimale, et ajoute une lampe locale (puissance selon la distance). Le décor entre la caméra et l'objet devient translucide pendant la tâche. Un mini-jeu peut resserrer le cadrage avec `ctx.reframe(cframe, fov?)`. Les objets vus en plongée (plante, ordinateur) gardent leur `FocusDistance` ; le recul automatique ne concerne que les objets muraux. Personnage figé, avatar masqué, Q ou « Quit » pour sortir. La validation serveur (`Tasks.openGesture`, `GestureRules`) ne change pas : le mini-jeu envoie les mêmes valeurs que le panneau.

Voir [[Système de tâches]] et [[FEAT-0003 - Incidents Facilities]].
