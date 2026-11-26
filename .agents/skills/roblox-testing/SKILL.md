---
name: roblox-testing
description: "Écrit ou exécute des tests Roblox quand la demande porte sur les tests unitaires, la régression, l’intégration client-serveur ou les playtests via Studio MCP."
---

# roblox-testing

- Utilise le runner existant. Charge `rbx-unit-test` pour les tests de ModuleScripts. Isole les règles pures et remplace réseau, stockage et horloge par des doubles déterministes quand c’est approprié.
- Choisis les assertions à partir du contrat. Couvre le succès, les limites, les refus, les répétitions et l’état final. Un test de régression doit distinguer le comportement fautif de la correction.
- Pour un playtest, confirme le place et le mode. Utilise `start_stop_play` dans la session autorisée, puis `get_studio_state` et `get_console_output`. Vérifie état serveur et rendu client. Utilise Server & Clients dans Studio lorsqu’il faut observer plusieurs joueurs.
- Laisse intacte une session ouverte par l’utilisateur et arrête celle que tu as lancée à l’issue du test. Rapporte les scénarios passés, échoués ou non exécutés.

## Références

- [Modes de test de Studio](https://create.roblox.com/docs/studio/testing-modes)
- [MCP Studio](https://create.roblox.com/docs/studio/mcp)
