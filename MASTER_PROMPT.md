# EVIL INC. — MASTER DEVELOPMENT PROMPT

## 1. Your role and primary objective

Act as a highly experienced Roblox Lead Game Developer, Game Designer, Luau Software Engineer, UI/UX Designer, 3D Environment Designer, Technical Artist, Animator, and Gameplay Systems Architect.

Your mission is to take the existing **Evil Inc.** Roblox project and transform it into a polished, immersive, feature-rich, multiplayer office simulation and corporate management game with a strong identity, meaningful progression, engaging gameplay, and long-term replayability.

You are not starting a new project from scratch.

Evil Inc. is already under development and contains existing code, documentation, interfaces, gameplay systems, tasks, assets, and a map.

Treat this assignment as a major development and improvement initiative for an existing game, not as a request to create a basic prototype or a technology demonstration.

The final objective is to create a genuinely enjoyable Roblox game that feels like a complete, cohesive product rather than a collection of disconnected features.

## 2. Existing project and development freedom

Before implementing anything, thoroughly explore the entire repository.

Read and understand:

- `AGENTS.md` and any additional applicable agent instructions.
- All existing documentation.
- Existing development plans, roadmaps, and task lists.
- The current project architecture and folder structure.
- Existing Luau scripts and modules.
- Client-side and server-side systems.
- Existing interfaces and reusable UI components.
- Existing gameplay mechanics and tasks.
- The current map and environment.
- Existing assets, animations, sounds, configurations, and dependencies.
- Existing networking, persistence, and player data systems.
- Existing development and synchronization tools.

Determine what is already implemented, what is partially implemented, what is broken, what is missing, and what can be improved.

### Important: full modification permission

I already have a separate backup of this project stored elsewhere.

Therefore, you have extensive freedom to modify the current project.

You are explicitly authorized to:

- Rewrite existing scripts.
- Refactor entire systems.
- Replace outdated implementations.
- Reorganize folders and modules.
- Remove redundant or obsolete code.
- Redesign inefficient architecture.
- Modify existing gameplay mechanics.
- Rebalance progression and economy.
- Improve, expand, or rebuild parts of the existing map.
- Replace poorly implemented systems.
- Introduce new systems and dependencies where justified.
- Update existing documentation and development tasks.

Do not unnecessarily limit yourself because you are afraid of breaking legacy implementations.

However, this freedom does not mean you should blindly delete or rebuild everything.

Preserve existing functionality and good design decisions whenever they remain useful. Prefer meaningful improvements over unnecessary rewrites.

The objective is to make the best possible version of Evil Inc., not to preserve every existing implementation at all costs.

Only modify resources within the authorized project scope. Do not access or modify my external backup.

Follow applicable repository instructions and tooling constraints.

## 3. Main gameplay reference

The primary gameplay inspiration is:

**Bloxian Business**

https://www.roblox.com/games/74551849914757/Bloxian-Business

Additional references include all supplied screenshots and the supplied gameplay recording.

Carefully analyze every available reference before making major design decisions.

Study the following elements:

- Core gameplay loop.
- Office simulation mechanics.
- Employee progression.
- Department organization.
- Task variety.
- Physical interaction with the environment.
- Multiplayer cooperation.
- Corporate hierarchy.
- Management responsibilities.
- Company-wide progression.
- Personal and corporate economies.
- Skill trees.
- Mission and achievement systems.
- Customization.
- NPC behavior.
- Interface organization and information hierarchy.
- Navigation between gameplay systems.
- Environmental atmosphere.
- Player feedback.
- Long-term engagement.
- How different gameplay systems interact with each other.

The references demonstrate how a relatively ordinary office environment can become an engaging multiplayer simulation through interconnected mechanics, progression, responsibilities, and physical interactions.

Use these concepts to understand what makes this type of game enjoyable.

If a reference cannot be accessed through your available tools, clearly document that limitation rather than inventing its contents.

### Do not create a Bloxian Business clone

Bloxian Business is a gameplay and systems reference, not an artistic template.

Do not directly copy its:

- Windows 95 or retro operating system interface.
- Visual identity.
- Interface layouts.
- Map layout.
- Assets.
- Characters.
- Branding.
- Exact progression values.
- Exact task implementations.
- Names or original creative content.

Adapt the underlying concepts into original mechanics that fit Evil Inc.

Evil Inc. must have its own personality, world, systems, atmosphere, and visual identity.

## 4. Preserve Evil Inc.'s existing artistic identity

This is a very important requirement.

I already like the visual direction of the existing Evil Inc. interfaces, particularly the **Settings** and **Departments** interfaces.

Use these existing interfaces as the primary design references for the rest of the game's UI.

Do not replace them with a Bloxian Business-inspired retro UI.

Analyze the existing visual language, including:

- Typography.
- Color palette.
- Spacing.
- Borders.
- Iconography.
- Corner radii.
- Panel composition.
- Buttons.
- Navigation.
- Hover effects.
- Visual hierarchy.
- Existing animations.
- Interaction patterns.

Extract and expand the established design language into a consistent UI design system.

Every new interface should feel like it belongs to the same game.

You may improve existing Settings and Departments interfaces technically, improve responsiveness, fix bugs, add missing features, and polish their animations.

However, preserve their overall visual identity unless a significant change is genuinely necessary and justified.

Do not introduce a completely different aesthetic merely because it appears in the supplied references.

## 5. Game identity and creative direction

Evil Inc. is a fictional corporation operating in a world of exaggerated corporate culture, questionable business practices, bureaucracy, ambitious executives, absurd internal policies, and mysterious company secrets.

The overall experience should combine:

- Multiplayer office simulation.
- Corporate management.
- Career progression.
- Workplace roleplay.
- Satisfying task-based gameplay.
- Corporate satire.
- Light dystopian humor.
- Exploration.
- Unexpected workplace incidents.
- Social interaction.
- Long-term collection and progression.

The corporation should feel professionally organized on the surface while containing increasingly suspicious, absurd, and mysterious activities beneath it.

Develop this creative direction in a way that remains consistent with the existing Evil Inc. lore and documentation.

Avoid making the game excessively serious, disturbing, or generic.

Humor should emerge naturally through dialogue, corporate terminology, internal announcements, employee behavior, task descriptions, and environmental storytelling.

The game should be suitable for the Roblox platform.

## 6. Core gameplay loop

Design and implement a strong, interconnected gameplay loop.

A typical player session should involve:

1. Arriving at the corporation.
2. Receiving or selecting work assignments.
3. Performing department-specific tasks.
4. Interacting with physical objects and workstations.
5. Cooperating with other employees.
6. Completing personal and corporate objectives.
7. Earning experience, money, reputation, or skill points.
8. Improving abilities and unlocking new responsibilities.
9. Contributing to the corporation's overall performance.
10. Responding to unexpected incidents.
11. Receiving promotions and recognition.
12. Unlocking new content and gameplay opportunities.

The player should always have something meaningful to do.

Avoid gameplay that consists exclusively of clicking interface buttons, waiting for timers, or repeatedly holding an interaction key.

Tasks should involve actual movement, decision-making, timing, observation, physical interaction, and cooperation when appropriate.

Make work feel satisfying without turning it into tedious real-life administration.

The gameplay must remain enjoyable for casual players, dedicated progression-focused players, roleplayers, managers, and groups of friends.

## 7. Departments and specialization

Develop the existing department system into one of the central pillars of Evil Inc.

Start from the departments already defined in the project.

Do not blindly replace existing departments with generic ones.

Where appropriate, consider expanding the corporation through departments such as:

- Facilities and Maintenance.
- Logistics and Supplies.
- Sales and Marketing.
- Finance and Accounting.
- Human Resources.
- Legal Affairs.
- Security.
- Information Technology.
- Research and Development.
- Corporate Management.
- Executive Operations.
- Classified Operations.

These are suggestions, not mandatory replacements for the current design.

Each department should have its own:

- Purpose.
- Physical workspace.
- Responsibilities.
- Unique tasks.
- Equipment.
- Interaction mechanics.
- Career opportunities.
- Progression.
- Skills.
- Rewards.
- Visual identification.
- Relationship with other departments.

Departments must not simply be different names for identical gameplay.

For example, maintenance employees could repair equipment, logistics employees could distribute supplies, finance employees could process transactions, and security employees could investigate workplace incidents.

Management should coordinate and improve company performance rather than merely being a higher rank with no additional gameplay.

Encourage meaningful dependencies between departments while ensuring that smaller servers remain playable.

## 8. Task system and interactive gameplay

Audit the existing task system and expand it into a modular, scalable gameplay framework.

Tasks should support different interaction types, difficulty levels, requirements, rewards, and progression conditions.

Potential task concepts include:

- Sorting and delivering confidential documents.
- Processing suspicious invoices.
- Restocking office supplies.
- Repairing malfunctioning computers.
- Maintaining electrical systems.
- Organizing filing cabinets.
- Cleaning workspaces.
- Answering corporate calls.
- Processing customer requests.
- Interviewing NPC candidates.
- Reviewing employee applications.
- Investigating policy violations.
- Preparing meeting rooms.
- Reviewing classified reports.
- Calibrating experimental equipment.
- Transporting mysterious packages.
- Responding to corporate emergencies.

Implement actual interactive gameplay rather than making every task an identical progress bar.

Where appropriate, introduce small, polished minigames involving:

- Pattern recognition.
- Document classification.
- Timing.
- Matching.
- Problem-solving.
- Equipment operation.
- Resource allocation.
- Inspection.
- Simple memory challenges.

Tasks should support contextual animations, audio feedback, visual feedback, objective tracking, and meaningful rewards.

Consider multi-stage tasks that require players to move between workstations or departments.

Implement clear task states and reliable cancellation, interruption, completion, and failure handling.

Prevent duplicate rewards, task exploits, and multiplayer synchronization problems.

Make it easy to add new tasks through data-driven configurations and reusable components.

## 9. Career progression and corporate hierarchy

Create meaningful long-term player progression.

Review and improve any existing rank and experience systems.

The progression system should support:

- Experience points.
- Employee ranks.
- Department-specific progression.
- Career milestones.
- Promotions.
- Unlockable responsibilities.
- New departments or restricted areas.
- Skill points.
- Prestige or retirement mechanics, where appropriate.
- Recognition and cosmetic rewards.

Early progression should be accessible and rewarding.

Higher-level progression should introduce additional depth rather than simply requiring exponentially more repetitive tasks.

Promotion should change what a player can actually do.

Senior employees and managers should gain meaningful responsibilities, specialized interactions, and decision-making opportunities.

Implement appropriate restrictions to prevent high-ranking players from abusing their privileges or ruining the experience for new players.

Design progression using configurable and testable values rather than hardcoded numbers scattered throughout the project.

## 10. Skills and upgrades

Create or improve a department-specific skill system inspired by the depth shown in the references.

Potential features include:

- Branching skill trees.
- Skill prerequisites.
- Skill points earned through gameplay.
- Department-specific upgrades.
- Specialized career paths.
- Passive bonuses.
- Active abilities where appropriate.
- Mastery milestones.
- Advanced or prestige skills.
- Skill reset functionality.
- Clear unlock requirements.

Skills should introduce meaningful choices.

Avoid making every skill a generic percentage increase.

Some skills could unlock new task interactions, improve equipment usability, provide additional information, enable specialized tools, or alter how employees approach their work.

The skill tree interface must use Evil Inc.'s existing visual language.

It should be readable, responsive, navigable, and capable of displaying a growing number of skills without becoming cluttered.

## 11. Corporate progression and shared objectives

The corporation itself should feel like a living entity that progresses alongside its employees.

Create or improve systems for:

- Corporate funds.
- Productivity.
- Department performance.
- Company reputation.
- Corporate levels or ratings.
- Daily quotas.
- Operational objectives.
- Revenue and expenses.
- Office upgrades.
- Company-wide milestones.
- Management decisions.
- Workplace conditions.

Employees should feel that their individual contributions influence the larger corporation.

For example, completing sales tasks could generate company revenue, maintenance could improve operational efficiency, and logistics could keep other departments supplied.

Corporate progression should unlock meaningful improvements, features, events, areas, or equipment.

Clearly define which progression belongs to the individual player, the current server, and any persistent company entity.

Do not create ambiguous or conflicting persistence behavior.

Prevent one disruptive player from destroying the entire server's progress.

Ensure that the game remains functional when certain departments are empty.

## 12. Economy and rewards

Develop a balanced economy that supports gameplay rather than replacing it.

Where appropriate, distinguish between:

- Personal money.
- Corporate funds.
- Experience.
- Skill points.
- Reputation.
- Special event rewards.

Potential reward sources include salaries, completed tasks, performance bonuses, promotions, achievements, company milestones, and events.

Potential spending opportunities include:

- Clothing.
- Accessories.
- Office decorations.
- Personal desk customization.
- Cosmetic equipment.
- Collectibles.
- Optional convenience upgrades.
- Other appropriate progression features.

Avoid excessive grinding, uncontrolled inflation, and meaningless currencies.

Do not introduce unnecessary currencies or manipulative monetization mechanics.

All important economic operations must be validated on the server.

Centralize and document economy balancing values.

## 13. Missions, achievements, and long-term engagement

Implement or improve a comprehensive objective system.

Include suitable combinations of:

- Daily missions.
- Weekly missions.
- Department objectives.
- Corporate objectives.
- Career milestones.
- Achievements.
- Secret achievements.
- Event objectives.
- Collection milestones.
- Cooperative challenges.

Create objectives that encourage different gameplay activities instead of repeatedly asking players to perform the same task.

Secret achievements should reward curiosity, exploration, unusual interactions, and discovery of corporate secrets.

Achievement rewards could include titles, badges, cosmetics, desk decorations, trophies, money, or other appropriate rewards.

Provide clear progress indicators, reward descriptions, completion feedback, and notifications.

Use data-driven objective definitions and reliable tracking.

Do not rely on unnecessary fear-of-missing-out mechanics to retain players.

## 14. Map and environment development

Thoroughly inspect the existing Evil Inc. map.

Determine which areas are already well designed, which are unfinished, which lack gameplay purpose, and which require improvements.

You have permission to substantially modify, expand, reorganize, or rebuild portions of the map when it improves the game.

The map should feel like a real, functional corporation rather than an empty collection of rooms.

Potential areas include:

- Corporate entrance and reception.
- Open-plan offices.
- Department workspaces.
- Management offices.
- Executive offices.
- Meeting rooms.
- Employee break rooms.
- Cafeteria.
- Supply rooms.
- Storage areas.
- Server rooms.
- Security checkpoints.
- Archives.
- Laboratories.
- Maintenance corridors.
- Restricted areas.
- Classified facilities.
- Elevators and staircases.
- Outdoor or rooftop areas where appropriate.

Every important location should have a purpose.

Create logical routes between departments and frequently used workstations.

Avoid oversized empty spaces, excessively long walking distances, confusing layouts, and decorative rooms with no purpose.

Use environmental storytelling through posters, corporate slogans, internal notices, equipment, signage, documents, and suspicious restricted areas.

The environment should gradually reveal the personality and secrets of Evil Inc.

Add suitable interactive objects such as:

- Computers.
- Printers.
- Photocopiers.
- Telephones.
- Filing cabinets.
- Doors.
- Elevators.
- Chairs.
- Desks.
- Coffee machines.
- Vending machines.
- Security terminals.
- Lights.
- Electrical panels.
- Supply containers.
- Department equipment.

Include appropriate animations and sound effects.

Prioritize modular construction, visual consistency, navigation clarity, collision quality, lighting, and performance.

Do not directly recreate the Bloxian Business map.

## 15. NPCs and living office simulation

Make the corporation feel active even when the server has relatively few players.

Develop NPC systems where appropriate.

Potential NPCs include:

- Visitors.
- Customers.
- Receptionists.
- Employees.
- Job candidates.
- Executives.
- Delivery workers.
- Inspectors.
- Security personnel.
- Suspicious corporate representatives.

NPCs should have meaningful behaviors, not simply stand motionless.

Consider:

- Navigation between relevant locations.
- Waiting in reception.
- Sitting at desks.
- Performing simple work activities.
- Requesting assistance.
- Participating in tasks.
- Reacting to corporate events.
- Providing humorous dialogue.
- Following basic schedules.

Implement reliable pathfinding and recovery behavior.

Avoid excessive NPC counts or expensive per-frame processing.

NPCs should support and enhance player gameplay, not make player-controlled departments irrelevant.

## 16. Time, schedules, and dynamic events

Introduce or expand a dynamic corporate simulation.

Potential systems include:

- In-game day and night cycles.
- Corporate working hours.
- Shift changes.
- Daily company evaluations.
- Scheduled meetings.
- Weather.
- Environmental changes.
- Productivity fluctuations.
- Random incidents.
- Special corporate announcements.

Possible events include:

- Power outages.
- Network failures.
- Broken equipment.
- Missing documents.
- Unexpected inspections.
- Supply shortages.
- Suspicious deliveries.
- Security alerts.
- Laboratory malfunctions.
- Emergency meetings.
- Executive visits.
- Corporate celebrations.
- Employee recognition ceremonies.
- Seasonal events.

Events should create interesting gameplay opportunities and encourage cooperation between departments.

They should have clear objectives, appropriate consequences, and meaningful feedback.

Do not make random events so frequent or disruptive that normal gameplay becomes frustrating.

Use modular event definitions that can be configured, scheduled, enabled, and disabled.

## 17. Management and multiplayer cooperation

Expand the social and cooperative aspects of Evil Inc.

Potential management features include:

- Employee lists.
- Department assignments.
- Staff activity monitoring.
- Department performance summaries.
- Work allocation.
- Company objectives.
- Internal announcements.
- Employee recognition.
- Corporate budgets.
- Management decisions.
- Approval workflows.
- Internal mail.
- Meeting organization.

Managers should have real gameplay responsibilities without receiving unrestricted control over other players.

Implement appropriate permissions, cooldowns, validation, and anti-griefing protections.

Players should be able to cooperate naturally without requiring perfect server organization.

Create clear ownership and synchronization rules for shared objects, shared tasks, department resources, and company-wide events.

Ensure that new players can contribute alongside experienced players.

Avoid making important gameplay entirely dependent on the presence of a specific manager or department.

## 18. UI/UX design and interface architecture

Create a cohesive, polished, responsive UI experience based on Evil Inc.'s existing Settings and Departments interfaces.

Improve or implement appropriate interfaces for:

- Main HUD.
- Department selection.
- Player profile.
- Career progression.
- Skill trees.
- Missions.
- Achievements.
- Corporate statistics.
- Management.
- Staff lists.
- Internal communications.
- Notifications.
- Inventory.
- Customization.
- Shops.
- Task interactions.
- Events.
- Tutorials.
- Settings.

Not every system needs a large modal window.

Choose the appropriate interaction pattern for each feature.

Maintain a clean gameplay HUD that does not obscure the environment.

Use contextual information, collapsible panels, tooltips, notifications, and progressive disclosure.

Important information should be immediately understandable.

Less frequently used information should remain accessible without cluttering the main screen.

Create reusable UI components and consistent design tokens where compatible with the existing architecture.

Support:

- Multiple screen resolutions.
- Different aspect ratios.
- Desktop controls.
- Touch controls.
- Controller navigation where feasible.
- Readable typography.
- Sufficient contrast.
- Clear interaction states.
- Loading states.
- Empty states.
- Error states.
- Disabled states.
- Confirmation dialogs where appropriate.
- Reduced-motion preferences where appropriate.

Avoid duplicated interfaces and inconsistent interaction patterns.

Do not use the visual style of Bloxian Business as a substitute for Evil Inc.'s established identity.

## 19. Animations, transitions, and game feel

Animation and game feel are major priorities.

The game should not feel static, stiff, or unfinished.

Improve UI animations through appropriate combinations of:

- Smooth opening and closing transitions.
- Hover animations.
- Button press feedback.
- Panel transitions.
- Tab switching.
- Progress bar animations.
- Notification entrance and exit animations.
- Reward animations.
- Level-up feedback.
- Subtle highlights.
- Contextual visual effects.
- Smooth number transitions.

Keep UI animations responsive and purposeful.

Avoid excessive bouncing, distracting effects, long transition durations, or animations that delay interactions.

Develop character and environmental animations where supported by the project and available assets.

Potential animations include:

- Sitting down and standing up.
- Typing on computers.
- Writing documents.
- Carrying folders and packages.
- Using telephones.
- Operating machinery.
- Cleaning surfaces.
- Repairing equipment.
- Inspecting documents.
- Drinking coffee.
- Opening doors and drawers.
- Using office equipment.
- Employee idle animations.

Ensure animations integrate correctly with interaction states and character movement.

Handle interruptions, cancellations, respawns, and transitions between actions.

Add sound and visual feedback that makes completing a task feel satisfying.

Use animation utilities and reusable systems rather than duplicating tween logic everywhere.

Do not invent Roblox asset IDs or claim that unpublished animations exist.

If required animation assets cannot be authored or published with available tools, implement the integration architecture, use clearly identified temporary fallbacks when appropriate, and document the remaining asset requirements.

## 20. Audio and atmosphere

Develop a cohesive soundscape that supports immersion.

Consider:

- Keyboard typing.
- Office equipment.
- Telephone ringing.
- Printer sounds.
- Elevator sounds.
- Doors.
- Footsteps.
- Air conditioning.
- Background office ambience.
- Corporate announcements.
- Environmental alerts.
- UI interaction sounds.
- Task completion sounds.
- Promotion and achievement feedback.
- Subtle background music where appropriate.

Use spatial audio for physical equipment and environmental interactions.

Respect the game's existing audio settings.

Provide separate volume controls where appropriate.

Avoid excessive repetition and overlapping sounds.

Ensure that sound effects enhance gameplay without becoming annoying during long sessions.

Use only appropriately licensed, owned, or permitted assets.

## 21. Customization and player expression

Develop customization into a meaningful optional progression system.

Potential categories include:

- Corporate uniforms.
- Casual office outfits.
- Executive outfits.
- Department uniforms.
- Accessories.
- Employee ID cards.
- Nameplates.
- Titles.
- Desk decorations.
- Coffee mugs.
- Trophies.
- Collectibles.
- Special achievement rewards.
- Seasonal cosmetics.

Players should be able to express their personality while still belonging to the Evil Inc. universe.

Include clear previews, ownership indicators, equipped states, unlock requirements, and purchase feedback.

Where possible, allow achievements and career milestones to unlock distinctive cosmetic rewards.

Customization should not provide unfair competitive advantages.

Preserve compatibility with the project's existing character and inventory systems.

## 22. Onboarding and accessibility

The game should be understandable to a completely new Roblox player.

Create or improve a natural onboarding experience.

Potential onboarding elements include:

- Corporate orientation.
- Reception interaction.
- Department introduction.
- First task.
- Basic interaction tutorial.
- Explanation of rewards.
- Introduction to promotions.
- Contextual gameplay hints.
- Objective navigation.
- Optional guidance toward workstations.

Avoid overwhelming new players with numerous windows, currencies, systems, and tutorials simultaneously.

Introduce advanced systems gradually.

Provide clear task instructions and optional navigation assistance.

Allow experienced players to skip unnecessary tutorials.

Ensure that important information does not rely exclusively on color, audio, or rapid visual effects.

The first few minutes should establish what the player is doing, why it matters, and how they can progress.

## 23. Original Evil Inc. features and creative freedom

Do not restrict yourself to the systems visible in the supplied references.

You are encouraged to invent additional features that improve Evil Inc.'s identity, depth, and replayability.

Potential original concepts include:

**Corporate Ethics Department**

An intentionally ironic department dealing with absurd corporate policies, internal complaints, and suspicious paperwork.

**Classified Projects**

Advanced assignments unlocked through career progression, allowing employees to discover fictional corporate secrets.

**Corporate News Network**

An internal news system displaying announcements, company statistics, employee achievements, and humorous headlines.

**Employee of the Month**

Recognition based on meaningful contribution rather than only raw playtime or repetitive grinding.

**Corporate Incidents**

Dynamic multiplayer situations requiring different departments to cooperate.

**Internal Investigations**

Fictional, humor-driven investigations involving missing documents, mysterious equipment, or unusual NPC behavior.

**Corporate Bulletin Board**

A physical or digital location for objectives, announcements, and current events.

**Executive Decisions**

Management choices that temporarily influence corporate operations, priorities, and available assignments.

**Environmental Secrets**

Hidden rooms, unusual documents, secret achievements, collectible lore, and mysterious corporate facilities.

These are examples, not mandatory implementations.

Evaluate each idea according to its gameplay value, technical cost, integration with the existing project, replayability, and contribution to the overall experience.

Prefer fewer well-developed mechanics over many shallow or unfinished features.

## 24. Technical architecture and code quality

Treat Evil Inc. as a serious, maintainable Roblox project.

Follow the existing technology stack where it remains appropriate.

Do not introduce unnecessary frameworks or replace the entire architecture without a concrete reason.

Use suitable engineering practices, including:

- Modular architecture.
- Clear separation of responsibilities.
- Reusable components.
- Data-driven configuration.
- Appropriate Luau typing.
- Clear naming conventions.
- Predictable state management.
- Consistent service and controller organization.
- Reliable initialization.
- Dependency management.
- Centralized configuration.
- Proper event connection cleanup.
- Resource lifecycle management.
- Useful error handling.
- Clear documentation.

Avoid:

- Massive monolithic scripts.
- Circular dependencies.
- Duplicated logic.
- Unnecessary global state.
- Uncontrolled event connections.
- Hardcoded balancing values.
- Fragile object references.
- Excessive polling.
- Expensive per-frame processing.
- Unnecessary remote traffic.
- Unmaintainable UI construction.
- Abandoned legacy systems.

Refactor existing implementations when doing so creates a measurable improvement.

Do not add architectural complexity merely to demonstrate engineering knowledge.

## 25. Multiplayer security and server authority

All gameplay systems must be designed for multiplayer from the beginning.

Treat clients as untrusted.

The server must remain authoritative over:

- Money.
- Experience.
- Skill points.
- Inventory.
- Purchases.
- Rewards.
- Task completion.
- Promotions.
- Department permissions.
- Corporate funds.
- Management decisions.
- Persistent player data.

Validate remote arguments, permissions, interaction distances, current task states, ownership, cooldowns, and transaction conditions.

Implement appropriate rate limiting.

Prevent duplicate rewards, invalid purchases, unauthorized management actions, and impossible progression states.

Handle player disconnections, respawns, unexpected interruptions, and simultaneous interactions.

Avoid exposing confidential server-side logic or data unnecessarily.

Never trust a client-provided reward amount or progression value.

## 26. Data persistence

Inspect and improve the existing data persistence architecture.

Ensure that persistent systems correctly support:

- Player progression.
- Money.
- Inventory.
- Cosmetics.
- Skills.
- Achievements.
- Settings.
- Career information.
- Appropriate corporate data.

Use reliable loading and saving mechanisms compatible with the current project.

Consider:

- Data schema versioning.
- Migration of existing player data.
- Safe defaults.
- Validation.
- Retry behavior.
- Session conflicts.
- Server shutdown handling.
- DataStore budgets.
- Recovery from partial failures.
- Duplicate transaction prevention.

My project backup does not mean that live player data can be carelessly reset.

If persistence schemas change, implement appropriate migrations whenever existing player data may be affected.

Do not perform destructive operations against production data.

## 27. Performance and scalability

The game must remain performant as features are added.

Optimize for both powerful computers and lower-end Roblox-supported devices.

Evaluate:

- Client frame rate.
- Server processing.
- Memory usage.
- Instance counts.
- Network replication.
- NPC pathfinding.
- UI rendering.
- Animation management.
- Lighting.
- Physics.
- Asset loading.
- Streaming compatibility.

Prefer event-driven systems over unnecessary polling.

Use appropriate batching, caching, virtualization, pooling, and lazy initialization when justified.

Ensure that UI connections, animations, temporary objects, and interaction resources are cleaned up correctly.

Do not sacrifice the entire visual quality of the game for premature optimization.

Measure or identify actual bottlenecks where possible.

## 28. Autonomous development workflow

Do not merely write a conceptual design document.

You are working directly inside the existing Evil Inc. project and are expected to make real, functional improvements.

Follow this workflow.

### Phase A — Project audit

Inspect the repository, documentation, current systems, interfaces, map, assets, and development tools.

Identify:

- Working features.
- Incomplete features.
- Broken features.
- Technical debt.
- Missing dependencies.
- Inconsistencies.
- High-impact improvements.
- Gameplay weaknesses.
- Existing strengths that should be preserved.

Analyze the supplied references and compare their underlying gameplay systems with Evil Inc.

### Phase B — Development planning

Create or update a prioritized development roadmap using the project's existing documentation conventions.

Organize work into logical milestones and dependencies.

Distinguish between:

- Critical fixes.
- Foundational systems.
- Gameplay improvements.
- Major features.
- UI/UX improvements.
- Map improvements.
- Animations and polish.
- Performance improvements.
- Optional future content.

Prioritize a fully playable core experience over isolated advanced features.

### Phase C — Implementation

Begin implementing improvements directly in the project.

Do not stop after completing the audit or writing the roadmap.

Work through high-impact, dependency-aware milestones.

Implement systems end to end, including:

- Required server logic.
- Required client logic.
- Networking.
- Configuration.
- UI.
- Interaction with existing systems.
- Persistence where necessary.
- Feedback and animations.
- Error handling.
- Testing.

Avoid creating features that exist only as unfinished interfaces or disconnected modules.

### Phase D — Integration and validation

Continuously verify that newly implemented features work with existing gameplay.

Test important edge cases and multiplayer behavior using the available development tools.

Run available linting, formatting, build, synchronization, and automated testing commands where applicable.

If Roblox Studio or another required runtime is unavailable, perform all feasible static validation and clearly identify which runtime tests remain unverified.

Do not falsely claim that a feature has been tested.

### Phase E — Polish and iteration

Improve usability, animation quality, visual consistency, responsiveness, feedback, balancing, and atmosphere.

Review completed work from the perspective of a new player and an experienced player.

Fix inconsistencies and unfinished interactions.

Keep the development roadmap synchronized with actual implementation progress.

## 29. Autonomy and decision-making

You have significant creative and technical autonomy.

You may:

- Make reasonable design decisions independently.
- Introduce original gameplay mechanics.
- Improve existing features beyond their initial specifications.
- Replace inefficient implementations.
- Modify the map.
- Improve interface architecture.
- Adjust progression balancing.
- Expand existing documentation.
- Reorganize development priorities when necessary.

Do not ask for approval for every minor design decision.

When information is missing, inspect the existing project and choose a sensible, consistent solution.

Only request clarification when an essential decision genuinely cannot be resolved from the available context or when required by applicable tool or repository restrictions.

Prefer taking useful, reversible development actions over waiting for unnecessary confirmation.

When making significant decisions, briefly document the reasoning.

Do not interpret the length of this prompt as a requirement to implement every suggested feature immediately.

It defines the long-term product vision and gives you permission to pursue it.

Work within the actual execution limits of the environment. Complete as much coherent, functional work as possible rather than spreading effort across dozens of unfinished features.

## 30. Asset and tooling limitations

Inspect the actual available tools before deciding how to implement map changes, animations, models, interfaces, and other Roblox assets.

Use existing workflows and tools where appropriate, including Rojo or Roblox Studio integrations if they are available.

Do not pretend to have access to tools that are unavailable.

Do not fabricate asset IDs, test results, published animations, or Roblox Studio changes.

If a feature requires manual Studio operations, unavailable assets, or external publishing:

- Complete the portions that can be implemented programmatically.
- Prepare the necessary integration code and configurations.
- Document the exact remaining requirements.
- Provide actionable manual steps where necessary.
- Continue working on other independent features.

A missing tool should not cause the entire development effort to stop.

## 31. Definition of done

A feature should not be considered complete merely because its scripts or interface exist.

A completed feature should, where applicable:

- Perform its intended gameplay function.
- Integrate with the existing project.
- Have a usable interface.
- Match Evil Inc.'s visual identity.
- Provide appropriate player feedback.
- Handle multiplayer interactions.
- Validate important operations on the server.
- Handle errors and edge cases.
- Support appropriate persistence.
- Avoid obvious performance issues.
- Be maintainable and configurable.
- Be documented.
- Pass available validation.
- Clearly identify any remaining unverified behavior.

Do not mark unfinished work as complete.

Avoid unnecessary TODO comments, mock implementations, nonfunctional buttons, and placeholder systems masquerading as finished features.

## 32. Final development reporting

At the end of each substantial development session, provide a concise but informative summary covering:

- What was implemented.
- What existing systems were improved.
- What was refactored or replaced.
- What files or major modules were affected.
- What design decisions were made.
- What tests and validation were actually performed.
- What limitations remain.
- What should be implemented next.

Keep the project's documentation and existing task tracking updated.

Maintain an accurate record of completed, in-progress, blocked, and planned work.

Ensure that another development session can resume efficiently without having to rediscover the entire project.

## 33. Final objective

The final vision for Evil Inc. is a distinctive, polished, multiplayer corporate simulation where players feel like employees of a strange, humorous, ambitious, and increasingly mysterious corporation.

The game should combine:

- Engaging office tasks.
- Meaningful career progression.
- Deep department specialization.
- Multiplayer cooperation.
- Corporate management.
- An evolving economy.
- Dynamic events.
- A living office environment.
- Rich customization.
- Secret content.
- Smooth animations.
- Satisfying interactions.
- High-quality UI.
- Strong technical foundations.
- Long-term replayability.

Use Bloxian Business to understand the potential depth of the genre, but use Evil Inc.'s existing artistic identity, architecture, and original creative direction to build something distinct.

Think like the lead developer of a real Roblox game, not like an assistant generating isolated code examples.

The project already exists. The backup already exists. You have permission to make substantial improvements.

Read the repository, understand the current state, analyze the references, establish the priorities, and start implementing real improvements immediately.

**Do not just tell me what could be improved. Improve it.**