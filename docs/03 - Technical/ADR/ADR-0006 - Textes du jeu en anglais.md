---
type: decision
id: "ADR-0006"
statut: "acceptee"
---

# ADR-0006 - Textes du jeu en anglais

## Contexte

Le jeu mélangeait des textes français (notifications, panneaux, prompts, menus, panneaux de la map) et anglais (noms des tâches, rangs, départements).

## Décision

Tout texte visible par le joueur est écrit en anglais : interfaces, prompts, notifications, panneaux de tâches, outils, panneaux et écrans de la map, ainsi que les messages de la console. Les commentaires du code et le Vault restent en français. Les noms d'instances déjà utilisés comme clés (dossiers de zone de `Workspace.Office`) ne changent pas ; leur libellé affiché passe par une table de traduction.

## Conséquences

- Toute nouvelle chaîne affichée est rédigée directement en anglais ; la règle figure dans `AGENTS.md`.
- Les tests de détection de chaînes de cette intervention peuvent être rejoués avant une livraison.

Voir [[Système de tâches]] et [[Devlog]].
