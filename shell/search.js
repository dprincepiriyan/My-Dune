.pragma library

// Name starts with the query, then a word in it does, then it appears anywhere. Ties keep their order.
function search(apps, query) {
    const q = query.trim().toLowerCase();
    if (!q) return apps;
    const rank = (app) => {
        const name = app.name.toLowerCase();
        if (name.startsWith(q)) return 0;
        if (name.includes(" " + q)) return 1;
        if (name.includes(q)) return 2;
        return (app.genericName || "").toLowerCase().includes(q) ? 3 : -1;
    };
    return apps
        .map((app, at) => ({ app, at, rank: rank(app) }))
        .filter((r) => r.rank >= 0)
        .sort((a, b) => a.rank - b.rank || a.at - b.at) // Qt's sort does not keep ties in order by itself
        .map((r) => r.app);
}
