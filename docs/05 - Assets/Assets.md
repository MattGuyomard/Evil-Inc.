---
type: inventaire
---

# Assets

## Observé dans Studio (25 novembre 2026, avant la reconstruction)
- `Workspace.Office` contient Accueil, Stockage, Laboratoire, Créatures, Technique, Réunion, Pause, Printing, Direction, RH, Base_OpenSpace, Hall et Murs.
- Le place contient aussi un mannequin `Dummy`, une baseplate et un point d’apparition observés lors de l’inventaire Studio précédent.

Pour chaque asset réutilisable, relever le chemin Studio, l’ID s’il existe, la provenance, le propriétaire et les droits contrôlés. Utiliser le [[Modèle asset]] lorsqu’une fiche individuelle est utile.

## Bibliothèque proposée
Réutiliser les dalles comme références temporaires et le Dummy comme gabarit de 5 studs. Aucun mobilier ou MeshPart n’a été identifié dans le monde du jeu.

Commencer par les cloisons et portes modulaires, puis un îlot de bureaux et des stations factices. Architecture suggérée sous AssetLibrary : Architecture, Furniture, Electronics, OfficeProps, Laboratory, Industrial, Characters et InteractiveStations. Isoler Blockout et ExternalReview. Garder la géométrie interchangeable et définir séparément les points d’usage et d’animation.

- [Kenney Furniture Kit](https://kenney.nl/assets/furniture-kit), gratuit, CC0, candidat P2 au prototypage low-poly. Vérifier pivots, collisions, proportions et style.
- [Poly Haven Concrete Floor](https://polyhaven.com/a/concrete_floor), gratuit, CC0, candidat P3 pour les zones techniques. Réduire la résolution et vérifier le rendu mobile.
- Recherches Creator Store : modular office glass partition, retro elevator door, beige CRT monitor, vintage office photocopier, analog lab workstation, industrial metal shelving, retro containment pod.

Avant tout import autorisé, contrôler licence, scripts et dépendances, coût, triangles, MeshParts, matériaux, textures, collisions et pivot. Aucun modèle importé.

## Imports disponibles pour la construction

Le dossier local `Assets` est rangé par catégorie : `Models3D` (Furniture Kit, Modular Space Kit), `Sounds` (Digital Audio, Sci-Fi Sounds), `UI` (images `EI_*` du kit et UI Pack Space Expansion), `Sprites` (emotes, objets génériques, particules), `Fonts` (Kenney Fonts) et `References` (captures fournies par le créateur). Studio contient 180 modèles importés à la racine de Workspace (hors Dummy). Dix sources clonées et redimensionnées pour [[Premier secteur du bureau]]. Aucun objet Sound de jeu repéré dans le DataModel lors de l’inspection. Les sons d’aperçu des plugins étaient visibles. Les identifiants audio éventuellement accessibles dans l’inventaire restent à confirmer.

Audit visuel des deux familles Kenney et relevé des proportions consignés dans [[Direction artistique - Bureau]].
