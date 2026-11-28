---
type: decision
id: "ADR-0002"
statut: "remplacee"
---

# ADR-0002 - Refonte visuelle de la map active

Décision : la refonte est appliquée directement à `Workspace.Office`, sans en reconstruire la géométrie. Les ajouts vont dans le Model `Workspace.Office.Redesign`, et les dalles `Base_*` ainsi que les repères de station sont conservés.

Raison : Clean the Floor détecte les sols en prenant les premières BaseParts des dossiers directs de `Workspace.Office`, et Departments s'appuie sur les `StationId`. Un Model placé sous `Office` n'est pas parcouru par cette détection. Les tapis et allées décoratifs ne bloquent pas les collisions, ne sont pas interrogeables et sont posés sous la hauteur des taches.

Conséquences : `default.project.json` porte les nouveaux réglages de Lighting et la Baseplate invisible, pour que Rojo ne les annule pas. Pour revenir en arrière, utiliser `ServerStorage.MapBackup_2026-11-26`. Voir [[Direction artistique - Bureau]] et [[Architecture technique]].

Point d'attention Rojo : le placement de la Baseplate se déclare avec `CFrame` dans `default.project.json`. Une propriété `Position` est ignorée lors de la synchronisation.

Remplacée par [[ADR-0004 - Reconstruction de la map (plan de référence)]] le 26 novembre 2026.
