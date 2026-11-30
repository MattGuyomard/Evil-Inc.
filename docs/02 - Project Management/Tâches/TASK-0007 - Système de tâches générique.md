---
type: tache
id: "TASK-0007"
statut: "en_cours"
priorite: "haute"
systeme: "[[Système de tâches]]"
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

Le 26 novembre, deux clients Studio ont présenté la même occurrence au service de crédit lors de l’essai du [[FEAT-0007 - Dossier de succursale]]. Un seul profil a été crédité pour cette occurrence. Restent à jouer à deux le geste sur un même objet physique, le remplacement d’un porteur et la chaîne du réacteur.

Le relais sur le stock physique Evil Cola a ensuite été validé avec deux clients, départ du premier porteur et livraison par le second. Voir [[FEAT-0005 - Premières tâches Supplies]]. La concurrence dans un mini-jeu en focus et la chaîne du réacteur restent ouvertes.

Le 30 novembre 2026, une session hors Studio a ajouté la mesure de performance commune aux 97 tâches : chrono serveur, erreurs, note, série, record, bilan `TaskResult` et carte de récompense. Les quatre mini-jeux de bureau ont été refaits. Rien n’a été exécuté : ni Studio ni outil Luau n’étaient disponibles. À vérifier en Play solo :
- une tâche 3D, une tâche en panneau, un dossier de bureau et un trajet de livraison, chacun crédité avec sa carte ;
- la migration v5 d’un profil existant ;
- l’absence d’erreur de type avec `lune run check`.

Voir [[ADR-0011 - Performance des tâches et série de travail]] et [[Devlog]].
