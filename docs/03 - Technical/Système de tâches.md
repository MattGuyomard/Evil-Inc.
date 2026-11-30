---
type: systeme
etat: "en_cours"
---

# Système de tâches

Le catalogue `src/shared/TaskCatalog.luau` est la seule source des règles d'une tâche : département, corps de métier, rang minimum, XP, récompense en EvilBucks, geste, mode d'apparition (`random` ou `triggered`) et tâches déclenchées (`triggers`). Ajouter une tâche commence par une entrée dans ce catalogue.

Le service `src/server/Services/Tasks.luau` applique les règles :
- `Tasks.canDo` / `Tasks.deny` : vérifie que le bureau est ouvert et le rang minimum ; un refus explique la raison au joueur (bureau fermé ou rang requis). Le crédit et la poursuite d'une session ne vérifient que le rang : une tâche commencée avant la fermeture se termine. Voir [[FEAT-0013 - Journée de bureau et quotas]].
- La récompense en EvilBucks est multipliée par la paie de l'horaire du jour (×0,85, ×1,25 ou ×1,5, arrondie).
- `Tasks.complete(player, id, occurrence, chain?, performance?)` : une seule mutation de profil pour les EvilBucks, l’XP (bonus compris), les promotions éventuelles, les compteurs et le record personnel. Le bilan `TaskResult`, le signal `GameEvents.TaskCompleted` et le déclenchement des chaînes suivent la mise à jour.
- `Tasks.onTrigger(id, handler)` : une fonctionnalité déclare comment faire apparaître une tâche déclenchée.
- `Tasks.openGesture` / `Tasks.closeGestures` : `TaskPrompt` distribue un identifiant par ouverture et renvoie la progression serveur. `TaskAction` reçoit les entrées. Le serveur contrôle l’incident, la session, le rang, la distance, la vie du personnage, la taille des lots et leur cadence. Le joueur a trois minutes pour effectuer le geste.

Les fonctionnalités (`src/server/Features`) gèrent le décor et l'interaction ; elles ne donnent jamais de récompense elles-mêmes.

Après le crédit d’une occurrence par `Tasks.complete`, le service `Energy` prélève 10 points au joueur. Une occurrence refusée, répétée ou annulée ne coûte rien. Le salaire de base et les récompenses des missions continuent d’être crédités séparément de l’énergie. Voir [[FEAT-0012 - Énergie]].

## Performance, note et série (30 novembre 2026)

Proposition non testée en Studio. Décision : [[ADR-0011 - Performance des tâches et série de travail]].

- **Mesure serveur.** `Tasks.openGesture` chronomètre l’occurrence de sa première ouverture à la réussite finale, étapes comprises. Les erreurs sont lues dans les instantanés des règles (`TaskPerformance.isMistake`). Un abandon remet le chrono et les erreurs à zéro. Les trajets de livraison transmettent leur durée à `Tasks.complete`.
- **Temps de référence.** Chaque geste a un temps de référence dans `Shared/TaskPerformance`, et une tâche peut le remplacer par un champ `par` du catalogue. Les dossiers comptent 10 s par page plus 6 s, les tris 4 s par e-mail plus 8 s, les ajustements 7 s par prix plus 8 s. Les trajets à plusieurs voyages comptent 30 s par voyage. Ces valeurs sont à calibrer en playtest.
- **Note.** S : aucune erreur et temps de référence respecté. A : au plus une erreur et 1,5 × le temps. B : au plus trois erreurs et 2,5 × le temps. C sinon. Bonus dans [[Économie]].
- **Série de travail.** Chaque tâche créditée moins de 150 s après la précédente prolonge la série, jusqu’à 10. Les attributs `WorkStreak` et `WorkStreakEnds` (horloge serveur) alimentent la jauge du portefeuille.
- **Record personnel.** `Stats.BestTimes` garde le meilleur temps par tâche. La carte affiche « FIRST CLEAR » au premier passage noté et « NEW RECORD! » quand il est battu.
- **Bilan.** Le remote `TaskResult` envoie les gains de base, les bonus de note et de série, la prime S, les missions accomplies, la note, le temps, les erreurs, la série et le record. Il remplace les notifications de gain de tâche et de mission. Carte : [[Interface et paramètres]].

### Retours en cours de tâche

- **Barre de tâche.** Elle affiche le chrono de l’occurrence, coloré par rapport au temps de référence (vert, ambre, rouge), et le nombre d’erreurs. La jauge porte des repères à 25, 50 et 75 %, un pourcentage et un reflet animé, et chaque palier joue une note plus aiguë. En mode panneau, une puce en haut de l’écran reprend le titre, le chrono et les erreurs.
- **Erreurs.** Une vignette rouge apparaît sur tous les modes. En 3D s’y ajoutent une secousse de caméra et un contour rouge sur l’objet.
- **Objet 3D.** Un contour ambré apparaît à l’ouverture. À la réussite, l’objet reçoit un contour vert, des étincelles et un léger zoom, avec un double carillon.
- **Tampon des panneaux.** Le tampon de fin a un cadre encré et s’accompagne de rayons, d’une onde de choc et de confettis. `TaskPanel.float` et `TaskPanel.pop` servent aux « +1 », « ✓ », « ✕ » et aux rebonds.
- **Mini-jeux de bureau.**
  - `sales_case` devient une messagerie : avatar et initiales, « en train d’écrire », message révélé lettre par lettre, réponses A/B/C (touches 1 à 3), pastilles d’étape, coche verte ou croix rouge, jauge de pénalité.
  - `inbox` : la carte se soulève et s’incline pendant le glisser, le dossier survolé s’allume et la note monte avec la série de bons classements.
  - `catalog` : ligne verte et ligne du mémo grisée quand le prix est juste, ligne orange si une valeur hors mémo a changé, défilement en maintenant − ou +, PUBLISH qui pulse quand tout est prêt.
  - `count_inventory` : clavier physique pris en charge, touches qui rebondissent, curseur, canettes marquables et numérotées en mode étagère. Ce module sert aussi aux devis et aux feuilles.
- **Tâches du rang 1.** Le balai fait gicler de la mousse et fait briller les cellules propres, avec une note qui monte avec la propreté. L’arrosage salue chaque zone réussie et rappelle l’éponge en cas d’excès d’eau.

## Gestes

État du 26 novembre 2026, remplacé par le mode focus puis par [[ADR-0009 - Tâches sur l'objet 3D ou en panneau]] (voir plus bas).

| Geste | Interaction | Exemple |
| --- | --- | --- |
| `scrub` | Vue rapprochée, frottement à la souris ou au doigt | Clean the Floor |
| `rotate` | Interface niveau à bulle, ◀ ▶ ou Q / E, puis Valider ; aperçu local, angle final validé par le serveur | Portrait, horloge |
| `sequence` | Prompts physiques à actionner dans l'ordre indiqué par une lampe | Disjoncteurs |
| `hold` | Appui long sur le prompt | Machine à espresso |

Les prompts portent l'attribut `TaskId` et affichent « Département · Rang N+ ». Pendant un geste, le client désactive les autres prompts (la touche E servait aussi à tourner).

## Tests Studio (26 novembre 2026)

Portrait redressé au clavier (+16 XP, +2 E$) ; panne de courant, séquence de 4 disjoncteurs, lumières coupées puis rétablies (+40 XP, +7 E$) ; tâches déclenchées horloge (geste rotate) et espresso (appui long) ; refus d'une tâche au rang insuffisant ; Clean the Floor via `Tasks.complete`. Non testé : deux clients simultanés (contributeurs multiples, fermeture des gestes concurrents), tactile et manette.

Voir [[FEAT-0003 - Incidents Facilities]], [[Progression]] et [[Économie]]. Les contrôles de la révision ci-dessous sont consignés dans le [[Devlog]].

## Mode focus (26 novembre 2026)

Les gestes « rotate », « sequence » et « hold » sont remplacés par des manipulations d'objets 3D en mode focus (`Client/Controllers/Focus`, `Client/Minigames`) : `clock` (aiguille à tirer), `frame` (niveau à bulle), `wires` (fils et levier du réacteur), `gauge` (manomètre). Le prompt est porté directement par la plus grande pièce de l'objet. La caméra reste verrouillée sur l'objet pendant le focus. Lancement direct depuis le Dev Tool : voir [[Interface et paramètres]].

Barre de tâche (26 novembre 2026) : module commun `Client/UI/TaskBar.luau`, centré en bas de l'écran (icône, titre, consigne, progression ambre, bouton « Quit (Q) »). Le mode focus l’utilise pour les gestes, y compris Clean the Floor, dont la progression suit la couverture acceptée par le serveur.

## Validation et crédit des tâches (26 novembre 2026)

| Geste | Condition calculée côté serveur |
| --- | --- |
| Chaudière | Pression dans la zone cible assez longtemps, avec chute de pression et remise à zéro en cas de soupape |
| Arrosage | Toutes les zones du pot dans leur intervalle d’humidité (arrosoir illimité depuis le 27 novembre 2026) |
| Vitre | Au moins 95 % des cellules propres et sèches après savon et raclette |
| Poussière | Couverture suffisante des cellules de l’écran et du clavier par le souffle |
| Corbeille | Préparation, transport, puis quatre bords du nouveau sac attachés à la bonne corbeille |
| Clean the Floor | 95 % des cellules sales balayées avec le balai équipé (sans rinçage depuis le 27 novembre 2026) |

Le portrait et l’horloge vérifient leur tolérance de placement, et le réacteur vérifie l’affectation des fils aux bornes. Voir [[ADR-0005 - Validation et crédit des tâches]].

## Gestes Custodial

Les détections de segments, les cellules et les étapes vivent dans `CustodialRules.luau`. Le client projette le pointeur vers le plan de travail dans le focus. Le serveur borne les positions et les mises à jour, applique les contacts et confirme la progression. Les surfaces de la vitre et du pot conservent leur état d’incident.

`TrashRoute.luau` réserve la corbeille entre la préparation et la pose. `Tasks.openGesture` accepte une transition intermédiaire `onStage` pour sortir du focus avec le sac équipé. Seule la réussite de la pose applique le crédit. Voir [[FEAT-0001 - Clean the Floor]] et [[FEAT-0006 - Entretien Custodial]].

## Stations de bureau

`OfficeJobs.luau` crée ses propres stations sous `Workspace.Office.OfficeJobs` à chaque démarrage, à partir du tableau, du terrarium, des casiers et de la palette de `Workspace.Office.Map`. Le décor permanent est géré dans Studio.

- `SurfaceWipe.luau` calcule la couverture par cellules pour la gomme. La gomme masque l’encre sous son passage côté client, et le serveur arbitre la couverture.
- Le serveur tire la ration et la destination à l’apparition de chaque occurrence. Les choix sont contrôlés dans le focus existant. Un mauvais choix laisse l’occurrence ouverte pour un nouvel essai.
- Le transport associe une caisse serveur, un porteur et une occurrence. La livraison contrôle le rang, la proximité du distributeur et l’équipement de la caisse. Elle utilise le même crédit unique du profil.

Lancement direct dans le Dev Tool et valeurs du catalogue dans [[FEAT-0004 - Tableau et terrarium]] et [[FEAT-0005 - Premières tâches Supplies]].

## Panneaux 2D et chemin guidé (26 novembre 2026)

Style des tâches revu façon Among Us : un mini-jeu peut déclarer `Module.mode = "panel"` ; le mode focus ne déplace alors pas la caméra et le mini-jeu affiche un panneau 2D (`Client/UI/TaskPanel.luau` : fond assombri, cadre métal vissé, écran à reflets, bouton « X », légende du lieu, tampon « DONE! »). Les étapes intermédiaires (« stageDone ») affichent aussi leur tampon avant de fermer. La validation reste côté serveur (`CustodialRules`) : le panneau envoie ses points dans le repère attendu par le serveur.

Chemin guidé : le serveur appelle `Services/Guide.show(joueur, cible, nom)` (remote `TaskGuide`) ; `Client/Controllers/Guide.luau` trace des points jaunes au sol (PathfindingService, contournement des murs), animés vers la cible, avec un repère flottant (nom, distance). `Guide.clear` l'efface.

Le volet Mail demande les affectations disponibles à `OfficeMail`. Le serveur sélectionne la cible d’entrée active la plus proche par type, y compris la tâche de bureau déjà attribuée au joueur. Il vérifie à nouveau le rang, l’ouverture et la disponibilité au clic. Les étapes réservées à un transport en cours sont exclues. Le guidage reçoit les coordonnées même si la cible est hors streaming, puis se libère quand l’affectation disparaît.

Fiche de guidage (26 novembre 2026) : `Guide.show(joueur, cible, nom, info)` accepte `info = { taskId, step, onCancel }`. Tant qu'un chemin est actif, le client affiche en haut à droite une fiche « CURRENT TASK » (icône et nom du `TaskCatalog`, consigne de l'étape) avec une croix rouge. La croix envoie `TaskGuideCancel` (cadence limitée à 2 par seconde) : le serveur appelle le `onCancel` de l'étape puis efface le chemin. L'abandon ne valide rien et la tâche reste à faire dans le monde :

| Tâche | Effet de l'abandon |
| --- | --- |
| Empty the Trash | le sac porté disparaît, la corbeille redevient pleine |
| Clean the Floor | la tache n'est plus mémorisée pour le retour après le balai |
| Water the Plants | la plante n'est plus mémorisée ; l'arrosoir reste en main |
| Restock Evil Cola | la caisse disparaît, le casier se remplit de nouveau 3 s plus tard |

Pendant le guidage, le client pose l'attribut local `Guiding` sur le joueur et `Controllers/Markers` masque toutes les bulles de tâches : seule la destination guidée reste signalée.

Premier exemple : Empty the Trash (corbeille → chariot de collecte → rouleau de sacs → corbeille), sacs portés construits à partir de `AssetLibrary.Models.Tools.TrashBagFull/TrashBagEmpty`. Sons : `AssetLibrary.Sounds` (rôles `panelOpen`, `paperGrab`, `plasticStretch`, `knot`, `plasticRip`, `taskDone`…).

### Toutes les tâches en panneaux (26 novembre 2026)

Depuis le 27 novembre 2026, dix tâches Facilities sont revenues sur l’objet 3D ([[ADR-0009 - Tâches sur l'objet 3D ou en panneau]]) ; les autres restent en panneau.

Chaque mini-jeu déclare `Module.mode = "panel"`. Panneaux : Clean the Floor (vue de dessus, balai, seau de rinçage), Water the Plants (sept zones de terre, arrosoir/éponge, jauge d'eau), Clean the Tank Glass (spray, éponge, raclette, crachat de la créature), Dust a Computer (CRT et clavier, bombe d'air, rallumage), Straighten a Crooked Frame (tableau et niveau à bulle), Set the Wall Clocks (cadran, petite et grande aiguilles déplaçables, heure du bureau), Restore Power (fils de couleur + levier), Reboot the Espresso Machine (manomètre et vanne), Erase the Plan (brosse effaceuse), Feed the Specimens / Sort the Pneumatic Mail (console à boutons). La règle serveur du dépoussiérage passe en coordonnées 2D (`GestureRules.DustLayout`).

Chemins guidés : balai (Clean the Floor), arrosoir puis plante (Water the Plants ; le robinet a été retiré le 27 novembre 2026), distributeur (Restock Evil Cola), chariot puis rouleau puis corbeille (Empty the Trash).

## Langue du jeu (26 novembre 2026)

Depuis le 28 novembre 2026, la fiche suit la maquette cuivre et bois.

- Elle comporte des bandes, la pastille verte « CURRENT TASK », des filets dorés et une croix rouge.
- Le panneau vert contient l'icône de la tâche sur fond jaune, le nom en grand et la consigne dans un bandeau sombre à liseré doré, avec une pastille qui pulse.
- La hauteur s'adapte à la consigne : `GetTextBoundsAsync` mesure le texte, puis le cadre est redessiné.
- `OfficeHub` publie `OfficeGuideTop` et `OfficeGuideRight`. Sur PC comme sur tactile, la fiche se place en haut à droite, sous le bouton des paramètres ; sur tactile, elle occupe environ un tiers de la largeur de l'écran. `Guide` publie sa hauteur dans `GuideCardHeight` (0 une fois masquée). `OfficeHub` descend alors les onglets Quota/Staff et leur volet sous la fiche, puis les remonte quand elle disparaît. Sur PC, la hauteur maximale du volet tient compte de ce décalage.
- La consigne par défaut est « Go to: … ».

Tous les textes visibles par le joueur sont en anglais : prompts, notifications, consignes et tampons des panneaux, fiche de guidage, descriptions du `TaskCatalog`, menus Paramètres, Departments et Dev Tool, outils portés, étiquettes des stations générées et panneaux de la map. Les noms des dossiers de zone de `Workspace.Office` (Accueil, Réunion, Créatures…) restent des clés internes ; `ZONE_NAMES` les traduit à l'affichage. Voir [[ADR-0006 - Textes du jeu en anglais]].

## Clean Suspicious Residue (26 novembre 2026)

Variante de Clean the Floor gérée par `Features/CleanTheFloor.luau` (`facilities.clean_residue`, Facilities, Custodial, rang 6, 34 XP, 5 E$). 30 % des apparitions sont des résidus (2 au maximum en même temps), placés à 75 % au Laboratoire ou aux Créatures. Le résidu est toujours tenace (2 ou 3 passages par cellule, comme le café séché), en Neon vert avec bulles (`ParticleEmitter`) et lueur (`PointLight`). Même balai, même rinçage et même validation serveur (`CustodialRules.floor`) ; le panneau `scrub.luau` reçoit `payload.residue` (pastilles vertes, bulles qui éclatent, son `creatureGlop`). Le chemin vers le balai et le retour au résidu utilisent la fiche de guidage avec la bonne tâche. Le Dev Tool lance la tâche (`DevTools.starterFor`).

## Clear the Paper Jam et Replace Fluorescent Tubes (26 novembre 2026)

Deux stations de `Features/OfficeJobs.luau` (`setupFocus`), lançables par le Dev Tool.

- `facilities.clear_paper_jam` (rang 6, Maintenance, 36 XP, 5 E$) : une des 4 photocopieuses de Printing se bloque (feuille qui dépasse, voyant `Display` qui clignote en rouge). Panneau `paper_jam.luau` : ouvrir la trappe (`"hatch"`), saisir la feuille et la tirer vers la gauche (`ctx.sample`, 0 à 1). `GestureRules.paperJam` mesure la vitesse : au-delà de 0,85 longueur/s (ou un saut de plus de 0,25), la feuille se déchire et repart à 0,15. Le client affiche une jauge de tension, le serveur seul décide de la déchirure.
- `facilities.replace_tube` (rang 7, Maintenance, 40 XP, 6 E$) : un plafonnier (`CeilingLights…Diffuser`, 241) au hasard clignote ; l'interaction se fait 9 studs sous la lampe. Panneau `fluorescent.luau` : 2 vis (3 tours chacune, `"s1"`/`"s2"`, au moins 0,12 s entre deux tours), capot qui tombe, quart de tour de l'ancien tube (angle 0 → 90), `"remove"`, clic sur le tube neuf (`"insert"`), quart de tour retour (90 → 0), grésillement puis « LIGHTS ON! ». `GestureRules.fluorescent` impose l'ordre des étapes ; l'affichage suit les instantanés du serveur (tours de vis, étape).

## Fix the Security Cameras (26 novembre 2026)

`facilities.fix_cameras` (rang 8, Technical, 44 XP, 6 E$), station de `Features/OfficeJobs.luau`. Six caméras murales sont créées au démarrage dans un coin du plafond de Hall, OpenSpace, Accueil, Stockage, Pause et Laboratoire (`Office.OfficeJobs.SecurityCameras`). En panne : la caméra pique du nez, voyant éteint, gerbes d'étincelles ; l'interaction se fait 8 studs sous la caméra (repère orienté vers le centre de la pièce). Panneau `camera_align.luau` : écran de surveillance dont l'image est décalée, inclinée et parasitée ; glisser l'image pour la recentrer, glisser sur la molette TILT pour la redresser, jauge SIGNAL LOCK. `GestureRules.cameraAlign` part du décalage tiré par le serveur, refuse les sauts (> 0,25 en position ou > 12° par échantillon) et valide après 0,8 s d'alignement (|x|, |y| ≤ 0,06, |a| ≤ 2,5°) et au moins 1,5 s d'effort.

## Repair the Blast Doors et Calibrate the Backup Generator (26 novembre 2026)

Stations de `Features/OfficeJobs.luau`. Avec elles, Facilities a au moins une tâche à chaque rang de 1 à 10.

- `facilities.repair_blast_door` (rang 9, Technical, 48 XP, 7 E$) : porte blindée créée au bord du sol du Laboratoire (cadre, tablier en tôle avec bandes jaunes, gyrophare). En panne : tablier coincé à mi-hauteur, gyrophare rouge, étincelles ; réparée, elle remonte. Panneau `blast_door.luau` : 6 coups de levier hydraulique (glisser de haut en bas), puis le code à 4 chiffres du post-it au clavier. `GestureRules.blastDoor(code)` : code tiré par le serveur, 0,22 s minimum entre deux coups, code faux remis à zéro.
- `facilities.calibrate_generator` (rang 10, Technical, 55 XP, 8 E$) : groupe électrogène dans un coin du sol Technique (fumée, vibration, gyrophare en panne). Panneau `generator.luau` : 3 cadrans dont la zone verte dérive (calculée par le serveur et envoyée dans chaque instantané) et 3 curseurs. Chaque cadran tenu 1,5 s dans le vert se verrouille ; les 3 verrouillés : calibré. Choix de conception : une première version exigeait les 3 en même temps, impossible avec un seul pointeur.

## Deliver Internal Files et Inspect Suspicious Packages (26 novembre 2026)

Supplies, dans `Features/OfficeJobs.luau`.

- `supplies.deliver_files` (rang 12, Mailroom, 60 XP, 8 E$) : pile de dossiers aux casiers du Mailroom ; « Take the files » donne l'outil « Internal Files » et désigne un poste tiré au hasard parmi les ordinateurs taggés `OfficeComputer` (repère `FileDesk` déplacé dessus). Chemin guidé, fiche avec croix d'abandon (`onCancel` → dossier repris, pile réapparaît 3 s plus tard), délai maximal 150 s, remise au moins 3 s après la prise, crédit par `Tasks.complete`.
- `supplies.inspect_package` (rang 15, Stockroom, 70 XP, 10 E$) : colis sur la palette du Stockage qui tremble et fait du bruit. Panneau `package.luau` : stéthoscope à promener (le battement accélère selon l'intensité envoyée par le serveur ; le point de bruit n'est jamais envoyé), 1 s dessus pour le trouver ; puis découpe du scotch au cutter de gauche à droite sans quitter la bande (sinon on repart de zéro), vitesse bornée ; contenu absurde tiré par le serveur (`GestureRules.PackageContents`). Règle : `GestureRules.package`.

## Supplies, rangs 13 à 20 (26 novembre 2026)

Dans `Features/OfficeJobs.luau`. Les quatre postes à panneau sont devant les 4 étagères `Shelving` du Stockroom (`setupStockroomPanels`) ; les deux transports passent par un moteur commun `setupCarry` (voyages multiples, chemin guidé et fiche à chaque étape, abandon par la croix, option « interdit de courir »).

| Rang | Tâche | Panneau / mécanique | Règle serveur |
| --- | --- | --- | --- |
| 13 | `supplies.pack_order` | `pack_order.luau` : bon de commande, 6 objets, glisser les 3 demandés dans le carton (intrus renvoyé), scotch de gauche à droite | `GestureRules.packOrder` (`PackItems` partagés) |
| 14 | `supplies.weigh_package` | `weigh.luau` : contrepoids +1/+2/+5 (clic sur un poids posé = retrait), SEAL | `GestureRules.weigh` (poids 7 à 26 kg) |
| 16 | `supplies.unload_delivery` | Transport : 3 cartons de la palette vers le côté d'une étagère tirée au hasard | `setupCarry`, 3 voyages, au moins 9 s |
| 17 | `supplies.count_inventory` | `count_inventory.luau` : canettes rouges (8 à 19) parmi des tasses, clavier, OK | `GestureRules.count` |
| 19 | `supplies.deliver_classified` | Transport : mallette du Mailroom à la table Approvals de Branch Management ; courir (vitesse > marche + 1,5) déclenche l'alarme et rappelle la mallette | `setupCarry` avec `noRun` |
| 20 | `supplies.secret_shipment` | `secret_shipment.luau` enchaîne `pack_order`, `weigh` puis `count_inventory` en mode code (mémo TOP SECRET), « SHIPPED! » | `GestureRules.secretShipment` (champ `phase`) |

Correction pendant les tests : des prompts se superposaient (dépôt du déchargement devant les postes à panneau, mallette près de la palette d'Evil Cola) ; le dépôt est maintenant sur le côté de l'étagère et la mallette au Mailroom.

## Tâches de bureau — Sales, rangs 21 à 30

`Features/DeskJobs.luau` : toutes les ~10 s, un joueur sans tâche de bureau et de rang suffisant reçoit une tâche Sales tirée au hasard (attribut `DeskTask`, notification, chemin guidé « Your desk » jusqu'à l'écran de son poste). Sur le terminal (FEAT-0010), `DeskApps` affiche une pastille sur l'application concernée ; le clic envoie `DeskTask` (remote, 0,5 s minimum entre deux demandes). Le serveur vérifie la tâche en attente, la bonne application, la présence à moins de 11 studs de son propre écran et le rang, puis ouvre le panneau (`Tasks.openGesture`, clé `desk:<UserId>`). Réussite : tâche effacée, suivante 45 à 90 s plus tard. Mode fenêtre : le serveur marque la charge utile `desk = true` ; `Workstation` ne se ferme plus pour ces tâches, et `TaskPanel.open({ window = true })` monte le panneau dans le bureau du terminal (`AppWindow` : barre de titre, croix, mise à l'échelle sur la zone du bureau). Sans terminal ouvert, le panneau classique s'affiche. `Pointer` accepte les clics « traités » qui tombent dans une `AppWindow` (le terminal est une interface : ses clics étaient ignorés).

| Rang | Tâche | Application / panneau | Règle |
| --- | --- | --- | --- |
| 21 | `sales.sort_inbox` | Mail, `inbox.luau` : 6 e-mails de super-vilains à glisser dans Clients, Spam ou Threats & Complaints | `GestureRules.inbox` |
| 22 | `sales.update_catalog` | Catalog, `catalog.luau` : 5 produits, mémo de 3 changements, − / + par 100 E$, PUBLISH | `GestureRules.catalog` |
| 23 | `sales.sales_quote` | Quotes, `quote.luau` (= `count_inventory` en mode devis) : quantités × prix, remise, total arrondi au clavier | `GestureRules.count` |

Le Dev Tool lance ces tâches (`DeskJobs.devStart` : tâche confiée immédiatement).

Pour les rangs suivants, `SalesCases` construit un dossier par session. Le panneau `sales_case` affiche la page envoyée par le serveur. Une mauvaise réponse donne un indice et conserve la page. La dernière réponse valide déclenche la récompense commune de `Tasks`. Le champ `deskApp` du catalogue relie la pastille, le guide et la vérification d’ouverture à la même application.

| Rang | Tâche | Application | Travail à accomplir |
| --- | --- | --- | --- |
| 24 | Schedule Demonstrations | Mail | Réserver une heure de laboratoire et inviter la cliente en privé. |
| 25 | Handle Refunds | Quotes | Identifier le retour admissible et créditer les articles hors frais de port. |
| 26 | Review Sales Reports | Catalog | Identifier le produit le plus vendu et calculer les ventes nettes. |
| 27 | Negotiate a Contract | Quotes | Convenir avec le baron d’un prix et d’un retrait compatibles avec ses contraintes. |
| 28 | Sell Henchman Insurance | Catalog | Conseiller le chef d’équipe sur la couverture et chiffrer la prime du groupe. |
| 29 | Manage VIP Villains | Mail | Réserver une salle discrète et confirmer l’accès sous le pseudonyme demandé. |
| 30 | Close a Major Deal | Quotes | Confirmer le montant de la commande, l’acompte et le solde à la livraison. |

## Accounts, rangs 31 à 40 (27 novembre 2026)

Application **Ledger** du terminal (`DeskApps`). Les tâches sont des données dans `Services/AccountsCases.luau`, construites avec `Services/DeskCases.luau` :

- `DeskCases.dossier` : dossier à choix (pages servies une à une, réponses mélangées). **Pénalité** : un mauvais choix bloque 1,5 s (clics ignorés côté serveur) et ramène à la question précédente ; le panneau `sales_case` grise les boutons pendant ce temps. S'applique aussi aux 7 dossiers Sales (rangs 24 à 30), qui utilisent désormais ces briques.
- `DeskCases.sort` : tri dans des dossiers nommés par le serveur (panneau `inbox` générique : en-tête, noms de dossiers, « TO FILE »).
- `DeskCases.sheet` : feuille de calcul et clavier (panneau `quote`/`count_inventory`, mode `sheet`), résultat de 0 à 9 999.
- `DeskCases.adjust` : valeurs à corriger d'après un mémo (panneau `catalog` générique : titre et mémo fournis).

| Rang | Tâches (type) |
| --- | --- |
| 31 | Check Expense Claims (dossier), Pay Company Bills (tri), Process Invoices (tri), File Receipts (tri) |
| 32 | Count Petty Cash (feuille) |
| 33 | Process Payroll, Calculate Overtime (feuilles) |
| 34 | Balance the Ledger (feuille) |
| 35 | Review Purchase Orders (dossier) |
| 36 | Recover Outstanding Payments (dossier) |
| 37 | Review Lair Construction Costs (dossier) |
| 38 | Set Department Budgets (ajustement), Investigate Missing Funds (dossier) |
| 39 | Assist the Tax Auditor (dossier) |
| 40 | Close the Financial Period (feuille) |

XP de 170 à 224, récompense de 28 à 37 E$ selon le rang.

## Legal, rangs 41 à 50 (27 novembre 2026)

Application **Legal** (§, rouge) du terminal. Les tâches sont des données dans `Services/LegalCases.luau`, construites avec les mêmes briques `DeskCases` qu'Accounts (pénalité des dossiers comprise).

| Rang | Tâches (type) |
| --- | --- |
| 41 | Retrieve Archived Files (tri : Contracts / Patents / Lawsuits), File Legal Documents (tri : Signed / Unsigned / Expired), Correct Rejected Paperwork (dossier) |
| 42 | Stamp Official Documents (tri : APPROVED / DENIED / NEEDS SIGNATURE) |
| 43 | Review Confidentiality Agreements (dossier), Redact Classified Files (dossier, 3 pages) |
| 44 | Process the Approval Tray (tri : Approve / Reject / Escalate) |
| 45 | Review Company Policies (dossier), Check Operating Licenses (feuille) |
| 46 | Handle Legal Disputes (dossier) |
| 47 | Register Invention Patents (feuille), Review Death Ray Permits (dossier) |
| 48 | Investigate Policy Violations (dossier) |
| 49 | Conduct a Compliance Audit (ajustement des amendes par département) |
| 50 | Prepare a Supervillain Defense (dossier, 3 tours) |

XP de 230 à 284, récompense de 38 à 47 E$ selon le rang.

## HR, rangs 51 à 60 (27 novembre 2026)

Application **HR** (&, rose) du terminal. Les tâches sont des données dans `Services/HRCases.luau`, sur les briques `DeskCases`. Le guide affiche les identifiants d'application de deux lettres en majuscules (« open HR »).

| Rang | Tâches (type) |
| --- | --- |
| 51 | Sort Job Applications (tri : Interview / Reject / Talent Pool), Update Personnel Records (tri : Promotion / Transfer / Leave), Onboard a New Henchman (dossier) |
| 52 | Plan Shift Coverage (feuille) |
| 53 | Handle Employee Complaints (dossier), Check Timesheets (tri : Approve / Missing Hours / Overtime) |
| 54 | Recruit Henchmen (dossier, 3 tours) |
| 55 | Update the Salary Grid (ajustement), Calculate Vacation Days (feuille) |
| 56 | Run Performance Reviews (dossier) |
| 57 | Resolve a Workplace Conflict (dossier), Plan the Training Budget (feuille) |
| 58 | Conduct an Exit Interview (dossier) |
| 59 | Review the Benefits Package (ajustement) |
| 60 | End the Minion Strike (dossier, 3 tours) |

XP de 290 à 344, récompense de 48 à 57 E$ selon le rang.

## Management, rangs 61 à 70 (27 novembre 2026)

Application **Board** (B, doré) du terminal. Les tâches sont des données dans `Services/ManagementCases.luau`, sur les briques `DeskCases`. Avec ce département, chaque rang de 1 à 70 a au moins une tâche.

| Rang | Tâches (type) |
| --- | --- |
| 61 | Clear the Manager Inbox (tri : Approve / Delegate / Decline), Assign Work Orders (tri : Facilities / Supplies / Sales), Write the Weekly Report (feuille) |
| 62 | Run the Team Meeting (dossier) |
| 63 | Set Quarterly Targets (ajustement) |
| 64 | Take an Investor Call (dossier), Forecast the Quarter (feuille) |
| 65 | Plan a Lair Expansion (dossier), Prioritize Projects (tri : Now / Next Quarter / Never) |
| 66 | Plan the Headcount Budget (feuille) |
| 67 | Handle a Corporate Crisis (dossier, 3 tours) |
| 68 | Fend Off a Takeover (dossier), Review Department Performance (tri : On Track / At Risk / Over Budget) |
| 69 | Split the Bonus Pool (ajustement) |
| 70 | Host the Board Meeting (dossier, 3 tours) |

XP de 350 à 404, récompense de 58 à 67 E$ selon le rang.

## Tâches sur l'objet 3D (27 novembre 2026)

Selon [[ADR-0009 - Tâches sur l'objet 3D ou en panneau]], une partie des tâches repasse en mode focus 3D. `Controllers/Focus` cadre désormais l'objet d'après sa boîte englobante (bande libre ≈ 60 % de la hauteur d'écran, `FocusDistance` comme minimum) et allume une lampe locale pendant la tâche.

- **Straighten a Crooked Frame** (`frame.luau`) : la caméra fait face au vrai cadre ; un niveau à bulle en laiton posé dessus tourne avec lui. Glisser à gauche/droite (0,05° par pixel), ← → ou boutons ◀ ▶ ; relâcher bulle entre les repères envoie l'angle (validation serveur ± 1,5°, 0,8 s minimum). Abandon : le cadre reprend la position du serveur.
- **Erase the Plan** (`whiteboard.luau`) : la caméra fait face au tableau de la salle de réunion ; le texte est recopié en 16 × 6 cellules sur une SurfaceGui locale (l'original est masqué), une brosse 3D suit le pointeur sur le plan du tableau. Points envoyés en studs depuis le centre, X vers la droite du joueur (−X de la surface), Y vers le haut, comme le panneau (`GestureRules.whiteboard`).

### Les dix tâches Facilities sur l'objet (27 novembre 2026)

Mêmes règles serveur qu'en panneau ; seul le repère des points change :

| Tâche | Module | Ce que fait le joueur | Repère envoyé |
| --- | --- | --- | --- |
| Clean the Floor, Clean Suspicious Residue | `scrub` | balai 3D sur la vraie tache (vue de dessus du serveur), rinçage dans le vrai seau | (X, Z) du monde depuis le centre de la tache |
| Empty the Trash | `trash` | papiers du serveur poussés dans le sac, oreilles, nœud ; installation vue de dessus | X, Y de `payload.frame` |
| Water the Plants | `water` | arrosoir et éponge sur le terreau, zones dessinées sur le pot, feuilles translucides puis reverdies | (X, Z) depuis `soilCenter` ÷ `soilRadius` |
| Clean the Tank Glass | `squeegee` | pulvérisateur, éponge, raclette sur la vraie vitre ; cellules posées sur la face | X, Y de `payload.face` |
| Dust a Computer | `dust` | bombe d'air sur la vraie dalle et le vrai clavier ; l'affichage se rallume une fois l'écran propre | converti vers `GestureRules.DustLayout` |
| Set the Wall Clocks | `clock` | on attrape l'aiguille la plus proche sur la vraie horloge | minutes |
| Feed the Specimens | `feeder` | l'écran du distributeur donne la ration, trois gros boutons, granulés et spécimens qui sautent | numéro du choix |

Outils (arrosoir, éponge, raclette…) : `Minigames/Util.tools` (boutons à droite, touches 1 à 4).

### Retours de jeu Facilities (27 novembre 2026)

- Sol et résidu : plus de seau ni de rinçage, le balai reste propre (`CustodialRules.floor`, seau retiré de `CleanTheFloor`).
- Corbeille : vrais déchets (banane, boule de papier, canette, trognon) à la place des cubes ; dépôt accepté près de la cible (rayon × 1,6) ou à 60 % du chemin (`CustodialRules.trash`) ; le nœud monte moins haut ; le sac revient toujours à sa place après la tâche.
- Vitre : savon (pulvérisateur) puis raclette, plus d'éponge ; mousse et crachat sans néon.
- Plantes : arrosoir à contenance infinie, plus de robinet.
- Ordinateur : souffle plus large et plus rapide (`DustLayout.radius` 0,5, vitesse × 2,5, 88 % suffisent).
- Machine à expresso : aiguille lissée, tous les segments allumés à la réussite.
- Générateur : la troisième lampe s'allume aussi à la réussite.
- Caméras : un geste rapide n'est plus renvoyé à la position d'origine, le serveur suit par pas bornés (`GestureRules.cameraAlign`).
- Tubes fluorescents : tirer l'ancien tube vers le bas, pousser le neuf vers le haut, tourner la molette ; flèches animées.
- Coupure de courant : toutes les 15 à 25 minutes au lieu de 5 à 10, en attendant le système d'événements.
- Mode focus : le chemin du guide est masqué pendant une tâche 3D ; le sol et le support de l'objet ne deviennent plus translucides (sol rose).

### Corbeille et plantes, second passage (27 novembre 2026)

- Sac « hors de la poubelle » : le repli d'origine (`BagFold`) était un disque plein Ø 1,9 posé sur le bord, lu comme un couvercle. `TrashRoute` le masque, pose 18 pans fins en liseré autour du bord (`BagLip`) et descend le sac (haut 0,3 stud sous le bord). Second défaut : `Focus` arrête le mini-jeu dès l'étape validée ; l'animation d'envol du sac finissait après la remise en place. Elle est annulée dans `stop`.
- Anses : une seule cible entre les deux, anse fantôme qui montre le geste en boucle, plastique tendu entre le bord et l'anse tenue.
- Nœud : cible du serveur à 1,6 (au lieu de 2,96), plafond client à +0,9, sac soulevé à moitié du tirage.
- Sac neuf : disque central fixe, un pan par coin qui ne s'étire que vers le coin tiré, prises rondes.
- Plantes : toutes les zones cochées à la réussite (même correction que l'expresso et le générateur).
