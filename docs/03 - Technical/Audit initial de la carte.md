---
type: audit
---
# Audit initial de la carte

## Périmètre
Place Evil Inc. `128026798869651`, MCP Studio en mode Edit. Relevé de `Size`, `Position`, `CFrame`, `Anchored`, `CanCollide`, groupe de collision et couleur de chaque BasePart. Enveloppe obtenue à partir des coins en coordonnées monde, intersections par paire dans le plan XZ avec une tolérance de 0,001 stud. La Baseplate et le Dummy sont exclus des mesures du bureau. Voir [[GDD]], [[Architecture technique]] et [[Assets]].

## Mesures

| Zone | Réel X × Z | Centre X, Z | Aire en studs² | V4 | Recommandation |
| --- | --- | --- | ---: | --- | --- |
| Emprise des dalles | 280 × 230 | −71, 103 | 50 705 de dalles | 280 × 230 | Conserver |
| Open space + accueil | 230 × 155 (enveloppe) | −96, 90,5 | 27 945 de dalles | 230 × 135 | Conserver les dalles, compacter l’usage de l’accueil |
| Accueil | 115 × 67 | -38.5, 46.5 | 7705 | Ensemble 230 × 135 | 115 × 67 pour le premier essai |
| Stockage | 35 × 25 | 1.5, 0.5 | 875 | 35 × 25 | 35 × 25 pour le premier essai |
| Laboratoire | 110 × 50 | -156, 193 | 5500 | 110 × 50 | 110 × 50 pour le premier essai |
| Créatures | 50 × 58 | 44, 139 | 2900 | 50 × 58 | 50 × 58 pour le premier essai |
| Technique | 40 × 44 | 39, 88 | 1760 | 40 × 44 | 40 × 44 pour le premier essai |
| Réunion | 70 × 50 | -66, 193 | 3500 | 70 × 50 | 70 × 50 pour le premier essai |
| Pause | 42 × 40 | -190, 60 | 1680 | 42 × 40 | 42 × 40 pour le premier essai |
| Printing | 38 × 40 | -115, 60 | 1520 | 38 × 40 | 38 × 40 pour le premier essai |
| Direction | 50 × 50 | -6, 193 | 2500 | 50 × 50 | 50 × 50 pour le premier essai |
| RH | 35 × 40 | -151.5, 60 | 1400 | 35 × 40 | 35 × 40 pour le premier essai |
| Base_OpenSpace | 230 × 88 | -96, 124 | 20240 | 230 × 95 | 230 × 88 pour le premier essai |
| Hall | 45 × 25 | -38.5, 0.5 | 1125 | Non fixée | 45 × 25 pour le premier essai |

Les douze dalles sont horizontales en `Plastic`, épaisses de 1 stud. Leur centre est à Y≈1,5 et leur face supérieure à Y≈2. Aucune différence de niveau significative ni chevauchement à aire positive au seuil retenu. Les douze ont `Anchored=false`, `CanCollide=true`, groupe `Default`. `Murs.Portes` est vide. Le `SpawnLocation` en (0, 0,5, 0) est sous Stockage, son dessus à Y=1 touche le dessous du plancher. La Baseplate ancrée culmine à Y=0 et laisse environ 1 stud sous les dalles. Le Dummy mesure 4 × 5 × 1 par boîte englobante, membres inclus.

L’enveloppe comprend environ 13 695 studs² hors dalles. Cela traduit surtout le plan asymétrique, dont le décroché sud-ouest devant Pause/RH/Printing et la bande de 10 studs à l’est de Technique sous Créatures. Aucun vide intérieur fermé n’a été identifié sur les dalles. Vérifier le traitement de ces bords lorsque l’étage sera délimité. Les couleurs constatées diffèrent de la légende pour Créatures (Burnt Sienna, identique à Pause), Technique (Smoky grey, comme l’open space et le hall) et Stockage (CGA brown). Les dossiers sont une meilleure référence de fonction.

## Aménagement proposé

| Zone | Capacité indicative | Mobilier et stations | Lecture architecturale |
| --- | --- | --- | --- |
| Accueil | 2–4 | Comptoir, attente, signalétique et téléphone | Grand contact avec l’open space. Délimiter un noyau d’accueil de 50–65 × 35–45 à l’intérieur de la dalle, garder un trajet direct sur X≈−38 et affecter le surplus à la circulation et à l’attente. |
| Stockage | 1–2 | Rayonnages bas, chariot, préparation | 35 × 25 à tester avec rayons en U et voie centrale. Conserver l’accès par l’accueil, éviter un accès direct depuis le hall public. |
| Laboratoire | 2–4 | Plans de travail, appareils analogiques, chariot | Créer deux îlots visibles par vitrage côté Z=168. Placer appareils et rangements en fond, façade dégagée pour les dépôts et collectes. |
| Créatures | 1–3 | Capsules, contrôle, alimentation fictive | Garder une allée d’observation au bord ouest, consoles en retrait, capsules au fond avec marge hors voie de passage. |
| Technique | 1–2 | Baies, armoire, établi | Entrée depuis la colonne à X=19. Placer les baies contre un mur et garder un accès de maintenance. Éviter le transit vers Créatures par cette salle. |
| Réunion | 4–8 assis | Table, sièges, tableau et projecteur | Avantage de la façade sur l’open space. Table au milieu, portes hors de l’axe du projecteur et passage libre derrière les sièges. |
| Pause | 2–4 | Coin café, distributeur, table | Garder le seuil dégagé des files de Printing. Regrouper les appareils et détourner la file vers un mur latéral. |
| Printing | 1–2 | Imprimante, photocopieur, tri et papier | Équipement latéral et attente intérieure. Plusieurs départements peuvent partager cette station. Prévoir une baie en retrait avant d’ajouter une seconde machine. |
| Direction | 1–3 | Bureau, deux chaises, classeurs | Entrée depuis l’open space et zone d’entretien compacte. Garder la façade semi-vitrée si le besoin de confidentialité est retenu. |
| RH | 1–3 | Poste entretien, chaises, classeurs et badges | Utiliser un vitrage partiel si nécessaire. Écarter la porte de la baie de Printing et laisser les candidats attendre à l’intérieur. |
| Base_OpenSpace | 8 joueurs + postes partagés, PNJ à tester | Huit bureaux personnalisables en deux îlots de quatre, puis postes partagés et PNJ | Conserver 230 × 88 pour l’essai. Corridors longitudinaux de 16–18, traversées de 10–12, postes PNJ sur une bordure. Regrouper les premiers postes actifs près du débouché de l’accueil. |
| Hall | 2–4 en transit | Porte d’ascenseur, panneau et signalétique | Aménager l’arrivée vers l’extrémité Z=13. Relier visuellement l’accueil et laisser libre le chemin devant l’ascenseur. |

Repères de façade proposés, centres indicatifs en coordonnées XZ. À valider sur copie.
- Hall → Accueil (−38,5, 13) puis Accueil → OpenSpace (−38,5, 80), ouverture libre de 16–18. Accueil → Stockage (1,5, 13), porte de service. Mettre le comptoir hors axe, à titre indicatif autour de X=−70, Z=44.
- OpenSpace → Laboratoire (−145, 168), Réunion (−66, 168), Direction (−6, 168). Vitrage sur la façade du labo et de la réunion. Éviter de faire traverser le labo pour rejoindre les autres salles.
- OpenSpace → Créatures (19, 139), Technique (19, 95). Vitrage côté créatures et porte technique opaque. Tester une baie de service réservée entre Technique et Créatures uniquement si un parcours la justifie.
- OpenSpace → Pause (−190, 80), RH (−151,5, 80), Printing (−115, 80). Répartir les baies le long de cette rive et faire attendre à l’intérieur des salles. Fermer le périmètre extérieur et boucher les limites entre pièces qui n’ont pas besoin de passage.
- Tester deux îlots de quatre bureaux dans l’open space autour de Z≈105 et Z≈145, hors axes des portes. Garder une traversée longitudinale vers l’ouest et relier les rives nord et sud par des traversées entre îlots. Regrouper les premiers postes actifs près de l’arrivée.
- Prototyper plafonds de 16–18 studs en bureaux et 19–20 au labo ou aux capsules, portes libres de 8–10 × 10–11 et grandes baies de 14–18. Pour une capsule de 17, tester une hauteur locale de 20 avec espace technique. Tester d’abord des bureaux de 10–12 × 4–4,5 × 5–7, assise autour de 2–2,5, CRT de 3–4 × 2,5–3,2 × 2–3 et cloisons d’îlot de 4–5 studs. Comparer à la caméra mobile et à un second gabarit avant de figer les modules.

## Charge de circulation et visibilité

Hall-centre vers labo-centre en passant par l’accueil, puis l’open space et la baie proposée représente environ 300 studs sur un tracé à angles droits, soit environ 19 s à 16 studs/s à titre d’hypothèse. Les diagonales, les obstacles, files et animations changent le résultat. Aucun temps de parcours en jeu n’a été mesuré. Le gabarit est favorable aux croisements via l’open space, mais l’effet des vitrages sur les lignes de vue reste à vérifier avec murs et meubles.

- Solo. Concentrer les tâches d’initiation entre accueil, îlots actifs et Printing. L’ouest et le grand laboratoire risquent de paraître vides si leurs stations sont toutes actives dès le début.
- 2–4 joueurs. Proposer des circuits courts entre postes partagés, documents et logistique. Une coopération utile peut séparer impression/collecte et livraison sans imposer un partenaire.
- 8 joueurs. Tester les croisements entre accueil, Printing et portes nord. Écarter les zones d’attente des axes et répartir les équipements sollicités.
- 8 joueurs avec PNJ. Séparer files, positions d’animation et axes de navigation. Vérifier les goulets de porte et une route alternative. Prévoir deux emplacements d’usage sur les équipements très sollicités si la mesure confirme le besoin.

## Priorités

- P0. Ancrer et vérifier la continuité des sols dans une copie, puis placer un spawn de test au niveau du hall. Voir [[BUG-0001 - Dalles du bureau non ancrées]]. Le contrôle statique ne démontre pas la chute en playtest.
- P1. Examiner le premier diff Rojo sur copie avant synchronisation. Le mapping racine ne déclare pas Office. Valider aussi le parcours hall–accueil–îlots, la largeur aux portes et le dégagement caméra.
- P2. Installer un îlot modulaire gris, un kit de cloisons vitrées et trois stations fictives. Tester la densité solo et les files à 8 avant tout agrandissement.
- P3. Ajouter textures finales, éclairage, variantes de mobilier et extensions après validation du parcours.

Dimensionnement conditionnel. Si les tests imposent un Stockage de 45 × 35 au lieu de 35 × 25 (+10 X, +10 Z, +700 studs²), conserver le bord X=−16 et la jonction Z=13. L’extension irait vers +X et −Z, jusqu’à X=29 et Z=−22. Le hall reste en place, le décroché sud-est change et l’emprise Z passerait à 240 si rien d’autre ne bouge. Privilégier l’aménagement de 35 × 25 avant de soumettre cette extension.

## Suite
Voir [[Roadmap]] pour l’ordre et [[Assets]] pour les ressources. Mesures statiques effectuées. Playtest, pathfinding, caméra mobile, performances et synchronisation Rojo restent à vérifier. Aucune mutation Studio.
