---
name: roblox-monetization
description: "Implémente ou audite les passes et Developer Products Roblox quand la demande concerne MarketplaceService, les droits d’achat, les reçus et l’attribution des récompenses."
---

# roblox-monetization

- Associe les identifiants aux droits ou produits dans un catalogue serveur. Pour un pass, utilise `UserOwnsGamePassAsync` côté serveur et traite séparément l’échec de consultation.
- Pour un Developer Product, conserve un dispatch serveur de reçus. Vérifie le mécanisme en place et la documentation `ProcessReceipt` ou `BindReceiptHandler` avant modification. Les événements de fermeture d’invite servent au flux de présentation.
- Déduplique par `PurchaseId`. Pour `ProcessReceipt`, valide la correspondance du produit et confirme avec `PurchaseGranted` après stockage durable du reçu et du droit associé, ou si ce reçu a déjà été appliqué durablement. Retourne `NotProcessedYet` quand l’attribution ne peut être confirmée.
- Garde droit et déduplication dans la même transaction ou utilise une attribution idempotente avec reprise explicite. Vérifie répétition, concurrence entre serveurs, profil absent, échec de sauvegarde et ordre variable des reçus.

## Références

- [MarketplaceService](https://create.roblox.com/docs/reference/engine/classes/MarketplaceService)
- [Données joueur et achats](https://create.roblox.com/docs/cloud-services/data-stores/player-data-purchasing)
