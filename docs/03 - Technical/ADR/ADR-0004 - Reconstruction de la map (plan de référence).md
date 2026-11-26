---
type: decision
id: "ADR-0004"
statut: "acceptee"
---

# ADR-0004 - Reconstruction de la map (plan de référence)

Décision : la map est reconstruite entièrement d'après le plan vu du dessus et la vue d'open space fournis le 26 novembre 2026. Elle remplace l'approche de [[ADR-0002 - Refonte visuelle de la map active]], qui conservait la géométrie d'origine.

Raison : le plan de référence impose une autre disposition des salles (rangée nord, colonnes ouest et est, open space central, entrée au sud). Retoucher l'ancienne géométrie aurait coûté plus cher que la reconstruire.

Conséquences :
- La géométrie est sous `Workspace.Office.Map`. Les sols de zone restent des dossiers directs de `Workspace.Office` (premier BasePart = sol), comme l'exige Clean the Floor.
- Les objets de gameplay sont repérés par tags CollectionService et non plus par chemin : `ReactorCabinet`, `EspressoBoiler`, `BroomSpot` (emplacement du râtelier), `OfficeClock`, `CrookedFrame`. Le code garde l'ancien chemin en secours.
- Les meubles sont construits en pièces Roblox. Les modèles gratuits de la Creator Store testés contenaient des scripts non déclarés et ont été écartés.
- Retour arrière : `ServerStorage.MapBackup_2026-11-26_beforeV3` (map, spawn et décor extérieur précédents).

Voir [[Direction artistique - Bureau]] et [[Architecture technique]].
