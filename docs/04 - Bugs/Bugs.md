---
type: index
---

# Bugs

Aucun signalement confirmé importé lors de l’initialisation. Une liste vide indique que le registre ne contient aucun bug ouvert.

```dataview
TABLE WITHOUT ID file.link AS "Bug", id AS "ID", statut AS "État", severite AS "Sévérité"
FROM "04 - Bugs/Signalements"
WHERE type = "bug" AND id AND statut != "ferme"
SORT id ASC
```

Utiliser le [[Modèle bug]] pour consigner un symptôme et sa reproduction.
