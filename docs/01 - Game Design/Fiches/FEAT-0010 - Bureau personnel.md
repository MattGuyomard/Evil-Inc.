---
type: fonctionnalite
id: "FEAT-0010"
statut: "livree"
---

# FEAT-0010 - Bureau personnel

À l’arrivée, le serveur attribue au hasard un poste libre parmi les 20 postes joueurs de l’open space. Les quatre autres postes équipés sont réservés aux [[FEAT-0011 - Employés et visiteurs]]. Le repère « Your desk » est personnel. La plaque en laiton au-dessus de la cloison affiche le titre de rang et le nom Roblox `(@username)`. Elle suit les changements de rang et de département. Le poste reste attribué pendant la réapparition et est libéré au départ.

Le titulaire ouvre son terminal en interagissant avec le CRT à proximité. Le bureau affiche le logo Evil Inc. sur fond vert, un encart d’accueil et le bouton « Log Off ». Ce bouton rend le contrôle au jeu. Les applications et la personnalisation de la plaque sont prévues pour une version ultérieure.

Voir [[Interface et paramètres]] et [[Architecture technique]].

## Applications de bureau (26 novembre 2026)

Le terminal affiche trois applications : Mail, Catalog et Quotes (`Client/UI/DeskApps.luau`). Les tâches de Sales (rangs 21 à 23) se font sur le terminal du poste attribué : le serveur (`Features/DeskJobs.luau`) confie une tâche à la fois, prévient le joueur et le guide vers son bureau ; une pastille rouge marque l'application concernée. Voir [[Système de tâches]].

Les tâches de bureau s'ouvrent dans le terminal, comme une fenêtre d'application (barre de titre verte au nom de l'application, petite croix) ; le bureau reste ouvert pendant et après la tâche.
