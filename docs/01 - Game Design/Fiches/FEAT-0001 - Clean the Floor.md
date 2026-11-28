---
type: fonctionnalite
id: "FEAT-0001"
statut: "livree"
---

# FEAT-0001 - Clean the Floor

Facilities, rang 1. Prendre le balai au râtelier de **Facilities Maintenance** avec E et l’équiper. Interagir avec une tache pour passer en vue du dessus sur la vraie tache (mode focus 3D, [[ADR-0009 - Tâches sur l'objet 3D ou en panneau]]). L’avatar est masqué pendant le geste et réapparaît au retour de la caméra.

Le serveur compose chaque tache de plusieurs nappes de tailles différentes. Le nettoyage avance dans les seules cellules balayées par la tête du balai. Le café frais part en un passage et le café séché en deux à trois. Le balai reste propre : le seau et le rinçage ont été retirés le 27 novembre 2026. Le balai laisse des traces humides temporaires. L’occurrence est créditée à partir de 95 % de couverture.

Cinq taches au maximum dans le bureau. Le serveur contrôle le balai attribué, son équipement, la distance et les déplacements du geste. Il garde la saleté restante de la tache et l’usure du balai pendant la partie. Le râtelier utilise le repère Studio `BroomSpot` de Maintenance.

Le flux passe par le focus commun. Voir [[Système de tâches]] et [[Devlog]] pour les preuves et les essais restants.

Le râtelier délivre le balai avec la finition équipée et la couleur suit le joueur jusque dans le panneau de nettoyage. La visibilité du prompt dépend de la proximité. Le serveur vérifie la ligne de vue du personnage au manche avant de remettre l’outil. Voir [[FEAT-0008 - Finitions de balai]].
