---
type: decision
id: "ADR-0010"
statut: "acceptee"
---

# ADR-0010 - Outillage Luau et bibliothèques

## Contexte

Codex et Claude Code travaillent sur le même dépôt. Il faut un lint, un format et un typage communs, et préparer Fusion, ProfileStore et Blink sans refonte du jeu. Voir [[Outillage Luau]].

## Options examinées

- Outils globaux ou plugins propres à chaque agent : rejeté (duplication, versions non verrouillées).
- Outils épinglés dans `rokit.toml`, configurations à la racine, scripts Lune communs : retenu.

## Choix et conséquences

- Luau LSP, Selene, StyLua et Blink épinglés dans `rokit.toml` ; Rojo reste dans `aftman.toml`.
- `lune run check` se limite par défaut aux fichiers modifiés, pour ne pas imposer de reformatage massif.
- Fusion via Wally (`ReplicatedStorage.Packages`) ; ProfileStore reste serveur (`ServerPackages`).
- Blink préparé (`net/Network.blink`) sans migration des remotes de `Remotes.luau`.
- `AGENTS.md` reste la source des instructions ; les Skills existants sont complétés.

## Conditions de révision

Une migration vers Fusion ou Blink, une montée de version majeure d'un outil, ou l'ajout d'une CI.
