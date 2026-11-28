---
type: dashboard
---

# Dashboard

[[Contexte du projet]] · [[Roadmap]] · [[Backlog]] · [[Kanban]] · [[Bugs]] · [[Systèmes Roblox]] · [[Devlog]] · [[Changelog]] · [[Convention du Vault]]

Installer Dataview et activer ses requêtes JavaScript pour afficher les indicateurs.

```dataviewjs
const project = dv.pages().array().filter(p =>
    /^0[0-7] - [^/]+\//.test(p.file.path) && !p.file.path.includes("/Notes personnelles/"));
const tasks = project.filter(p => p.type === "tache" && p.id);
const bugs = project.filter(p => p.type === "bug" && p.id && p.statut !== "ferme");
const count = status => tasks.filter(p => p.statut === status).length;
const done = count("termine");
const open = tasks.filter(p => !["termine", "annule"].includes(p.statut));
const total = tasks.length - count("annule");
const version = dv.page("00 - Dashboard/Contexte du projet")?.version;
const rank = { haute: 0, normale: 1, basse: 2 };
const next = open.filter(p => ["en_cours", "a_faire"].includes(p.statut))
    .sort((a, b) => Number(b.statut === "en_cours") - Number(a.statut === "en_cours")
        || (rank[a.priorite] ?? 3) - (rank[b.priorite] ?? 3) || a.id.localeCompare(b.id));
dv.paragraph("**Version actuelle** · " + (version || "Non renseignée"));
if (total) {
    const progress = dv.el("progress", "");
    progress.max = total;
    progress.value = done;
    progress.setAttribute("aria-label", "Tâches terminées");
}
dv.paragraph(total ? "**Progression** · " + done + "/" + total + " (" + Math.round(done / total * 100) + " %)"
    : "**Progression** · Aucune tâche active ou terminée");
dv.table(["Terminées", "En cours", "Restantes", "Bugs ouverts", "Bugs critiques ouverts"],
    [[done, count("en_cours"), open.length, bugs.length, bugs.filter(p => p.severite === "critique").length]]);
dv.header(2, "Prochaines étapes");
if (next.length) dv.table(["Tâche", "État"], next.slice(0, 6).map(p => [p.file.link, p.statut]));
else dv.paragraph("Aucune tâche prête ou en cours.");
dv.header(2, "Progression des systèmes");
dv.table(["Système", "État observé", "Tâches terminées"], project.filter(p => p.type === "systeme")
    .sort((a, b) => a.file.name.localeCompare(b.file.name)).map(p => {
        const related = tasks.filter(t => t.systeme?.path === p.file.path
            || (t.systeme?.path && dv.page(t.systeme.path)?.file.path === p.file.path)).filter(t => t.statut !== "annule");
        return [p.file.link, p.etat, related.length
            ? related.filter(t => t.statut === "termine").length + "/" + related.length : "Aucune tâche liée"];
    }));
dv.header(2, "Dernières modifications");
dv.table(["Note", "Modification locale"], project.filter(p => p.file.path !== dv.current().file.path)
    .sort((a, b) => b.file.mtime.toMillis() - a.file.mtime.toMillis())
    .slice(0, 8).map(p => [p.file.link, p.file.mtime]));
```

Les compteurs reflètent les fiches du Vault. Les tâches restantes incluent les tâches bloquées et en cours. Les tâches annulées sont exclues de la progression.
