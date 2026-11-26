---
name: roblox-code-review
description: "Audite une modification, des scripts ou un système Roblox quand une revue explicite doit identifier bugs, régressions, risques de sécurité, coûts et problèmes de maintenabilité."
---

# roblox-code-review

- Délimite le diff ou les scripts visés, puis lis les appelants, les contrats, les tests et le contexte Studio utile. N’édite que si la demande inclut une correction.
- Recherche les violations d’autorité serveur, les transitions impossibles, les courses de session et d’achat, les problèmes de nettoyage et les coûts sur les chemins fréquents. Vérifie la compatibilité avec les profils et appelants existants.
- Classe chaque constat par impact. Donne le fichier et la ligne ou le chemin Studio, la condition déclenchante, la conséquence observable et la correction minimale. Distingue les constats des hypothèses à mesurer.
- Priorise les défauts exploitables par le jeu en usage normal, les corruptions d’état et les régressions. Indique l’étendue vérifiée, les tests lancés et les zones non couvertes.

## Références

- [Frontière client-serveur](https://create.roblox.com/docs/scripting/security/client-server-boundary)
- [MicroProfiler](https://create.roblox.com/docs/performance-optimization/microprofiler)
