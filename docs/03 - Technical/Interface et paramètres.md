---
type: systeme
etat: "en_cours"
---

# Interface et paramètres

## Kit UI Evil Inc.

`src/client/UI/Kit.luau` : panneaux bois et sombre, boutons et onglets teintables, curseurs, cases à cocher, tuiles d'icône, bandes diagonales, mise à l'échelle de l'écran. Les images sont dans `ReplicatedStorage.UI_Folder` (préfixe `EI_`, sources dans `Assets/UI`). Roblox réduit les images à 1024 px de côté : `src/shared/UIImages.luau` recadre la zone utile et calcule les marges 9-slice à partir de la taille d'origine. `EI_Btn` et `EI_Tab` sont gris et se teintent par `ImageColor3`. Polices : Oswald (titres), Roboto Condensed (libellés). Les glyphes ✕, ↻ et ⚙ ne s'affichent pas dans ces polices : utiliser « X » ou un emoji (⚙️).

## Barre du haut

Les boutons natifs (logo, menu, chat, micro) font partie de la CoreGui et ne peuvent pas être restylés par un jeu. `TopBar.luau` ajoute le bouton Paramètres au gabarit des boutons natifs (rond sombre de 44 px, engrenage blanc du client Roblox, aligné sur leur centre) et masque la liste des joueurs, les émotes et la barre de vie (le sac à dos reste pour le balai).

`CareerHud.luau` affiche le jour, le numéro de jour, l’heure, les étoiles avec une jauge jaune de progression et le statut d’ouverture au-dessus de la progression personnelle. L’en-tête utilise des valeurs fixes de maquette. Le rang, le titre du département et l’XP utilisent les attributs existants du joueur. Depuis le 26 novembre 2026, le bandeau (770 × 133) reproduit la maquette validée : cadre cuivre octogonal, case calendrier verte à rayures, case horaire dorée avec horloge, étoiles et jauge jaune, case OPEN vert lumineux, pastille dorée du rang, barre d’XP menthe. La même mise en page est réduite par `UIScale` sur les écrans étroits (au moins 0,35) ; le bouton Missions se place sous le bandeau s’il manque de place. Les primitives communes aux deux HUD (octogones, cases cerclées, rayures, textes) sont dans `Client/UI/CopperKit.luau`.

## Paramètres

`SettingsMenu.luau`, reproduction de la maquette : onglets Gameplay (repères de tâches, titres des joueurs), Audio (musique, effets sonores, ambiance, muet), Interface (taille 80–120 %, masquer le HUD), Commandes (rappel des touches). Aperçu immédiat ; « Appliquer » sauvegarde dans le profil (`Settings`, schéma v2, voir [[DataStore]]) ; « Fermer » annule ; « Réinitialiser » remet les défauts. Les volumes pilotent les SoundGroups `Music`, `SFX` et `Ambience` créés par le serveur ; `Shared.Assets.play` range chaque son dans son groupe.

Musique : `ReplicatedStorage.Music_Folder`, trois morceaux libres de la Creator Store (Noir Ghost Lounge, Lounge Elevator Jazz, Sneak Up), lus en boucle par `Music.luau`.

## Departments

Settings et Departments partagent le même voile noir léger sur tout l’écran. Un clic sur le voile ferme le menu comme la croix. Les clics sur le cadre et les zones vides sont captés par la fenêtre. Dans Settings, fermer par le voile annule aussi l’aperçu des réglages encore en attente d’application.

Les boutons et cases de menus utilisent un clic fixe dans le groupe `SFX`. Le son précédent s’arrête au clic suivant pour éviter la superposition.

Le registre réutilise les panneaux et boutons `EI_*` du kit. Il respecte l’échelle d’interface et le masquage du HUD. La composition large juxtapose les tâches et le classement, et la composition portrait les empile sous une barre défilante. Le rang requis vient de `Shared.Ranks`, les lignes de tâches de `Shared.TaskCatalog`. Voir [[FEAT-0002 - Departments]].

## Portefeuille

`WalletHud.luau` affiche les EvilBucks du joueur à partir de son attribut répliqué. Depuis le 26 novembre 2026, le panneau (300 × 152) est dessiné en Frames d'après la maquette validée : cadre cuivre octogonal sur fond bois, ligne Wallet verte avec badge doré « $ », rayures et pastille dorée octogonale du solde, lignes Company funds et Energy cerclées de cuivre, jauge à 10 segments. Il se place en bas à gauche sur bureau, sous Missions en portrait et à côté du bouton en paysage tactile compact. Il suit les réglages de taille et de masquage du HUD.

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
- Tactile (`PreferredInput == Touch`) : portefeuille en haut à gauche réduit (`CopperKit.TouchWalletScale` = 0,55), bouton Missions dessous ; bandeau compact (507 × 129 : heure, étoiles, OPEN, puis rang et XP, sans calendrier ni titre) en bas au centre, entre le stick et le saut ; onglet Departments placé sous le bouton Missions réel (au moins à 60 % de la hauteur), recalé quand l'écran change.
- Taille tactile : facteur `CopperKit.touchFactor` = plus petit côté de l'écran / 400, borné entre 1 et 1,8 (téléphone 1, iPad jusqu'à 1,8). En portrait, le bandeau compact passe au-dessus du stick et du saut, sur toute la largeur.

### Mise à l'échelle tactile et bulles (26 novembre 2026)

- Choix de la disposition : `CopperKit.touchLayout(viewport)` = appareil tactile ET (entrée tactile active OU petit côté de l'écran < 1050 px), manette exclue. Utilisé par `WalletHud`, `CareerHud` et l'onglet Departments. Avant, la disposition suivait `PreferredInput` seul et basculait en PC dès qu'une touche clavier était utilisée (émulateur).
- `Controllers/BillboardScale.luau` : tous les `BillboardGui` du PlayerGui et du Workspace (bulles de tâches, repère de guidage, « Your desk », visiteurs…) sont réduits selon le petit côté de l'écran / 720, entre 0,55 et 1 (taille d'origine dans l'attribut `BaseSize`, `UIScale` « AutoScale » pour le contenu ; exclusion par l'attribut `NoAutoScale`). La taille du texte du bubble chat suit le même facteur. PC et tablettes inchangés.
- Échelle PC : `CopperKit.desktopScale` = min(largeur / 1920, hauteur / 1080) de l'écran entier (caméra), borné entre 0,45 et 1,5, multiplié par le réglage de taille d'interface. Référence validée : en 1920 × 1080, le bandeau fait 770 px (40 % de la largeur). Appliquée au bandeau, au portefeuille, au bouton Missions (UIScale) et à l'onglet Departments (UIScale, position fermée ajustée).

### Déplacement et sprint (26 novembre 2026)

- Marche 18 (`StarterPlayer.CharacterWalkSpeed` dans `default.project.json`), course 22 ; valeurs dans `GameConfig.Movement`.
- `Controllers/Sprint.luau` : Shift gauche/droit maintenu (PC, action « EvilSprint » prioritaire, remplace le verrouillage Shift de Roblox), L3 (manette), bouton rond « RUN » à bascule en tactile, placé au-dessus à gauche du bouton de saut. La vitesse n'est modifiée que si elle vaut 18 ou 22 (gel du mode focus et vitesse du Dev Tool respectés).
- Effet de course : le champ de vision passe de sa valeur de base à +8 (lissé) et la caméra oscille légèrement (`Humanoid.CameraOffset`) tant que le joueur court en mouvement au sol ; seulement avec la caméra de jeu normale.
- Menu Paramètres, onglet Controls : ligne « Shift — Sprint (hold) ».
- Énergie : pendant la course, pas de récupération et perte de 2 par seconde (`GameConfig.Energy.sprintPerSecond`). Le serveur (`Services/Energy`) détecte la course par la vitesse réelle au sol (> marche + 1,5 studs/s), sans faire confiance au client. À 0 d'énergie, le client ne lance plus la course.
- Limite connue : la vitesse est fixée côté client (le personnage appartient au client) ; pas de contrôle anti-triche de vitesse côté serveur.
