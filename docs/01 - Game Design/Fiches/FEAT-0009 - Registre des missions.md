---
type: fonctionnalite
id: "FEAT-0009"
statut: "livree"
---

# FEAT-0009 - Registre des missions

Le bouton Missions sous la fiche de carrière ouvre trois onglets. Daily présente une mission à 3 E$, Weekly une mission à 9 E$, et Career trois jalons permanents. Les jalons reprennent les tâches terminées et le rang déjà présents dans le profil.

Les missions alternent entre volume et variété. Le quotidien demande trois travaux ou deux types distincts. L’hebdomadaire demande douze travaux ou quatre types distincts, réalisables avec les tâches Facilities dès le rang 2. Une tâche validée peut avancer les deux périodes. Les récompenses personnelles sont versées automatiquement et peuvent financer les [[FEAT-0008 - Finitions de balai]].

Le jour change à minuit UTC et la semaine le lundi à minuit UTC. Le serveur arbitre les périodes, les progrès et les gains dans la transaction de tâche. Les seuils et les versements sont définis dans `Shared.WorkJournal`. Voir [[TASK-0014 - Quêtes journalières et hebdomadaires]], [[DataStore]] et [[Devlog]].
