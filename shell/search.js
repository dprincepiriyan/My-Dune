.pragma library

// Name starts with the query, then a word in it does, then it appears anywhere.
function search(apps, query) {
    const q = query.trim().toLowerCase();
    const rank = app => {
        const name = app.name.toLowerCase();
        if (name.startsWith(q)) return 0;
        if (name.includes(" " + q)) return 1;
        if (name.includes(q)) return 2;
        return (app.genericName || "").toLowerCase().includes(q) ? 3 : -1;
    };
    return apps.map(app => ({ app, rank: rank(app) }))
        .filter(r => r.rank >= 0)
        .sort((a, b) => a.rank - b.rank || a.app.name.localeCompare(b.app.name))
        .map(r => r.app);
}
