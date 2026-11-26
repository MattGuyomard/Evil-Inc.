---
type: fonctionnalite
id: "FEAT-0008"
statut: "livree"
---

# FEAT-0008 - Finitions de balai

Dans Maintenance, trois échantillons sur l’établi montrent les couleurs du manche, de la tête et des poils. Le joueur peut comparer les finitions sur place avant de maintenir l’interaction sur son choix. Le présentoir affiche le prix catalogue. Le prompt personnel indique le prix à payer, la possibilité d’équiper un achat antérieur ou la finition portée.

| Finition | Prix | Aspect |
| --- | --- | --- |
| Standard Issue | Fournie | Manche bois, tête vert gris |
| Archive Green | 8 E$ | Manche vert archives, tête laiton |
| Signal Lacquer | 18 E$ | Manche rouge laqué, tête anthracite |

Le serveur vérifie la présence du personnage vivant près de l’échantillon et le solde du profil actif. Une seule mise à jour débite les EvilBucks, attribue la propriété et équipe la finition. Le rééquipement est gratuit. La finition s’applique au balai actuel, au prochain balai pris au râtelier et au balai affiché pendant le nettoyage du café ou du résidu. La vitesse et les conditions de réussite restent celles de [[FEAT-0001 - Clean the Floor]].

Les prix et les trois couleurs de chaque finition se règlent dans `Shared.BroomFinishes`. L’état individuel est décrit dans [[DataStore]]. Le premier prix correspond à quatre travaux de débutant à 2 E$ de base. Voir [[Économie]], [[TASK-0011 - Boutique et améliorations]] et [[Devlog]].

Test du 26 novembre sur profils en mémoire. Archive Green a été achetée au clavier, remise gratuitement puis observée sur le balai porté et dans le panneau de nettoyage. Un second salarié, chargé depuis le schéma v2, a acheté Signal Lacquer. La réouverture de sa session ProfileStore a restitué la finition, sa propriété et son solde de 7 E$.
