---
type: audit
---

# Direction artistique - Bureau

## 26 novembre 2026 — Phase 1 sur copie

La géométrie testée est dans `Workspace.Office_ArtPreview`, décalée de +1 200 studs sur X. `Workspace.Office` reste la source de la map. Aucune version publiée ou sauvegardée. Voir [[GDD]], [[Assets]] et [[Premier secteur du bureau]].

### Audit

180 modèles sources de premier niveau ont été inventoriés et mesurés. Six cadrages d’un showroom temporaire ont servi à lire leurs silhouettes et couleurs par lots. Le showroom a été retiré. Les 1 760 fichiers de Models3D comprennent diverses représentations des mêmes ressources et ne sont pas 1 760 modèles Studio. Le dépôt contient également sept familles de packs locaux, dont deux kits audio sous Sounds. Les ressources 2D et audio ont été recensées comme fichiers, sans validation d’intégration, d’audition ou de permissions audio.

| Famille | Constat | Usage |
| --- | --- | --- |
| Mobilier civil Kenney | Stylisation simple, dominante neutre à l’import ; objets miniatures, par exemple desk 0,73 × 0,38 × 0,41 stud et chairDesk 0,33 × 0,61 × 0,31 | Redimensionner selon le gabarit joueur ; regrouper meubles et accessoires par fonction |
| Accessoires | Livres, lampes et plantes lisibles en silhouette, peu de détail isolément | Utiliser dans des ensembles de bureau, éviter les objets orphelins dans les allées |
| Mobilier domestique | Lits et sanitaires identifiables et hors contexte dans le bureau | Réserver aux zones dont la fonction le justifie |
| Kit spatial | Modules arrondis bleu et jaune, contraste fort avec le mobilier civil ; gate-door 4,20 × 5,62 × 1,40 studs, room-wide 20 × 4,25 × 12 | Écarter de l’espace administratif, réévaluer les détails techniques isolés et recolorés avant usage dans le labo |

### Direction et hiérarchie

Bureau rétro-industriel d’un service d’anomalies. Béton sable `#A2937C` et papier `#E5D2B0` en fonds, bois `#644531` et graphite `#2C322B` pour le mobilier, olive `#586351` et terre cuite `#85513C` en secondaires, laiton `#B58548` en accent local. Le regard va d’abord vers l’accueil et son enseigne, puis vers le poste pneumatique. Les archives et la table commune deviennent la destination de l’aile ouest. Les vitrages, les passages et les seuils servent d’intermédiaires visuels. Les portes et panneaux de service restent secondaires.

### Essais et corrections

Blockout de huit masses et axes, prises de vue à hauteur de joueur, puis finition de la copie. Les cadrages ont conduit à relever la retombée d’accueil, relever l’enseigne derrière le CRT, ajouter les suspentes et éclaircir les seuils. Le panneau suspendu a ensuite été réduit et l’îlot ouest a été décalé de 7 studs en X et 4 en Z avec ses repères. Les routes principales restent au même niveau ; le relief a été obtenu avec les retombées, le mobilier et la lumière.

Trois lectures en caméra Custom avec avatar visibles : accueil, poste pneumatique et table commune. Trajet hall–accueil–open space testé, puis trajet de l’accueil vers l’aile ouest après la dernière correction. Reste à harmoniser les pièces de service et à tester les valeurs de lumière et la lisibilité sur mobile et en multijoueur. La copie est une base de validation artistique, sans transfert à la map active.

## 26 novembre 2026 — Refonte appliquée à la map active

Direction retenue : le siège d'Evil Inc., étage 66, en 1986, au crépuscule. Bois noyer, plâtre crème, moquette lie-de-vin, laiton patiné et accents néon rouges. Le vert CRT est réservé aux laboratoires. Décision : [[ADR-0002 - Refonte visuelle de la map active]].

Les ajouts sont regroupés sous `Workspace.Office.Redesign`, un Model que la détection des sols de Clean the Floor ignore. Le décor extérieur est sous `Workspace.Backdrop`. Sauvegarde de la map d'origine : `ServerStorage.MapBackup_2026-11-26`. Les modèles Kenney sources, `Office_ArtPreview` et `Dummy` ont été rangés dans `ServerStorage.AssetLibrary`.

| Zone | Point focal |
| --- | --- |
| Hall d'ascenseur | Portique en laiton, annuaire de l'étage, axe vers le globe |
| Accueil | Mur logo rétroéclairé, galerie de trois vitrines avec cordons |
| Open space | Globe d'Evil Inc. tournant, colonnade, allées à liseré laiton |
| Overlook (ouest) | Baie panoramique de 76 studs sur la ville et l'Evil Spire, télescope |
| Salon clients (est) | Canapés cuir, vue sur les créatures |
| Salle de pause | Comptoir à café, tables avec suspensions, distributeur Evil Cola |
| Recherche | Cuve de confinement avec spécimen, ordinateurs à bandes, tableau noir |
| Créatures | Habitats lumineux, spécimens animés |
| Direction | Carte de domination, bibliothèques, tapis |

Animations locales : [`Ambience.client.luau`](../../src/client/Ambience.client.luau) gère les tags CollectionService `Spin`, `Bob`, `Blink` et `Flicker`.

Limites connues : aucune ambiance sonore n'a été ajoutée, car les fichiers de `Assets/Sounds` n'existent pas comme assets Roblox et leur import serait une publication. Deuxième passe : Printing (casiers de courrier, palette de papier, poste pneumatique), People Office (tapis, fauteuils visiteurs, classeurs, affiches), Facilities (mur à outils, établi, bande de sécurité, seau, panneau « Wet Floor », échelle, tuyaux), Logistics (palettes, diable, marquage au sol) et salle de réunion (fauteuils cuir, tapis, tableau « The Plan », crédence, faisceau du projecteur). Les chaises primitives de la salle de réunion sont rangées dans la sauvegarde.

Repères de maintenance : pour un modèle Kenney, l'avant est le LookVector de ses MeshParts. Les panneaux de salle suivent le style plaque noyer, cadre laiton, titre Bodoni crème doré et filet laiton. Tout calque posé au sol doit garder au moins 0,015 stud d'écart avec le calque voisin et rester sous +0,07, la hauteur des taches.

## 26 novembre 2026 — Reconstruction d'après le plan de référence

Décision : [[ADR-0004 - Reconstruction de la map (plan de référence)]]. Style : moquette lie-de-vin, boiseries sombres, cloisons vitrées à meneaux, plafond suspendu à dalles et pavés lumineux, bureaux bois à caisson métal, CRT beiges à écran vert, classeurs colorés, plantes, cuir marron. Panneaux de salle : plaque bois sombre, liseré doré, icône et titre Oswald crème, sous-panneaux au-dessus des portes. Logos : `EI_Logo` et `EI_Emblem` de `UI_Folder`.

Plan (u vers l'est de l'image, v vers le fond ; X = 47 − u, Z = 30 + v, sol à Y = 2, plafond à Y = 16) :

| Zone | Emprise (u, v) | Contenu |
| --- | --- | --- |
| Hall d'ascenseurs | 100–140, −22–0 | Spawn, trois ascenseurs, tapis |
| Accueil | 92–148, 0–26 | Tapis logo, banque d'accueil face à la porte, mur logo, coin attente |
| Open space | centre | Six îlots de quatre bureaux en croix, plantes, affiches |
| Lounge | autour de (162, 73) | Canapés Chesterfield, table ronde, globe, bibliothèque à trophées, lampadaires |
| Facilities | 18–78, 110–150 | Maintenance (établi, panneau à outils, coffres rouges, réacteur, râtelier à balais) et IT (baies serveurs à LED) |
| Creature Care | 92–162, 110–150 | Observation (grand bassin, créature, bulles) et Habitats (terrarium, cuve verte) |
| Branch Management | 172–240, 100–150 | Reports (bureau de direction, bibliothèques, portrait) et Approvals (tampons, trophées, classeurs) |
| Meeting | 0–50, 74–102 | Table ovale, fauteuils cuir, tableau blanc « Plan domination » |
| Laboratoire | 0–50, 38–74 | Paillasses, verrerie fluorescente, cuve à spécimen, douche de sécurité |
| Break Room | 0–78, 0–38 | Damier rouge, cuisine avec la machine à espresso, distributeur, tables bistrot |
| People Office | 182–240, 64–100 | Hiring (entretiens, tableau blanc) et Records (rangées de classeurs) |
| Printing | 182–240, 38–64 | Photocopieurs, table de tri, bannière |
| Supplies | 160–240, 0–38 | Stockroom (rayonnages, palette, diable) et Mailroom (casiers, chariot) |

Le décor de ville entoure désormais l'immeuble (copies allégées `CityEast`, `CityNorth`, `CitySouth` sous `Workspace.Backdrop`). Outils de construction réutilisables : `ServerStorage.MapKit` et `ServerStorage.MapProps` (non répliqués).
