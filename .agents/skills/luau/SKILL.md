---
name: luau
description: "Écrit, type et refactorise du Luau lorsque la demande porte sur la syntaxe, le mode strict, les ModuleScripts, les types exportés ou les génériques."
---

# luau

- Ajoute `--!strict` aux nouveaux modules. Annote les entrées et sorties publiques, laisse l’inférence traiter les valeurs locales évidentes et affine `unknown` avec des gardes à la frontière des entrées.
- Utilise les génériques quand une relation de type doit être conservée entre paramètres et retour. Utilise une union discriminée pour les résultats métier distincts. Évite les conversions vers `any` pour faire taire l’analyse.
- Dans un ModuleScript, expose une surface réduite et rends l’initialisation explicite si elle a des effets. Les types exportés documentent un contrat statique. Les entrées externes nécessitent une validation à l’exécution.

```luau
--!strict
local Collections = {}

function Collections.first<T>(items: {T}): T?
    return items[1]
end

return Collections
```

## Références

- [Types Luau](https://luau.org/types/)
- [Syntaxe Luau](https://luau.org/syntax/)
