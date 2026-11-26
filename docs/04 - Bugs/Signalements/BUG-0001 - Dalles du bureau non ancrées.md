---
type: bug
id: "BUG-0001"
statut: "ferme"
severite: "majeure"
---

# BUG-0001 - Dalles du bureau non ancrées

Dans Studio Edit, sélectionner les douze BaseParts sous `Workspace.Office` et inspecter leurs propriétés. Attendu pour un plancher fixe : `Anchored=true`. Observé : `Anchored=false`, `CanCollide=true`. Risque de déplacement sous simulation. Effet à reproduire sur une copie du place. Voir [[Audit initial de la carte]].

Correctif vérifié : les douze dalles ont `Anchored=true` et la traversée du hall à l’open space a réussi en playtest solo. Voir [[Premier secteur du bureau]].
