---
type: decision
id: "ADR-0012"
statut: "proposee"
---

# ADR-0012 - Système d'interface commun

## Contexte

L'interface mélangeait quatre styles (cuivre et bois, images `EI_*`, panneaux cartoon, terminaux CRT), au moins six polices et environ 680 couleurs écrites en dur. Plusieurs `ScreenGui` partageaient le même `DisplayOrder`, si bien que leur ordre de superposition n'était pas garanti. Le réglage de mouvement réduit n'était respecté que dans deux fichiers. Les toasts et la fenêtre de promotion dataient de la Phase 1. Voir [[Interface et paramètres]].

## Options examinées

- Migrer d'un coup vers `StyleSheet` / `StyleRule` : rejeté, car l'interface est générée par le code et aucune vérification en Studio n'était possible.
- Modules de jetons et d'animation lus par le code, avec une migration progressive : retenu.

## Choix et conséquences

- `Client/UI/Theme` regroupe :
  - la palette, reprise de CopperKit et Kit ;
  - les polices : Oswald pour les titres, Roboto Condensed pour les libellés, Fredoka One pour les panneaux de tâches ;
  - les symboles d'état, sous forme d'emoji car les polices du kit n'affichent pas ✓ ni ✕ ;
  - les statuts (couleur, symbole et libellé) ;
  - les couches `Theme.Layers` (une valeur par écran) ;
  - les durées d'animation et les espacements.
- `Client/UI/Motion` remplace les tweens directs. En mouvement réduit (réglage système de Roblox ou case « Reduce motion » des paramètres), les transitions sont instantanées et les effets décoratifs (secousses, confettis, rayons, pulsations) sont supprimés. `Client/UI/Confetti` respecte la même règle.
- `Client/UI/Feed` : une seule colonne de notifications, sous le bandeau de carrière sur ordinateur et en haut de l'écran en tactile. Toasts, cartes de récompense et astuces d'accueil s'y empilent.
- Une information n'est jamais transmise par la couleur seule : chaque statut porte un symbole ou un libellé.
- Les nouveaux écrans utilisent ces modules. Les anciens y migrent au fil des interventions. Les ordres d'affichage sont déjà tous migrés.

## Conditions de révision

Une migration vers `StyleSheet`, un éditeur d'interface dans StarterGui, ou des symboles emoji mal rendus sur un appareil.
