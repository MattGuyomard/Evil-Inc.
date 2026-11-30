---
type: tache
id: "TASK-0010"
statut: "en_cours"
priorite: "normale"
systeme: "[[Interface et paramètres]]"
---

# TASK-0010 - Kit UI et HUD

Phase 2 de la [[Roadmap]].

## Résultat attendu

Composants UI communs au style Evil Inc. et HUD : argent, XP, rang, notifications.

## Critères de validation

Lisible sur PC, mobile et manette ; menu Departments migré sur le kit.

## Preuves et tests

- Le volet Quota et Staff utilise le kit existant et a été vérifié en Play sur ordinateur et sur téléphone simulé. Voir [[Interface et paramètres]] et [[Devlog]].
- En paysage sur iPhone 17 Pro simulé, Menu ouvre une grille et garde sa position. Quota et Staff s’ouvrent à côté des onglets de droite. Sur PC, la flèche ouvre toujours Missions et Tab ouvre Staff. Voir [[Devlog]].
- Navigation mobile en paysage, pages plein écran et bouton Back commun. Voir [[Interface et paramètres]] et [[Devlog]].
- La barre du haut propose Daily Rewards, Patch Notes, Shop, Customize, Invite et Settings. Daily Rewards présente le calendrier en aperçu. Voir [[Interface et paramètres]] et [[Devlog]].
- [[FEAT-0015 - Menu Branch]] ajoute cinq rubriques et leur mise en page compacte au volet latéral. Les données de journée et de quota utilisent les sources répliquées existantes.
- [[FEAT-0014 - Profil employé]] partage le volet de Departments et réutilise le kit pour les cinq onglets décrits dans [[Interface et paramètres]].
- Registre [[FEAT-0002 - Departments]] migré sur le kit de [[Interface et paramètres]]. Rendu contrôlé sur bureau et dans le simulateur iPhone 17 Pro en portrait et en paysage. La navigation à la manette physique reste à vérifier.
- Portefeuille affiché avec solde répliqué et jauge de [[FEAT-0012 - Énergie]]. Le placement du portefeuille a été contrôlé sur bureau et sur iPhone 17 Pro simulé lors de sa création. L’emplacement de trésorerie reste réservé.
- Bandeau supérieur intégré au kit. Le jour, l’heure et l’ouverture suivent la journée de bureau ([[FEAT-0013 - Journée de bureau et quotas]]) ; les étoiles utilisent encore des valeurs de présentation. Rang et XP réagissent à la progression du joueur. Voir [[Interface et paramètres]].
- 30 novembre 2026, hors Studio et non testé : système commun [[ADR-0012 - Système d'interface commun]] (thème, animations, couches, fil de notifications). Toasts et écran de promotion refaits, symboles d'état en plus des couleurs, option « Reduce motion » et [[FEAT-0016 - Accueil des nouveaux employés]]. À vérifier en Play sur PC, mobile et manette.
