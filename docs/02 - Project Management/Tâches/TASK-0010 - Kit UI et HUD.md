---
type: tache
id: "TASK-0010"
statut: "en_cours"
priorite: "normale"
systeme: null
---

# TASK-0010 - Kit UI et HUD

Phase 2 de la [[Roadmap]].

## Résultat attendu

Composants UI communs au style Evil Inc. et HUD : argent, XP, rang, notifications.

## Critères de validation

Lisible sur PC, mobile et manette ; menu Departments migré sur le kit.

## Preuves et tests

- Registre [[FEAT-0002 - Departments]] migré sur le kit de [[Interface et paramètres]]. Rendu contrôlé sur bureau et dans le simulateur iPhone 17 Pro en portrait et en paysage. La navigation à la manette physique reste à vérifier.
- Portefeuille affiché avec solde répliqué et jauge de [[FEAT-0012 - Énergie]]. Le placement du portefeuille a été contrôlé sur bureau et sur iPhone 17 Pro simulé lors de sa création. L’emplacement de trésorerie reste réservé.
- Bandeau supérieur intégré au kit. Calendrier, heure, étoiles et ouverture utilisent des valeurs de présentation. Rang et XP réagissent à la progression du joueur. Voir [[Interface et paramètres]].
