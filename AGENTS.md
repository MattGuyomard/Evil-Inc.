# Evil-Inc

## Operating principles

- Match investigation, implementation, validation, documentation and communication to the scope and risk of the task. Avoid unnecessary work without compromising correctness, security or maintainability.
- Use targeted searches and reads; expand scope when dependencies or uncertainty justify it. Reuse context already available unless it may be stale. Keep tool output focused without hiding relevant errors.
- Batch independent operations when practical. Avoid repeated checks without a reason, unrelated edits and speculative refactors.
- Resolve routine issues autonomously. Ask before consequential changes outside the authorized scope.

## Development rules

- Git is the canonical source for code; Studio holds the map. Confirm the repository, relevant paths and target before changes. The Studio place is `Evil Inc.` and contains `Workspace.Office`. When using Studio MCP, verify the place and execution mode. The Rojo project under `roblox-dev` is its test harness, not the main game project.
- Prefer simple modules, explicit contracts and `--!strict` for new Luau code. Preserve caller behavior and existing data unless the requested change requires otherwise.
- Treat all client data as untrusted. The server validates types, bounds, permissions and business state, and owns progression, economy and entitlements.
- Verify unfamiliar, uncertain or version-sensitive API signatures, execution contexts and deprecations against Roblox Creator Hub or Luau documentation.
- Isolate persistence and purchase tests. Publishing, production writes and real spending require explicit authorization. Documentation-only tasks must not modify scripts or the Studio place.
- Validate affected behavior and relevant dependencies. Use local tools when Studio MCP is unavailable; report any remaining manual checks. Do not claim unperformed tests passed.

## Language

- Write code, identifiers, new or updated code comments, logs and all player-facing text in English (UI, prompts, notifications, task panels, tools, map signs and screens).
- Prefer English for agent instructions, skills and technical documentation. Keep project management notes, game design documents, changelogs and devlogs in French.
- Communicate with the user in French by default. Preserve technical identifiers and API terminology. Do not translate existing files or rename identifiers solely to enforce language consistency.

## Shared tooling

Codex and Claude Code share root configurations, binaries (`rokit.toml` for Rokit-managed tools including Wally and Lune; `aftman.toml` for Rojo) and project skills under `.agents/skills/`.

Use [README.md](README.md) for setup and commands, and [luau-tooling](.agents/skills/luau-tooling/SKILL.md) for troubleshooting. Run setup only when required. For Luau changes, use `lune run check` for targeted lint, type and format checks; broaden validation when warranted. Use `lune run fmt` for targeted formatting and `lune run blink -- <directory>` when the network contract requires compilation. Do not reformat existing scripts in bulk.

## Git and parallel sessions

- Before editing or committing, inspect Git status and relevant diffs. Treat pre-existing changes outside the task as user-owned or belonging to another session.
- Preserve unrelated changes, including staged changes. Never overwrite, revert, stash or reformat another session's work without authorization.
- Keep edits and commits scoped to the task. Stage explicit paths or hunks; inspect the staged diff before committing. Do not use blanket staging by default.
- If overlapping edits or dependencies prevent safe isolation, explain the issue and obtain authorization before including unrelated work. Do not silently commit another session's changes.
- Commit and push only when requested. Avoid destructive Git operations and history rewrites unless explicitly authorized.

## Skill selection

Use the skill matching the primary intent; load additional skills only when their domains are relevant. Follow their applicable guidance, keeping effort proportional to the task. `roblox-dev` is a supplementary reference; verify version-sensitive guidance against official sources and available tools.

Install missing project skills from the Git root only when needed. Before adding an external guide, check existing coverage and preserve Evil-Inc-specific rules.

| Skill | When to use |
| --- | --- |
| [luau](.agents/skills/luau/SKILL.md) | Luau syntax, strict typing, ModuleScripts, exported types, generics and language-level refactoring. |
| [roblox-architecture](.agents/skills/roblox-architecture/SKILL.md) | Script placement, replication, service/module boundaries and dependencies. |
| [roblox-security](.agents/skills/roblox-security/SKILL.md) | Client input, remotes, server authority, anti-cheat, rate limiting and economy integrity. |
| [roblox-debugging](.agents/skills/roblox-debugging/SKILL.md) | Observable bugs, errors, traces, replication discrepancies and Studio reproduction. |
| [roblox-performance](.agents/skills/roblox-performance/SKILL.md) | Measurable frame time, CPU, GPU, memory, network or streaming issues. |
| [roblox-ui](.agents/skills/roblox-ui/SKILL.md) | HUDs, menus, layouts, touch, keyboard/mouse, gamepad and transitions. |
| [roblox-datastore](.agents/skills/roblox-datastore/SKILL.md) | DataStore, ProfileStore, player sessions, schema migrations, saves and recovery. |
| [roblox-gameplay](.agents/skills/roblox-gameplay/SKILL.md) | Mechanics, game loops, rewards, progression and balancing. |
| [roblox-testing](.agents/skills/roblox-testing/SKILL.md) | Unit, regression, client-server integration tests and Studio MCP playtests. |
| [roblox-monetization](.agents/skills/roblox-monetization/SKILL.md) | Passes, Developer Products, MarketplaceService, purchase entitlements, receipts and rewards. |
| [roblox-animation](.agents/skills/roblox-animation/SKILL.md) | Rigs, AnimationTracks, tweens, visual effects, priority, timing and replication. |
| [roblox-building](.agents/skills/roblox-building/SKILL.md) | Map geometry, terrain, lighting and collisions. |
| [roblox-physics](.agents/skills/roblox-physics/SKILL.md) | Constraints, assemblies, collision groups, spatial queries and network ownership. |
| [roblox-characters](.agents/skills/roblox-characters/SKILL.md) | Character lifecycle, rigs, respawn and equipped tools. |
| [luau-tooling](.agents/skills/luau-tooling/SKILL.md) | Rojo, Rokit, Wally, Selene, StyLua, Lune, Luau LSP, Git and tooling integration. |
| [roblox-code-review](.agents/skills/roblox-code-review/SKILL.md) | Explicit reviews for bugs, regressions, security, costs and maintainability. |

## Native Studio procedures

When relevant, use the session's exposed tools (e.g. `list_skills`, `skill`) to discover and load the applicable native guide.

| Need | Native skill |
| --- | --- |
| Author a published Studio skill | `rbx-create-skill` |
| Documentation search | `rbx-docs-search` |
| Breakpoints and threads | `rbx-debug` |
| Screen sizes and network conditions | `rbx-device-simulator-lua`, `rbx-network-simulator` |
| Profiling and scene analysis | `rbx-perf-profiling`, `rbx-scene-analysis` |
| ModuleScript unit tests | `rbx-unit-test` |
| External model import | `rbx-import-asset` |
| Live configuration, experiments and instrumentation | `rbx-configs-experimentation`, `rbx-instrument-analytics` |
| Open Cloud and permissions | `rbx-open-cloud-usage`, `rbx-permissions` |

## Obsidian documentation and tracking

The `docs/` Vault is shared project context across sessions. Identify relevant tasks, bugs, systems and decisions. Verify potentially stale facts against their canonical source.

Scale documentation work to the change:

- Minor fixes, visual adjustments and local refactors: read only directly relevant notes. Update affected tracked tasks or bugs when necessary; skip documentation churn with no durable value.
- Functional changes: read relevant project context and update affected task, bug, feature and technical notes. Record durable changes in the Changelog and meaningful validation in the Devlog.
- Major features, architectural decisions, cross-system changes or session handoffs: consult [Project context](docs/00%20-%20Dashboard/Contexte%20du%20projet.md), [Dashboard](docs/00%20-%20Dashboard/Dashboard.md), the latest Devlog and relevant notes. Record significant architectural decisions in an ADR and link affected notes.

For applicable updates:

- Preserve task and bug IDs; provide evidence before closing them.
- Record significant test results, relevant unperformed tests and reasons. Document new features and keep affected technical notes accurate.
- Update canonical notes rather than duplicating content. Check only affected wikilinks and properties used by Dashboard, Backlog and Kanban. Preserve unaffected data and personal notes.
- Complete required documentation before marking a development task done. If documentation is unnecessary, do not create an entry solely to record that fact.
- Consult the [Vault convention](docs/00%20-%20Dashboard/Convention%20du%20Vault.md) for relevant properties and statuses.

| Skill | When to use |
| --- | --- |
| [obsidian-project-manager](.agents/skills/obsidian-project-manager/SKILL.md) | Tasks, backlog, Kanban, dashboard and session resumption. |
| [obsidian-documentation](.agents/skills/obsidian-documentation/SKILL.md) | Technical notes, changelog, Devlog and architectural decisions. |
| [obsidian-roadmap](.agents/skills/obsidian-roadmap/SKILL.md) | Milestones, dependencies, prioritization and delivery order. |
| [obsidian-bug-tracker](.agents/skills/obsidian-bug-tracker/SKILL.md) | Bug triage, deduplication, tracking, verification and closure. |
| [obsidian-game-design](.agents/skills/obsidian-game-design/SKILL.md) | GDD, feature notes, game rules, economy, progression and ideas to validate. |

## Communication

- Maximize information density. Skip routine narration, recoverable errors without consequences and repetition of visible tool output.
- Provide concise updates for meaningful discoveries, decisions, risks, blockers and milestones, particularly during longer tasks. Surface consequential decisions before acting when authorization is needed.
- End with a concise summary of results, validation and remaining limitations or issues. Scale detail to task complexity; include enough context for the user to verify consequential changes.
- Optimize communication, not reasoning depth, implementation quality or necessary testing.
