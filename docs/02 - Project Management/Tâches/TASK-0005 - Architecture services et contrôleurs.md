---
type: tache
id: "TASK-0005"
statut: "termine"
priorite: "haute"
systeme: "[[Architecture technique]]"
---

# TASK-0005 - Architecture services et contrôleurs

Phase 0 de la [[Roadmap]].

## Résultat attendu

Services serveur, contrôleurs client, configuration partagée et remotes déclarés au même endroit.

## Critères de validation

Scripts existants migrés sans changement de comportement, mode strict, Rojo comme source canonique du code.

## Preuves et tests

Scripts migrés en modules (Services, Features, Controllers), remotes centralisés ; Clean the Floor, Departments, titres et ambiance fonctionnent en playtest. Voir [[ADR-0003 - Fondations techniques]].
