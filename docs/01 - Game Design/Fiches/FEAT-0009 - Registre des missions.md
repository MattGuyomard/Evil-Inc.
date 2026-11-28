---
type: fonctionnalite
id: "FEAT-0009"
statut: "livree"
---

# FEAT-0009 - Registre des missions

Missions s’ouvre depuis le volet de la flèche sur PC et depuis la grille Menu sur mobile. Daily présente trois missions à 3 E$ chacune, aussi affichées dans Staff → Missions. Weekly présente une mission à 9 E$. Achievements présente les trois jalons également visibles dans [[FEAT-0014 - Profil employé]], alimentés par les tâches terminées et le rang.

La première mission quotidienne alterne entre trois travaux et deux types distincts. Les deux autres demandent d’arroser quatre plantes et de nettoyer cinq taches ou résidus. L’hebdomadaire demande douze travaux ou quatre types distincts. Une tâche validée peut avancer plusieurs missions. Les récompenses personnelles sont versées automatiquement et peuvent financer les [[FEAT-0008 - Finitions de balai]].

Le jour change à minuit UTC et la semaine le lundi à minuit UTC. Le serveur arbitre les périodes, les progrès et les gains dans la transaction de tâche. Les seuils et les versements sont définis dans `Shared.WorkJournal`. Voir [[TASK-0014 - Quêtes journalières et hebdomadaires]], [[DataStore]] et [[Devlog]].

Le registre affiche le temps restant, les jauges individuelles et l’état Paid. Track trouve une affectation compatible parmi celles disponibles et utilise le chemin jaune de l’Office Hub. Swap reste désactivé en attendant les remplacements. Les succès secrets et leurs récompenses restent à intégrer avec [[TASK-0015 - Succès]].

Depuis le 2026-11-28, la fenêtre suit la maquette cuivre et bois. L’en-tête réunit le logo, les bandes, MISSIONS, l’écran CRT et X. Les onglets portent un calendrier ou un trophée, et l’onglet actif est vert à liseré doré. Un bandeau vert montre le compte terminé, la réinitialisation et une jauge dorée. Chaque carte comporte une pastille (✓ menthe, anneau vide ou étoile dorée pour les succès), un titre en capitales, la consigne, une récompense dorée en italique, le statut et sa jauge. Track reste disponible sur les missions incomplètes. Weekly ajoute une note sur le renouvellement du lundi et Achievements la note sur les succès à venir. La fenêtre est dessinée en 960 × 720 et mise à l’échelle. Sur mobile, l’en-tête est masqué au profit de l’en-tête Back.
