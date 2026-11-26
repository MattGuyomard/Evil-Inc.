---
type: tache
id: "TASK-0002"
statut: "termine"
priorite: "haute"
systeme: "[[Intégration Rojo]]"
---

# Tâches/TASK-0002 - Vérifier le premier diff Rojo

Étape proposée. Sur une copie du place, vérifier les changements proposés par Rojo et la préservation de `Workspace.Office` avant toute synchronisation du place principal. Voir [[Architecture technique]].

## Validation du 26 novembre 2026

Premier commit local : `0305bb7`. Archive locale datée dérivée de l’export Studio fourni : `Backup/Evil Inc V3 - 2026-11-26.rbxl`. Copie de test distincte : `Backup/Evil Inc V3 - test Rojo.rbxl`.

Connexion du plugin Studio Rojo 7.7.1 à un serveur local dédié sur 34879, uniquement depuis la copie de test. Avant/après : 9 668 descendants d’Office et même empreinte des chemins, classes et propriétés géométriques contrôlées ; 12 tags de Workspace et 262 associations tag–objet identiques ; Baseplate à (0, -10, 0), 512 × 20 × 512, ancrée et invisible. Après sync, 49 sources Luau identiques au dépôt après normalisation des fins de ligne. Copie resynchronisée sauvegardée localement. Aucun playtest ni push.
