---
name: roblox-gameplay
description: "Conçoit et implémente les mécaniques, boucles de jeu, récompenses, progression et paramètres d’équilibrage quand le comportement joueur doit évoluer."
---

# roblox-gameplay

- Définis l’action du joueur, les préconditions, l’issue, la récompense et la remise à zéro. Sépare les règles calculables de la présentation, de la persistance et des horloges.
- Décris les transitions valides, y compris abandon, reconnexion et actions simultanées. Le serveur arbitre la progression et les gains. Le client peut présenter une anticipation visuelle réconciliable.
- Regroupe les paramètres d’équilibrage dans la configuration existante. Vérifie quelques profils de rythme (première session, joueur régulier, fin de progression) et mesure le temps ou le nombre d’actions attendu.
- Charge `rbx-configs-experimentation` pour modifier des paramètres à chaud ou mener un test A/B, et `rbx-instrument-analytics` pour une demande de mesure. Définis le signal de succès avant l’instrumentation.

## Références

- [Exécution client-serveur](https://create.roblox.com/docs/projects/client-server)
