---
name: roblox-ui
description: "Conçoit et implémente les HUD, menus et interfaces Roblox lorsque la mise en page, le tactile, le clavier-souris, la manette ou les transitions sont en jeu."
---

# roblox-ui

- Inspecte la hiérarchie de l’interface et les conventions existantes. Prévois les états de chargement, d’action indisponible, d’erreur et de succès en fonction de l’état réel.
- Utilise des layouts et contraintes pour les groupes. Vérifie `ScreenGui.ScreenInsets`, les textes longs, les petits écrans, les proportions et les cibles tactiles.
- Utilise `GuiButton.Activated` pour les actions communes. Vérifie le focus visible, la navigation manette, l’ouverture et la fermeture des modales et la restauration du focus.
- Garde la navigation utilisable pendant les transitions. Annule ou remplace les tweens concurrents et rends les confirmations métier à partir de l’état serveur. Utilise `rbx-device-simulator-lua` pour les contrôles de format et d’orientation.

## Références

- [GuiButton.Activated](https://create.roblox.com/docs/reference/engine/classes/GuiButton#Activated)
- [ScreenGui.ScreenInsets](https://create.roblox.com/docs/reference/engine/classes/ScreenGui#ScreenInsets)
- [TweenService](https://create.roblox.com/docs/reference/engine/classes/TweenService)
