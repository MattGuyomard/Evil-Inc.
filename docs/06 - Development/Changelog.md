---
type: historique
---

# Changelog

## Non publié — Entretien Custodial (2026-11-26)

- Refonte du sol avec empreinte du balai, café séché, rinçage et seuil de 95 %. Voir [[FEAT-0001 - Clean the Floor]].
- Corbeilles avec trajet de collecte et pose du sac neuf, arrosage à sept zones et vitre à trois outils. Voir [[FEAT-0006 - Entretien Custodial]].

## Non publié — Tâches de bureau (2026-11-26)

- Ajout de l’effacement du plan et du doseur du terrarium pour Facilities. Voir [[FEAT-0004 - Tableau et terrarium]].
- Ajout du tri des capsules et du transport de caisses Evil Cola pour Supplies. Voir [[FEAT-0005 - Premières tâches Supplies]].

## Non publié — Validation des tâches (2026-11-26)

- La chaudière et les quatre tâches Custodial calculent leur réussite côté serveur à partir des gestes. Chaque occurrence réussie crédite en une opération les EvilBucks, l’XP et les statistiques du profil. Le classement Facilities reçoit la réussite confirmée. Voir [[Système de tâches]].

## Non publié — 2026-11-25

- Mise en place du Vault de projet, des vues Dataview et des procédures Codex.
- Inventaire initial du dépôt et du place. Voir [[Devlog]] pour les contrôles et [[Contexte du projet]] pour la version de jeu.

- Documentation de la vision d’Evil Inc. et ajout de l’[[Audit initial de la carte]].

- Premier secteur du bureau construit en mode Edit : arrivée, accueil, huit postes, façades vitrées et station d’impression décorative. Voir [[Premier secteur du bureau]].

- Open space réaménagé en deux îlots, plafond et éclairage intégrés, impression et salle de réunion meublées. Voir [[Premier secteur du bureau]].


- Carte terminée pour le prototype des métiers : sept salles équipées et dix-huit repères de station. Voir [[Premier secteur du bureau]].

- Ajout du premier métier jouable : balai dans Printing et taches de café aléatoires avec un plafond de cinq. Voir [[FEAT-0001 - Clean the Floor]].

- Clean the Floor passe au frottement à la souris ou au doigt. Voir [[FEAT-0001 - Clean the Floor]].

- E ouvre désormais une vue rapprochée en plongée avant le frottement de la tache. Voir [[FEAT-0001 - Clean the Floor]].


- Le balai est visible pendant le frottement et l’avatar est masqué pendant le zoom. Voir [[FEAT-0001 - Clean the Floor]].


- Ajout de 71 rangs et de leurs titres au-dessus des avatars. Voir [[Progression]].


- Titres de rang plus discrets et redimensionnés par la perspective. Voir [[Progression]].


- Titres de rang sur deux lignes : couleur individuelle du grade et couleur du département. Voir [[Progression]].


- Ajout du menu coulissant et de Departments, des travaux disponibles et du classement par tâches terminées. Voir [[FEAT-0002 - Departments]].


- Prototype de direction artistique sur copie : accueil, poste pneumatique et aile ouest. Voir [[Direction artistique - Bureau]].

- Refonte visuelle de la map active : palette rétro-industrielle chaude, éclairage de crépuscule, baie panoramique sur une ville et son Evil Spire, globe central, salles thématiques et animations d'ambiance. Voir [[Direction artistique - Bureau]] et [[ADR-0002 - Refonte visuelle de la map active]].

- Fondations : profil joueur persistant (ProfileStore), architecture services et contrôleurs, signaux de jeu, échelle de 70 rangs sur 7 départements, monnaie EvilBucks. Voir [[ADR-0003 - Fondations techniques]].

- Phase 1 : système de tâches, XP et promotions, EvilBucks par tâche, incidents Facilities (portrait, panne de courant et sa chaîne), fenêtre de promotion et choix du département. Voir [[Système de tâches]] et [[FEAT-0003 - Incidents Facilities]].

- Menu Paramètres au style Evil Inc. (audio, interface, gameplay, commandes), bouton Paramètres dans la barre du haut, musique d'ambiance, Dev Tool (sons, lancement de tâches, joueurs). Voir [[Interface et paramètres]].
- Barre de progression des tâches déplacée en bas au centre (nouveau style) ; bouton Paramètres aligné sur les boutons natifs de la barre du haut.
- Clean the Floor utilise la même barre de tâche que les autres tâches (progression du nettoyage affichée).
- Map reconstruite d'après le plan de référence : accueil avec banque face à l'entrée, open space à îlots en croix, lounge, Facilities, Creature Care, Branch Management, Meeting, Laboratoire, Break Room, People Office, Printing, Supplies, ville tout autour. Voir [[ADR-0004 - Reconstruction de la map (plan de référence)]].
- Empty the Trash en panneaux 2D façon Among Us (corbeille, installation du sac) et chemin en pointillés entre les étapes. Voir [[Système de tâches]].
- Toutes les tâches existantes passent en panneaux 2D façon Among Us ; chemins guidés pour le balai, l'arrosoir et la caisse Evil Cola.
- Nouvelle tâche Facilities rang 6 : Clean Suspicious Residue (résidu vert qui bulle, 34 XP, 5 E$). Voir [[Système de tâches]].
- Tous les textes du jeu passent en anglais (interfaces, prompts, notifications, panneaux de tâches, outils, panneaux de la map, messages console). Voir [[ADR-0006 - Textes du jeu en anglais]].
- Fiche « Tâche en cours » en haut à droite pendant un chemin guidé (tâche, consigne, croix pour abandonner l'étape) ; les bulles des autres tâches sont masquées pendant le guidage. Voir [[Système de tâches]].
