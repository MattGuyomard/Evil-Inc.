---
type: journal
---

# Devlog

## 2026-11-30 — Interface commune, promotion et accueil (brouillon hors Studio)

- **Contexte.** Même session hors Studio que la note précédente, sur l'export ZIP. Aucun outil Luau n'était disponible.
- **Résultat.** Système d'interface commun ([[ADR-0012 - Système d'interface commun]]) :
  - modules `UI/Theme`, `UI/Motion`, `UI/Confetti` et `UI/Feed` ;
  - couches d'affichage uniques sur les 15 `ScreenGui` ;
  - Feedback réécrit (toasts dans le fil, écran de promotion) ;
  - carte de récompense ancrée sous le bandeau de carrière ;
  - TaskBar et TaskPanel migrés sur le thème et le mouvement réduit ;
  - symboles d'état en plus des couleurs ;
  - option « Reduce motion » ;
  - [[FEAT-0016 - Accueil des nouveaux employés]].
- **Fichiers.**
  - Nouveaux : `UI/Theme.luau`, `UI/Motion.luau`, `UI/Confetti.luau`, `UI/Feed.luau`, `Controllers/Onboarding.luau`.
  - Réécrits : `Controllers/Feedback.luau`, `Controllers/TaskCelebration.luau`.
  - Modifiés, interface : `UI/TaskBar.luau`, `UI/TaskPanel.luau`, `UI/WalletHud.luau`, `UI/ClientSettings.luau`, `UI/Kit.luau`.
  - Modifiés, contrôleurs : `Controllers/Focus.luau`, `Controllers/OfficeHub.luau`, `Controllers/Departments.luau`, `Controllers/SettingsMenu.luau`.
  - Modifiés, mini-jeux : `sales_case`, `inbox`, `catalog`.
  - Partagé : `Shared/Settings.luau`.
  - Ordre d'affichage seulement : Guide, OfficeDayHud, Sprint, TopBar, Workstation, DevPanel, MobileLauncher.
- **Choix à confirmer.**
  - La grille Menu tactile passe sous le volet latéral (18 contre 19), alors qu'ils étaient à égalité.
  - Les menus du haut passent au-dessus du terminal (23 contre 22).
  - La réunion passe au-dessus de la barre du haut (16 contre 15).
- **Vérifications faites.**
  - Relecture des fichiers modifiés.
  - Équilibre des blocs, parenthèses et accolades sur les fichiers nouveaux ou réécrits : sans écart.
  - Recherche des identifiants utilisés sans `require`.
  - Remplacement de ✓ et ✕ par des emoji dans les mini-jeux. Les polices du kit ne les affichent pas d'après [[Interface et paramètres]].
- **Non testé** (pas de Studio ni d'outils) :
  - `lune run check` et build Rojo ;
  - rendu des emoji dans Oswald, Roboto Condensed et Fredoka One ;
  - position du fil sous le bandeau surélevé sur ordinateur ;
  - écran de promotion et proposition de département ;
  - accueil avec un profil vierge ;
  - sauvegarde de `TutorialDone` ;
  - mouvement réduit ;
  - superpositions après le changement des couches ;
  - mobile et manette.

## 2026-11-30 — Tâches notées, série de travail et carte de récompense (brouillon hors Studio)

- **Contexte.** Session sur un autre ordinateur, à partir d’un export ZIP du dépôt sans `.git`. Cette copie est plus ancienne que l’outillage du 28 novembre : `.lune/`, `selene.toml`, `stylua.toml`, `.luaurc` et Fusion sont absents. Aucun outil Luau n’était installé et Studio n’était pas accessible. Ces changements sont à fusionner à la main avec la version à jour.
- **Résultat.** Mesure de performance commune aux 97 tâches : chrono serveur de l’occurrence, erreurs lues dans les instantanés des règles, note S/A/B/C, bonus d’XP, prime S, série de travail et record personnel (profil v5). Le bilan passe par `TaskResult` et une carte de récompense animée. Voir [[ADR-0011 - Performance des tâches et série de travail]] et [[Système de tâches]].
- **Fichiers.**
  - Partagé : `Shared/TaskPerformance.luau` (nouveau), `Remotes.luau`, `TaskCatalog.luau`.
  - Serveur : `Services/Tasks.luau`, `Stats.luau`, `PlayerData.luau`, `GameEvents.luau`, `Features/OfficeJobs.luau`.
  - Client, contrôleurs : `Focus.luau`, `TaskCelebration.luau` (nouveau).
  - Client, interface : `TaskBar.luau` (réécrit), `TaskPanel.luau`, `WalletHud.luau`.
  - Client, mini-jeux : `Util.luau`, `sales_case.luau` (réécrit), `inbox.luau`, `catalog.luau`, `count_inventory.luau`, `scrub.luau`, `water.luau`.
- **Corrections.**
  - Messages console de Focus en anglais.
  - Consigne de Clean the Floor sans seau.
  - Raccourcis 1 à 3 et pavé numérique des panneaux liés par `ContextActionService` en priorité haute, pour ne pas équiper un outil de la barre Roblox. À confirmer en jeu.
- **Vérifications faites.**
  - Relecture complète des fichiers modifiés.
  - Contrôle rudimentaire de l’équilibre des blocs `function`/`do`/`if`/`end` sur les 20 fichiers touchés. Le seul écart, dans OfficeJobs, vient d’une expression `if` en argument, déjà présente.
  - Vérification que les rôles sonores utilisés existent dans `Shared.Assets`.
- **Non testé** (pas de Studio, pas d’outils) :
  - `lune run check` (Selene, Luau LSP, StyLua) ;
  - build Rojo ;
  - Play solo d’une tâche 3D, d’un panneau, d’un dossier de bureau et d’un trajet de livraison ;
  - migration v5 d’un profil existant ;
  - mise en page de la carte, de la puce de chrono et de la jauge de série sur PC et mobile, et chevauchement avec le bandeau de carrière ;
  - contour `Highlight` parenté au modèle ;
  - raccourcis clavier face au sac à dos ;
  - calibrage des temps de référence ;
  - manette.

## 2026-11-28 — Menus Staff et Quota au style de la maquette

- Couche d'affichage de `Controllers/OfficeHub.luau` réécrite d'après la maquette. La sélection des menus, Track/OfficeMail, l'interrogation périodique des affectations, la mise en page tactile et le décalage sous la fiche de guidage sont conservés. Les affectations ne passent plus par Mail mais restent dans Quota. Voir [[Interface et paramètres]].
- `DailyQuotas` journalise les arrivées et les départs. Les entrées ont un type, et `DailyQuotas.record` est prêt pour les pertes de points d'étoile, qui ne sont pas encore implémentées. Voir [[FEAT-0013 - Journée de bureau et quotas]].
- Play solo sur PC :
  - Staff : avatar, @pseudo, badge « Head of Facilities » et repli du département.
  - Activity : quatre entrées d'essai écrites dans l'attribut, une par type, avec leurs couleurs.
  - Mail, Missions et Quota s'affichent. Track a lancé le guidage et fait apparaître la fiche.
  - Sur iPhone 17 Pro simulé en paysage, la fenêtre s'ajuste au contenu après correction de sa hauteur.
- Selene et StyLua ne signalent rien, et Luau LSP aucune erreur dans `OfficeHub`. Les erreurs de typage de `DailyQuotas` existaient déjà.
- Non testés :
  - plusieurs vrais joueurs dans la liste et la recherche (un seul joueur en Play solo) ;
  - l'entrée « join » réelle, effacée par la remise à zéro de l'ouverture pendant l'essai ;
  - la manette et un appareil physique.
- Studio est revenu en édition, simulateur arrêté, sans publication.

## 2026-11-28 — Fiche « Current Task » au style de la maquette

- `buildCard` de `Controllers/Guide.luau` a été redessiné avec CopperKit : cadre, pastille, bandeau d'étape et croix. La hauteur suit la consigne. `OfficeHub` publie aussi `OfficeGuideRight`, et la consigne par défaut française (« Rends-toi : ») est remplacée par « Go to: ». Voir [[Système de tâches]].
- Play solo avec un `TaskGuide` d'essai (Water the Plants). Sur PC, l'icône, le titre et la consigne s'affichent sur une ligne, et la croix ferme la fiche. Sur un iPhone 17 Pro simulé en paysage, la fiche réduite se place à gauche de Quota/Staff sans les recouvrir.
- Selene et StyLua ne signalent rien. Luau LSP ne trouve aucune erreur dans les deux fichiers ; les erreurs restantes viennent d'autres modules et existaient déjà.
- Non testés : un parcours complet à plusieurs étapes, la manette et un appareil physique. Studio est revenu en édition, simulateur arrêté, sans publication.

## 2026-11-28 — Missions au style de la maquette

- `MissionRegister.luau` redessiné d’après la maquette. Il utilise CopperKit (cadre, cases cuivre, dégradés, rayures), une taille de référence de 960 × 720 et un UIScale. Les données, Track/OfficeMail, le minuteur, la navigation manette et MobileMenu sont inchangés. Voir [[FEAT-0009 - Registre des missions]].
- Play solo sur PC. Les trois onglets ont été vérifiés : missions à 0, payées et partielles (attributs WorkJournal d’essai), Weekly à 7 sur 12 et trois succès Earned. Contrôle sur iPhone 17 Pro simulé en paysage : en-tête Back, onglets, bandeau et trois cartes lisibles.
- Selene et Luau LSP sont sans erreur sur le fichier, qui est formaté avec StyLua. Non testés : le clic Track jusqu’au guidage (inchangé), la manette, le portrait et un appareil physique. Studio est revenu en édition, simulateur arrêté, sans publication.

## 2026-11-28 — Outillage Luau et bibliothèques

Intégration de Luau LSP, Selene, StyLua, Blink (Rokit) et Fusion (Wally) ; ProfileStore 1.0.3 était déjà installé côté serveur et reste inchangé. Configurations à la racine, scripts `.lune/`, Skills `luau-tooling`, `roblox-datastore`, `roblox-ui`, `roblox-security`, `roblox-architecture` complétés, section « Outillage commun » dans `AGENTS.md`. Versions et licences vérifiées sur les dépôts officiels et l'index Wally. Voir [[Outillage Luau]], [[ADR-0010 - Outillage Luau et bibliothèques]].

Problèmes trouvés : la std roblox de Selene exige un message à `assert` et ignore les méthodes de `Vector3.yAxis` (std `evil_inc.yml`) ; Blink 0.18.9 échoue sous Windows avec des sorties relatives (chemins absolus dans `lune run blink`) ; `lune run x -- a` transmet `--` aux scripts.

Tests : versions des quatre binaires ; `lune run setup` ; Selene sur `src/` : 0 erreur ; Luau LSP : module témoin `--!strict` requérant `ReplicatedStorage.Packages.Fusion` sans erreur, 256 erreurs préexistantes sur `src/` ; StyLua détecte un écart sur une entrée témoin ; `lune run check` exécuté (échoue sur la dette existante des fichiers modifiés) ; Blink compile le contrat vers le scratchpad ; build Rojo hors place inspecté avec Lune : `ReplicatedStorage.Packages.Fusion` présent, ProfileStore seulement dans `ServerScriptService.ServerPackages`. Studio MCP (Edit) : ProfileStore présent, `ReplicatedStorage.Packages` absent tant que `rojo serve` n'a pas relu le projet. Non testés : `require` de Fusion en jeu (synchronisation non relancée), `lune run fmt` en écriture (pour ne pas reformater les fichiers en cours), extension VS Code, environnement Codex sous Linux.

## 2026-11-28 — Navigation du HUD et volets mobiles

- Le registre Missions s’ouvre par le volet de la flèche sur ordinateur ou par la grille de Menu sur mobile. Menu reste sous le portefeuille pendant l’ouverture. La case Skills est désactivée en attendant le système. Quota, Staff et Event s’ouvrent à côté des onglets de droite. Voir [[Interface et paramètres]].
- Play solo avec profil temporaire. Sur PC, la flèche, Missions et Tab → Staff ont été vérifiés. Sur iPhone 17 Pro simulé en paysage gauche, le bouton Menu a gardé sa position et la grille a ouvert Missions, Branch, Daily Rewards et Patch Notes. Contrôle de Quota, Staff, Staff → Missions, fermeture au second appui et affichage conditionnel d’Event avec une annonce temporaire. Le contrôle final confirme une première ligne de joueur visible sans défilement et un espace au-dessus de Run. Les boutons sont restés dans la zone sûre en paysage droit.
- Les captures Studio rendaient l’interface sur un fond sombre même avec les menus fermés. Le rendu 3D derrière les volets n’a pas pu être contrôlé sur ces captures. Appareil physique et envoi d’invitation non essayés. Studio revenu en édition, simulateur arrêté et profil temporaire retiré, sans publication.
- Compilation Lune des modules modifiés et build Rojo réussis.

## 2026-11-27 — Menus mobiles en paysage

- `LandscapeSensor` configuré dans Rojo et sur le place. L’en-tête tactile affiche Back et le titre, à côté des contrôles natifs Roblox. Les pages masquent le bureau derrière leur fond opaque. Voir [[Interface et paramètres]].
- Play solo sur iPhone 17 Pro simulé. Ouverture et retour au jeu vérifiés pour Branch, Missions, Profile, Departments, Shop, Customize, Daily Rewards, Patch Notes, Settings, Quota et Staff en paysage gauche. Event a été ouvert et fermé en paysage droit depuis une annonce serveur temporaire. Au retour sur ordinateur, Settings et Branch ont repris leur fenêtre.
- Compilation Lune et build Rojo réussis. Vérification du réglage d’orientation dans le fichier construit. Appareil physique et manette non essayés. Studio revenu en édition avec le simulateur désactivé et le profil temporaire retiré, sans publication.

## 2026-11-27 — Voile plein écran des menus du haut

- Shop, Customize, Daily Rewards et Patch Notes partagent la couverture plein écran et l’opacité de Settings et Branch. Le volet compact reste dans la zone sûre sous la barre. Voir [[Interface et paramètres]].
- Studio avec profil en mémoire. Les quatre menus ont été ouverts et fermés depuis l’ancienne bande claire sur ordinateur. Couverture contrôlée sur iPhone 17 Pro simulé dans les deux orientations, accès compact et fermeture par la croix vérifiés en portrait. Compilation Lune et build Rojo réussis. Retour en édition sans publication.

## 2026-11-27 — Barre du haut, Daily Rewards et Patch Notes

- Ajout des raccourcis autour du bandeau de carrière et d’un volet compact lorsque la place manque. Settings conserve sa fenêtre, Shop renvoie à l’établi et Customize présente la garde-robe et les décorations à venir. Voir [[Interface et paramètres]].
- En Play solo avec profil en mémoire, le groupe se replie, le calendrier montre les sept jours et Claim est désactivé. Le journal ouvre la dernière édition, contient trois éditions navigables et retire le point de notification après marquage dans la session. L’engrenage ouvre Settings. Chat et sac à dos sont restés activés et le contrôle d’éligibilité aux invitations a réussi. L’envoi réel d’une invitation n’a pas été essayé.
- Vérifications sur ordinateur et iPhone 17 Pro simulé. Accès compact, Shop, Customize et défilement jusqu’au septième jour vérifiés en portrait. En paysage, les sept cartes sont visibles sur une rangée après rotation. Compilation Lune et build Rojo réussis. Manette et appareil physique non essayés. Studio revenu en édition, simulateur et profil temporaire désactivés, sans publication.

## 2026-11-27 — Carnet d’idées et références

- Tri thématique des cinq captures dans [[Idées]], avec état observé dans Evil Inc., écarts et scénarios de régression issus des références. La vérification du catalogue repère une tâche dédiée à chacun des rangs sauf le rang 18.
- Statuts recoupés avec les fichiers et les essais déjà documentés. Intervention documentaire, sans nouveau playtest.

## 2026-11-27 — Refonte du registre Missions

- [[FEAT-0009 - Registre des missions]] accessible depuis le volet latéral et le raccourci du HUD. Daily, Weekly et Achievements affichent les jauges et les états réels avec le kit Evil Inc.
- Play solo sur profil en mémoire. Les deux accès, trois onglets et comptes à rebours ont été vérifiés. Track a fermé le registre et activé le guidage vers une affectation réelle. Des attributs d’essai ont montré une mission payée, une progression de 2 sur 4 et les mêmes trois jalons acquis dans Missions et Profile.
- Rendu contrôlé sur ordinateur et iPhone 17 Pro simulé en portrait et paysage. Compilation Lune et build Rojo réussis. Les récompenses continuent d’être validées par le serveur. La manette physique et un nouveau parcours complet de versement n’ont pas été testés. Studio est revenu en édition, simulateur désactivé, sans publication.

## 2026-11-27 — Menu Branch

- Ajout de Branch dans le volet partagé avec Profile et Departments. Les cinq rubriques, leurs sous-vues et les données à raccorder sont décrites dans [[FEAT-0015 - Menu Branch]].
- Play solo avec profil en mémoire. Vérification des neuf vues, de l’aide, de la fermeture au clic extérieur et des accès Profile et Departments. Le menu a répercuté un quota de 2 sur 5, un avis et un portefeuille de 1 234 E$ à partir de données d’essai serveur. Un appel de crédit direct dans le contexte MCP a été refusé. Le test d’affichage du quota a utilisé les attributs répliqués.
- Rendu vérifié sur ordinateur et iPhone 17 Pro simulé, avec ouverture de Today en portrait et de Bills et Upgrades en paysage. Les achats et le don restent désactivés. Compilation Lune et build Rojo réussis. Manette physique non essayée. Studio revenu en édition, simulateur désactivé et attribut d’essai retiré, sans publication.

## 2026-11-27 — Profil employé

- Ajout de Profile dans le volet de Departments. Les cinq onglets, les données répliquées et les emplacements en attente sont décrits dans [[FEAT-0014 - Profil employé]].
- Play solo avec profil en mémoire sur « Evil Inc. ». Ouverture depuis le volet, cinq onglets, choix This branch, fermeture par le voile et accès à Departments vérifiés. Le profil a affiché le rang 11, 75 XP et 1 234 E$ après mise à jour serveur. Le bouton Retire est désactivé.
- Rendu vérifié sur ordinateur et sur iPhone 17 Pro simulé en portrait et en paysage. Les cinq libellés tiennent dans les deux orientations. Compilation Lune et build Rojo réussis. La manette physique n’a pas été testée. Retour en édition avec le simulateur désactivé et l’attribut de profil temporaire retiré, sans publication.

## 2026-11-27 — Playtest quotas, tactile et dossiers Sales

- Studio Server & Clients, deux profils en mémoire. Horloge avancée aux transitions du jour 2, de la réunion à la fermeture. Quota Facilities à 10/10 avec cinq contributions par joueur, compteur répliqué sur les deux clients et prime de 40 E$ versée une seule fois à chacun, y compris après une tâche supplémentaire. Le cadre disputé a ouvert le mini-jeu pour le premier client et a crédité une seule réussite. Les autres tâches du quota ont été créditées via le service de tâches.
- iPhone 17 Pro simulé en paysage. Glisser reconnu comme entrée Touch, cadre redressé et réussite confirmée par le serveur.
- Sept dossiers Sales des rangs 24 à 30 joués dans Mail, Quotes et Catalog au terminal. Un choix erroné a été refusé, les réponses valides ont versé les salaires et l’XP attendus, les fenêtres se sont fermées et leurs badges ont disparu.
- Studio a détecté une manette Xbox émulée. La navigation n’a pas été validée avant l’arrêt du contrôle de la fenêtre. Aucun essai sur appareil physique, aucun enregistrement ni publication. Profils et scripts d’essai retirés et retour en édition.

## 2026-11-27 — Accès au volet Staff

- Volet replié à l’arrivée. Tab sur ordinateur et flèche tactile ouvrent le volet sur la liste Staff. Voir [[Interface et paramètres]].
- En Play solo avec profil en mémoire, Tab a ouvert Staff, refermé le volet depuis Mail et rétabli Staff à la réouverture. La flèche a ouvert puis replié le volet sur iPhone 17 Pro simulé en portrait. La manette et le paysage mobile n’ont pas été essayés. Studio est revenu en édition avec le simulateur désactivé, sans publication.

## 2026-11-27 — Volet Quota et Staff

- Remplacement du panneau des quotas par Quota et Staff, dans le style du kit Evil Inc. Activity affiche les crédits de tâches et les quotas manqués avec l’heure du bureau. Event ne s’affiche que si un événement fournit un titre. Voir [[FEAT-0013 - Journée de bureau et quotas]].
- Mail liste les tâches disponibles et mène à une cible vérifiée par le serveur via le guidage jaune. Le bouton de groupe est en attente. Staff → Missions et le registre Daily affichent les mêmes trois objectifs. Voir [[FEAT-0009 - Registre des missions]] et [[Interface et paramètres]].
- Play solo avec profil en mémoire. Quota Facilities à 1/5 après un crédit et rejet du doublon. Activity a montré le gain et le déficit de quatre tâches à 17 h. Clic dans Mail, fermeture du volet et points jaunes observés. Event testé avec des attributs temporaires. Les trois objectifs ont été vérifiés dans les deux menus sur ordinateur et/ou iPhone 17 Pro simulé en portrait.
- Lune a validé la compilation, la reprise d’une journée existante, le versement unique et le passage à la période suivante. Build Rojo réussi. Paysage mobile, manette et multijoueur non essayés. Studio remis en édition avec le simulateur désactivé, sans publication.

## 2026-11-27 — Sales, rangs 24 à 30

- Ajout de sept dossiers dans les applications du [[FEAT-0010 - Bureau personnel]]. Chaque échange avance sur réponse valide du joueur. Les rangs, les applications et les objectifs figurent dans [[Système de tâches]].
- Lune a compilé les cinq modules modifiés ou ajoutés. Les 700 dossiers générés ont abouti après vérification des montants, des réponses erronées et du rejet des étapes périmées. Un test de `DeskJobs` avec services simulés a vérifié les conditions d’ouverture, la clôture et le délai de réattribution. Build Rojo réussi.
- Studio était indisponible pour cette intervention. Le rendu sur les différents écrans, les contrôles à la manette et le versement en Play restent à vérifier.

## 2026-11-27 — Corbeille et plantes, second passage

Retours du joueur : sac toujours hors de la poubelle, anses peu satisfaisantes (deux cercles), nœud trop haut, sac neuf peu réaliste (tout grandit d'un coup), plantes : dernière coche manquante. Causes et corrections dans [[Système de tâches]].

Tests Play (Studio MCP, PC) : corbeille rendue ouverte (bord et sac visibles) ; tâche complète : déchets, anses (cible unique, anse fantôme, plastique tendu visible), nœud (sac soulevé d'environ 0,4 stud), chariot, sac neuf (pans qui s'étirent un par un, disques des coins à plat), validée ; après la tâche, sac visible à −1,17 sous le bord, liseré au bord. Vue 3D noire pendant la fin du test (Studio en arrière-plan) : orientation des coins vérifiée par les données, pas à l'image. Non testés : coche finale des plantes, tactile.

## 2026-11-27 — Retours de jeu sur Facilities

Liste du joueur traitée : sol et résidu (balai toujours propre, sol rose), corbeille (vrais déchets, dépôt trop précis, nœud trop haut, cercle jaune pulsant, sac resté hors de la corbeille), vitre (néons, éponge retirée), plantes (arrosoir infini), ordinateur (trop long), expresso (dernier segment, aiguille saccadée), tubes fluorescents (étape gauche/droite peu claire), caméras (image renvoyée à l'origine), générateur (troisième lampe), coupure de courant (trop fréquente). Causes : sol rose = le décor translucide de `Focus` touchait le sol sous la tache ; cercle jaune = anneau du guide ; sac hors corbeille = pose locale non rendue après réussite ; segments et lampe = la réussite arrivait avant le dernier instantané ; image des caméras = le serveur refusait les grands pas et renvoyait sa position.

Fichiers serveur touchés par petites retouches : `CustodialRules`, `GestureRules`, `Custodial` (arrosoir), `CleanTheFloor` (seau), `FacilitiesIncidents` (fréquence des coupures). Une autre session modifiait ces fonctionnalités en parallèle : seuls ces passages ont été commités.

Interprétation : « Restore Power s'éteint trop rapidement » compris comme des coupures trop fréquentes (délai porté à 15–25 minutes).

Tests Play (Studio MCP, PC) : Replace Fluorescent Tubes validé de bout en bout (vis qui sautent, tube tiré vers le bas, tube neuf poussé dans les douilles, molette, allumage ; +40 XP) ; Fix the Security Cameras : déplacement rapide de 200 px, l'image reste où on la lâche. Non testés en jeu : sol, résidu, corbeille, vitre, plantes, ordinateur, expresso, générateur, fréquence des coupures, tactile ; flèche de la molette (glyphe remplacé après le test, l'ancien ne s'affichait pas).

## 2026-11-27 — Huit tâches Facilities sur l'objet 3D

Conversion de `clock`, `scrub` (sol et résidu), `water`, `trash`, `squeegee`, `dust` et nouveau `feeder` (Feed the Specimens ; `station_choice` reste le panneau du courrier). Les règles serveur (`CustodialRules`, `GestureRules`) et les charges utiles existantes sont réutilisées telles quelles ; aucun fichier serveur modifié. `Focus` : recul automatique réservé aux objets muraux, lampe selon la distance, décor gênant translucide, `ctx.reframe`. `Util.tools` : barre d'outils commune.

Problèmes trouvés en test et corrigés : caméra trop haute sur la plante (recul automatique appliqué à un objet vu en plongée) ; lampe trop proche qui éblouissait le terreau ; feuilles fanées qui cachaient le terreau ; boutons d'outils sur la fiche « Current task » ; affichage de l'écran d'ordinateur (SurfaceGui) dessiné par-dessus la poussière ; poignées du sac invisibles sur la corbeille noire ; corbeille trop loin et cachée par une plante.

Tests Play (Studio MCP, PC) : Set the Wall Clocks validé (+14 XP) ; Clean the Floor validé avec rinçage du balai (+12 XP) ; Dust a Computer validé (+12 XP) ; Empty the Trash validé de bout en bout, sac, chariot, nouveau sac, installation vue de dessus (+12 XP) ; Feed the Specimens : mauvaise ration refusée (bouton rouge, message), bonne ration validée (+18 XP). Clean the Tank Glass : pulvérisateur, éponge, crachat de la créature et changements d'outil vérifiés, session expirée (limite de 3 min) pendant mes passages scriptés, non validée. Water the Plants : arrosage, coches, feuilles qui reverdissent et jauge vérifiés, arrosoir vide à 30 %, non terminée. Non testés : Clean Suspicious Residue (même module que le sol), tactile, petits écrans, rendu de l'écran d'ordinateur éteint puis rallumé, poignées jaunes du sac.

## 2026-11-27 — Pilote des tâches sur l'objet 3D

Classement Facilities validé par le joueur (10 tâches objet 3D, 7 panneaux), consigné dans [[ADR-0009 - Tâches sur l'objet 3D ou en panneau]] ; référence : vidéo d'un autre jeu (images extraites et regardées, sans le son). Pilote : `frame.luau` (repris de la version 3D d'origine, textes en anglais, boutons Kit) et `whiteboard.luau` (nouveau, cellules effaçables sur SurfaceGui locale, brosse 3D). `Focus` : cadrage d'après la boîte englobante et lampe locale.

Premier essai du cadre : cadre trop grand et niveau caché sous le bandeau du haut, coin sombre ; d'où le cadrage automatique et la lampe.

Tests Play (Studio MCP, PC, fenêtre 975 × 603) : cadre SoulPoster incliné de 12°, glisser de 240 px vers la gauche, bulle centrée, barre pleine, relâché → validé (+16 XP, +E$2), caméra rendue, cadre droit ; Erase the Plan : tableau cadré et lisible, effacement en zigzag, barre de progression, validé (+13 XP, +E$2), tableau vide. Aucune erreur console nouvelle. Non testés : tactile (glisser au doigt, boutons ◀ ▶), petits écrans, abandon par Q au milieu du geste, brosse masquée hors du tableau (changée après le test).

## 2026-11-27 — Journée de bureau : nouveaux horaires, Normal Day, corrections

Retours du joueur : l'entreprise ouvre à 7:00, vote à 7:15, clients à 8:00 ; vote seulement à partir du jour 2 ; Normal Day sans bonus ni malus (jour 1 et défaut) ; sans vote, l'horaire de la veille reste ; le menu de vote doit se fermer dès la fin du vote ; un clic rapide laissait le compteur sur une autre carte ; horloges murales décalées.

Corrections :
- Vote : le serveur limitait à une requête toutes les 0,3 s et ignorait le dernier clic, alors que le client surlignait ce clic. Le serveur accepte un vote toutes les 0,1 s et renvoie le vote retenu (attribut `MeetingVote`), que le client surligne.
- Horloges : `ClockFace` gardait la pose de repos des aiguilles dans une table à clés faibles ; Luau libérait l'entrée et la pose était relue sur l'aiguille déjà tournée, d'où des sauts d'heure. Table forte. Bug antérieur à la journée de bureau, rendu visible par l'heure réelle.
- Clients (`OfficeLife`) : arrivées seulement bureau ouvert, départ des clients présents à la fermeture.

Tests Play (Studio MCP, PC) : jour 1 démarré à 7:55 AM, Normal Day, ouvert à 8:00, aucune pop-up ; horloge du labo relevée 7 fois sur 20 s, écart < 0,2 min (avant : sauts de plusieurs heures en quelques secondes) ; « Next day step » : fermeture à 5:00 PM, jour 2 à 7:00 avec pop-up ; JOIN ; vote avec 4 clics à 50 ms (Short, Long, 24h, Long) : carte Long surlignée et « 1 vote » sur Long ; à 7:30 le menu se ferme, Long Day appliqué ; jour 3 sans vote : Long Day conservé ; carte Normal Day : « normal » en couleur neutre ; clients : 5 présents à l'ouverture, 0 vingt secondes après la fermeture. Aucune erreur console nouvelle. Non testés : tactile et petits écrans (vote à 4 cartes, plus large), plusieurs joueurs.

## 2026-11-27 — Journée de bureau, réunion, vote et quotas

`Shared/OfficeDay` (horaires, horloge lue depuis les attributs de Workspace), `Features/DayCycle` (phases, réunion, vote, ouverture et fermeture), `Features/DailyQuotas`, `Controllers/OfficeDayHud` (pop-up, vote, panneau des quotas), bandeau du haut relié à l'heure réelle, `Tasks` (bureau fermé, paie de l'horaire), `Energy` (multiplicateurs), `OfficeTime` (horloges murales), bouton Dev « Next day step ». Décisions dans [[ADR-0008 - Journée de bureau]] ; règles dans [[FEAT-0013 - Journée de bureau et quotas]]. Nouvelles règles des étoiles notées dans [[Idées]].

Bug trouvé au premier lancement : annotation de type sur un champ de table dans `OfficeDay` (erreur de syntaxe) ; corrigée.

Tests Play (Studio MCP, PC) : pop-up à 9:00 avec compte à rebours ; JOIN : +E$25 (692 → 717) et téléportation à la table de réunion ; vote à 9:15 (carte Short Day surlignée, « 1 vote ») ; résultat Short Day, ouverture à 10:00, bandeau OPEN, quotas Facilities 0/3 et Supplies 0/3 (rang 17) ; « Next day step » : fermeture à 4:00 PM, jour 2, réunion, vote sans votant → Long Day ; rang mis à 40 le temps du test (attribut seulement, rétabli à 17) : quota Accounts 6, Count Petty Cash complété → +36 E$ (29 × 1,25) et Accounts 1/6 ; bureau fermé : l'app Legal refuse avec « The office is closed. It opens at 10:00 AM. » ; panneau des quotas agrandi et déplacé à droite (il chevauchait l'onglet de gauche), revérifié. Aucune erreur console nouvelle. Non testés : tactile et petits écrans pour la pop-up, le vote et les quotas ; plusieurs joueurs (égalité, contributeurs multiples) ; prime d'un quota atteint ; journée 24 h complète ; coût d'énergie modulé (non mesuré).

## 2026-11-27 — Management (rangs 61 à 70)

`ManagementCases` (15 tâches sur les briques `DeskCases`), entrées du catalogue (département Management, `deskApp = "board"`), application Board (B) dans `DeskApps` (colonne agrandie à 7 applications), fusion dans `DeskJobs`. Base de tâches complète pour les 7 départements. Voir [[Système de tâches]].

Correction avant test : la prévision trimestrielle pouvait être négative (borne basse relevée, la feuille refuse les résultats hors 0 à 9 999).

Tests (Studio MCP) : chaque constructeur Management exécuté 200 fois côté serveur (0 erreur). En jeu : guide « open Board » ; Handle a Corporate Crisis joué jusqu'au bout avec un mauvais choix volontaire (boutons grisés, indice « People first. », réponses mélangées), puis 3 pages réussies, « FILED », pastille effacée. Aucune erreur console nouvelle. Non testés : les 14 autres tâches Management en jeu (mêmes panneaux que ceux déjà testés), tactile, icône « B » à l'écran (changée après le test, `*` trop petit).

## 2026-11-27 — HR (rangs 51 à 60)

`HRCases` (15 tâches sur les briques `DeskCases`), entrées du catalogue (département HR, `deskApp = "hr"`), application HR (&) dans `DeskApps` (colonne agrandie), fusion dans `DeskJobs` ; le texte du guide écrit « HR » en majuscules. Voir [[Système de tâches]].

Tests (Studio MCP) : chaque constructeur HR exécuté 50 fois côté serveur (0 erreur, catalogue et application cohérents). En jeu, terminal : pastille sur HR ; Calculate Vacation Days complété (16 jours, « FILED! », pastille effacée) ; Review the Benefits Package affiché (5 lignes, mémo lisible). Aucune erreur console nouvelle. Non testés : les 13 autres tâches HR en jeu (mêmes panneaux que ceux déjà testés), tactile, texte du guide « open HR ».

## 2026-11-27 — Legal (rangs 41 à 50)

`LegalCases` (15 tâches sur les briques `DeskCases`), entrées du catalogue (département Legal, `deskApp = "legal"`), application Legal (§) dans `DeskApps`, fusion dans `DeskJobs`. Voir [[Système de tâches]].

Tests (Studio MCP) : chaque constructeur Legal, Accounts et Sales exécuté 50 fois côté serveur (0 erreur, chaque identifiant présent dans le catalogue). En jeu, terminal : pastille sur Legal ; Register Invention Patents complété (575 E$, « FILED! », pastille effacée) ; Stamp Official Documents affiché (6 documents, dossiers APPROVED / DENIED / NEEDS SIGNATURE). Aucune erreur console nouvelle. Non testés : les 13 autres tâches Legal en jeu (mêmes panneaux que ceux testés), tactile. Note de test : `DeskJobs.devStart` appelé depuis la console MCP agit sur une autre copie du module ; passer par l'action Dev `startTask`.

## 2026-11-27 — Accounts (rangs 31 à 40) et pénalité des dossiers

Briques `DeskCases` (dossier avec pénalité, tri, feuille, ajustement), `AccountsCases` (15 tâches), application Ledger, panneaux `inbox`, `catalog` et `count_inventory` rendus génériques, `SalesCases` (Codex) branché sur les briques communes. Commits de Codex (Sales 24 à 30) poussés avant l'intervention. Voir [[Système de tâches]].

Tests (Studio MCP) : chaque constructeur Sales et Accounts exécuté 50 fois côté serveur (1 100 constructions, 0 erreur, montants dans la plage du clavier) ; pénalité vérifiée (trois clics rapides : mauvais, ignoré, ignoré). En jeu, terminal : Pay Company Bills affiché (dossiers Pay Now / Disputed / Not Our Lair, pastille sur Ledger), fermeture par la croix de la fenêtre ; Count Petty Cash complété (189 E$, +176 XP) ; Set Department Budgets affiché (titre et mémo). Sell Henchman Insurance (Codex) joué avant la pénalité : complété et crédité. Aucune erreur console nouvelle. Non testés : les 12 autres tâches Accounts en jeu (même mécanique que les panneaux testés), tactile.

## 2026-11-27 — Tâches de bureau en fenêtre dans le terminal

Les panneaux Mail, Catalog et Quotes s'ouvrent dans le terminal (`TaskPanel` mode fenêtre, `payload.desk`, `Workstation` reste ouvert). Bug trouvé au test : aucun glisser ni clic ne passait, car `Pointer` ignorait les entrées « traitées » et le terminal est une interface ; correction : clics acceptés dans une `AppWindow`. Voir [[Système de tâches]].

Tests Play (Studio MCP, Dev Tool, PC) : Mail, 6 e-mails rangés dans la fenêtre, +120 XP, fenêtre refermée, bureau toujours ouvert, pastille effacée ; Catalog, 3 prix ajustés, publication, +125 XP ; Quotes, 2 325 E$ (3 100 − 25 %), +130 XP. Aucune erreur console nouvelle. Non testés : tactile et petits écrans en mode fenêtre, fermeture par la croix de la fenêtre.

## 2026-11-26 — Bandeau de carrière et pauses des employés

- Bandeau en bois et laiton sur deux rangées. Le jour, l’heure, les étoiles, la jauge jaune et l’ouverture sont des valeurs fixes de maquette. La carrière suit le rang, le titre et l’XP du joueur. Les segments remplacent le nombre dans la jauge d’énergie. Voir [[Interface et paramètres]] et [[FEAT-0012 - Énergie]].
- Play solo avec profil en mémoire. Le passage de 0 à 25 XP a rempli la moitié de la jauge de rang 1. Le masquage du bandeau et de l’accès aux missions a été vérifié. Rendu contrôlé sur ordinateur et sur iPhone 17 Pro simulé en portrait et en paysage, avec déplacement du bouton Missions pour dégager l’onglet de navigation.
- Les quatre employés sont entrés dans la salle de pause. Des pauses assises et des retours au poste ont été observés, ainsi que la préparation d’un café et la tasse tenue par Felix. Voir [[FEAT-0011 - Employés et visiteurs]].
- Compilation Lune et build Rojo réussis. Le test à plusieurs joueurs et la manette physique restent à faire. Studio est revenu en édition avec le simulateur désactivé, sans publication.

## 2026-11-26 — Énergie et salle de pause

- Retrait du panneau de l’accueil, du quota et de la prime de succursale. Les files de visiteurs sont toujours présentes. Le portefeuille affiche la jauge de [[FEAT-0012 - Énergie]].
- Play solo avec profil en mémoire. Vérification du passage de 100 à 90 après le crédit d’une tâche, du rejet d’une occurrence répétée et des vitesses de récupération debout et assis. Contrôle de la jauge et du salaire de base sur le client bureau.
- Deux fontaines dans l’open space et machine à café existante dans la salle de pause. En Play, les interactions natives ont accordé 10 et 70 points. Un second verre depuis l’autre fontaine et un second café ont été refusés pendant leurs délais respectifs. Les deux boissons ont de nouveau été disponibles après l’attente.
- Compilation Lune, build Rojo et contrôle des wikilinks réussis. Mobile, manette physique et multijoueur non essayés pendant cette session solo. Retour en mode Edit sans publication.

## 2026-11-26 — Déplacements et apparence des PNJ

- Groupes de collision dédiés aux PNJ et aux personnages. L’animation de marche suit le déplacement réel des employés et la sortie du siège reprend depuis l’emplacement où ils se sont installés. Les dialogues passent par les bulles natives de Roblox. Voir [[FEAT-0011 - Employés et visiteurs]] et [[Architecture technique]].
- Dix tenues de bureau chargées sur des rigs R15 dans Studio. En Play solo, des visiteurs fictifs et des visiteurs aux traits d’amis ont occupé les files. Six minuteurs de 180 secondes, la plainte et le départ à l’échéance ont été vérifiés.
- Les quatre employés ont changé de position de 18 à 43 studs pendant l’observation et ont repris leur siège. Groupes de collision contrôlés pour les joueurs, les PNJ et le décor. Bulles vérifiées visuellement et via l’événement natif côté client.
- Compilation Lune et build Rojo réussis. Les essais mobile et multijoueur restent à faire, le scénario exécuté ici étant un Play solo. Retour en mode Edit sans publication.

## 2026-11-26 — Employés et visiteurs

- Quatre employés fictifs avec grade, activité, travail assis, déplacements et conversations. Quatre postes sont réservés dans l’open space. Deux files de trois visiteurs devant le comptoir, avec départ après expiration. Voir [[FEAT-0011 - Employés et visiteurs]] et [[TASK-0018 - Coopération et PNJ]].
- Play solo sur le place « Evil Inc. ». Quatre employés observés assis puis en déplacement, échanges entre collègues et salutation personnalisée observés. Six visiteurs ont occupé les deux files. Les échanges, la plainte et la sortie après expiration ont été observés. Les trois couleurs de jauge et le minuteur à zéro ont été contrôlés à partir de valeurs temporaires côté client. L’orientation vers le comptoir et l’exclusion des postes réservés de l’attribution joueur ont été vérifiées.
- Compilation Lune, build Rojo et contrôle des liens réussis. Le rendu mobile et les performances à huit joueurs restent à mesurer. Retour en mode Edit sans publication.

## 2026-11-26 — Bureau personnel

- Attribution aléatoire parmi les postes libres de l’open space, plaque au titre de rang et au compte Roblox, repère personnel et terminal au fond Evil Inc. Voir [[FEAT-0010 - Bureau personnel]].
- Dans Studio, deux clients ont reçu des postes distincts. Le départ de l’un a effacé sa plaque et libéré son poste. Le terminal du titulaire s’est ouvert avec E à proximité, tandis que la demande à distance a été refusée. « Log Off » et Q ont fermé le terminal. La plaque a réagi à une modification temporaire du rang et a été contrôlée visuellement après la pose du support.
- Le bureau du terminal a été contrôlé sur PC et iPhone 17 Pro simulé en portrait. Manette physique non testée. Compilation Lune, build Rojo et contrôle des liens réussis. Le place est revenu en mode Edit sans publication.

## 2026-11-26 — HUD de portefeuille

- Solde du profil déplacé du bloc carrière vers le portefeuille, en bas à gauche sur bureau et sous le bloc carrière sur mobile. Badge conditionnel pour la prime du [[FEAT-0007 - Dossier de succursale]] et emplacements « Soon » pour la trésorerie et l’énergie. Voir [[Interface et paramètres]].
- Play solo sur le place « Evil Inc. ». Solde du profil observé, format d’un grand montant et cycles d’affichage du badge vérifiés avec attributs temporaires côté client. « Hide HUD » et la restauration après fermeture de Settings testés. Rendu contrôlé sur bureau et iPhone 17 Pro simulé en portrait et paysage. La manette physique n’a pas été testée. Studio est revenu en mode Edit et le simulateur a été rétabli.
- Compilation Lune, cycle serveur de la prime de trois tâches à zéro en mémoire et build Rojo réussis.

## 2026-11-26 — Finitions de Departments et Settings

- Voile commun, fermeture au clic extérieur, clic sonore fixe et casque Sales redessiné avec un fond transparent. Voir [[Interface et paramètres]].
- Play solo sur le place « Evil Inc. ». Les deux voiles ont les mêmes dimensions, la même couleur et la même transparence. La croix et les clics extérieurs ferment chacun avec un seul son SFX. Les clics sur le cadre laissent les deux menus ouverts. Dans Settings, un changement de repères est revenu à sa valeur initiale après fermeture extérieure, sans appliquer. Le casque Sales a été contrôlé dans le menu.
- Compilation Lune et build Rojo réussis. Tactile et manette non retestés pour ces finitions. Retour en mode Edit sans publication.

## 2026-11-26 — Refonte du registre Departments

- Le registre réutilise le kit de Settings et les assets `EI_*`. Le catalogue alimente la liste de tâches par rang. L’affectation reste validée par la carrière côté serveur. Voir [[FEAT-0002 - Departments]] et [[TASK-0010 - Kit UI et HUD]].
- Play solo sur le place « Evil Inc. », avec le profil Studio séparé. Menu ouvert et fermé à la souris. Sales a affiché « Closed » et « Rank 21 required ». Supplies a affiché « Open to you » et « Claim Department » avec un rang d’essai côté client. Le serveur a refusé la demande pour le profil réel de rang 10.
- Mise à jour de l’état « Claimed » après réponse serveur positive et affichage de cinq scores plus « You » vérifiés avec des données temporaires dans la session Play. Aucun test d’affectation persistante ou de classement global publié.
- Rendu vérifié sur bureau et en simulation iPhone 17 Pro, portrait et paysage. En portrait, contrôle des blocs de texte et du défilement disponible. Manette physique non testée. Compilation Lune et build Rojo réussis. Retour en mode Edit sans publication.

## 2026-11-26 — Rangement des skills Roblox

- Retrait du lot imbriqué de 29 skills `roblox-brain` et de son lockfile. Le catalogue du dépôt utilise `.agents/skills` depuis la racine Git.
- Guides de physique, de personnages et d’UI adaptés depuis `awesome-gamedev-agent-skills` au commit `c6ca6c41c839b68319ffc08430b99ab768debc32`. Le guide UI conserve les règles du projet sur les états métier, le focus et les transitions. Les guides déjà en place restent les points d’entrée pour Luau, ProfileStore et la sécurité des remotes.
- Vérification des noms de skills, des renvois locaux et du diff Git. Aucun playtest, car le changement concerne les guides de développement.

## 2026-11-26 — Refonte Custodial

- Les quatre parcours sont validés par les règles serveur de [[Système de tâches]]. Les mini-jeux partagent le focus. Le serveur suit l’eau disponible, l’état des surfaces et le sac réservé à chaque porteur.
- Play solo Roblox Studio MCP, sur le profil Studio séparé. Sol : maintien immobile sans usure, balayage et rinçage puis crédit. Corbeille : déchets, poignées, extraction et sac équipé sans crédit, dépôt au chariot et prise au rouleau avec E, pose des quatre bords et crédit final. Le chemin jusqu’au chariot a été calculé et l’avatar a été repositionné entre les stations pour l’essai.
- Arrosage : prise et remplissage au robinet, flaque créée puis retirée à l’éponge, parcours complet crédité. Vitre : trois outils jusqu’à la fin, crédit observé. Les captures ont servi à dégager la vue sur la terre du pot et à libérer les bords de la vitre des commandes.
- Compilation et tests Lune des quatre validateurs réussis, ainsi que le build Rojo. Les avertissements Studio déjà connus sur l’asset 203785492 et le plugin Determinant restent visibles. Le trajet complet à pied, la pose de portage en marche, le tactile et la concurrence à deux joueurs restent à tester. Retour en mode Edit, aucune publication. Voir [[FEAT-0001 - Clean the Floor]] et [[FEAT-0006 - Entretien Custodial]].

## 2026-11-26 — Quatre nouvelles tâches de bureau

- Les stations et leurs prompts sont générés au démarrage depuis la géométrie Studio. Le tableau réutilise le calcul de couverture de la vitre. Nourrissage et tri partagent le même contrat de choix serveur. La livraison vérifie le porteur et sa caisse équipée. Voir [[Système de tâches]].
- Studio MCP, Play solo avec le profil Studio séparé : une réussite et un crédit observés pour chacune des quatre tâches. Nouveau passage à la souris sur le tableau après correction du rendu. Le mauvais casier est refusé. La portion trop grande affiche le gonflement des trois spécimens sans crédit supplémentaire. Prise et dépôt de caisse vérifiés avec E lors des essais. Le calcul de chemin relie le Stockage au distributeur (58 points), et la livraison a été testée en repositionnant l’avatar près de l’arrivée.
- Lune : compilation, couverture du tableau, régression de la vitre à deux passages, choix des portions et casiers, catalogue de 13 tâches. Build Rojo réussi. Avertissements Studio déjà connus sur l’asset 203785492 et le plugin Determinant.
- Trajet complet à pied, tactile, manette et concurrence à deux joueurs non testés. Studio est revenu en mode Edit. Aucune publication. Voir [[FEAT-0004 - Tableau et terrarium]] et [[FEAT-0005 - Premières tâches Supplies]].

## 2026-11-26 — Validation et crédit des tâches

- Le serveur recalcule la pression de la chaudière, l’arrosage et l’éponge, le nettoyage de la vitre, le dépoussiérage et les trois phases de la corbeille à partir d’entrées bornées. Clean the Floor conserve son frottement vérifié côté serveur et utilise la tache comme occurrence.
- Compilation de `src` et essais déterministes avec Lune réussis. Cinq parcours de geste et cas de soupape, de débordement récupéré, de traces à deux passages et de dépôt hors chariot. Profil simulé avec refus d’un doublon, refus sans profil actif, reprise avec profil actif et signal après mise à jour de tous les compteurs. Build Rojo 7.7.1 réussi.
- Inspection Studio MCP en mode Edit du place Evil Inc. et de `Workspace.Office` : 16 corbeilles, 41 plantes, 3 panneaux et 24 ordinateurs taggés. Les pièces attendues par les validateurs sont présentes.
- Gestes à la souris et au tactile en jeu, deux clients sur le même incident, réseau dégradé et persistance réelle non testés sur cette révision. Le place cloud a été utilisé en lecture seule et aucun playtest n’y a été lancé. Voir [[Système de tâches]] et [[ADR-0005 - Validation et crédit des tâches]].

## 2026-11-26 — Applications du terminal et premières tâches Sales

`DeskJobs` (attribution, remote `DeskTask`, vérifications serveur), `DeskApps` sur le terminal existant (une ligne ajoutée à `Workstation.luau`), règles `inbox` et `catalog`, panneaux `inbox`, `catalog`, `quote` (mode devis de `count_inventory`). Voir [[Système de tâches]] et [[FEAT-0010 - Bureau personnel]].

Tests Play (Studio MCP, compte développeur, Dev Tool) : tâche confiée (notification, fiche « Sort the Inbox — Use your computer and open Mail »), terminal ouvert au poste, pastille sur Mail ; tri des 6 e-mails, +120 XP ; Catalog, 3 prix ajustés, publication, +125 XP ; Quotes, total 1 065 E$ (1 420 − 25 %) accepté, +130 XP. Aucune erreur console nouvelle. Non testés : attribution automatique (rang 21 requis, profil de test au rang 13), refus d'une mauvaise application ou hors du poste, mauvais classement ou mauvais prix, tactile.

## 2026-11-26 — Six tâches Supplies (rangs 13 à 20)

Catalogue, règles `packOrder`, `weigh`, `count`, `secretShipment`, postes du Stockroom, moteur de transport `setupCarry`, panneaux `pack_order`, `weigh`, `count_inventory`, `secret_shipment`. Voir [[Système de tâches]].

Tests Play (Studio MCP, compte développeur) : Weigh (refus à 0 kg, 25 kg scellé, +66 XP) ; Count (14 canettes, +80 XP) ; Pack (canard intrus renvoyé, 3 objets, scotch, +64 XP) ; Unload (3 voyages, +76 XP, après correction des prompts superposés) ; Classified (alarme en courant, puis livraison à pied, +90 XP) ; Secret Shipment (3 phases enchaînées, « SHIPPED! », passage au rang 13 sur le profil Studio). Aucune erreur console nouvelle. Non testés : apparition naturelle, abandon par la croix des transports, tactile, refus sous les rangs (compte développeur exempté).

## 2026-11-26 — Deliver Internal Files et Inspect Suspicious Packages

Catalogue (Supplies 12 et 15), stations `setupFiles` et `setupPackage` dans `OfficeJobs`, règle `GestureRules.package`, panneau `package.luau`. Voir [[Système de tâches]] et [[Idées]].

Tests Play (Studio MCP, compte développeur, Dev Tool) : dossiers pris (outil, notification, fiche « Deliver Internal Files », chemin), remise au poste tiré, crédit observé (+60 XP), chemin et fiche effacés. Colis : balayage au stéthoscope jusqu'à trouver le bruit (croix affichée), découpe complète, contenu révélé, crédit observé (+70 XP, +10 E$, passage au rang 12 sur le profil Studio). Correction : le tampon masquait le texte du contenu, révélation déplacée sous le colis (non revérifiée en jeu). Aucune erreur console nouvelle. Non testés : abandon par la croix, glissade hors du scotch, refus sous les rangs 12 et 15 (compte développeur exempté), tactile.

## 2026-11-26 — Repair the Blast Doors et Calibrate the Backup Generator

Catalogue, règles `GestureRules.blastDoor` et `GestureRules.generator`, porte blindée et groupe électrogène dans `OfficeJobs`, panneaux `blast_door.luau` et `generator.luau`. Voir [[Système de tâches]] et [[Idées]].

Tests Play (Studio MCP, Dev Tool) : porte blindée, 6 coups de pompe, code 4762 accepté, porte relevée, crédit observé (+48 XP, +7 E$). Générateur : panneau affiché (cadrans, zones qui dérivent, curseurs) ; règle serveur testée directement : suivi parfait verrouillé en 1,5 s, curseurs immobiles jamais verrouillés en 20 s, saut de curseur ignoré. Partie complète à la souris non jouée (suivi continu impossible avec l'outil de test). Aucune erreur console nouvelle. Non testés : apparition naturelle, tactile, refus sous les rangs 9 et 10, légende du panneau de la porte (affiche la pièce voisine selon l'emplacement).

## 2026-11-26 — Fix the Security Cameras

Catalogue, règle serveur `GestureRules.cameraAlign`, 6 caméras et station dans `OfficeJobs`, panneau `camera_align.luau`. Règles proposées pour la note de l'entreprise consignées dans [[Idées]]. Voir [[Système de tâches]].

Tests Play (Studio MCP, Dev Tool) : 6 caméras créées ; panneau ouvert (image décalée de 0,79 / 0,44 et inclinée de 21,6°), recentrage et redressement à la souris, signal verrouillé, crédit observé (+44 XP, +6 E$). Correction : le Dev Tool plaçait le joueur hors du bâtiment ; le repère regarde désormais le centre de la pièce (joueur placé dans la Break Room au test suivant). Aucune erreur console nouvelle. Non testés : apparition naturelle, accessibilité du prompt dans chaque coin, tactile, refus sous le rang 8.

## 2026-11-26 — Coût énergétique de la course

`Services/Energy` : course détectée par la vitesse réelle au sol côté serveur, perte de 2/s sans récupération ; `Sprint` bloqué à 0 d'énergie. Voir [[FEAT-0012 - Énergie]].

Tests Play (Studio MCP, PC) : vitesse vue par le serveur 22,0 pendant la course, énergie 100 → 92 en quelques secondes de course ; à l'arrêt complet, 95 → 99 en 4 s (+1/s). Un premier essai contre un mur n'a rien consommé (pas de déplacement réel), comportement attendu. Non testés : course jusqu'à 0, mobile, effet des boissons pendant la course.

## 2026-11-26 — Vitesse de marche et sprint

`GameConfig.Movement`, `StarterPlayer.CharacterWalkSpeed` = 18 (Rojo), contrôleur `Sprint`, ligne de commande dans les Paramètres. Voir [[Interface et paramètres]].

Tests Play (Studio MCP) : PC, marche 18 ; Shift + W, vitesse 22 (vitesse mesurée 22,0) et champ de vision 70 → 78 ; Shift relâché, retour à 18 et 70. Simulateur iPhone 7 : bouton RUN à côté du saut (50 px), appui = vert, vitesse 22 et champ de vision 78. Aucune erreur console nouvelle ; simulateur remis par défaut. Non testés : manette (L3), sprint pendant le mode focus (vitesse gelée attendue), vrai téléphone. Le place n'est pas enregistré (la propriété CharacterWalkSpeed y a été synchronisée par Rojo).

## 2026-11-26 — Échelle des HUD selon l'écran (référence 1920 × 1080)

`CopperKit.desktopScale` appliqué au bandeau, au portefeuille, au bouton Missions et à l'onglet Departments. Correction en cours de test : le premier calcul utilisait la zone du ScreenGui (sans la barre Roblox) et donnait 727 px au lieu de 770 en 1080p ; il lit désormais la taille de la caméra.

Tests Play (simulateur Studio, appareils personnalisés) : 1920 × 1080, bandeau 768 px (0,40 de la largeur), portefeuille 299 px ; 1200 × 740, bandeau 481 px (0,40 de la largeur), mêmes proportions que la capture de référence ; aucune erreur console nouvelle ; simulateur remis par défaut. Non testés : écran 4K, réglage de taille d'interface modifié, re-vérification mobile après ce changement (seul le bouton Missions y prend le facteur tactile).

## 2026-11-26 — Revue d'échelle des HUD sur mobile

Cause de la bascule signalée : la disposition tactile suivait `PreferredInput`, qui passe à `KeyboardAndMouse` dès qu'on se déplace au clavier dans l'émulateur. Règle commune `CopperKit.touchLayout` (appareil tactile + entrée tactile ou petit écran), conforme au Skill roblox-ui (composition selon la taille d'écran). Bulles trop grandes : nouveau contrôleur `BillboardScale` (facteur petit côté / 720, 0,55 à 1) et taille du bubble chat. Voir [[Interface et paramètres]].

Tests Play (Studio MCP) : iPhone 7 paysage, bulle de tâche 46 → 25 px (contenu 40 → 22 px), bubble chat 16 → 11 ; déplacement au clavier (W) : `PreferredInput` passe à KeyboardAndMouse et la disposition reste mobile ; PC 1615 × 963 : bulles 46 px, bandeau complet, bubble chat inchangé ; aucune erreur console nouvelle ; simulateur remis par défaut. Non testés : vrai téléphone, titres au-dessus des têtes dimensionnés en studs (non concernés), manette.

## 2026-11-26 — Clear the Paper Jam et Replace Fluorescent Tubes

Catalogue, règles serveur (`GestureRules.paperJam`, `GestureRules.fluorescent`), stations `OfficeJobs` (photocopieuse et plafonnier au hasard) et panneaux `paper_jam.luau`, `fluorescent.luau`. Voir [[Système de tâches]] et [[Idées]].

Tests Play (Studio MCP, PC, Dev Tool) : photocopieuse, trappe ouverte, traction trop rapide déchirée par le serveur (message et morceau arraché), puis traction lente jusqu'au bout, crédit observé (+36 XP, +5 E$). Plafonnier : 2 × 3 tours de vis, capot tombé, quart de tour, tube neuf posé, quart de tour retour, « LIGHTS ON! », crédit observé (+40 XP, +6 E$). Aucune erreur console nouvelle. Non testés : apparition naturelle (délais aléatoires), visibilité du clignotement en jeu, tactile, refus sous les rangs 6 et 7, réseau dégradé (seuil de déchirure). Crédits versés sur le profil Studio.

## 2026-11-26 — Tests mobiles des HUD (petit téléphone, tablette, portrait)

Simulateur Studio, Play, entrée tactile. iPhone 7 (667 × 375) : correct. Galaxy A06 (705 × 338) : onglet Departments sur le bas du bouton Missions, corrigé (placé sous le bouton Missions réel, recalé à chaque changement d'écran). iPad Pro 13 (1375 × 1032) : HUD minuscules, corrigé par `CopperKit.touchFactor` (jusqu'à × 1,8). iPhone 17 Pro portrait : portefeuille trop grand et bandeau minuscule, corrigé (facteur sur le plus petit côté, bandeau au-dessus du stick et du saut). Captures finales sans chevauchement, aucune erreur console nouvelle ; simulateur remis par défaut. Remarque : le bouton Missions garde sa taille fixe sur tablette. Non testés : manette, consoles, tablette en portrait.

## 2026-11-26 — HUD sur mobile et bandeau remonté sur PC

`CareerHud` : variante tactile compacte en bas au centre et bandeau remonté au niveau des boutons Roblox sur PC large ; `WalletHud` : coin haut gauche réduit en tactile ; `Departments` : onglet abaissé en tactile. Voir [[Interface et paramètres]].

Tests Play (Studio MCP) : PC 1615 × 963, bandeau aligné sur le bouton Paramètres ; simulateur iPhone 17 Pro paysage (750 × 381, entrée tactile), portefeuille et Missions en haut à gauche, bandeau compact entre le stick et le saut, onglet Departments sans chevauchement après correction ; aucune erreur console nouvelle ; simulateur remis par défaut. Non testés : portrait, tablette, petits téléphones (Galaxy A06), manette, PC étroit (bandeau non remonté).

## 2026-11-26 — Bandeau du haut d'après la maquette

`Client/UI/CareerHud.luau` redessiné (770 × 133) d'après la maquette fournie ; primitives extraites dans `Client/UI/CopperKit.luau`, que `WalletHud` utilise aussi (rendu inchangé). Jour, heure, étoiles et OPEN restent des valeurs de maquette ; rang, titre et XP suivent les attributs du joueur. Voir [[Interface et paramètres]].

Tests Play (Studio MCP, bureau) : bandeau centré en haut, rang 10, Head of Facilities, 228/341 XP et barre à 67 %, capture comparée à la maquette puis textes agrandis ; portefeuille identique après la factorisation ; aucune erreur console nouvelle. Non testés : écrans étroits et tactile (réduction par UIScale), état CLOSED, rang maximal, titres longs (tronqués).

## 2026-11-26 — HUD du portefeuille d'après la maquette

`Client/UI/WalletHud.luau` redessiné en Frames (sans image) pour reproduire la maquette fournie : octogones cuivre et bois, ligne Wallet verte à rayures, badge « $ », pastille dorée du solde, Company funds « Soon », jauge Energy à 10 segments. Placement, échelle tactile, masquage du HUD et couleurs de la jauge inchangés. Voir [[Interface et paramètres]].

Tests Play (Studio MCP, bureau 1615 × 963) : panneau affiché en bas à gauche (300 × 152), solde E$187 et jauge pleine, capture comparée à la maquette puis tailles de texte agrandies ; aucune erreur console nouvelle. Non testés : tactile portrait et paysage, échelle d'interface modifiée, solde à 5 chiffres ou plus, jauge basse (couleurs ambre et rouge).

## 2026-11-26 — Registre des missions et jalons de carrière

[[FEAT-0009 - Registre des missions]] relie le crédit de tâche, la progression personnelle et le portefeuille. Rotation déterministe de deux variantes par période. Le profil v4 conserve les progrès et applique les primes dans le même rappel que le salaire et l’XP. Les trois jalons de carrière utilisent le total des tâches et le rang existants.

- Studio sur profil vierge fictif. Treize crédits de tâches Facilities ont versé 44 E$ au total, soit 26 E$ de salaires, 6 E$ de primes du dossier, 3 E$ pour Daily et 9 E$ pour Weekly. La treizième tâche n’a pas redéclenché le versement Weekly.
- Règles testées de part et d’autre du lundi minuit UTC avec les deux variantes. Les anciennes tâches disparaissent des périodes courantes et la première tâche suivante repart de zéro.
- Ouverture du registre et navigation Daily, Weekly et Career à la souris. Vérification du panneau final sur iPhone 13 simulé en portrait, sans débordement du texte.
- Les crédits de l’essai ont utilisé le point d’entrée du service Tasks via DevTools. La découverte de la mission en jeu libre, la reconnexion sur une clé fictive v4 et la navigation à la manette restent à tester. Studio est revenu en Edit et l’attribut de profils fictifs a été retiré.

## 2026-11-26 — Première dépense sur l’établi de Maintenance

Les huit captures et la vidéo de 62,4 s sont maintenant disponibles. La lecture par séquences, dont les déplacements, le tableau et la déchiqueteuse, est consignée dans le [[GDD]]. Le contraste entre prix affiché, achat et équipement observé dans la personnalisation a guidé le comptoir physique de [[FEAT-0008 - Finitions de balai]]. Les prix suivent les gains propres à Evil Inc.

| Scénario testé sur profils en mémoire | Résultat |
| --- | --- |
| Achat sur l’établi | À 0 E$, message de manque de 8 E$. Quatre tâches créditées par le service donnent 9 E$. Maintenir E sur Archive Green débite 8 E$. Une nouvelle activation laisse le solde à 1 E$. |
| Équipement | Revenir à Standard Issue puis rééquiper Archive Green recolore le balai tenu. Le panneau de la tache présente le manche vert, la tête laiton et les poils prévus. La finition est encore sélectionnée après réapparition du personnage. |
| Migration et départ, deux clients Studio | Le second client charge un profil v2 préparé dans le store fictif. Rang 4, 11 XP, 17 tâches, réglage muet et 25 E$ conservés en v3. Achat de Signal Lacquer au comptoir, solde de 7 E$. Le premier client garde son propre équipement. Après départ du second, lecture puis réouverture de sa clé fictive avec 7 E$, la propriété et la sélection. |
| Râtelier | Depuis un angle où la caméra masquait le prompt, le personnage avait la ligne de vue au manche. Après correction, E délivre le balai depuis cette position. |
| Implantation | Les échantillons ont été resserrés après détection d’une intersection avec les classeurs de l’établi. Le dernier contrôle spatial des trois socles renvoie zéro chevauchement avec le décor. |

Le simulateur iPhone 13 a affiché les textes du prompt en portrait (388 × 762). Le maintien à la souris sur le bouton généré en simulation mobile n’a pas déclenché l’achat. Un essai au doigt sur appareil et à la manette reste à faire. La capture Studio a rendu le HUD sur fond uni, y compris au spawn. Le cadrage et l’éclairage de l’établi restent à valider visuellement. Aucun achat en Robux ni écriture de profil de production.

**Relais Supplies.** Deux clients de rang 11 ont activé le prompt sur le même stock Evil Cola. Un seul a reçu la caisse. Son départ a réouvert le stock. Le deuxième a pris la nouvelle caisse et a livré au distributeur pour 4 E$, 20 XP et une tâche comptée. Aucun paiement au ramassage. Le test a placé les personnages aux postes et utilisé les prompts du jeu. Il ne mesure pas la marche entre les salles. Voir [[FEAT-0005 - Premières tâches Supplies]].

Les sessions sont arrêtées, les deux jeux de scripts temporaires retirés, l’attribut de profils fictifs effacé et Studio revenu en Edit. Aucun enregistrement cloud ni publication.

Le build Rojo final réussit. Les 70 sources compilées avec Lune correspondent aux 70 scripts Rojo du place en mode Edit après normalisation des fins de ligne. Les 310 wikilinks du Vault relevés hors blocs de code ont une cible.

## 2026-11-26 — Premier quota de succursale

**Audit.** Le dépôt Rojo et le place Evil Inc. en mode Edit présentaient les mêmes 65 sources Luau avant modification. La carte V3, le comptoir de réception, le spawn face au comptoir, les salles et le matériel des métiers ont été retrouvés dans Studio. Le catalogue comprend douze tâches Facilities et deux Supplies. Trois tâches Facilities sont accessibles au rang 1. Les sept départements ont des rangs et des titres mais cinq attendent encore leur premier travail dans le catalogue. Le profil v2, le crédit de tâches, le guidage et le kit Settings/Departments offrent déjà les bases de la première prise de poste.

**Référence.** La présentation publique de Bloxian Business décrit la gestion coopérative d’une agence, les tâches, événements et améliorations. La pièce jointe disponible contient le brief seul. La comparaison porte sur la boucle annoncée par le créateur. La mise en scène, les contrôles et les valeurs de progression de la référence n’ont pas été observés en jeu. [Fiche Roblox de Bloxian Business](https://www.roblox.com/games/74551849914757/Bloxian-Business)

**Livraison.** [[FEAT-0007 - Dossier de succursale]] et [[ADR-0007 - Quota local de succursale]]. Une prime limitée donne un objectif collectif aux interventions déjà jouables. Le tableau réutilise le comptoir de réception et le HUD affiche les mêmes compteurs. Les gains restent attachés au joueur. Les repères du département suivent le rang. Les reçus peuvent revenir à la ligne sur téléphone et le bouton de promotion propose « Join » en anglais. [[Roadmap]] actualisée avec les dépendances et critères de sortie.

| Essai sur profils en mémoire | Résultat observé |
| --- | --- |
| Solo, service de crédit | Identifiant inconnu refusé. Trois occurrences du même travail ne suffisent pas à ouvrir la prime. La répétition d’une occurrence ne paie rien, y compris pendant la prime. |
| Solo, geste réel | Doseur lancé par le Dev Tool. Un mauvais choix laisse le solde à 14 E$. Le clic sur la ration prescrite verse 4 E$ (3 + 1), inscrit la septième tâche et ouvre le mémo 002. |
| Deux clients simulés, même serveur | Refus Supplies au rang 1. Une occurrence présentée depuis deux appels serveur concurrents paie une fois. Six tâches à 2 E$ de base paient 15 E$ cumulés. Chaque client confirme son HUD au départ, à l’ouverture de la prime et au renouvellement. |
| PC et simulateur iPhone 13 portrait | Tableau lisible depuis l’accueil, pièce sans collision, quatre textes contenus dans le cadre. Sur viewport 388 × 762, texte du HUD et reçu de prime contenus. Quatre repères actifs au rang 1, aucun au-dessus du rang. Le réglage Hide HUD masque le suivi. |
| Vérification du dépôt | Les 67 sources de `src` compilent avec Lune et correspondent au place en mode Edit après normalisation des fins de ligne. Le build Rojo racine passe. Selene, StyLua et luau-analyze n’étaient pas disponibles sur le PATH. |

Studio est revenu en Edit. Les scripts de test temporaires et l’attribut de profils fictifs ont été retirés. Aucun enregistrement cloud ni publication. La console a aussi signalé un type d’asset incompatible pour `203785492` et une attente de `ChatRE` dans le plugin Determinant. Leur origine détaillée reste à qualifier. La manipulation tactile réelle, la manette, les gestes concurrents sur une même station et la durée du premier dossier en conditions de découverte restent à vérifier.

## 2026-11-26 — Clean Suspicious Residue

Nouvelle tâche Facilities de rang 6, variante de Clean the Floor : entrée `TaskCatalog`, apparition et rendu serveur, panneau vert avec bulles, lancement par le Dev Tool. Voir [[Système de tâches]] et [[Idées]].

Tests Play (Studio MCP, solo) : lancement par le Dev Tool (`DevAction startTask`), panneau ouvert avec E (pastilles vertes, bulles, consigne anglaise), balai encrassé puis rincé au seau, nettoyage complet joué à la souris, crédit observé (+34 XP, +5 E$). Aucune erreur console nouvelle. Non testés : apparition naturelle au Laboratoire (le résidu testé est apparu en Branch Management, cas des 25 % hors zone), chemin vers le balai depuis un résidu, refus sous le rang 6, tactile, manette, deux joueurs. Le crédit a été versé sur le profil Studio.

## 2026-11-26 — Textes du jeu en anglais

Environ 235 chaînes traduites dans `src` (client, serveur, `TaskCatalog`, messages console) et 10 textes de la map en mode Edit (affiches, slogans, plan du tableau, panneaux Laboratory et réacteur). Le panneau du courrier détecte désormais le titre « MAIL ». Les clés de zone restent en français, leurs libellés affichés sont en anglais. Règle ajoutée à `AGENTS.md`. Voir [[ADR-0006 - Textes du jeu en anglais]].

Incident pendant l'intervention : vers 16 h 05, la sauvegarde de dossiers OneDrive (compte Efrei) a déplacé le Bureau, projet compris, vers `OneDrive - Efrei\Bureau`. Aucun fichier perdu : copie de secours, comparaison fichier par fichier, sauvegarde du Bureau désactivée par l'utilisateur, projet remis sur le Bureau. Il reste dans `OneDrive - Efrei\Bureau\Roblox_Project` 1 086 doublons, tous présents sur le Bureau.

Tests Play (Studio MCP, solo) : tous les prompts du monde en anglais (19 libellés relevés) ; parcours Clean the Floor sans balai avec notification, fiche « CURRENT TASK » et consigne en anglais (capture) ; balayage des textes du PlayerGui : seuls 2 faux positifs (« × », code « LE » de Legal) ; aucune erreur console nouvelle. Non testés : chaque panneau ouvert un par un après traduction (textes vérifiés dans le code), menus Paramètres et Departments ouverts, tactile et manette. La place modifiée en mode Edit n'est pas enregistrée.

## 2026-11-26 — Fiche de guidage et masquage des bulles

Remote `TaskGuideCancel`, `Guide.show` enrichi (`taskId`, `step`, `onCancel`), consignes et abandons branchés dans TrashRoute, CleanTheFloor, Custodial (arrosoir) et OfficeJobs (Evil Cola). Fiche en haut à droite dans `Controllers/Guide.luau`, bulles masquées par `Markers` via l'attribut local `Guiding`. Voir [[Système de tâches]].

Tests Play (Studio MCP, solo) : fiche affichée par un guidage serveur (Empty the Trash) ; 0 bulle sur 8 visible pendant le guidage ; clic sur la croix → `onCancel` exécuté côté serveur, points, repère et fiche retirés, bulles revenues (9/9). Parcours réel Clean the Floor sans balai : message, fiche « Clean the Floor / Prends un balai au râtelier de la Maintenance », croix fonctionnelle. Aucune erreur console liée. Non testés : abandon en cours de route pour la corbeille, l'arrosoir et Evil Cola (même mécanisme, non joués), reprise du balai après abandon (le prompt du râtelier ne s'est pas déclenché pendant l'essai, rendu 3D absent dans la capture), tactile, manette, deux joueurs.

## 2026-11-26 — Toutes les tâches en panneaux

Panneaux réécrits : scrub, water, squeegee, dust, frame, clock, wires, gauge, whiteboard, station_choice. Serveur : charge utile des cellules de tache, guide du balai et de l'arrosoir, dépoussiérage en 2D, guide Evil Cola. Bugs corrigés pendant les tests : prompt de tache sans ligne de vue (repère au ras du sol), rinçage impossible sans mouvement (échantillons envoyés à chaque image), collision de nom `station` qui empêchait la création du poste d'arrosage, aiguilles qui tournaient sur leur propre centre, horloge réglable uniquement à la grande aiguille.

Tests Play : Clean the Floor complet (frotter, rincer, finir), chaîne arrosoir → robinet → plante, arrosage (zone détrempée affichée), dépoussiérage partiel, cadre redressé, réacteur complet, horloge réglée, effacement partiel du tableau, doseur (mauvais puis bon choix). Affichage vérifié : vitre, manomètre. Non testés : vitre jusqu'au bout, manomètre jusqu'au bout, courrier pneumatique (même module que le doseur), chemin du balai depuis zéro, tactile, manette, deux joueurs.

## 2026-11-26 — Panneaux de tâches et chemin guidé

Kit `TaskPanel`, mode « panel » dans le focus, service et contrôleur `Guide`, `trash.luau` réécrit en 2D (déchets à pousser, oreilles à rapprocher, nœud à tirer ; coins du sac propre à étirer), `TrashRoute` relié au guide. Tests Play : parcours complet joué à la souris (4 déchets, 2 oreilles, nœud, dépôt au chariot, rouleau, 4 coins), validations serveur à chaque étape, tampon et récompense (+12 XP, +E$2), chemin affiché vers le chariot puis le rouleau puis la corbeille. Non testés : tactile, manette (le panneau n'a pas encore de commandes manette), deux joueurs.

## 2026-11-26 — Référence Git et test Rojo

Commit local 0305bb7 et sauvegarde datée à partir de l’export Studio fourni. Synchronisation Rojo 7.7.1 réalisée sur une copie locale distincte. Carte, tags, Baseplate et 49 sources contrôlés. Aucun playtest. Voir [[TASK-0002 - Vérifier le premier diff Rojo]].

## 2026-11-26 — Audit de la feuille de route

Audit en lecture seule du code et de Studio Edit. Les 49 sources Luau du dépôt correspondent aux 49 sources du place après normalisation des fins de ligne. La map V3 et sa copie de secours sont présentes. Aucun commit Git sur main. La décision d'échelle unique 1–70, le profil v2, les signaux, neuf tâches Facilities et le kit UI de base sont déjà en place.

Priorités proposées : conserver une référence Git et une copie locale de la carte, valider une resynchronisation sur copie pour TASK-0002, puis stabiliser les récompenses, la validation des gestes et les parcours Facilities à deux joueurs avant d'étendre à Supplies. TASK-0010 reste à qualifier comme partiellement réalisée. La roadmap et les états des tâches sont conservés pour validation. Aucun playtest supplémentaire ni accès DataStore pour cet audit. Voir [[Roadmap]], [[Système de tâches]] et [[ADR-0003 - Fondations techniques]].

## 2026-11-26 — Reconstruction de la map

Map reconstruite d'après les deux images de référence (vue du dessus et open space). Sauvegarde préalable : `ServerStorage.MapBackup_2026-11-26_beforeV3`. Objets récupérés : horloges, armoire du réacteur, machine à espresso et électroménager, quatre cadres, globe, cuve de confinement, spécimens. Code : objets du réacteur et de la machine à espresso cherchés par tag, râtelier à balais placé sur `BroomSpot`. Trois modèles de la Creator Store essayés puis supprimés (scripts cachés).

Tests : vérification automatique des 17 portes (aucune bloquée) et des chevauchements meubles/murs (corrigés, restent le bassin et le terrarium contre la façade nord, voulus). Play : aucune erreur console, 14 prompts, 6 horloges, 4 cadres, réacteur et machine trouvés, râtelier en Maintenance, taches générées ; tâches réacteur et cadre lancées depuis le Dev Tool ; captures de l'accueil, de l'open space, du lounge et vue aérienne. Non testés : parcours complet à pied de chaque salle, performance mobile (environ 120 SurfaceLights sans ombres), deux joueurs. Le rendu 3D de Studio a cessé de s'afficher pendant une partie de la construction ; les vérifications ont alors été faites par calcul.

## 2026-11-26 — Barre de tâche et bouton Paramètres

Bouton Paramètres refait au gabarit des boutons natifs (plus de cadre ni de contour jaune), aligné verticalement. Carte de tâche remplacée par une barre centrée en bas, conforme à la maquette. Testé en Play : horloge lancée depuis le Dev Tool, rendu et alignement vérifiés par capture. Non testés : petits écrans mobiles.

Clean the Floor passe sur la barre de tâche commune (`UI/TaskBar.luau`). Testé en Play : affichage, progression à 60 %, état « Parfait ! » à la disparition de la tache, puis horloge toujours fonctionnelle. Frottement réel à la souris non rejoué.

## 2026-11-26 — Paramètres, barre du haut et Dev Tool

Kit UI à partir des images EI_ importées, menu Paramètres conforme à la maquette, réglages sauvegardés (schéma v2), SoundGroups, trois musiques de la Creator Store, Dev Tool réservé au compte 223922708. Bugs corrigés pendant les tests : recadrage des images réduites à 1024 px, glyphes non affichés, contour de case à cocher, caméra du focus reprise par le script par défaut après téléportation, aiguilles d'horloge et du manomètre en miroir. Tests : menus, horloge réussie de bout en bout, manomètre visuel, actions joueurs. Non testés : tactile, manette, deux joueurs. Voir [[Interface et paramètres]].

## 2026-11-26 — Tâches immersives

Première version du mode focus, reprise ensuite par les panneaux puis par [[ADR-0009 - Tâches sur l'objet 3D ou en panneau]].

Mode focus sur les objets 3D (`Client/Controllers/Focus`, `Client/Minigames`), 6 horloges murales qui suivent l'heure du bureau (`Shared/OfficeTime`), cadres avec niveau à bulle, armoire du réacteur avec fils de couleur et levier, chaudière à espresso avec manomètre, repères d'incident, sons de `Sounds_Folder` et icônes de `UI_Folder`. Testés en Studio : cadre (clavier, validation auto, +16 XP) ; réacteur (4 fils, levier, courant rétabli, +40 XP, horloges et chaudière déclenchées). Non testés : mini-jeux horloge et manomètre, tactile, deux joueurs. À corriger : le fil vert passe devant le levier ; les bornes peuvent tomber dans l'ordre des fils (mélange à forcer).

## 2026-11-26 — Phase 1 : boucle de base

Catalogue de tâches, services Tasks et Economy, XP et promotions dans Career, incidents Facilities, contrôleurs Feedback (mini-HUD, notifications, promotion) et TaskGestures (rotation). Playtests Studio en solo : portrait, panne et ses 4 disjoncteurs, horloge, espresso, promotion 10 → 11 et passage à Supplies, menu Departments, refus au rang insuffisant. Bugs corrigés pendant les tests : prompt espresso non créé (pièce imbriquée dans le modèle Kenney), touche E qui relançait le prompt pendant un geste, chaîne mal échappée dans le menu. Panneau « Logistics » renommé « Supplies ». Profil de test remis à zéro. Non testé : deux clients, tactile, manette. Voir [[Système de tâches]].

## 2026-11-26 — Phase 0 : fondations

TASK-0004, TASK-0005 et TASK-0006 terminées. ProfileStore 1.0.3 installé par Wally ; code réorganisé en Services, Features et Controllers ; remotes centralisés ; nouvelle échelle de rangs (Facilities → Management, rang 1 au départ). Playtests Studio : chargement du profil, statistiques après une tâche, persistance après relance, titre « Head of Facilities » au rang 15 affecté à Facilities, refus d'un département verrouillé, menu Departments à 7 onglets, console sans nouvelle erreur. Profil de test remis à zéro. Non testé : deux serveurs simultanés, arrêt pendant sauvegarde, mobile. Voir [[ADR-0003 - Fondations techniques]].

## 2026-11-26 — Roadmap par phases

Roadmap réécrite en 9 phases ordonnées par dépendances, avec les fiches TASK-0004 à TASK-0019 au statut `a_faire`. Intervention documentaire uniquement : ni script ni place modifiés. Voir [[Roadmap]].

## 2026-11-26 — Corrections après retour du créateur

- Animations : `Ambience.client.luau` mémorise désormais la pose de repos de chaque pièce par rapport à un centre explicite (`SpinCenter`) et anime via `BulkMoveTo`. Le StreamingEnabled ne peut plus fausser la rotation du globe. Les modèles animés sont en streaming `Atomic`, l'atrium du globe et le Backdrop en `Persistent`. L'effet `Flicker` des écrans a été retiré.
- Scintillement : 44 plinthes, montants et moulures étaient coplanaires avec leur mur et dépassent maintenant légèrement. Les 70 tapis et allées sont étagés avec un écart de 0,015 stud.
- Orientation : les modèles Kenney regardent vers leur LookVector. 32 sièges, le frigo, les bibliothèques de la direction et la radio ont été retournés, ainsi que le canapé d'attente d'origine de l'accueil.
- Panneaux : 14 panneaux d'origine passés au style noyer, laiton et typographie crème dorée.
- Ajouts : écrans de terminal verts sur 14 CRT, accessoires sur les 8 postes, dirigeable Evil Inc. tournant autour de l'Evil Spire.
- Tests : playtest solo, globe immobile en position et anneaux en rotation, dirigeable en mouvement, spawn à la bonne hauteur, console sans nouvelle erreur. Mobile, multijoueur et son non testés. Place non enregistré.

## 2026-11-26 — Finitions des six salles secondaires

Habillage de Printing, People Office, Facilities, Logistics et de la salle de réunion, avec vérification par captures. Incident corrigé : la modification de `default.project.json` a relancé la synchronisation Rojo, qui a replacé la Baseplate en y = 0, car Rojo ne prend pas en compte `Position`. Le fichier utilise maintenant un `CFrame` explicite et la Baseplate est revenue en y = -10. Playtest solo après correction : Logistics, Facilities, salle de réunion, People Office et zone du balai atteints, ligne de vue du ramasse-balai dégagée, taches présentes. Mobile, multijoueur et son toujours non testés. Place non enregistré.

## 2026-11-26 — Refonte visuelle de la map

Map active modifiée dans Studio Edit après une sauvegarde dans `ServerStorage.MapBackup_2026-11-26`. Captures en vue joueur et en vue aérienne après chaque phase, avec des corrections successives des couleurs, de la saturation, des lumières en double, des panneaux et du plafond. Playtest solo : le personnage a parcouru, sans blocage, l'itinéraire spawn → open space → Overlook → laboratoire → salle de pause → direction → accueil. Les taches de Clean the Floor apparaissent toujours, le globe tourne côté client, et la console ne montre que l'avertissement connu sur l'asset 203785492.

Tests non réalisés : mobile, multijoueur, profilage des performances (193 lumières, dont 7 avec ombres, et environ 2 500 parts), nettoyage complet d'une tache après la refonte, et ambiance sonore, faute d'assets audio importés. Place non enregistré ni publié. Voir [[Direction artistique - Bureau]].

## 2026-11-26 — Prototype artistique du bureau

Inventaire de 180 modèles, showroom temporaire et six cadrages. Blockout, corrections d’éclairage et de composition sur la copie, deux parcours en playtest caméra Custom. Mobile, multijoueur et salles secondaires restent à vérifier. Voir [[Direction artistique - Bureau]].

## 2026-11-25 — Departments

Playtest Studio : ouverture via la flèche, Facilities et son travail disponible, sélection Logistics avec liste vide, fermeture et réouverture. Une tache réellement nettoyée a affiché 1 au classement Facilities. Écritures DataStore de production, test avec cinq joueurs et appareils mobiles non exécutés. Voir [[FEAT-0002 - Departments]].

## 2026-11-25 — Palette de rang et département visible

Playtest Studio : les 71 couleurs de grade et les huit noms et couleurs de département sont validés. Les deux lignes sont répliquées au client. Hauteur affichée de 55 pixels à 8 studs et de 18 pixels à 24 studs. Mobile et deuxième client non testés. Voir [[Progression]].

## 2026-11-25 — Perspective des titres

Playtest client Studio : hauteur affichée de 30 pixels à 8 studs et 10 pixels à 24 studs, à champ de vision constant. Aucun essai sur mobile. Voir [[Progression]].

## 2026-11-25 — Rangs et titres visibles

Playtest Studio : les 71 intitulés, couleurs et départements ont été vérifiés, ainsi que le repli au rang 0, la mise à jour, la réapparition et la réception du BillboardGui côté client. Le titre propre au joueur se masque pendant le zoom du nettoyage et revient à la sortie. Pas de test à deux clients ni de sauvegarde de progression. Voir [[Progression]].

## 2026-11-25 — Balai visible et avatar masqué

Playtest souris : masquage à l’entrée, brosse au sol suivant le pointeur pendant que la tache s’efface, puis suppression du balai de vue et restauration de l’avatar et de la caméra. Tactile et multijoueur non testés. Voir [[FEAT-0001 - Clean the Floor]].

## 2026-11-25 — Vue de nettoyage

Playtest Studio solo : E déclenche la transition, le clic immobile laisse la progression à zéro, le frottement fait progresser puis disparaître la tache. Retour vérifié à la caméra Custom et au champ de vision initial. Tactile et multijoueur non vérifiés. Voir [[FEAT-0001 - Clean the Floor]].

## 2026-11-25 — Frottement manuel

Playtest solo : maintien du clic immobile sans progrès, disparition après plusieurs allers-retours. Tactile et multijoueur non exécutés. Voir [[FEAT-0001 - Clean the Floor]].

## 2026-11-25 — Clean the Floor

- Script serveur ajouté au dépôt Rojo et au place ouvert. Playtest solo : ramassage et anti-doublon, refus sans balai équipé, équipement et nettoyage clavier, plafond de cinq confirmé après une fenêtre maximale d’apparition. Playtest arrêté.
- Pas de test avec plusieurs clients, sur mobile ou après réapparition. Aucun enregistrement cloud, aucune publication. Voir [[FEAT-0001 - Clean the Floor]].

## 2026-11-25 — Carte prête pour les métiers

- Sept salles fermées et équipées dans Studio. Dix-huit repères de station vérifiés sur plancher, sans collision, avec des identifiants uniques.
- Dix trajets locaux contrôlés par raycast au niveau du joueur. Playtest solo effectué depuis le spawn du hall jusqu’au poste d’analyse dans le laboratoire en passant par l’open space.
- Multijoueur, appareils mobiles et navigation des PNJ restent à tester. Aucun script du jeu modifié. Aucun changement publié ou sauvegardé dans le cloud. Voir [[Premier secteur du bureau]].

## 2026-11-25 — Révision du bureau après références visuelles

- Capture à hauteur de joueur dans l’open space. Playtest solo : arrivée, passage entre les îlots et accès à l’impression vérifiés. L’outil de navigation automatique a ensuite signalé un trajet bloqué. Un second test par points de passage a confirmé la traversée du hall jusqu’à l’intérieur de la salle de réunion.
- Essais mobile, multijoueur et navigation PNJ non exécutés. Édition du place ouvert, sans publication. Voir [[Premier secteur du bureau]].

## 2026-11-25 — Premier secteur du bureau

- Construction dans Studio Edit, sous `Workspace.Office.FirstPlayable` : hall d’ascenseur, accueil avec attente, huit postes de travail en deux rangées, façades vitrées, signalétique et station d’impression décorative. Palette bois, métal, beige, vert sourd, éclairage fluorescent. Les sources importées restent à leur emplacement.
- Douze dalles ancrées, spawn repositionné dans le hall. Vérification Edit, capture de contrôle et playtest solo réussi du hall à l’open space. Le plafond et les finitions non collisionnelles ont été ajoutés après le playtest.
- La console a relevé un avertissement du plugin Determinant et un type de contenu incorrect pour l’asset 203785492. Aucun lien avec un objet du secteur établi. Tests à huit joueurs, mobile, PNJ et salles complètes non exécutés.
- Compte rendu dans [[Premier secteur du bureau]]. Aucune publication ni sauvegarde cloud lancée.

## 2026-11-25 — Audit initial du blockout

- Relevé statique MCP Studio des douze dalles, dimensions, collisions, niveaux, spawn et hiérarchie. Lecture du code de démarrage et du mapping Rojo.
- Brief, mesures et propositions consignés dans [[Audit initial de la carte]]. Aucun changement Studio, synchronisation ou import.
- Playtest, caméra mobile, navigation PNJ et performances à vérifier sur une copie après validation.

## 2026-11-25 — Initialisation du Vault

- Studio MCP utilisé en mode Edit pour inventorier scripts, remotes, interfaces et salles.
- Les scripts de démarrage ont été lus côté dépôt. Le projet Rojo racine et les chemins montés ont été relevés.
- Playtest, synchronisation Rojo et essais de persistance non exécutés pour cette intervention documentaire.

- Contrôles réalisés : lecture de 36 frontmatters YAML, résolution de 52 wikilinks, unicité des identifiants existants, vérification des exclusions Git et comparaison des empreintes des scripts. Logique du dashboard exercée sur des données simulées. Rendu Dataview dans Obsidian à vérifier après activation du plugin.

Reprendre depuis le [[Dashboard]]. Pour une nouvelle intervention, utiliser le [[Modèle intervention]] comme trame.
