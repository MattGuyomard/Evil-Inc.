---
name: roblox-building
description: "Construit ou optimise les maps, salles, modèles 3D, collisions, terrain et éclairage dans Studio lorsqu’une intervention sur l’environnement est demandée."
---

# roblox-building

- Inspecte l’Explorer et le parcours existant. Pour les espaces du bureau, pars de `Workspace.Office` après confirmation dans le place cible. Vérifie l’échelle depuis la caméra joueur, les accès et les spawns.
- Construis une première version jouable, puis valide les volumes, collisions utiles, visibilité et lisibilité avant les détails. Garde les modèles logiquement groupés et les éléments statiques ancrés.
- Vérifie le terrain, l’éclairage et les coûts de collision, d’ombres et de géométrie sur une qualité graphique représentative. Parcours les salles avec streaming si celui-ci est activé.
- Charge `rbx-import-asset` pour un import externe et `rbx-scene-analysis` pour un audit scène. Après un import autorisé, vérifie les permissions, les scripts et dépendances embarqués, l’échelle, les matériaux et le pivot.

## Références

- [Terrain](https://create.roblox.com/docs/reference/engine/classes/Terrain)
- [Lighting](https://create.roblox.com/docs/reference/engine/classes/Lighting)
- [Streaming](https://create.roblox.com/docs/workspace/streaming)
