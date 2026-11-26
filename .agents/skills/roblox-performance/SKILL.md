---
name: roblox-performance
description: "Mesure et corrige les problèmes Roblox de temps de trame, CPU, GPU, mémoire, réseau ou streaming quand un profil ou un scénario observable permet la comparaison."
---

# roblox-performance

- Fixe un scénario reproductible et des conditions comparables (appareil, qualité, nombre de joueurs, trajet, durée). Mesure temps de trame et pics, mémoire et trafic avant/après selon le symptôme. Distingue client et serveur.
- Utilise `rbx-perf-profiling` pour le MicroProfiler, `rbx-scene-analysis` pour la composition et les allocations de scène, et `rbx-network-simulator` pour varier le réseau.
- Optimise le coût confirmé. Réduis les calculs par trame, les allocations répétées, les requêtes ou diffusions trop fréquentes, ou la géométrie et les effets selon le profil.
- Avec le streaming, teste l’arrivée, la disparition et la réapparition des objets. Inspecte la mémoire après plusieurs cycles et compare aussi sur un appareil représentatif.

## Références

- [MicroProfiler](https://create.roblox.com/docs/performance-optimization/microprofiler)
- [Streaming](https://create.roblox.com/docs/workspace/streaming)
