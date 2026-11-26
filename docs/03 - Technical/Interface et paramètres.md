---
type: systeme
etat: "en_cours"
---

# Interface et paramètres

## Kit UI Evil Inc.

`src/client/UI/Kit.luau` : panneaux bois et sombre, boutons et onglets teintables, curseurs, cases à cocher, tuiles d'icône, bandes diagonales, mise à l'échelle de l'écran. Les images sont dans `ReplicatedStorage.UI_Folder` (préfixe `EI_`, sources dans `Assets/UI`). Roblox réduit les images à 1024 px de côté : `src/shared/UIImages.luau` recadre la zone utile et calcule les marges 9-slice à partir de la taille d'origine. `EI_Btn` et `EI_Tab` sont gris et se teintent par `ImageColor3`. Polices : Oswald (titres), Roboto Condensed (libellés). Les glyphes ✕, ↻ et ⚙ ne s'affichent pas dans ces polices : utiliser « X » ou un emoji (⚙️).

## Barre du haut

Les boutons natifs (logo, menu, chat, micro) font partie de la CoreGui et ne peuvent pas être restylés par un jeu. `TopBar.luau` ajoute le bouton Paramètres au gabarit des boutons natifs (rond sombre de 44 px, engrenage blanc du client Roblox, aligné sur leur centre) et masque la liste des joueurs, les émotes et la barre de vie (le sac à dos reste pour le balai).

## Paramètres

`SettingsMenu.luau`, reproduction de la maquette : onglets Gameplay (repères de tâches, titres des joueurs), Audio (musique, effets sonores, ambiance, muet), Interface (taille 80–120 %, masquer le HUD), Commandes (rappel des touches). Aperçu immédiat ; « Appliquer » sauvegarde dans le profil (`Settings`, schéma v2, voir [[DataStore]]) ; « Fermer » annule ; « Réinitialiser » remet les défauts. Les volumes pilotent les SoundGroups `Music`, `SFX` et `Ambience` créés par le serveur ; `Shared.Assets.play` range chaque son dans son groupe.

Musique : `ReplicatedStorage.Music_Folder`, trois morceaux libres de la Creator Store (Noir Ghost Lounge, Lounge Elevator Jazz, Sneak Up), lus en boucle par `Music.luau`.

## Dev Tool

Bouton dans les Paramètres, visible pour les comptes de `GameConfig.isDev` (UserId 223922708). Chaque action passe par le RemoteFunction `DevAction`, revérifié côté serveur.
- **Sons** : écoute de `Sounds_Folder` et `Music_Folder`, recherche, arrêt.
- **Tâches** : fait apparaître l'incident si besoin, téléporte devant l'objet et ouvre le geste ; la tâche reste à faire à la main. Les développeurs ignorent le rang requis.
- **Joueurs** : ajouter ou retirer des EvilBucks (jamais sous zéro), régler la vitesse de marche (0 à 200).

## Tests Studio (26 novembre 2026)

Ouverture du menu depuis la barre du haut, rendu conforme à la maquette après chargement des images, Dev Tool et liste des sons, lancement de « Set the Wall Clocks » et de la chaudière depuis le Dev Tool, geste de l'horloge validé (+14 XP), argent et vitesse modifiés. Non testés : tactile et manette dans les menus, deuxième joueur dans l'onglet Joueurs.

Voir [[Système de tâches]] et [[FEAT-0003 - Incidents Facilities]].
