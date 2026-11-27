---
type: fonctionnalite
id: "FEAT-0012"
statut: "livree"
---

# FEAT-0012 - Énergie

Le joueur rejoint le serveur avec 100 points. Une tâche validée coûte 10 points. La jauge du portefeuille représente la réserve uniquement par ses segments. Le joueur peut continuer à travailler à zéro.

| Source | Récupération |
| --- | --- |
| Debout ou en déplacement | 1 point par seconde |
| Assis sur une chaise ou un fauteuil | 5 points par seconde |
| Verre d’eau à l’une des deux fontaines de l’open space | 10 points |
| Café à la machine de la salle de pause | 70 points |

L’eau et le café ont chacun un délai de 30 secondes par joueur. Les deux fontaines partagent le délai de l’eau. Une boisson prise à pleine énergie ne déclenche aucun délai. L’énergie et les délais restent en mémoire pendant la session, y compris après une réapparition. Voir [[Interface et paramètres]], [[Système de tâches]] et [[Architecture technique]].

Le 26 novembre 2026, le Play solo a vérifié le coût d’une tâche, la récupération, les gains des boissons et leur disponibilité après le délai. Voir [[Devlog]].

## Course (26 novembre 2026)

Courir (Shift, L3 ou bouton RUN) coûte 2 d'énergie par seconde et suspend la récupération de 1 par seconde. Le serveur mesure la vitesse réelle ; à 0 d'énergie, le joueur ne peut plus courir. Voir [[Interface et paramètres]].

## Horaire du jour (27 novembre 2026)

Le coût d'une tâche et la récupération (debout ou assis) suivent l'horaire voté à la réunion : journée courte ×0,75 et ×1,25, longue ×1,25 et ×0,75, 24 h ×1,5 et ×0,5. La course et les boissons ne changent pas. Voir [[FEAT-0013 - Journée de bureau et quotas]].
