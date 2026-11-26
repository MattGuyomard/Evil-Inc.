---
name: roblox-animation
description: "Crée et diagnostique les animations de rigs, AnimationTracks, tweens et effets visuels Roblox quand la priorité, le timing, la réplication ou les transitions sont à régler."
---

# roblox-animation

- Vérifie le rig, les droits de l’asset et le contexte de réplication. Utilise un `Animator` créé côté serveur et disponible dans le monde avant `Animator:LoadAnimation`. Pour un PNJ répliqué, charge et joue la piste côté serveur.
- Réutilise les pistes sur le même Animator. Choisis priorité, fondu, vitesse et boucle en fonction des pistes concurrentes. Gère interruption et recréation du rig.
- Utilise `AnimationTrack:GetMarkerReachedSignal` pour synchroniser les effets. Le serveur tranche les conséquences métier selon sa propre logique.
- Avec `TweenService:Create`, identifie le propriétaire de chaque propriété et annule la transition remplacée. Nettoie connexions et effets à la fin du cycle de vie.

## Références

- [Animator](https://create.roblox.com/docs/reference/engine/classes/Animator)
- [AnimationTrack](https://create.roblox.com/docs/reference/engine/classes/AnimationTrack)
- [TweenService](https://create.roblox.com/docs/reference/engine/classes/TweenService)
