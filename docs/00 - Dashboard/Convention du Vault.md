---
type: guide
---

# Convention du Vault

Une tâche, un bug, une fonctionnalité ou une décision possède sa fiche canonique. Les index utilisent Dataview et les notes liées utilisent des wikilinks. Décision : [[ADR-0001 - Source documentaire du projet]].

| Fiche | Préfixe | Dossier | Propriétés |
| --- | --- | --- | --- |
| Tâche | TASK- | 02 - Project Management/Tâches | `type: tache`, `id`, `statut`, `priorite`, `systeme` (wikilink facultatif) |
| Bug | BUG- | 04 - Bugs/Signalements | `type: bug`, `id`, `statut`, `severite` |
| Fonctionnalité | FEAT- | 01 - Game Design/Fiches | `type: fonctionnalite`, `id`, `statut` |
| Décision | ADR- | 03 - Technical/ADR | `type: decision`, `id`, `statut` |

Prendre le prochain numéro à quatre chiffres disponible en recherchant les IDs existants et garder l’ID lors d’un déplacement. Nommer la fiche avec son identifiant suivi du titre. Copier le modèle depuis [[Modèles]], puis renseigner les champs avant de suivre la fiche.

- Tâches — `a_faire`, `en_cours`, `bloque`, `termine`, `annule`. Priorités `haute`, `normale`, `basse`.
- Bugs — `ouvert`, `en_cours`, `a_verifier`, `ferme`. Sévérités `critique`, `majeure`, `mineure`, `a_qualifier`.
- Fonctionnalités — `proposee`, `validee`, `en_cours`, `livree`, `abandonnee`. Associer une preuve avant de déclarer une livraison.
- Systèmes — `observe`, `a_confirmer`, `en_conception`, `en_cours`, `valide`. Un élément observé peut rester incomplet.
- Décisions — `proposee`, `acceptee`, `remplacee`.

Garder les brouillons personnels dans `Notes personnelles/` à la racine du Vault si l’on souhaite les exclure du suivi et de Git. Laisser les notes personnelles existantes à leur emplacement et obtenir l’accord du propriétaire avant de les déplacer.
