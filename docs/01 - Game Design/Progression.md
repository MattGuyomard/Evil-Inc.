---
type: systeme
etat: "en_cours"
---

# Progression

Échelle de carrière unique, du rang 1 au rang 70, dix rangs par département. Le joueur commence au rang 1 (Facilities Trainee) ; Internship n'existe plus. Décision : [[ADR-0003 - Fondations techniques]].

| Département | Rangs | Couleur | Rôle |
| --- | --- | --- | --- |
| Facilities | 1 à 10 | `#4285D4` | Maintenance et services généraux |
| Supplies | 11 à 20 | `#E89535` | Logistique et approvisionnement |
| Sales | 21 à 30 | `#D94A4A` | Ventes et commerce |
| Accounts | 31 à 40 | `#42B883` | Comptabilité et finances |
| Legal | 41 à 50 | `#9656D9` | Juridique |
| HR | 51 à 60 | `#D975A8` | Ressources humaines |
| Management | 61 à 70 | `#D4AF37` | Gestion et direction |

Les intitulés sont définis dans `src/shared/Ranks.luau` ; la teinte de chaque grade est dérivée de la couleur du département, du clair au foncé.

## Règles validées par le créateur

- Terminer une tâche rapporte de l'XP ; l'XP fait monter le rang.
- Atteindre le premier rang d'un département (11, 21…) affiche une fenêtre de promotion : le joueur change d'affectation tout de suite ou ferme la fenêtre. Le nouveau département devient alors sélectionnable dans le menu Departments.
- Les tâches des départements déjà débloqués restent faisables. Plus tard, les indicateurs de tâches n'afficheront que celles du département d'affectation, mais les autres restent faisables sur place.

## État technique

Le rang, l'XP et le département d'affectation sont sauvegardés dans le profil (voir [[DataStore]]) et répliqués en attributs `CareerRank`, `XP` et `Department`. Le serveur refuse un département non débloqué. Un joueur affecté à un département inférieur à son rang porte le titre le plus élevé de ce département (ex. rang 15 affecté à Facilities : Head of Facilities) ; règle à confirmer.

XP et promotion (implémentés) : chaque tâche donne de l'XP ; `Ranks.xpToNext(rang) = 50 + 15 × (rang − 1)^1,35` (rang 1 : 50 XP, rang 10 : ~340, rang 69 : ~4 500), courbe provisoire à équilibrer en Phase 3. L'XP restante est reportée. Atteindre le premier rang d'un département envoie `PromotionOffer` : fenêtre « Rejoindre / Plus tard ». Le menu Departments liste les tâches de chaque département avec leur rang requis et propose « Rejoindre ce département » si celui-ci est débloqué (`ChangeDepartment`, validé par le serveur). Un mini-HUD provisoire affiche titre, rang, barre d'XP et solde.

Le titre au-dessus de l'avatar affiche le grade sur la première ligne avec sa teinte et le département en dessous ; les deux lignes rétrécissent avec la distance.
