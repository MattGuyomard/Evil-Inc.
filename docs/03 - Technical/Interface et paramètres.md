---
type: systeme
etat: "en_cours"
---

# Interface et paramètres

## Système commun (30 novembre 2026)

Non testé en Studio. Décision : [[ADR-0012 - Système d'interface commun]].

- **`UI/Theme.luau`** regroupe la palette cuivre et bois, les polices (Oswald, Roboto Condensed, et Fredoka One pour les panneaux de tâches), les symboles d'état en emoji, les statuts, les couches d'affichage, les durées et les espacements.
- **`UI/Motion.luau`** fournit `tween`, `pop`, `countUp`, `shake` et `reduced()`. Le mouvement réduit suit le réglage système de Roblox et la case « Reduce motion » (Settings → Interface).
- **`UI/Confetti.luau`** lance des confettis, supprimés en mouvement réduit.
- **`UI/Feed.luau`** gère le fil de notifications en haut au centre, sous le bandeau de carrière sur ordinateur et en haut en tactile. Toasts, cartes de récompense et astuces d'accueil s'y empilent, à six éléments au plus, et le plus ancien toast part en premier.
- **Couches d'affichage** (`Theme.Layers`), une valeur par écran :

| Couche | Ordre |
| --- | --- |
| Sprint, fiche de tâche, HUD | 5, 6, 8 |
| Orientation, Quota/Staff | 10, 12 |
| Barre du haut, réunion | 15, 16 |
| Grille Menu, volet latéral | 18, 19 |
| Settings, volet compact | 20, 21 |
| Terminal, menus du haut, Dev Tool | 22, 23, 24 |
| Panneau de tâche, barre de tâche | 40, 41 |
| Fil de notifications, promotion, bienvenue | 44, 46, 48 |

- **Toasts** : carte bois avec un liseré cuivre, un bandeau et une pastille à symbole selon le type (gain, info, refus). Ils restent 3,2 s, et 4 s pour un refus.
- **Écran de promotion.** Il s'ouvre à chaque montée de rang (attribut `CareerRank`), après la fin de la tâche en cours.
  - Contenu : médaillon du rang qui défile de l'ancien au nouveau, titre affiché, département, et jusqu'à trois tâches qui s'ouvrent (sinon le prochain rang à nouvelles tâches).
  - Récompense visuelle : rayons et confettis.
  - Quand un département se débloque (`PromotionOffer`), l'écran propose « Join <département> » ou « Later », et le serveur valide l'affectation. Sinon, un bouton « Continue ».
  - À la manette, le bouton principal est sélectionné. Le toast « Promotion! » du serveur n'est plus affiché.
- **Symboles en plus des couleurs** :
  - chrono de la barre de tâche : ⏱️, puis ⚠️ au-delà du temps de référence ;
  - erreurs : ❌ ;
  - énergie basse : « Low ⚠️ » ;
  - série : 🔥 ;
  - journal Activity : 👋 arrivée, 🚪 départ, 📉 perte, ✅ gain ;
  - lignes de bonus de la carte de récompense.
- **Barre de tâche** : couleurs du thème et police Oswald pour le titre. Le reflet animé en boucle est supprimé. En mode panneau, la puce du chrono se place en bas sur ordinateur et en haut en tactile, pour ne pas couvrir le bandeau de carrière.
- **Manette** : les boutons du kit grossissent quand ils sont sélectionnés, comme au survol.
- **Accueil** : [[FEAT-0016 - Accueil des nouveaux employés]].

## Kit UI Evil Inc.

`src/client/UI/Kit.luau` : panneaux bois et sombre, boutons et onglets teintables, curseurs, cases à cocher, tuiles d'icône, bandes diagonales, mise à l'échelle de l'écran. Les images sont dans `ReplicatedStorage.UI_Folder` (préfixe `EI_`, sources dans `Assets/UI`). Roblox réduit les images à 1024 px de côté : `src/shared/UIImages.luau` recadre la zone utile et calcule les marges 9-slice à partir de la taille d'origine. `EI_Btn` et `EI_Tab` sont gris et se teintent par `ImageColor3`. Polices : Oswald (titres), Roboto Condensed (libellés). Les glyphes ✕, ↻ et ⚙ ne s'affichent pas dans ces polices : utiliser « X » ou un emoji (⚙️).

## Barre du haut

Les commandes natives (logo, menu, chat, micro et sac à dos selon le client) restent dans la CoreGui. `TopBar.luau` place Shop puis la flèche et le groupe Customize, Invite a friend et Daily Rewards, puis Patch Notes et Settings sur la droite. Selon l’espace disponible, la flèche ouvre un volet compact. Le dialogue d’invitation appartient à Roblox. Settings ouvre le menu existant.

`UI/TopBarMenus.luau` contient le calendrier Daily Rewards, les notes et les accès Shop et Customize. Daily Rewards montre les sept jours en aperçu, avec le dernier jour mis en avant. La série, le délai de 48 h, les boosts et le crédit de récompenses restent à implémenter. Shop indique l’établi des finitions de balai, et Customize présente l’emplacement de garde-robe et de décoration de poste.

Le journal liste les éditions fournies par `UI/PatchIssues.luau`. On peut passer à l’édition précédente ou suivante, ou ouvrir l’archive. « Mark as read » retire le signalement de la dernière édition le temps de la session.

Shop, Customize, Daily Rewards et Patch Notes utilisent le même voile noir semi-transparent plein écran que Settings et Branch. Le voile couvre la zone de la barre du haut et ferme le menu au clic extérieur. Le volet compact reste sous la barre dans son propre `ScreenGui`.

`CareerHud.luau` affiche le jour, le numéro de jour, l’heure, les étoiles avec une jauge jaune de progression et le statut d’ouverture au-dessus de la progression personnelle. Le rang, le titre du département et l’XP utilisent les attributs existants du joueur. Depuis le 26 novembre 2026, le bandeau (770 × 133) suit la maquette validée avec un cadre cuivre octogonal, une case calendrier verte, une case horaire dorée et une barre d’XP menthe. La mise en page sur ordinateur est réduite par `UIScale` sur les écrans étroits. Les primitives communes aux deux HUD sont dans `Client/UI/CopperKit.luau`.

## HUD Quota et Staff

Le volet `OfficeHub` en haut à droite utilise le kit bois, cuivre et vert sombre. Quota montre les objectifs d’équipe. Staff regroupe les joueurs connectés selon leur affectation et donne accès à Activity, Mail et aux trois missions Daily du [[FEAT-0009 - Registre des missions]]. Le bouton de groupe est en attente. Le bouton Event apparaît lorsqu’un événement fournit un `Workspace.OfficeEventTitle` non vide et affiche `OfficeEventDescription` si elle existe. Voir [[FEAT-0013 - Journée de bureau et quotas]].

Sur ordinateur, le volet démarre replié. Tab ouvre Staff ou replie le volet. Sur mobile, Quota et Staff sont empilés en haut à droite. Un appui ouvre le volet défilant à gauche des boutons et laisse le bureau visible. La croix ou un nouvel appui sur l’onglet actif ferme le volet. Event utilise la même disposition lorsqu’une annonce existe.

Depuis le 2026-11-28, la fenêtre suit la maquette cuivre et bois.

- **Structure :** un en-tête avec pictogramme, titre, écran CRT (masqué sur mobile) et croix ronde. Staff a quatre sous-onglets à pictogramme : Staff, Activity, Mail et Missions. La liste occupe un cadre vert à liseré doré, avec un pied de page.
- **Staff :**
  - Les joueurs sont regroupés par département. Chaque en-tête se replie et affiche son nombre de membres.
  - Chaque ligne montre l’avatar (`GetUserThumbnailAsync`, mis en cache), le nom affiché, le @pseudo et un badge de rang.
  - Le titre du rang suit la règle du HUD de carrière : il est plafonné au chef du département affecté. Le badge porte une couronne pour le chef, deux chevrons vers le bas pour les rangs 7 à 9 et deux chevrons vers le haut en dessous.
  - Le joueur local est surligné en vert. Le pied de page compte les membres et propose une recherche par nom (masquée sur mobile).
- **Activity :** les colonnes What happened / Time. Une entrée est bleue pour une arrivée ou un départ, verte pour un gain et rouge pour une perte.
- **Mail :** la carte « Join our group » (bouton Join · Soon désactivé tant que le groupe n’existe pas). Les affectations proposées ne passent plus par Mail : elles restent dans Quota.
- **Missions :** les trois Daily en cartes compactes (pastille, titre, consigne, récompense, statut et jauge).
- **Quota (« Today's Quota ») :** une carte par département avec un objectif. Elle indique la récompense par contributeur, le compte de tâches et une jauge, puis les tâches déjà comptées (✓) et les affectations disponibles avec Track. Le pied de page affiche les employés en service.
- **Mobile :** la fenêtre peut prendre toute la hauteur de l’écran tant qu’elle est ouverte, et s’ajuste à son contenu.

## Menus en paysage sur mobile

`StarterGui.ScreenOrientation` est réglé sur `LandscapeSensor` dans le projet Rojo et dans le place Studio. Les deux sens du paysage sont autorisés. Sous le portefeuille, Menu garde sa position lorsqu’il devient Close. `UI/MobileLauncher.luau` place à côté une grille de trois colonnes donnant accès à Branch, Missions, Profile, Departments, Invite, Daily Rewards et Patch Notes. La case Skills signale la fonctionnalité à venir.

`UI/MobileMenu.luau` présente Shop, Customize, Daily Rewards, Patch Notes, Settings, Branch, Missions, Profile et Departments en pages opaques avec un en-tête commun. Back ferme la page et rétablit la vue du bureau. Le bouton laisse de la place aux commandes natives. Les onglets de Branch et Settings restent à gauche, et le contenu long défile à droite. Sur ordinateur, ces menus utilisent des fenêtres avec un voile.

## Paramètres

`SettingsMenu.luau`, reproduction de la maquette : onglets Gameplay (repères de tâches, titres des joueurs), Audio (musique, effets sonores, ambiance, muet), Interface (taille 80–120 %, masquer le HUD, réduire les animations), Controls (rappel des touches). Aperçu immédiat ; « Apply » sauvegarde dans le profil (`Settings`, schéma v2, voir [[DataStore]]) ; « Close » annule ; « Reset » remet les défauts. Les volumes pilotent les SoundGroups `Music`, `SFX` et `Ambience` créés par le serveur ; `Shared.Assets.play` range chaque son dans son groupe.

Musique : `ReplicatedStorage.Music_Folder`, trois morceaux libres de la Creator Store (Noir Ghost Lounge, Lounge Elevator Jazz, Sneak Up), lus en boucle par `Music.luau`.

## Departments

Settings et Departments partagent le même voile noir léger sur tout l’écran. Un clic sur le voile ferme le menu comme la croix. Les clics sur le cadre et les zones vides sont captés par la fenêtre. Dans Settings, fermer par le voile annule aussi l’aperçu des réglages encore en attente d’application.

Les boutons et cases de menus utilisent un clic fixe dans le groupe `SFX`. Le son précédent s’arrête au clic suivant pour éviter la superposition.

Le registre réutilise les panneaux et boutons `EI_*` du kit. Il respecte l’échelle d’interface et le masquage du HUD. La composition large juxtapose les tâches et le classement, et la composition portrait les empile sous une barre défilante. Le rang requis vient de `Shared.Ranks`, les lignes de tâches de `Shared.TaskCatalog`. Voir [[FEAT-0002 - Departments]].

## Profile

Le volet latéral de `Controllers/Departments.luau` partage la flèche entre Profile et Departments. `UI/ProfileView.luau` réutilise le voile, le kit en bois et métal, les réglages d’interface et le clic sonore. L’identité reste visible au-dessus de la page défilante. Les cinq onglets sont documentés dans [[FEAT-0014 - Profil employé]].

Le portrait vient du service de miniature de Roblox. Le rang, l’affectation, l’XP, le portefeuille et le total de tâches utilisent les attributs répliqués existants. Ladder lit `Shared.Ranks` et `Shared.TaskCatalog`. Le profil reste en lecture seule côté client, avec des emplacements pour les données futures.

## Branch

`UI/BranchView.luau` utilise le volet et le cycle de fermeture de Departments et Profile. Les sections Overview, Plan, Growth, Money et Upgrades s’adaptent à la largeur disponible. Le bouton d’aide affiche le répertoire dans la fenêtre. Le lien « What tiers give » ouvre Growth → Next Tier.

Le menu lit `Shared.OfficeDay`, les compteurs de `ReplicatedStorage.DailyQuotas`, les attributs d’annonce de l’Office Hub, la liste des joueurs et l’attribut EvilBucks du joueur. La vue se rafraîchit pendant l’ouverture. Les systèmes de gestion à venir n’ont pas de connexion serveur. Voir [[FEAT-0015 - Menu Branch]].

## Missions

`UI/MissionRegister.luau` s’ouvre depuis la flèche du volet latéral sur PC et la grille Menu sur mobile. Daily et Weekly affichent la progression fournie par `Shared.WorkJournal` et le temps jusqu’à la réinitialisation UTC. Achievements utilise les mêmes jalons que Profile via `UI/DailyMissions.luau`. Track réutilise la liste des affectations disponibles et la validation de trajet du RemoteFunction `OfficeMail`. Voir [[FEAT-0009 - Registre des missions]].

## Portefeuille

`WalletHud.luau` affiche les EvilBucks du joueur à partir de son attribut répliqué. Depuis le 26 novembre 2026, le panneau (300 × 152) est dessiné en Frames d'après la maquette validée : cadre cuivre octogonal sur fond bois, ligne Wallet verte avec badge doré « $ », rayures et pastille dorée octogonale du solde, lignes Company funds et Energy cerclées de cuivre, jauge à 10 segments. Il se place en bas à gauche sur ordinateur et en haut à gauche, au-dessus de Menu, sur mobile. Il suit les réglages de taille et de masquage du HUD.

Depuis le 30 novembre 2026 (non testé en Studio), un gain fait défiler le solde vers sa nouvelle valeur. La pastille rebondit et un « +E$ » doré s’élève. La pastille « STREAK ×N +X% XP » apparaît au-dessus du panneau sur ordinateur et en dessous en tactile. Sa jauge se vide jusqu’à la fin de la série et clignote dans les dernières secondes. Voir [[Système de tâches]].

## Carte de récompense

`Controllers/TaskCelebration.luau` (30 novembre 2026, non testé en Studio) écoute `TaskResult` et place la carte dans le fil de notifications (`UI/Feed`), sous le bandeau de carrière. Les cartes reçues en rafale passent en file et accélèrent.

1. La note S/A/B/C s’écrase dans un médaillon, avec des rayons pour S et A. Un ✓ remplace la note si la tâche n’est pas mesurée.
2. L’XP et les E$ de base défilent, puis grimpent à chaque ligne de bonus : note, prime S, série, missions.
3. Le record tombe en bandeau. Des confettis saluent les notes S et les nouveaux records.

Tous les montants viennent du serveur.

La jauge « Energy » lit `Player.Energy` et affiche des segments verts, ambre ou rouges selon la réserve. Les boissons affichent le gain réel ou le délai restant via les notifications. « Company funds » reste marqué « Soon ». Voir [[FEAT-0012 - Énergie]].

## Terminal personnel

Le terminal réutilise le kit de Departments et les assets `EI_Logo` et `EI_Emblem`. Sur un écran portrait, l’encart d’accueil passe sous le logo. Le terminal se ferme aussi lorsque le joueur quitte la zone du poste ou entame une tâche. Voir [[FEAT-0010 - Bureau personnel]].

## Dev Tool

Bouton dans les Paramètres, visible pour les comptes de `GameConfig.isDev` (UserId 223922708). Chaque action passe par le RemoteFunction `DevAction`, revérifié côté serveur.
- **Sons** : écoute de `Sounds_Folder` et `Music_Folder`, recherche, arrêt.
- **Tâches** : fait apparaître l'incident si besoin, téléporte devant l'objet et ouvre le geste ; la tâche reste à faire à la main. Les développeurs ignorent le rang requis.
- **Joueurs** : ajouter ou retirer des EvilBucks (jamais sous zéro), régler la vitesse de marche (0 à 200).

## Tests Studio (26 novembre 2026)

Ouverture du menu depuis la barre du haut, rendu conforme à la maquette après chargement des images, Dev Tool et liste des sons, lancement de « Set the Wall Clocks » et de la chaudière depuis le Dev Tool, geste de l'horloge validé (+14 XP), argent et vitesse modifiés. Non testés : tactile et manette dans les menus, deuxième joueur dans l'onglet Joueurs.

Voir [[Système de tâches]] et [[FEAT-0003 - Incidents Facilities]].

### Disposition PC et mobile des HUD (26 novembre 2026)

- PC : le bandeau du haut remonte au niveau des boutons Roblox (Paramètres) quand il reste au moins 290 px de chaque côté (`GuiService:GetGuiInset`), sinon il reste sous la barre Roblox. Portefeuille en bas à gauche.
- Tactile : portefeuille réduit en haut à gauche (`CopperKit.TouchWalletScale` = 0,55) avec Menu dessous. Le bandeau compact (507 × 129, avec heure, étoiles, ouverture, rang et XP) se place en bas au centre, entre le stick et le saut.
- Taille tactile : facteur `CopperKit.touchFactor` = plus petit côté de l'écran / 400, borné entre 1 et 1,8 (téléphone 1, iPad jusqu'à 1,8). En portrait, le bandeau compact passe au-dessus du stick et du saut, sur toute la largeur.

### Mise à l'échelle tactile et bulles (26 novembre 2026)

- Choix de la disposition : `CopperKit.touchLayout(viewport)` = appareil tactile ET (entrée tactile active OU petit côté de l'écran < 1050 px), manette exclue. Utilisé par `WalletHud`, `CareerHud`, `OfficeHub` et la navigation des menus.
- `Controllers/BillboardScale.luau` : tous les `BillboardGui` du PlayerGui et du Workspace (bulles de tâches, repère de guidage, « Your desk », visiteurs…) sont réduits selon le petit côté de l'écran / 720, entre 0,55 et 1 (taille d'origine dans l'attribut `BaseSize`, `UIScale` « AutoScale » pour le contenu ; exclusion par l'attribut `NoAutoScale`). La taille du texte du bubble chat suit le même facteur. PC et tablettes inchangés.
- Échelle PC : `CopperKit.desktopScale` = min(largeur / 1920, hauteur / 1080) de l'écran entier (caméra), borné entre 0,45 et 1,5, multiplié par le réglage de taille d'interface. Référence validée : en 1920 × 1080, le bandeau fait 770 px (40 % de la largeur). Appliquée au bandeau, au portefeuille et au volet de navigation (UIScale, position fermée ajustée).

### Déplacement et sprint (26 novembre 2026)

- Marche 18 (`StarterPlayer.CharacterWalkSpeed` dans `default.project.json`), course 22 ; valeurs dans `GameConfig.Movement`.
- `Controllers/Sprint.luau` : Shift gauche/droit maintenu (PC, action « EvilSprint » prioritaire, remplace le verrouillage Shift de Roblox), L3 (manette), bouton rond « RUN » à bascule en tactile, placé au-dessus à gauche du bouton de saut. La vitesse n'est modifiée que si elle vaut 18 ou 22 (gel du mode focus et vitesse du Dev Tool respectés).
- Effet de course : le champ de vision passe de sa valeur de base à +8 (lissé) et la caméra oscille légèrement (`Humanoid.CameraOffset`) tant que le joueur court en mouvement au sol ; seulement avec la caméra de jeu normale.
- Menu Paramètres, onglet Controls : ligne « Shift — Sprint (hold) ».
- Énergie : pendant la course, pas de récupération et perte de 2 par seconde (`GameConfig.Energy.sprintPerSecond`). Le serveur (`Services/Energy`) détecte la course par la vitesse réelle au sol (> marche + 1,5 studs/s), sans faire confiance au client. À 0 d'énergie, le client ne lance plus la course.
- Limite connue : la vitesse est fixée côté client (le personnage appartient au client) ; pas de contrôle anti-triche de vitesse côté serveur.
