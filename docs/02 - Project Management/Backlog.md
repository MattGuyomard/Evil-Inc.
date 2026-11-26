---
type: index
---

# Backlog

```dataview
TABLE WITHOUT ID file.link AS "Tâche", id AS "ID", statut AS "État", priorite AS "Priorité", systeme AS "Système"
FROM "02 - Project Management/Tâches"
WHERE type = "tache" AND id
SORT id ASC
```

Créer une fiche avec le [[Modèle tâche]].
