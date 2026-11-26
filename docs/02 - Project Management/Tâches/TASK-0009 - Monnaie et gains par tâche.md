---
type: tache
id: "TASK-0009"
statut: "termine"
priorite: "haute"
systeme: "[[Économie]]"
---

# TASK-0009 - Monnaie et gains par tâche

Phase 1 de la [[Roadmap]].

## Résultat attendu

Monnaie Evil Inc. gagnée en terminant des tâches, entièrement arbitrée par le serveur.

## Critères de validation

Aucun gain sans tâche validée côté serveur, solde sauvegardé.

## Preuves et tests

Les gains de tâche passent par une seule mise à jour de profil dans `Tasks.complete` avec l’XP et les statistiques. Les notifications suivent cette mise à jour. Les essais avec profil simulé couvrent le doublon et l’indisponibilité du profil. Voir [[Économie]], [[DataStore]] et [[Devlog]].
