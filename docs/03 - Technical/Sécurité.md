---
type: systeme
etat: "a_confirmer"
---

# Sécurité

Les remotes de jeu sont créés au démarrage. Sur `TaskAction`, le client transmet des entrées de geste pour une session ouverte par le serveur. Le serveur contrôle le joueur, l’incident, le rang, la distance, l’état du personnage et la cadence. Il borne le type, les coordonnées et la taille des lots, puis évalue la réussite à partir de l’état qu’il calcule. Chaque occurrence serveur peut donner lieu à un seul crédit de profil. Voir [[Système de tâches]] et [[ADR-0005 - Validation et crédit des tâches]].

[Roblox Creator Hub — Frontière client-serveur](https://create.roblox.com/docs/scripting/security/client-server-boundary)

## Réunion du matin (27 novembre 2026)

`MeetingJoin` est accepté seulement de 7:00 à 7:30, une fois par joueur et par jour ; la prime de 25 E$ et la téléportation sont décidées par le serveur. `MeetingVote` n'accepte qu'un horaire connu, d'un participant, pendant le vote (7:15 à 7:30), au plus un toutes les 0,1 s ; le vote retenu est renvoyé au joueur (attribut `MeetingVote`). `MeetingJoin` est limité à une requête toutes les 0,3 s. Voir [[ADR-0008 - Journée de bureau]].
