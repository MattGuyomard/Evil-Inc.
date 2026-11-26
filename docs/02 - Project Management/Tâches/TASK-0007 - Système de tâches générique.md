---
type: tache
id: "TASK-0007"
statut: "en_cours"
priorite: "haute"
systeme: null
---

# TASK-0007 - Système de tâches générique

Phase 1 de la [[Roadmap]].

## Résultat attendu

Définitions de tâches en données (département, corps, rang minimum, récompense, aléatoire ou déclenchée, tâches déclenchées), 4 gestes réutilisables, validation serveur.

## Critères de validation

Clean the Floor migré, une tâche aléatoire et une chaîne fonctionnent en multijoueur.

## Preuves et tests

Catalogue, service Tasks, 4 gestes, Clean the Floor migré, tâche aléatoire (portrait) et chaîne (panne de courant) validées en solo dans Studio. Validation renforcée pour la chaudière et les quatre tâches Custodial, crédit unique des occurrences et transaction du profil vérifiés localement avec Lune. Build Rojo réussi. En attente du test avec deux clients sur le même incident, des gestes souris/tactile en jeu et de la vérification des chaînes sur cette révision. Voir [[Système de tâches]] et [[Devlog]].

[[FEAT-0004 - Tableau et terrarium]] réutilise la couverture de surface et introduit une station de choix avec retour visuel. [[FEAT-0005 - Premières tâches Supplies]] introduit le portage. Les quatre tâches ont crédité le profil en solo dans Studio.

La refonte de [[FEAT-0001 - Clean the Floor]] et de [[FEAT-0006 - Entretien Custodial]] valide les quatre nouveaux parcours en solo et les règles via Lune. La concurrence à deux joueurs et la validation tactile restent ouvertes.
