---
type: fonctionnalite
id: "FEAT-0003"
statut: "livree"
---

# FEAT-0003 - Incidents Facilities

Source : `src/server/Features/FacilitiesIncidents.luau`. Système : [[Système de tâches]].

## Portrait du fondateur (aléatoire)

Toutes les 45 à 120 secondes, le portrait de Dr. Malvora (galerie de l'accueil) se met de travers de 7 à 18°. Maintenance, rang 3 : prompt E, interface de rotation, tolérance 1,5°. Le premier qui valide est récompensé et ferme l'interface des autres.

## Panne de courant (aléatoire, rare) → chaîne

Toutes les 5 à 10 minutes : l'étage s'éteint (lumières, néons, ambiance rouge) et l'horloge se dérègle. Technique, rang 5 : au tableau de disjoncteurs de Facilities, actionner les 4 leviers dans l'ordre indiqué par la lampe ambre ; une erreur relance une nouvelle séquence. Le dernier levier rétablit le courant. Le joueur qui le baisse déclenche la chaîne ; les autres contributeurs sont récompensés sans redéclencher.

Conséquences déclenchées :
- **Remettre l'horloge à l'heure** (Maintenance, rang 3) : geste de rotation sur l'horloge du mur sud, tolérance 4°.
- **Relancer la machine à espresso** (Maintenance, rang 3) : appui long de 2,5 s sur la machine de la salle de pause.

Une nouvelle panne n'arrive pas tant que la chaîne précédente n'est pas résolue.

## Décor

Objets repérés par tags (map reconstruite, [[ADR-0004 - Reconstruction de la map (plan de référence)]]) : armoire du réacteur `ReactorCabinet` (Maintenance), machine à espresso `EspressoBoiler` (Break Room), six horloges `OfficeClock`, quatre cadres `CrookedFrame` (Reports, Approvals, Hiring, Records). La fonctionnalité avertit dans la console si un élément manque.

Preuves : playtests Studio du 26 novembre 2026 décrits dans [[Système de tâches]].
