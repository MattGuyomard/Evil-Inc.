# Evil-Inc

## Règles de développement

- Confirme le dépôt et le place cible. Studio expose le place « Evil Inc. » et `Workspace.Office`. Vérifie les chemins à chaque intervention. Le `rokit.toml` racine déclare Wally et Lune. Le projet Rojo sous le Skill `roblox-dev` sert à son harnais de test. Identifie la source canonique avant tout changement.
- Privilégie les modules simples, les contrats explicites et `--!strict` dans le nouveau Luau. Préserve les comportements des appelants et les données existantes.
- Écris en anglais tout texte visible par le joueur : interfaces, prompts, notifications, panneaux de tâches, outils, panneaux et écrans de la map, messages de la console. Les commentaires du code et le Vault `docs/` restent en français.
- Traite toute donnée client comme non fiable. Le serveur valide les types, bornes, permissions et l’état métier, puis arbitre progression, économie et droits.
- Vérifie signatures, contexte d’exécution et dépréciations auprès de Roblox Creator Hub ou de Luau. Avec Studio MCP, vérifie le place et son mode. Sans MCP, utilise les outils locaux et précise les vérifications qui restent manuelles.
- Isole les essais de persistance et d’achats. Toute publication, écriture en production ou dépense réelle doit faire partie de la demande. Une intervention documentaire laisse les scripts et le place intacts.

## Choix des Skills

Ouvre le Skill correspondant à l’intention principale et ajoute les autres seulement si leurs domaines sont concernés. Le dossier généraliste `roblox-dev` est une référence complémentaire. Recoupe ses indications dépendantes de la version avec les sources officielles et les outils effectivement exposés.

Installe les skills du projet depuis la racine Git. Avant d’ajouter un guide externe, vérifie si un skill couvre déjà le même usage et conserve les règles propres à Evil Inc dans le guide retenu.

| Skill | Quand l’utiliser |
| --- | --- |
| [luau](.agents/skills/luau/SKILL.md) | Écrit, type et refactorise du Luau lorsque la demande porte sur la syntaxe, le mode strict, les ModuleScripts, les types exportés ou les génériques. |
| [roblox-architecture](.agents/skills/roblox-architecture/SKILL.md) | Structure ou refactorise des fonctionnalités Roblox lorsque le placement des scripts, la réplication ou les dépendances entre services et modules doivent être décidés. |
| [roblox-security](.agents/skills/roblox-security/SKILL.md) | Durcit les entrées client, RemoteEvents et interactions Roblox quand la demande concerne l’autorité serveur, la prévention de la triche, la limitation de débit ou l’intégrité de l’économie. |
| [roblox-debugging](.agents/skills/roblox-debugging/SKILL.md) | Diagnostique et corrige un bug Roblox observable à partir d’une erreur, d’une trace, d’un écart de réplication ou d’une reproduction fonctionnelle dans Studio. |
| [roblox-performance](.agents/skills/roblox-performance/SKILL.md) | Mesure et corrige les problèmes Roblox de temps de trame, CPU, GPU, mémoire, réseau ou streaming quand un profil ou un scénario observable permet la comparaison. |
| [roblox-ui](.agents/skills/roblox-ui/SKILL.md) | Conçoit et implémente les HUD, menus et interfaces Roblox lorsque la mise en page, le tactile, le clavier-souris, la manette ou les transitions sont en jeu. |
| [roblox-datastore](.agents/skills/roblox-datastore/SKILL.md) | Conçoit et fiabilise la persistance Roblox lors de changements DataStore, ProfileStore, sessions de joueur, migrations de schéma, sauvegardes ou récupération des données. |
| [roblox-gameplay](.agents/skills/roblox-gameplay/SKILL.md) | Conçoit et implémente les mécaniques, boucles de jeu, récompenses, progression et paramètres d’équilibrage quand le comportement joueur doit évoluer. |
| [roblox-testing](.agents/skills/roblox-testing/SKILL.md) | Écrit ou exécute des tests Roblox quand la demande porte sur les tests unitaires, la régression, l’intégration client-serveur ou les playtests via Studio MCP. |
| [roblox-monetization](.agents/skills/roblox-monetization/SKILL.md) | Implémente ou audite les passes et Developer Products Roblox quand la demande concerne MarketplaceService, les droits d’achat, les reçus et l’attribution des récompenses. |
| [roblox-animation](.agents/skills/roblox-animation/SKILL.md) | Crée et diagnostique les animations de rigs, AnimationTracks, tweens et effets visuels Roblox quand la priorité, le timing, la réplication ou les transitions sont à régler. |
| [roblox-building](.agents/skills/roblox-building/SKILL.md) | Construit ou optimise la géométrie, le terrain, l’éclairage et les collisions de la map. |
| [roblox-physics](.agents/skills/roblox-physics/SKILL.md) | Règle les contraintes, assemblages, groupes de collision, requêtes spatiales et la propriété réseau des pièces. |
| [roblox-characters](.agents/skills/roblox-characters/SKILL.md) | Gère le cycle de vie du personnage, les rigs, le respawn et les outils équipés. |
| [luau-tooling](.agents/skills/luau-tooling/SKILL.md) | Configure et dépanne la chaîne Luau et Git lorsque la tâche concerne Rojo, Rokit, Wally, Selene, StyLua, Lune, Luau LSP ou leur intégration. |
| [roblox-code-review](.agents/skills/roblox-code-review/SKILL.md) | Audite une modification, des scripts ou un système Roblox quand une revue explicite doit identifier bugs, régressions, risques de sécurité, coûts et problèmes de maintenabilité. |

## Procédures natives Studio

Utilise les outils exposés par la session, par exemple `list_skills` et `skill`, pour trouver et charger le guide natif pertinent.

| Besoin | Skill natif |
| --- | --- |
| Auteur d’un Skill publié dans Studio | `rbx-create-skill` |
| Recherche documentaire | `rbx-docs-search` |
| Points d’arrêt et threads | `rbx-debug` |
| Formats d’écran et conditions réseau | `rbx-device-simulator-lua`, `rbx-network-simulator` |
| Profilage et analyse de scène | `rbx-perf-profiling`, `rbx-scene-analysis` |
| Tests unitaires de ModuleScripts | `rbx-unit-test` |
| Import d’un modèle externe | `rbx-import-asset` |
| Configuration à chaud, expérimentation et instrumentation | `rbx-configs-experimentation`, `rbx-instrument-analytics` |
| Open Cloud et permissions | `rbx-open-cloud-usage`, `rbx-permissions` |

## Documentation et suivi Obsidian

Le Vault `docs/` contient le contexte partagé entre sessions. Avant chaque intervention, lis [Contexte du projet](docs/00%20-%20Dashboard/Contexte%20du%20projet.md), le [Dashboard](docs/00%20-%20Dashboard/Dashboard.md), le dernier Devlog et les fiches pertinentes. Identifie les tâches, bugs, systèmes et décisions concernés. Si le contexte a changé, vérifie les faits dans leur source.

Après chaque intervention, traite les points suivants selon ce qui a changé.

- Actualise les fiches de tâches et bugs concernés. Conserve leurs identifiants et indique la preuve de clôture.
- Ajoute les changements durables au Changelog. Consigne dans le Devlog le résultat, les tests réalisés, leurs résultats, les tests non réalisés et leur raison.
- Documente les nouvelles fonctionnalités et actualise les notes techniques concernées. Inscris les décisions importantes dans une fiche ADR et lie les notes touchées.
- Vérifie les wikilinks nouveaux ou modifiés et la cohérence des propriétés utilisées par le Dashboard, le Backlog et le Kanban. Pour une rubrique sans changement, conserve ses données.
- Termine une tâche de développement après mise à jour de sa documentation pertinente. Garde les notes personnelles intactes et effectue les mises à jour dans les fiches canoniques.

| Skill | Quand l’utiliser |
| --- | --- |
| [obsidian-project-manager](.agents/skills/obsidian-project-manager/SKILL.md) | Pilote le suivi d’Evil-Inc dans Obsidian lorsque la demande concerne les tâches, le backlog, le Kanban, le dashboard ou la reprise de session. |
| [obsidian-documentation](.agents/skills/obsidian-documentation/SKILL.md) | Maintient les notes Obsidian d’Evil-Inc pour les changements techniques, le changelog, le Devlog et les décisions architecturales. |
| [obsidian-roadmap](.agents/skills/obsidian-roadmap/SKILL.md) | Actualise les jalons, les dépendances et l’ordre des livraisons d’Evil-Inc lorsque la demande concerne la feuille de route ou la priorisation. |
| [obsidian-bug-tracker](.agents/skills/obsidian-bug-tracker/SKILL.md) | Tient le registre Obsidian des bugs d’Evil-Inc quand il faut qualifier, dédupliquer, suivre, vérifier ou fermer un signalement. |
| [obsidian-game-design](.agents/skills/obsidian-game-design/SKILL.md) | Maintient le GDD et les fiches de fonctionnalités d’Evil-Inc quand une demande porte sur les règles de jeu, l’économie, la progression ou les idées à valider. |

Consulte la [Convention du Vault](docs/00%20-%20Dashboard/Convention%20du%20Vault.md) pour les propriétés et statuts.
