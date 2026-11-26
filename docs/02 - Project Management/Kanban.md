---
type: index
---

# Kanban

Modifier le statut dans la fiche source. Les colonnes se recalculent avec Dataview.

```dataview
TABLE WITHOUT ID
map(filter(rows, (r) => r.statut = "a_faire"), (r) => r.file.link) AS "À faire",
map(filter(rows, (r) => r.statut = "en_cours"), (r) => r.file.link) AS "En cours",
map(filter(rows, (r) => r.statut = "bloque"), (r) => r.file.link) AS "Bloquées",
map(filter(rows, (r) => r.statut = "termine"), (r) => r.file.link) AS "Terminées"
FROM "02 - Project Management/Tâches"
WHERE type = "tache" AND id AND statut != "annule"
GROUP BY true
```
