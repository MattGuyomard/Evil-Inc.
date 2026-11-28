---
type: systeme
etat: "valide"
---

# Intégration Rojo

Rojo 7.7.1 est épinglé dans `aftman.toml`. Le serveur a précédemment répondu pour Evil Inc et le plugin Studio a été observé. La synchronisation initiale a été validée sur une copie du place le 26 novembre 2026. Voir [[TASK-0002 - Vérifier le premier diff Rojo]]. Voir [[Architecture technique]].

Rojo synchronise le code en direct (`rojo serve`). Depuis le 28 novembre 2026, `Packages/` (Wally, Fusion) est mappé sur `ReplicatedStorage.Packages` ; relancer `rojo serve` après `wally install` pour que Studio le reçoive. Voir [[Outillage Luau]]. Le place porte la carte ; le dépôt porte le code, les paquets Wally et les réglages de Lighting et Baseplate. Piège connu : la Baseplate se place avec `CFrame`, `Position` est ignorée. Voir [[ADR-0003 - Fondations techniques]].
