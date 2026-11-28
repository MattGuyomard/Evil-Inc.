---
type: decision
id: "ADR-0008"
statut: "acceptee"
---

# ADR-0008 - Journée de bureau

Décision du 27 novembre 2026. La journée de bureau est un état du serveur, en mémoire, comme la succursale de [[ADR-0007 - Quota local de succursale]] : un redémarrage repart au jour 1.

Le serveur (`Features/DayCycle`) est le seul arbitre. Il publie l'horloge en trois attributs de Workspace (minutes de référence, instant serveur, vitesse) ; serveur et clients calculent l'heure avec `workspace:GetServerTimeNow()` dans `Shared/OfficeDay`, sans envoi périodique. La vitesse change la nuit (×5) par un simple recalage des attributs. Les minutes ne repartent pas à zéro à minuit pour qu'une journée de 24 h reste une seule journée de travail.

Les horloges murales et la tâche de réglage d'horloge (`Shared/OfficeTime`) suivent cette heure. `Tasks.canDo` refuse de commencer une tâche bureau fermé ; le crédit et la poursuite d'une session ne vérifient que le rang, pour qu'une tâche commencée finisse. La paie (`Tasks.complete`) et l'énergie (`Services/Energy`) lisent les multiplicateurs de l'horaire voté.

Le client n'envoie que `MeetingJoin` (accepté seulement de 7:00 à 7:30, une fois par jour, à partir du jour 2) et `MeetingVote` (participants, de 7:15 à 7:30, horaire connu). Le serveur renvoie le vote retenu dans l'attribut joueur `MeetingVote` : l'interface affiche ce vote confirmé, pas le dernier clic (révision du 27 novembre 2026, après un écart entre carte surlignée et compteur). Sans aucun vote, l'horaire de la veille est conservé ; le jour 1 est un Normal Day sans réunion. Voir [[FEAT-0013 - Journée de bureau et quotas]] et [[Sécurité]].

Le volet Quota lit `DailyQuotas`, qui réplique les compteurs par type et les 40 dernières entrées d’activité. Le serveur horodate les contributions et le déficit de fin de service. Si aucun profil n’était chargé à l’ouverture, le premier profil prêt permet de fixer les quotas de ce jour. Le quota du jour est distinct de la période UTC des missions personnelles du [[FEAT-0009 - Registre des missions]].
