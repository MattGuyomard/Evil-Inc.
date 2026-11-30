---
type: systeme
etat: "en_conception"
---

# Économie

Monnaie : **EvilBucks (E$)**, champ `EvilBucks` du profil, entier positif arbitré par le serveur (voir [[DataStore]]). Sources, dépenses et équilibrage : [[TASK-0009 - Monnaie et gains par tâche]] et [[TASK-0012 - Équilibrage économique]].

## Sources

| Source | Montant | Référence |
| --- | --- | --- |
| Tâche validée | 2 à 67 E$ de base selon `TaskCatalog` (2 à 8 E$ dans Facilities), multipliés par l’horaire du jour : ×0,85 (court), ×1,25 (long), ×1,5 (24 h) | [[Système de tâches]] |
| Réunion du matin | +25 E$ pour chaque participant, à partir du jour 2 | [[FEAT-0013 - Journée de bureau et quotas]] |
| Quota du jour atteint | 40 E$ à chaque contributeur du département | [[FEAT-0013 - Journée de bureau et quotas]] |
| Missions | jusqu’à 3 × 3 E$ par jour et 9 E$ par semaine | [[FEAT-0009 - Registre des missions]] |
| Note S d’une tâche | +20 % de la paie de la tâche, au moins 1 E$ | [[ADR-0011 - Performance des tâches et série de travail]] |

`Tasks.complete` crédite le montant avec l’XP et les statistiques en une seule mutation du profil.

## Bonus de performance (XP)

Proposés le 30 novembre 2026, non calibrés en jeu. Le serveur note chaque tâche d’après son temps et ses erreurs (`Shared/TaskPerformance`).

| Bonus | XP en plus | Condition |
| --- | --- | --- |
| Note S | +25 % | aucune erreur et temps de référence respecté |
| Note A | +10 % | au plus une erreur et 1,5 × le temps de référence |
| Série de travail | +5 % par tâche enchaînée, au plus +25 % | moins de 150 s entre deux tâches créditées |

Le cumul maximal est de +50 % d’XP par tâche. Les notes B et C ne donnent pas de bonus.

## Dépenses

Le comptoir de Maintenance propose les [[FEAT-0008 - Finitions de balai]] à 8 et 18 E$. En partant de zéro, sans autre dépense ni bonus, la première finition est accessible au quatrième travail de débutant à 2 E$ et la seconde au neuvième. Les achats sont facultatifs et le rééquipement est gratuit.

## À mesurer

Le temps réel entre les tâches, la part de la réunion et des quotas dans le revenu d’une journée, et l’effet des multiplicateurs d’horaire. Mesurer aussi la part de notes S et la longueur des séries, pour vérifier que les bonus de performance n’accélèrent pas trop la montée en rang. L’ancienne prime de succursale (+1 E$ par travail) a été retirée avec le [[FEAT-0007 - Dossier de succursale]].
