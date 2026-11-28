---
type: fonctionnalite
id: "FEAT-0003"
statut: "livree"
---

# FEAT-0003 - Incidents Facilities

Source : `src/server/Features/FacilitiesIncidents.luau`. Système : [[Système de tâches]].

## Portrait du fondateur (aléatoire)

Toutes les 40 à 100 secondes, le portrait de Dr. Malvora (galerie de l'accueil) se met de travers de 7 à 18°. Maintenance, rang 3 (Straighten a Crooked Frame) : la caméra fait face au vrai cadre et le joueur le redresse avec le niveau à bulle, tolérance 1,5°. Le premier qui valide est récompensé et ferme l'interface des autres.

## Panne de courant (aléatoire, rare) → chaîne

Toutes les 15 à 25 minutes (en attendant le système d'événements) : l'étage s'éteint (lumières, néons, ambiance rouge) et l'horloge se dérègle. Technique, rang 5 (Restore Power) : à l'armoire du réacteur, relier les fils de couleur à leurs bornes dans le panneau, puis actionner le levier. Le levier rétablit le courant. Le joueur qui l'actionne déclenche la chaîne ; les autres contributeurs sont récompensés sans redéclencher.

Conséquences déclenchées :
- **Set the Wall Clocks** (Maintenance, rang 3) : sur la vraie horloge, attraper l'aiguille la plus proche et la régler sur l'heure du bureau, tolérance 4°.
- **Reboot the Espresso Machine** (Maintenance, rang 3) : panneau du manomètre et de la vanne sur la machine de la salle de pause ; tenir la pression dans la zone cible.

Une nouvelle panne n'arrive pas tant que la chaîne précédente n'est pas résolue.

## Décor

Objets repérés par tags (map reconstruite, [[ADR-0004 - Reconstruction de la map (plan de référence)]]) : armoire du réacteur `ReactorCabinet` (Maintenance), machine à espresso `EspressoBoiler` (Break Room), six horloges `OfficeClock`, quatre cadres `CrookedFrame` (Reports, Approvals, Hiring, Records). La fonctionnalité avertit dans la console si un élément manque.

Preuves : playtests Studio du 26 novembre 2026 décrits dans [[Système de tâches]].
