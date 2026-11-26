---
type: systeme
etat: "a_confirmer"
---

# Sécurité

Les remotes de jeu sont créés au démarrage. Sur `TaskAction`, le client transmet des entrées de geste pour une session ouverte par le serveur. Le serveur contrôle le joueur, l’incident, le rang, la distance, l’état du personnage et la cadence. Il borne le type, les coordonnées et la taille des lots, puis évalue la réussite à partir de l’état qu’il calcule. Chaque occurrence serveur peut donner lieu à un seul crédit de profil. Voir [[Système de tâches]] et [[ADR-0005 - Validation et crédit des tâches]].

[Roblox Creator Hub — Frontière client-serveur](https://create.roblox.com/docs/scripting/security/client-server-boundary)
