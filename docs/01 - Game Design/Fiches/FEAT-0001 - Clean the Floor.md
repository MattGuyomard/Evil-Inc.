---
type: fonctionnalite
id: "FEAT-0001"
statut: "livree"
---

# FEAT-0001 - Clean the Floor

Facilities, rang 1. Prendre le balai au râtelier de **Facilities Maintenance** avec E et l’équiper. Interagir avec une tache pour passer progressivement en vue du dessus. L’avatar est masqué pendant le geste et réapparaît au retour de la caméra.

Le serveur compose chaque tache de plusieurs nappes de tailles différentes. Le nettoyage avance dans les seules cellules balayées par la tête du balai. Le café frais part en un passage et le café séché en deux à trois. Lorsque le balai est sale, maintenir sa tête dans l’eau du seau associé à la tache. Le balai laisse des traces humides temporaires et le rinçage produit des éclaboussures. L’occurrence est créditée à partir de 95 % de couverture.

Cinq taches au maximum dans le bureau. Le serveur contrôle le balai attribué, son équipement, la distance et les déplacements du geste. Il garde la saleté restante de la tache et l’usure du balai pendant la partie. Le râtelier utilise le repère Studio `BroomSpot` de Maintenance.

Le flux passe par le focus commun. Voir [[Système de tâches]] et [[Devlog]] pour les preuves et les essais restants.

Le râtelier délivre le balai avec la finition équipée et la couleur suit le joueur jusque dans le panneau de nettoyage. La visibilité du prompt dépend de la proximité. Le serveur vérifie la ligne de vue du personnage au manche avant de remettre l’outil. Voir [[FEAT-0008 - Finitions de balai]].
