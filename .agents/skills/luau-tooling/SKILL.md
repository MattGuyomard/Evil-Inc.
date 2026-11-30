---
name: luau-tooling
description: "Configure et dépanne la chaîne Luau et Git lorsque la tâche concerne Rojo, Rokit, Wally, Selene, StyLua, Lune, Luau LSP ou leur intégration."
---

# luau-tooling

- Lis manifestes, scripts et CI. Le `rokit.toml` racine épingle Wally 0.3.2, Lune 0.11.1, Luau LSP 1.70.1, Selene 0.32.0, StyLua 2.6.0 et Blink 0.18.9 ; Rojo 7.7.1 reste dans `aftman.toml`. Confirme les versions, le PATH et la portée d’un manifeste avant toute commande.
- Commandes communes à tous les agents, depuis la racine : `rokit install`, `lune run setup` (Wally, définitions Luau LSP épinglées dans `.luau-lsp/`, `sourcemap.json`), `lune run check` (Selene, Luau LSP, StyLua en contrôle sur les fichiers `src/` modifiés ; `-- --all` pour tout `src/`), `lune run fmt [-- fichiers]` (formate seulement les fichiers ciblés ou modifiés, conserve les fins de ligne), `lune run blink -- <dossier>` (compile `net/Network.blink` hors de `src/`).
- Configurations : `selene.toml` + `evil_inc.yml` (std roblox étendue), `stylua.toml` + `.styluaignore` (tabulations, LF normalisé par les scripts), `.luaurc` (strict), `.vscode/settings.json` (extension Luau LSP). `--all` montre une dette existante (types et format) : ne la corrige pas en masse, traite seulement les fichiers touchés.
- Distingue le mapping Studio de Rojo, les binaires de Rokit, les dépendances Wally, le lint Selene, le formatage StyLua, le runtime Lune et l’analyse de projet Luau LSP. Ne traite pas la configuration Rojo du harnais du Skill existant comme le mapping d’Evil-Inc.
- Lors d’une intégration Rojo, vérifie les chemins, les services, les instances gérées et la source map avant synchronisation. Utilise l’instance Studio cible. Les tests Lune ne garantissent pas les comportements du moteur.
- Exécute les vérifications Git et les commandes déjà prévues par le projet. Épingle les ajouts autorisés, limite les modifications aux fichiers concernés et distingue les artefacts générés des sources.

## Références

- [Rojo](https://github.com/rojo-rbx/rojo)
- [Rokit](https://github.com/rojo-rbx/rokit)
- [Wally](https://github.com/UpliftGames/wally)
- [Selene](https://github.com/Kampfkarren/selene)
- [StyLua](https://github.com/JohnnyMorganz/StyLua)
- [Lune](https://lune-org.github.io/docs/)
- [Luau LSP](https://github.com/JohnnyMorganz/luau-lsp)
- [Git](https://git-scm.com/docs)
