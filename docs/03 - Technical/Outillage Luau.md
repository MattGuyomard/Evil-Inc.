---
type: systeme
etat: "valide"
---

# Outillage Luau

Chaîne commune à Codex et Claude Code. Instructions dans `AGENTS.md`, Skills dans `.agents/skills/` (détails dans `luau-tooling`). Décision : [[ADR-0010 - Outillage Luau et bibliothèques]]. Voir aussi [[Intégration Rojo]] et [[DataStore]].

| Outil | Version | Licence | Manifeste | Configuration |
| --- | --- | --- | --- | --- |
| Rojo | 7.7.1 | MPL-2.0 | `aftman.toml` | `default.project.json` |
| Wally | 0.3.2 | MPL-2.0 | `rokit.toml` | `wally.toml`, `wally.lock` |
| Lune | 0.11.1 | MPL-2.0 | `rokit.toml` | scripts `.lune/` |
| Luau LSP | 1.70.1 | MIT | `rokit.toml` | `.luaurc`, `.vscode/settings.json` |
| Selene | 0.32.0 | MPL-2.0 | `rokit.toml` | `selene.toml`, `evil_inc.yml` |
| StyLua | 2.6.0 | MPL-2.0 | `rokit.toml` | `stylua.toml`, `.styluaignore` |
| Blink | 0.18.9 | MIT | `rokit.toml` | `net/Network.blink` |

## Commandes

- `lune run setup` : `wally install`, téléchargement des définitions Roblox de Luau LSP épinglées sur 1.70.1 (`.luau-lsp/globalTypes.None.d.luau`, ignoré par Git), `sourcemap.json`.
- `lune run check` : Selene (`--allow-warnings`), `luau-lsp analyze` et `stylua --check` sur les fichiers `src/` modifiés ou nouveaux. `-- --all` étend à tout `src/`.
- `lune run fmt` : formate les fichiers passés en argument, sinon les fichiers modifiés. Les fins de ligne CRLF (`core.autocrlf`) sont conservées.
- `lune run blink -- <dossier>` : compile le contrat dans un dossier hors de `src/`. Blink 0.18.9 sous Windows échoue (`os error 5`) avec des sorties relatives ; le script passe des chemins absolus.

## Réglages propres au projet

- Selene : `multiple_statements` autorisé (style `if x then return end`), `assert` à un argument, méthodes des constantes `Vector3.yAxis` etc. autorisées.
- StyLua : tabulations, 120 colonnes, guillemets doubles. Pas de reformatage massif.

## Dette relevée le 28 novembre 2026 (`--all`)

- Selene : 0 erreur, 23 avertissements.
- Luau LSP : 256 erreurs de type dans le code existant (surtout des valeurs pouvant être `nil`).
- StyLua : 91 fichiers sur 123 diffèrent du format.

Ces écarts ne sont pas corrigés : traiter les fichiers touchés au fil des interventions.

## Bibliothèques

- ProfileStore 1.0.3 : `[server-dependencies]`, `ServerScriptService.ServerPackages`, utilisé par `PlayerData` uniquement.
- Fusion 0.3.0 : `[dependencies]`, `Packages/` mappé sur `ReplicatedStorage.Packages`. Aucune interface migrée.
- Blink : contrat vide, sorties prévues dans `src/shared/Net/Generated/` lors d'une future migration. Aucun remote migré.
