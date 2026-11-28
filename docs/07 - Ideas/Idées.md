---
type: index
---

# Idées

Consigner ici les pistes à discuter avec leur hypothèse, la valeur attendue et une façon de les tester. Une piste validée peut devenir une fiche dans [[Fonctionnalités]], puis une tâche dans le [[Backlog]].

## Tâches par département — tri pour la première version (26 novembre 2026)

Source : liste de 120 tâches (7 départements, rangs 1 à 70, gains de 2 à 20 E$). Les noms en jeu sont en anglais. Voir [[Système de tâches]].

### Facilities (rangs 1 à 10)

Déjà en jeu (ou équivalent) : Clean the Floor + Dust a Computer (Clean the office), Water the Plants, Erase the Plan (Wipe the whiteboard), Straighten a Crooked Frame (Straighten the portraits / Hang posters en partie), Feed the Specimens (Feed the fish), Empty the Trash, Set the Wall Clocks, Reboot the Espresso Machine (Fix the coffee machine), Restore Power (rang 5), plus Clean the Tank Glass.

Le manque de tâches aux rangs 6 à 10 a été comblé. Priorités du tri initial :

| Prio | Tâche | Rang | Pourquoi |
| --- | --- | --- | --- |
| 1 | ✅ Clean suspicious residue (fait le 26/11) | 6 | Emblématique (substance verte), reprend Clean the Floor |
| 2 | ✅ Clear the paper jam (fait le 26/11) | 6 | Nouvelle mécanique : tirer doucement sinon la feuille se déchire (Printing) |
| 3 | ✅ Replace fluorescent tubes (fait le 26/11) | 7 | Dévisser, quart de tour, grésillement |
| 4 | ✅ Fix the security cameras (fait le 26/11) | 8 | Réaligner l'image d'un écran de surveillance |
| 5 | ✅ Repair the blast doors (fait le 26/11) | 9 | Séquence façon Restore Power, grosse porte qui s'ouvre |
| 6 | ✅ Calibrate the backup generator (fait le 26/11) | 10 | Tâche finale, jauge du manomètre, chaîne de la panne |

Bonus rapides : Replace the water cooler (transport + chemin guidé), Fix the thermostat (jauge), Dust the vents (comme Dust a Computer).

Plus tard : Make coffee, Collect newspapers, Refill soap dispensers, Unclog the sink, Repair the shredder (trop proches de l'existant) ; Prepare the meeting room (chaîne « visite VIP ») ; Service the company vehicle (pas de véhicule sur la map) ; Repair the CRT monitor (proche de Dust a Computer).

### Supplies (rangs 11 à 20)

Déjà en jeu : Sort the Pneumatic Mail (Sort incoming mail), Restock Evil Cola (Restock the vending machines), ✅ Deliver Internal Files (rang 12, fait le 26/11), ✅ Inspect Suspicious Packages (rang 15, fait le 26/11), ✅ Pack an Order (13), ✅ Weigh Packages (14), ✅ Unload a Delivery (16), ✅ Count the Inventory (17), ✅ Deliver Classified Equipment (19), ✅ Prepare a Secret Shipment (20) — tous faits le 26/11. Supplies couvre les rangs 11 à 20 (18 sans tâche dédiée). Plus tard : Restock office supplies, Restock the paper racks, Label packages, Organize the stockroom, Dispatch trucks, Process supply request, Order new stock (ordinateur rétro).

### Sales, Accounts, Legal, HR, Management (rangs 21 à 70)

Le tri initial proposait de bloquer au rang 20. Depuis le 27 novembre, le dépôt contient des tâches jouables pour les sept départements, dont des dossiers de bureau de Sales à Management. Le catalogue contient au moins une tâche dédiée à 69 des 70 rangs. Le rang 18 reste sans tâche dédiée. Voir [[Système de tâches]] pour la couverture et les essais.

Familles de mécaniques réutilisables : nettoyage, réparation, transport, vérification de documents, informatique, dialogue, tri. Tâches emblématiques à garder : Suspicious residue, Blast doors, Inspect suspicious packages, Prepare a secret shipment, Sell henchman insurance, Review lair construction costs, Review death ray permits, Recruit henchmen, Handle a corporate crisis, Host the board meeting.

## Note de l'entreprise (étoiles du bandeau) — règles proposées (27 novembre 2026)

À faire plus tard (la journée et les quotas passent avant). Règles données le 27 novembre 2026, qui remplacent la version du 26 :

- Une tâche bien faite rapporte des points d'étoile : 0,1, et davantage pour les tâches difficiles (0,3 au maximum).
- Les erreurs en retirent : tâche ratée (par exemple −0,8), événement raté (incendie non éteint, monstre qui détruit le mobilier…). Un quota manqué en retirera aussi (voir [[FEAT-0013 - Journée de bureau et quotas]]).
- Jauge de 0 à 100 points : 1 étoile de 0 à 19, 2 de 20 à 39, 3 de 40 à 59, 4 de 60 à 79, 5 de 80 à 100.
- Chaque palier donne des bonus : plus de visiteurs, visiteurs plus patients, événements négatifs moins fréquents et positifs plus fréquents, pourcentage de gains en plus pour l'entreprise, etc.

## Cinq notes de mise à jour de référence — 27 novembre 2026

Source : cinq captures fournies par le créateur, numérotées dans l’ordre d’envoi. Les exemples de prix, codes, récompenses et dates proviennent du jeu de référence. Ils servent de pistes d’équilibrage. Les statuts décrivent Evil Inc. d’après le dépôt, les fiches et les essais déjà consignés dans le [[Devlog]].

**Fait** signifie qu’un équivalent est implémenté. **Partiel** signale la base existante et ce qui manque. **À faire** désigne une piste à décider ou à implémenter. **À vérifier** désigne un essai à reproduire dans Evil Inc.

### Succursale, finances et rythme

| Piste | État dans Evil Inc. | Captures |
| --- | --- | --- |
| Une note de succursale unique remplace les indicateurs de moral, réputation, risque et cours de bourse. Tâches réussies, erreurs, événements et quotas font varier la note. | **Partiel.** Bandeau et rubrique Growth présents. Le calcul et ses effets restent à raccorder. Voir les règles de note plus haut et [[FEAT-0015 - Menu Branch]]. | 2, 3 |
| Les cinq étoiles modifient la paie, les postes libres, les événements, l’activité et le nombre de visiteurs. Changements appliqués le lendemain matin. Exemple de fermeture sous 8/100 après trois bilans consécutifs à 17 h. | **À faire.** Conditions et effets à décider pour les quatre horaires existants. La note et les seuils restent sans effet en jeu. | 2, 5 |
| Objectifs de département, ou quotas journaliers avec prime et retard reporté. Exemple de bonus de paie de 5 % pour l’objectif atteint. | **Partiel.** Les quotas par département, la prime et le bilan de fermeture existent. Le retard n’est pas reporté. Les captures décrivent des choix successifs qui se contredisent : trois objectifs, retrait, puis retour aux quotas. Voir [[FEAT-0013 - Journée de bureau et quotas]]. | 2, 3, 5 |
| Votes de direction, horaires et récompenses d’équipe. Fenêtre de management et PNJ référent itinérant, comme Michael dans la capture. | **Partiel.** Réunion, vote des horaires, primes de quota, tâches Board et vue Plan existent. Conseil, votes stratégiques et PNJ référent avec accès à sa fiche restent à faire. | 1, 3 |
| Débloquer les systèmes par jour, par étoiles ou par palier de succursale. Exemple : arrivée du comptoir des contrats aux jours 11, 21 et 26. | **À faire.** Le jour et le rang existent. Growth présente les paliers. Il reste à décider quel critère déclenche chaque service. Les permis d’expansion sont retirés dans une référence et encore représentés dans Branch. | 1, 2, 3 |
| Achats auprès d’un fournisseur depuis le téléphone quand les stocks sont bas, magasins livrés par usine ou entrepôt, camions à acheter, expédier et réparer via Dispatch. | **Partiel.** Sites et stocks ont une vue, Supplies dispose de tâches physiques de stock et de livraison. Téléphone fournisseur, achats, flotte et expéditions restent à intégrer. | 1, 5 |
| Factures vérifiables avant paiement ou contestation, registre de reçus fiscaux avec actions réclamer ou jeter. Salaires et revenus effectivement crédités aux comptes concernés. | **Partiel.** Accounts propose des dossiers de factures, reçus et fiscalité. Le salaire personnel est crédité à chaque tâche. La trésorerie commune, les échéances et le registre transactionnel restent à faire. | 1, 3, 5 |
| Progression en serveur privé identique au public, sauvegarde de la succursale et retraite possible. | **À faire.** Le profil joueur est persistant. Les captures mentionnent une suspension puis une reprise de la sauvegarde de succursale. Persistance collective et retraite en privé restent à définir. | 1, 3, 5 |
| Bannir de la session le joueur expulsé par vote. | **À faire.** Définir les droits de vote, la durée de l’exclusion et le comportement au retour sur le même serveur. | 1 |

### Carrière, compétences et récompenses

| Piste | État dans Evil Inc. | Captures |
| --- | --- | --- |
| 70 rangs sur sept départements, ouverture tous les dix rangs, tâches par rang, affectation dans le volet latéral, grades supérieurs autorisés sur des travaux inférieurs, IT dans Facilities. | **Fait** pour l’échelle, l’affectation, l’accès aux rangs inférieurs et les tâches techniques Facilities. **Partiel** pour l’objectif d’une nouvelle tâche par rang. Le rang 18 manque, et certaines promotions débloquent plusieurs travaux. Voir [[Progression]], [[Système de tâches]] et [[FEAT-0002 - Departments]]. | 2, 3 |
| Progression d’ancienneté propre au département, nécessitant une série complète de tâches par niveau, ou conversion des anciens niveaux en XP lors d’une refonte. | **À faire si retenu.** Rang et XP sont sauvegardés. Ancienneté distincte et migration des anciens niveaux restent des variantes à décider. | 1, 2, 3 |
| Arbre de compétences par département et par rang, bonus de vitesse, paie, portage et étapes. Variantes : achat avec la monnaie ou point tous les cinq travaux du département. Réinitialisation payante avec remboursement partiel, ou remboursement intégral à la migration. Améliorations individuelles dans un onglet dédié. | **À faire.** Choisir monnaie ou points, puis préciser conservation et remboursement. Les exemples de la référence incluent 5 000 B$ pour réinitialiser, Click to Dial (Sales), Contacts Book (HR), Nimble Fingers et Pick-Me-Up. | 2, 5 |
| Retraite à partir d’un rang et réintégration à un rang inférieur, conservation de l’arbre, bonus de paie et XP, chèque, trophée, tenue, titre, dégradé et mur des derniers retraités. Exemples : jusqu’à six retraites, seuil 30, reprise 5/10/15, bureau doré à la deuxième retraite. | **Partiel.** Profile → Retire présente prérequis et conservation. Calcul, action, bonus, récompenses, rangs de reprise et mur des retraités restent à raccorder. Voir [[FEAT-0014 - Profil employé]] et [[TASK-0017 - Rebirth]]. | 1, 2, 5 |
| Titre de département sur l’étiquette, titre honorifique coloré devant le nom et dégradés équipables via Profile. Déblocages par classement, succès, retraite, lancement, don ou Corner Office. | **Partiel.** Le titre de grade/département est visible, et Profile prévoit des titres. Dégradés et équipement restent à faire. Exemples : First Week et titre pour le top 3. | 1, 2, 3, 4, 5 |
| Classement global, classement par département et accès depuis le terminal ou la barre du haut, avec dégradé spécial pour les meilleurs. | **Partiel.** Facilities dispose d’un classement global en jeu publié et d’un résultat de session en Studio. Les autres départements, le classement global multi-catégories, les récompenses et l’accès type BloxNet restent à faire. | 1, 4, 5 |
| Succès de département, secrets et récompenses en tenues, décorations ou trophées. Exemple : huit de chaque catégorie, récompenses rééquilibrées et un seul trophée collectif par serveur. | **Partiel.** Trois jalons sont visibles dans Missions et Profile. Récompenses, secrets, succès de département et attribution collective restent à faire. Voir [[TASK-0015 - Succès]]. | 3, 4 |
| Cadeaux de connexion jours 1 à 7, objet spécial du jour 7 (Rock Buddy ou Giraffe Light selon la référence), et paie hors ligne plafonnée à 24 h. | **Partiel.** Le calendrier Daily Rewards présente les sept jours. Série, réclamation, récompenses et paie hors ligne restent à définir. Voir [[Interface et paramètres]]. | 4, 5 |

### Tâches, employés et événements

| Piste | État dans Evil Inc. | Captures |
| --- | --- | --- |
| Panne où l’on relie des câbles de même couleur, comptage des stocks révisé et réassort du distributeur. | **Fait.** Équivalents Restore Power, Count the Inventory et Restock Evil Cola. Une refonte propre au comptage reste optionnelle. Voir [[Système de tâches]]. | 1 |
| Des affectations individuelles tout au long de la journée, même sans collègues d’autres départements, et une première prise de poste guidée à son rythme. | **Partiel.** Les incidents apparaissent pendant la journée, certains démarrent en chaîne et des dossiers sont assignés individuellement. Plusieurs tâches se suivent déjà via le guide. Le parcours tutoriel complet et une checklist d’ouverture qui lance immédiatement ses travaux restent à faire. | 1, 3 |
| Applications de travail au terminal, dont Case Desk Legal et tâches d’Accounts, HR et Management. HR traite embauches, intégration, plaintes et congés. Acheter une calculatrice à utiliser dans les tâches Accounts. | **Partiel.** Terminal et dossiers de chaque service présents, notamment Legal, Ledger, HR et Board. Les dossiers HR couvrent les thèmes cités. L’application Calculatrice achetable et le partage de cet outil entre tâches restent à intégrer. | 1, 3, 5 |
| Nouvelles tâches : dépoussiérer les aérations, commander du stock et tester les badges. Ajouter le portage amélioré pour les papiers épars et le déchiquetage. | **À faire.** Le dépoussiérage d’ordinateur, les tâches de stock et les parcours de portage offrent des bases. Voir la liste par département au début du carnet. | 3 |
| Présentation en salle de réunion avec diapositives, double paie et historique consultable au projecteur. Une chaise pour chaque participant. | **Partiel.** La réunion d’ouverture répartit les participants sur les sièges disponibles et le terminal propose un dossier de réunion. Présentation au projecteur, révision des diapositives, bonus et capacité garantie à vérifier. | 1, 3 |
| Boire seul ou apporter de l’eau à un collègue. Ajuster l’arrosage et le nourrissage, avec trajet de la nourriture au pointeur. | **Partiel.** Les fontaines rendent de l’énergie et le café est utilisable. Arrosage et nourrissage existent, avec gestion du sol et choix de portion. Service à un collègue et variante au pointeur restent des pistes. | 3, 4 |
| Accueil avec vérification ou passage direct, gratuit si le joueur a raison. Visiteurs rares et rencontres particulières. | **Partiel.** Files, patience, visiteurs fictifs ou inspirés d’amis sont en place. Accueil jouable, règles de vérification et véritables visiteurs rares restent à faire. Voir [[FEAT-0011 - Employés et visiteurs]]. | 1, 4 |
| Employés avec statistiques et traits : embaucher, gérer, payer, proposer des spécialistes (concierge, réception, technicien, aide) débloqués par les étoiles. Les PNJ nettoient et arrosent de façon autonome. | **Partiel.** Les PNJ ambiants se déplacent, travaillent au poste et prennent des pauses. Gestion RH, spécialistes et interventions réelles sur les incidents restent à faire. | 3, 5 |
| Un événement quotidien annoncé au mémo du matin, audits notés de A à F. Exemples de rotation ou retrait : exercice incendie, livraison de café, consultant et afflux de visiteurs. | **Partiel.** Event et Branch affichent une annonce quand elle est fournie, et Legal a un dossier d’audit. Calendrier d’événements et notation restent à faire. Choisir les variantes adaptées à Evil Inc. | 3 |
| App Paint au terminal pour affiches, offres d’emploi et cartes de remerciement. Répertoire téléphonique avec contacts débloquables et liste défilante. | **À faire.** Terminal présent. Éditeur, téléphone et contacts progressifs restent à intégrer. | 5 |
| Une poubelle ou un sac inaccessible revient après un délai. | **Partiel.** TrashRoute rend la tâche récupérable après annulation ou expiration d’un trajet. Le cas précis d’un objet jeté hors d’accès reste à vérifier. | 5 |

### Boutique, cosmétiques et saisons

| Piste | État dans Evil Inc. | Captures |
| --- | --- | --- |
| Entrée Customize dans la barre du haut, onglets Yours et Shop, essayage avant achat et bouton vers les véritables articles du catalogue Roblox. Remplacer la vitrine séparée et les offres ou packs du jour. | **Partiel.** Le comptoir des finitions de balai permet déjà de voir, acheter et équiper une finition. La garde-robe, l’essayage d’avatar et la boutique générale restent à faire. Voir [[FEAT-0008 - Finitions de balai]] et [[TASK-0011 - Boutique et améliorations]]. | 4 |
| Vêtements groupés par marques et gammes, nouvelles tenues, costumes, casquettes, écharpes, lunettes, oreillettes, lanyard de première semaine et ajout ou retrait d’articles avec remboursement. Exemple : Navy Sash Polo retiré et 300 B$ remboursés. | **À faire.** Le projet dispose de tenues pour les PNJ. Une collection d’objets possédés par le joueur et les règles de retrait restent à concevoir. | 1, 2, 5 |
| Empiler plusieurs chapeaux, conserver ou masquer les accessoires d’avatar Roblox, ajouter des emplacements d’accessoires et de déco. Exemples de pass Office Space et Extra Accessory Slot. | **À faire.** Définir les limites et l’aperçu avant de fixer une offre ou un prix. | 2 |
| Décorer le poste, recolorer les accessoires de bureau (bouton ou C), mugs en boutique, nouveaux objets, 30 décorations au maximum, poste numéro 20 achetable. | **Partiel.** Les postes personnels sont attribués et le balai peut être recoloré. Inventaire et placement de décorations, achat de postes et contrôles dédiés restent à faire. | 2, 4 |
| Codes et boosts temporaires. Exemples : BACKPAY (2 500 B$ et 30 min Golden Handshake), COFFEEBREAK (Espresso Shot), NEWLOOK (500 B$), HARVEST (15 jetons), expiration des anciens codes. | **À faire.** Le café rend déjà de l’énergie. Les codes, leur rédemption et les boosts temporaires associés relèvent d’un autre mécanisme. | 1, 4, 5 |
| Saison d’automne : jetons gagnés avec feuilles, tartes et événement de dindon, lots à 25 jetons, titre et tenue pour la collection complète, boost Event Hunter ×2. Fin d’une saison effrayante : dépense du reliquat, trophée du top 3, bol de bonbons avec boost aléatoire et recharge accélérée. | **À faire.** Les interfaces savent afficher une annonce. Les deux exemples donnent des pistes de calendrier, boutique saisonnière, récompenses, clôture et traitement de la monnaie restante. | 4, 5 |

### Interface et vérifications

| Piste | État dans Evil Inc. | Captures |
| --- | --- | --- |
| Journal des nouveautés au premier lancement d’une version et accès depuis la barre, écran de chargement, fiches de découverte des fonctionnalités, refonte du journal local (Bugle) et de la fenêtre Business. | **Partiel.** Branch dispose d’une aide et d’une vue Sites. Les notes Evil Inc. sont consultables depuis la barre du haut. L’ouverture automatique, le suivi de lecture entre sessions, le chargement dédié et les fiches de première visite restent à faire. | 1, 3 |
| HUD supérieur autour des étoiles, volets de droite pour objectif, Staff, Mail et Event, Branch en cinq rubriques, terminal plein écran avec applications, une fenêtre à la fois et HUD en retrait. | **Partiel.** Ces vues principales et leurs équivalents existent. Les menus du volet latéral partagent une seule fenêtre active, et le mode focus masque le HUD concerné. L’exclusivité de toutes les fenêtres du jeu reste à vérifier. | 3 |
| Paramètres par onglets, taille d’interface, aperçu avant sauvegarde et réinitialisation. | **Fait.** Settings offre l’aperçu immédiat, Apply et Reset. Voir [[Interface et paramètres]]. | 3, 5 |
| Plus de lisibilité sur téléphone, textes plus grands, couleur distincte pour XP et argent. Exemple visuel : XP bleu et argent vert. | **Partiel.** Les menus récents ont des mises en page compactes testées en simulation. La palette Evil Inc. existe déjà. Reste à vérifier les anciens gestes et l’ensemble des textes sur petits écrans. | 3 |
| Icônes propres aux tâches, survol à longue distance et clic direct sur le repère pour activer le suivi. | **Partiel.** Les repères utilisent les icônes du catalogue. Le suivi est disponible via Mail et Missions. Survol distant et clic du repère dans le monde restent à faire. | 1, 3 |
| Écarter les systèmes devenus redondants. Les captures citent le cours et les options boursières, l’ancien procès remplacé par Case Desk, le guide de l’employé et les infobulles, ainsi que certains événements et permis. | **À décider.** Evil Inc. a notamment des quotas actifs et conserve la défense Legal et une vue de permis dans Branch. | 2, 3 |

### Scénarios de régression à reprendre

Les correctifs ci-dessous sont signalés dans le jeu montré en référence. Vérifier les parcours équivalents dans Evil Inc. au moment de les toucher.

| À vérifier | État ou scénario dans Evil Inc. | Captures |
| --- | --- | --- |
| Salaires annoncés, revenus de succursale et niveaux de département. | Comparer le catalogue, la paie réellement créditée, les multiplicateurs de journée et les notifications. Vérifier les seuils de grade et le changement de département. Les revenus collectifs viendront avec la trésorerie. | 1 |
| Tenues des joueurs, effets d’épuisement et tâches bloquées. | Les changements de tenues seront à tester avec Customize. En l’état, l’énergie vide coupe la course et permet de travailler. Pour les tâches, tester abandon, éloignement, fermeture, déconnexion et deux joueurs sur une seule occurrence. | 1 |
| Tutoriel mobile immobile, accumulation de pop-ups à l’arrivée, texte minuscule ou tronqué. | Refaire un premier lancement sur téléphone, puis tester petit portrait, paysage et tailles extrêmes avec les notifications concurrentes. | 2 |
| Repères et prompts : performances pour départements verrouillés, empilement, libellés longs, portée lointaine et visibilité à travers les murs. | Vérifier en situation avec plusieurs incidents simultanés, sur PC et mobile, avec et sans guidage et depuis une pièce voisine. | 1, 2 |
| Impression de politique depuis n’importe quel poste, double tampon par clic rapide et signature d’un collègue qui s’éloigne. | Rejouer l’impression et les signatures quand elles existent. Pour le tampon Legal, vérifier l’anti-doublon du crédit en envoyant deux actions rapprochées sur la même occurrence. | 4 |
| Extincteur, fléchettes et dossier RH sur mobile, défilement du téléphone, colis et entretiens affichés du mauvais côté. | Tester les équivalents disponibles, en particulier le colis Supplies et les dossiers HR. Extincteur, fléchettes et téléphone deviennent des scénarios dès qu’ils sont ajoutés. | 4 |
