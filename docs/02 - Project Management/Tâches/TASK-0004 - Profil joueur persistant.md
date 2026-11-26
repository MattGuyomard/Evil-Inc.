---
type: tache
id: "TASK-0004"
statut: "termine"
priorite: "haute"
systeme: "[[DataStore]]"
---

# TASK-0004 - Profil joueur persistant

Phase 0 de la [[Roadmap]].

## Résultat attendu

Un profil par joueur, chargé à l'arrivée et sauvegardé au départ, avec un schéma versionné : argent, XP, rang, statistiques.

## Critères de validation

Sessions verrouillées, migration de schéma testée, aucun test sur les données publiées, sauvegarde à la fermeture du serveur.

## Preuves et tests

Profil ProfileStore chargé dans Studio (store `PlayerData_Studio`), persistance vérifiée après relance (monnaie, rang, statistiques), département verrouillé refusé. Voir [[DataStore]].
