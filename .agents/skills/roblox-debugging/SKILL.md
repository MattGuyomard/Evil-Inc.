---
name: roblox-debugging
description: "Diagnostique et corrige un bug Roblox observable à partir d’une erreur, d’une trace, d’un écart de réplication ou d’une reproduction fonctionnelle dans Studio."
---

# roblox-debugging

- Note l’attendu, le symptôme, les actions minimales et le contexte client ou serveur. Dans Studio, identifie la session et le DataModel, puis utilise `get_console_output` et lis le script autour de la première erreur pertinente.
- Active `rbx-debug` pour les points d’arrêt et l’inspection des threads. Quand une condition réseau explique le symptôme, utilise `rbx-network-simulator` si disponible.
- Isole une hypothèse à la fois. Instrumente précisément la transition fautive, distingue une erreur primaire des conséquences et retire l’instrumentation temporaire.
- Corrige dans la source canonique puis rejoue le scénario et un chemin voisin. Indique le contexte, les résultats et les vérifications restées manuelles.

## Références

- [Modes de test de Studio](https://create.roblox.com/docs/studio/testing-modes)
- [MCP Studio](https://create.roblox.com/docs/studio/mcp)
