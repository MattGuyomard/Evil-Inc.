---
type: historique
---

# Changelog

## Non publié — Interface commune, promotion et accueil des nouveaux employés

- **Notifications.** Elles partagent une seule colonne sous le bandeau de carrière (en haut sur mobile) : plus de chevauchement entre toasts et cartes de récompense. Les toasts adoptent le style cuivre et bois, avec un symbole par type.
- **Écran de promotion.** Chaque montée de rang ouvre un écran avec le nouveau rang, le titre et les tâches qui s'ouvrent. Il propose de rejoindre un département quand l'un se débloque.
- **Accueil des nouveaux employés.** Un écran de bienvenue, une liste Orientation et un bouton « Find me a job ». Le HUD se dévoile au fil des trois premiers travaux, avec une astuce à chaque étape. Le tutoriel peut être passé.
- **Accessibilité.**
  - Option « Reduce motion » (et respect du réglage Roblox).
  - Symboles en plus des couleurs (chrono, erreurs, énergie basse, journal Activity).
  - Boutons qui grossissent à la sélection manette.
- **Cohérence.** Le thème commun fixe les couleurs, les polices et les couches d'affichage. Les écrans ne se superposent plus de façon aléatoire.

Voir [[ADR-0012 - Système d'interface commun]], [[FEAT-0016 - Accueil des nouveaux employés]] et [[Interface et paramètres]].

## Non publié — Tâches notées, série de travail et carte de récompense

- **Note de chaque tâche.** Le serveur chronomètre chaque tâche et compte les erreurs, puis la note S, A, B ou C. Une note S donne +25 % d'XP et une prime en E$, une note A donne +10 % d'XP.
- **Série de travail.** Enchaîner les tâches en moins de 150 s ajoute +5 % d'XP par tâche, jusqu'à +25 %. Une jauge au-dessus du portefeuille indique le temps restant.
- **Record personnel.** Chaque tâche garde son meilleur temps, salué par « FIRST CLEAR » puis « NEW RECORD! ». Le profil passe en version 5.
- **Carte de récompense.** Elle remplace la notification de gain : note, gains qui défilent, bonus un par un, missions, record et confettis. Le solde du portefeuille défile lui aussi.
- **Pendant la tâche.**
  - Chrono et erreurs dans la barre de tâche ou en haut de l'écran.
  - Jauge à paliers sonores.
  - Vignette rouge et secousse en cas d'erreur.
  - Contour, étincelles et zoom à la réussite d'une tâche 3D.
  - Nouveau tampon de fin des panneaux.
- **Tâches de bureau.** Les dossiers deviennent des conversations (touches 1 à 3). Le tri, le catalogue et le pavé numérique gagnent un retour visuel et sonore à chaque action, et le pavé accepte le clavier.
- **Tâches de départ.** Le balai et l'arrosoir ont des retours visibles à chaque zone réussie. La consigne de Clean the Floor ne mentionne plus le seau.

Voir [[ADR-0011 - Performance des tâches et série de travail]], [[Système de tâches]] et [[Économie]].

## Non publié — Menus Staff et Quota au style de la maquette

- Quota et Staff reprennent le cadre cuivre et bois avec des onglets à pictogramme.
- **Staff :** avatars, @pseudos et badges de rang (couronne, chevrons), départements repliables, recherche et nombre de membres.
- **Activity :** les arrivées et départs du bureau en plus des contributions et des pertes, avec l'heure du jeu.
- **Mail :** l'invitation « Join our group » (bouton en attente du groupe).
- **Missions :** les trois Daily en cartes compactes.
- **Quota :** une carte par département (récompense, jauge, tâches comptées, affectations avec Track).
- **Mobile :** la fenêtre utilise la hauteur disponible.

Voir [[Interface et paramètres]] et [[FEAT-0013 - Journée de bureau et quotas]].

## Non publié — Fiche « Current Task » au style de la maquette

- La fiche de la tâche en cours reprend le cadre cuivre et bois, la pastille CURRENT TASK, l'icône sur fond jaune et la consigne dans un bandeau doré. Sur mobile, elle ne recouvre plus les onglets Quota et Staff. Voir [[Système de tâches]].

## Non publié — Missions au style de la maquette

- La fenêtre Missions reprend la maquette cuivre et bois. Elle comprend un en-tête avec logo et écran CRT, des onglets à icône, un bandeau de progression doré et des cartes vertes à pastille. Daily, Weekly et Achievements partagent ce style. Voir [[FEAT-0009 - Registre des missions]].

## Non publié — Outillage Luau et bibliothèques

- Luau LSP 1.70.1, Selene 0.32.0, StyLua 2.6.0 et Blink 0.18.9 épinglés dans `rokit.toml`. Commandes communes `lune run setup`, `check`, `fmt`, `blink`. Fusion 0.3.0 ajouté via Wally. Aucune mécanique modifiée. Voir [[Outillage Luau]] et [[ADR-0010 - Outillage Luau et bibliothèques]].

## Non publié — Menus mobiles en paysage

- Paysage requis sur mobile. Les menus principaux s’ouvrent en plein écran avec Back. Menu, Quota et Staff sont accessibles depuis le HUD. Voir [[Interface et paramètres]].
- Missions est accessible dans le volet sur PC et dans la grille Menu sur mobile. Le bouton Menu reste en place lorsque la grille est ouverte. Quota, Staff et Event s’affichent dans un volet compact à droite sur mobile.

## Non publié — Barre du haut

- Le voile de Shop, Customize, Daily Rewards et Patch Notes couvre aussi le haut de l’écran, comme Settings et Branch.
- Ajout du groupe repliable Customize, Invite et Daily Rewards. Le calendrier présente sept jours d’aperçu. Patch Notes propose l’historique des nouveautés Evil Inc., et l’engrenage ouvre Settings. Voir [[Interface et paramètres]].

## Non publié — Refonte du registre Missions

- Ajout de Missions au volet latéral. Daily, Weekly et Achievements utilisent le kit Evil Inc. avec jauges, réinitialisations et état Paid. Track utilise le guidage existant. Voir [[FEAT-0009 - Registre des missions]].

## Non publié — Menu Branch

- Le volet latéral donne accès à Overview, Plan, Growth, Money et Upgrades. Horloge, horaires, quotas et effectif reflètent le serveur. Les systèmes financiers et les actions de gestion à venir disposent de leurs emplacements. Voir [[FEAT-0015 - Menu Branch]].

## Non publié — Profil employé

- Le volet de Departments donne accès à Profile. Career, Titles, Achievements, Ladder et Retire utilisent le kit Evil Inc. L’identité, la progression, le portefeuille, le total de tâches et l’échelle de carrière utilisent les données existantes. Voir [[FEAT-0014 - Profil employé]].

## Non publié — Volet Quota et Staff

- Le volet s’ouvre avec Tab sur ordinateur et avec une flèche sur téléphone. Il affiche la liste Staff à chaque ouverture.

- Volet supérieur droit pour les quotas par département, la liste des joueurs, les contributions horodatées, les affectations guidées et les trois missions Daily. Le bouton Event s’affiche seulement quand un événement est renseigné. Voir [[FEAT-0013 - Journée de bureau et quotas]], [[FEAT-0009 - Registre des missions]] et [[Interface et paramètres]].

## Non publié — Sales, rangs 24 à 30

- Sept tâches complètent le département sur le terminal personnel. Les clients y prennent rendez-vous, négocient leurs conditions et confirment leurs commandes. Voir [[Système de tâches]].

## Non publié — Tâches 3D, journée de bureau, Accounts à Management (2026-11-27)

- Corbeille revue : sac dans la corbeille (repli en liseré, sac plus bas), une seule cible et une anse fantôme pour les anses, plastique tendu derrière l'anse, nœud moins haut, sac neuf rond qui s'étire du côté tiré ; plantes : toutes les zones cochées à la réussite. Voir [[Système de tâches]].
- Retours de jeu Facilities : balai toujours propre, vrais déchets et dépôts plus tolérants, vitre savon + raclette, arrosoir infini, dépoussiérage plus rapide, aiguille et voyants corrigés, caméras fluides, tubes fluorescents refaits, coupures de courant plus rares, sol rose corrigé. Voir [[Système de tâches]].
- Tâches sur l'objet 3D : les dix tâches Facilities de l'ADR-0009 se font sur le vrai objet (sol, corbeille, plante, vitre, ordinateur, horloge, distributeur en plus du cadre et du tableau) ; décor gênant translucide, lampe adaptée à la distance. Voir [[ADR-0009 - Tâches sur l'objet 3D ou en panneau]].
- Tâches sur l'objet 3D (pilote) : Straighten a Crooked Frame et Erase the Plan se font sur le vrai cadre et le vrai tableau ; cadrage automatique et lampe locale du mode focus. Voir [[ADR-0009 - Tâches sur l'objet 3D ou en panneau]].
- Journée de bureau revue : l'entreprise ouvre à 7:00 (réunion), vote à 7:15, clients et tâches à 8:00 ; Normal Day ajouté (jour 1 sans réunion, défaut) ; sans vote, l'horaire de la veille est gardé ; menu de vote fermé dès la fin du vote ; vote affiché selon le serveur ; clients seulement bureau ouvert ; horloges murales corrigées. Voir [[FEAT-0013 - Journée de bureau et quotas]].
- Journée de bureau : horloge partagée (jour, heure, OPEN / CLOSED en direct dans le bandeau), réunion de 9:00 (+E$25), vote de l'horaire (court, long, 24 h) qui change la paie et l'énergie, bureau fermé la nuit, quotas du jour par département avec prime. Voir [[FEAT-0013 - Journée de bureau et quotas]].
- Management (rangs 61 à 70) : 15 tâches dans la nouvelle application Board du terminal (crise, conseil d'administration, objectifs, primes) ; tous les rangs de 1 à 70 ont désormais des tâches. Voir [[Système de tâches]].
- HR (rangs 51 à 60) : 15 tâches dans la nouvelle application HR du terminal (recrutement, plannings, congés, salaires, grève des minions). Voir [[Système de tâches]].
- Legal (rangs 41 à 50) : 15 tâches dans la nouvelle application Legal du terminal (tris, dossiers, feuilles de calcul, audit). Voir [[Système de tâches]].
- Accounts (rangs 31 à 40) : 15 tâches dans la nouvelle application Ledger du terminal ; pénalité sur les mauvais choix des dossiers (Sales et Accounts). Voir [[Système de tâches]].

## Non publié — Bandeau de carrière et pauses des employés

- Bandeau supérieur en deux rangées. Jour, heure, étoiles, progression vers la prochaine étoile et ouverture sont illustrés par des valeurs de maquette. Le rang, le titre et la jauge d’XP suivent le joueur. La jauge d’énergie du portefeuille n’affiche plus de nombre. Voir [[Interface et paramètres]].
- Les employés peuvent s’asseoir ou prendre un café dans la salle de pause pendant leur tournée. Voir [[FEAT-0011 - Employés et visiteurs]].

## Non publié — Énergie et salle de pause

- Jauge d’énergie active dans le portefeuille. Chaque tâche réussie coûte 10 points et le joueur récupère plus vite sur une chaise ou un fauteuil. Deux fontaines à eau dans l’open space et machine à café utilisable dans la salle de pause. Voir [[FEAT-0012 - Énergie]].
- Retrait du panneau d’accueil, du quota de succursale, de sa prime et de leurs indicateurs du HUD. Voir [[FEAT-0007 - Dossier de succursale]].

## Non publié — Employés et visiteurs

- Quatre employés avec postes réservés et conversations, deux files de visiteurs à l’accueil avec jauge de satisfaction et départ à l’expiration. Voir [[FEAT-0011 - Employés et visiteurs]].
- Patience portée à trois minutes. Tenues de bureau du catalogue, visiteurs inspirés des amis, bulles natives, collisions joueur–PNJ désactivées et reprise des déplacements après le fauteuil.

## Non publié — Bureau personnel

- Attribution d’un bureau libre dans l’open space, plaque de rang personnalisée et terminal individuel au fond Evil Inc. Voir [[FEAT-0010 - Bureau personnel]].

## Non publié — Portefeuille

- Nouveau HUD de portefeuille au style de Departments. Affiche les EvilBucks, la prime de succursale active et les emplacements de trésorerie et d’énergie. Voir [[Interface et paramètres]].

## Non publié — Registre des missions

- Missions quotidiennes et hebdomadaires avec versement automatique. Ajout de trois jalons de carrière et migration des profils en v4. Voir [[FEAT-0009 - Registre des missions]].

## Non publié — Finitions de balai (2026-11-26)

- Premier achat en EvilBucks sur l’établi de Maintenance. Les finitions possédées et équipées sont enregistrées dans le profil v3 et visibles pendant le travail. Voir [[FEAT-0008 - Finitions de balai]] et [[DataStore]].

## Non publié — Dossier de succursale (2026-11-26)

- Tableau de service à l’accueil, suivi dans le HUD et prime d’équipe sur les trois interventions suivant le quota. Les repères personnels tiennent compte du rang. Voir [[FEAT-0007 - Dossier de succursale]].
- Les essais économiques peuvent démarrer avec des profils Studio en mémoire. Voir [[DataStore]].

## Non publié — Registre Departments (2026-11-26)

- Refonte du registre dans le style de Settings. Ajout des états d’accès par rang, de la mise en page portrait et du compteur personnel « You » dans le panneau de classement. Voir [[FEAT-0002 - Departments]].
- Voile plein écran et clic sonore communs à Departments et Settings. Fermeture au clic extérieur, correction du fond du pictogramme Sales.

## Non publié — Skills du dépôt (2026-11-26)

- Retrait de l’installation imbriquée de `roblox-brain` et de son lockfile. Ajout des guides de physique et de personnages, et mise à jour du guide UI à partir de `awesome-gamedev-agent-skills`.

## Non publié — Entretien Custodial (2026-11-26)

- Refonte du sol avec empreinte du balai, café séché, rinçage et seuil de 95 %. Voir [[FEAT-0001 - Clean the Floor]].
- Corbeilles avec trajet de collecte et pose du sac neuf, arrosage à sept zones et vitre à trois outils. Voir [[FEAT-0006 - Entretien Custodial]].

## Non publié — Tâches de bureau (2026-11-26)

- Ajout de l’effacement du plan et du doseur du terrarium pour Facilities. Voir [[FEAT-0004 - Tableau et terrarium]].
- Ajout du tri des capsules et du transport de caisses Evil Cola pour Supplies. Voir [[FEAT-0005 - Premières tâches Supplies]].

## Non publié — Validation des tâches (2026-11-26)

- La chaudière et les quatre tâches Custodial calculent leur réussite côté serveur à partir des gestes. Chaque occurrence réussie crédite en une opération les EvilBucks, l’XP et les statistiques du profil. Le classement Facilities reçoit la réussite confirmée. Voir [[Système de tâches]].

## Non publié — Map, fondations, tâches et HUD (2026-11-26)

- Terminal de bureau : applications Mail, Catalog et Quotes ; premières tâches Sales (rangs 21 à 23) faites au poste attribué, dans une fenêtre d'application à l'intérieur du terminal. Voir [[FEAT-0010 - Bureau personnel]].
- Supplies rangs 13 à 20 : Pack an Order, Weigh Packages, Unload a Delivery, Count the Inventory, Deliver Classified Equipment, Prepare a Secret Shipment. Voir [[Système de tâches]].
- Nouvelles tâches Supplies : Deliver Internal Files (rang 12) et Inspect Suspicious Packages (rang 15). Voir [[Système de tâches]].
- Nouvelles tâches Facilities rang 9 et 10 : Repair the Blast Doors et Calibrate the Backup Generator ; Facilities couvre désormais les rangs 1 à 10. Voir [[Système de tâches]].
- Nouvelle tâche Facilities rang 8 : Fix the Security Cameras (6 caméras dans le bureau). Voir [[Système de tâches]].
- La course consomme 2 d'énergie par seconde et bloque la récupération ; impossible de courir à 0. Voir [[FEAT-0012 - Énergie]].
- Vitesse de marche 18, sprint 22 (Shift, L3 ou bouton RUN sur mobile) avec effet caméra de course. Voir [[Interface et paramètres]].
- PC : les HUD gardent les proportions validées en 1920 × 1080 sur toute taille d'écran. Voir [[Interface et paramètres]].
- Mobile : la disposition des HUD ne bascule plus en PC quand le clavier sert ; bulles de tâches, repères et bulles de discussion réduits sur petit écran. Voir [[Interface et paramètres]].
- Nouvelles tâches Facilities : Clear the Paper Jam (rang 6) et Replace Fluorescent Tubes (rang 7). Voir [[Système de tâches]].
- HUD tactiles adaptés aux tablettes (taille selon l'écran) et au portrait ; onglet Departments sous Missions. Voir [[Interface et paramètres]].
- HUD repensés pour mobile (portefeuille en haut à gauche, bandeau compact en bas au centre) ; sur PC le bandeau remonte au niveau du bouton Paramètres. Voir [[Interface et paramètres]].
- Bandeau du haut (jour, heure, étoiles, OPEN, rang et XP) refait d'après la maquette, même style que le portefeuille. Voir [[Interface et paramètres]].
- HUD du portefeuille (bas gauche) refait d'après la maquette : cadre cuivre octogonal, pastille dorée du solde, jauge Energy segmentée. Voir [[Interface et paramètres]].
- Nouvelle tâche Facilities rang 6 : Clean Suspicious Residue (résidu vert qui bulle, 34 XP, 5 E$). Voir [[Système de tâches]].
- Tous les textes du jeu passent en anglais (interfaces, prompts, notifications, panneaux de tâches, outils, panneaux de la map, messages console). Voir [[ADR-0006 - Textes du jeu en anglais]].
- Fiche « Tâche en cours » en haut à droite pendant un chemin guidé (tâche, consigne, croix pour abandonner l'étape) ; les bulles des autres tâches sont masquées pendant le guidage. Voir [[Système de tâches]].
- Toutes les tâches existantes passent en panneaux 2D façon Among Us ; chemins guidés pour le balai, l'arrosoir et la caisse Evil Cola.
- Empty the Trash en panneaux 2D façon Among Us (corbeille, installation du sac) et chemin en pointillés entre les étapes. Voir [[Système de tâches]].
- Map reconstruite d'après le plan de référence : accueil avec banque face à l'entrée, open space à îlots en croix, lounge, Facilities, Creature Care, Branch Management, Meeting, Laboratoire, Break Room, People Office, Printing, Supplies, ville tout autour. Voir [[ADR-0004 - Reconstruction de la map (plan de référence)]].
- Clean the Floor utilise la même barre de tâche que les autres tâches (progression du nettoyage affichée).
- Barre de progression des tâches déplacée en bas au centre (nouveau style) ; bouton Paramètres aligné sur les boutons natifs de la barre du haut.
- Menu Paramètres au style Evil Inc. (audio, interface, gameplay, commandes), bouton Paramètres dans la barre du haut, musique d'ambiance, Dev Tool (sons, lancement de tâches, joueurs). Voir [[Interface et paramètres]].
- Phase 1 : système de tâches, XP et promotions, EvilBucks par tâche, incidents Facilities (portrait, panne de courant et sa chaîne), fenêtre de promotion et choix du département. Voir [[Système de tâches]] et [[FEAT-0003 - Incidents Facilities]].
- Fondations : profil joueur persistant (ProfileStore), architecture services et contrôleurs, signaux de jeu, échelle de 70 rangs sur 7 départements, monnaie EvilBucks. Voir [[ADR-0003 - Fondations techniques]].
- Refonte visuelle de la map active : palette rétro-industrielle chaude, éclairage de crépuscule, baie panoramique sur une ville et son Evil Spire, globe central, salles thématiques et animations d'ambiance. Voir [[Direction artistique - Bureau]] et [[ADR-0002 - Refonte visuelle de la map active]].
- Prototype de direction artistique sur copie : accueil, poste pneumatique et aile ouest. Voir [[Direction artistique - Bureau]].

## Non publié — Vault, premier secteur et Clean the Floor (2026-11-25)

- Ajout du menu coulissant et de Departments, des travaux disponibles et du classement par tâches terminées. Voir [[FEAT-0002 - Departments]].
- Titres de rang sur deux lignes : couleur individuelle du grade et couleur du département. Voir [[Progression]].
- Titres de rang plus discrets et redimensionnés par la perspective. Voir [[Progression]].
- Ajout de 71 rangs et de leurs titres au-dessus des avatars. Voir [[Progression]].
- Le balai est visible pendant le frottement et l’avatar est masqué pendant le zoom. Voir [[FEAT-0001 - Clean the Floor]].
- E ouvre désormais une vue rapprochée en plongée avant le frottement de la tache. Voir [[FEAT-0001 - Clean the Floor]].
- Clean the Floor passe au frottement à la souris ou au doigt. Voir [[FEAT-0001 - Clean the Floor]].
- Ajout du premier métier jouable : balai dans Printing et taches de café aléatoires avec un plafond de cinq. Voir [[FEAT-0001 - Clean the Floor]].
- Carte terminée pour le prototype des métiers : sept salles équipées et dix-huit repères de station. Voir [[Premier secteur du bureau]].
- Open space réaménagé en deux îlots, plafond et éclairage intégrés, impression et salle de réunion meublées. Voir [[Premier secteur du bureau]].
- Premier secteur du bureau construit en mode Edit : arrivée, accueil, huit postes, façades vitrées et station d’impression décorative. Voir [[Premier secteur du bureau]].
- Documentation de la vision d’Evil Inc. et ajout de l’[[Audit initial de la carte]].
- Inventaire initial du dépôt et du place. Voir [[Devlog]] pour les contrôles et [[Contexte du projet]] pour la version de jeu.
- Mise en place du Vault de projet, des vues Dataview et des procédures Codex.
