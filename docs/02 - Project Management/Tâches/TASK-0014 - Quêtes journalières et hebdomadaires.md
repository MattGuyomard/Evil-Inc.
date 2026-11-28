---
type: tache
id: "TASK-0014"
statut: "termine"
priorite: "normale"
systeme: null
---

# TASK-0014 - Quêtes journalières et hebdomadaires

Phase 5 de la [[Roadmap]].

## Résultat attendu

Rotation déterministe des missions quotidiennes et hebdomadaires, alimentée par le crédit des tâches.

## Critères de validation

Réinitialisation UTC fiable, progression sauvegardée, récompense unique.

## Preuves et tests

[[FEAT-0009 - Registre des missions]] relie les objectifs au HUD et au crédit serveur. Deux versements uniques vérifiés sur profil Studio en mémoire. Le test des règles couvre minuit UTC, le lundi et les deux types de missions. Voir [[Devlog]].

Le registre Daily et Staff → Missions affichent les mêmes trois objectifs depuis la même progression. La première mission et l’hebdomadaire gardent leurs règles. La compatibilité avec une journée déjà entamée et le versement unique des nouveaux objectifs ont été contrôlés avec Lune.

Le registre affiche désormais les échéances, jauges et états de versement. L’essai du 27 novembre a ouvert le guidage jaune depuis Track et vérifié la lecture de la progression répliquée. Voir [[Devlog]].
