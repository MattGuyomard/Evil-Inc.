---
type: bug
id: "BUG-0002"
statut: "ferme"
severite: "majeure"
---

# BUG-0002 - Menu latéral absent

Au lancement, la flèche du menu sur PC et le bouton Menu sur mobile étaient absents. Le reste du HUD s’affichait. Studio signalait un échec de chargement dans `MobileLauncher` puis dans le contrôleur `Departments`. Le module partagé `LauncherIcons.luau` était vide dans Git et dans Studio après le dernier formatage.

Le module a été restauré. Une protection testée dans l’outillage local fait échouer `lune run fmt` lorsqu’un fichier non vide produit une sortie vide. Elle reste dans le lot d’outillage en cours, séparé du correctif UI.

Vérifié sur « Evil Inc. » en Play solo avec profil temporaire. La flèche du volet ouvre Missions sur PC. Menu ouvre la grille et Branch sur iPhone 17 Pro simulé en paysage. Skills reste désactivé. Une sortie vide simulée a provoqué l’arrêt du formatage et le fichier d’essai a gardé la même empreinte. Aucune publication. Voir [[Interface et paramètres]].
