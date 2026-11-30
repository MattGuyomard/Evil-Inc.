# Evil Inc

Jeu Roblox synchronisé avec [Rojo](https://github.com/rojo-rbx/rojo) 7.7.1 (`default.project.json`). Le dépôt Git est la source canonique du code ; le place Studio porte la carte.

## Mise en route

```bash
rokit install        # wally, lune, luau-lsp, selene, stylua, blink (rokit.toml)
aftman install       # rojo (aftman.toml)
lune run setup       # paquets Wally, définitions Luau LSP, sourcemap.json
rojo serve           # synchronisation avec Studio (plugin Rojo)
```

## Vérifications (communes à Codex et Claude Code)

| Commande | Rôle |
| --- | --- |
| `lune run check` | Selene, typage Luau LSP et contrôle StyLua des fichiers `src/` modifiés |
| `lune run check -- --all` | Même chose sur tout `src/` (rapport de la dette existante) |
| `lune run fmt [-- fichiers]` | Formate les fichiers ciblés ou modifiés, sans reformatage massif |
| `lune run blink -- <dossier>` | Compile le contrat `net/Network.blink` hors de `src/` |

## Bibliothèques (Wally, versions exactes)

| Paquet | Version | Licence | Emplacement Roblox |
| --- | --- | --- | --- |
| ProfileStore | 1.0.3 | Apache-2.0 | `ServerScriptService.ServerPackages` (serveur uniquement) |
| Fusion | 0.3.0 | MIT | `ReplicatedStorage.Packages` |

Instructions des agents : [AGENTS.md](AGENTS.md). Documentation : Vault Obsidian `docs/`, note [Outillage Luau](docs/03%20-%20Technical/Outillage%20Luau.md).
