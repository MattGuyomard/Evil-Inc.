---
type: decision
id: "ADR-0008"
statut: "acceptee"
---

# ADR-0008 - Journée de bureau

Décision du 27 novembre 2026. La journée de bureau est un état du serveur, en mémoire, comme la succursale de [[ADR-0007 - Quota local de succursale]] : un redémarrage repart au jour 1.

Le serveur (`Features/DayCycle`) est le seul arbitre. Il publie l'horloge en trois attributs de Workspace (minutes de référence, instant serveur, vitesse) ; serveur et clients calculent l'heure avec `workspace:GetServerTimeNow()` dans `Shared/OfficeDay`, sans envoi périodique. La vitesse change la nuit (×5) par un simple recalage des attributs. Les minutes ne repartent pas à zéro à minuit pour qu'une journée de 24 h reste une seule journée de travail.

Les horloges murales et la tâche de réglage d'horloge (`Shared/OfficeTime`) suivent cette heure. `Tasks.canDo` refuse de commencer une tâche bureau fermé ; le crédit et la poursuite d'une session ne vérifient que le rang, pour qu'une tâche commencée finisse. La paie (`Tasks.complete`) et l'énergie (`Services/Energy`) lisent les multiplicateurs de l'horaire voté.

Le client n'envoie que `MeetingJoin` (accepté seulement de 9:00 à 9:30, une fois par jour) et `MeetingVote` (participants, de 9:15 à 9:30, horaire connu). Voir [[FEAT-0013 - Journée de bureau et quotas]] et [[Sécurité]].
