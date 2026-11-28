---
type: technique
---

# Premier secteur du bureau

Note historique : ce secteur a été remplacé par la map reconstruite de [[ADR-0004 - Reconstruction de la map (plan de référence)]]. Les chemins et repères ci-dessous ne décrivent plus le place actuel.

Le secteur est construit dans Studio sous `Workspace.Office.FirstPlayable`. Il regroupe `ElevatorLobby`, `Reception`, `OpenOffice`, `PrintStation` et `LightingFixtures`. Les huit postes sont sous `OpenOffice.Workstations`.

Les modèles de mobilier sont des copies. Les pièces structurelles sont ancrées. Les petits accessoires visuels désactivent les collisions, avec des volumes simples pour les obstacles importants. Le nouveau point d’apparition est dans le hall près de X = −38,5, Z = 1. Les cloisons vitrées gardent une ligne de vue sur les futures salles. Les stations restent décoratives.

Le premier parcours solo hall → accueil → open space est validé. Le périmètre de construction actuel ne comprend pas l’aménagement complet des salles annexes, les interactions, la sonorisation et les essais mobile ou multijoueur. Voir [[Devlog]] et [[Assets]].

## Révision de l’aménagement

`BranchInterior` contient deux îlots de quatre postes, bureaux avec retours, rangements, téléphones et bacs à dossiers. Le faux plafond et les luminaires structurent l’open space. La salle de réunion et l’espace d’impression ont été aménagés. Les références fournies ont orienté la densité, l’échelle et les matériaux. Evil Inc. conserve sa disposition et sa signalétique propres.

## Carte prête pour le prototypage des métiers

La géométrie des sept salles terminées est regroupée sous `Workspace.Office.Departments`. Les stations sont des Parts invisibles, ancrées et sans collision, avec les attributs `StationId` et `Department`. Aucun script ou prompt n’est attaché à ces repères.

| Salle | StationId |
| --- | --- |
| Stockage | `stock_packing` |
| Technique | `facilities_service` |
| Créatures | `creatures_monitor` |
| Laboratoire | `research_analyzer` |
| RH | `hr_intake` |
| Pause | `break_coffee` |
| Direction | `management_review` |
| Accueil | `reception_desk` |
| Impression | `printing_copier` |
| Réunion | `meeting_briefing` |
| Open space | `office_01` à `office_08` |

Les futurs scripts peuvent relever ces repères sous Departments, y compris ceux regroupés dans `StationMarkers`. Conserver les IDs pendant les finitions visuelles.
