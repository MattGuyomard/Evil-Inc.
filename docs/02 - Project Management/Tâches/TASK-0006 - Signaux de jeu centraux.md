---
type: tache
id: "TASK-0006"
statut: "termine"
priorite: "haute"
systeme: "[[Architecture technique]]"
---

# TASK-0006 - Signaux de jeu centraux

Phase 0 de la [[Roadmap]].

## Résultat attendu

Bus d'événements serveur : tâche terminée, argent gagné, XP gagnée, promotion.

## Critères de validation

Les systèmes futurs s'abonnent sans modifier l'émetteur ; payloads typés.

## Preuves et tests

`GameEvents` (TaskCompleted, CurrencyChanged, XPChanged, RankChanged, DepartmentChanged) ; Clean the Floor émet TaskCompleted, Stats et le classement s'y abonnent. Vérifié en Studio.
