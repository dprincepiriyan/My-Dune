.pragma library

// Newest first, 50 at most. An app that changes a popup changes its entry instead of adding one.
function remember(history, entry) {
    // Each stored UTF-16 code unit needs at most three bytes in UTF-8.
    const saved = [];
    let space = 256 * 1024 - 6;
    for (const item of [entry, ...history.filter((e) => e.id !== entry.id)]) {
        const size = item.cost ?? 3 * (JSON.stringify(item).length + 24);
        if (size > space || saved.length === 50) break;
        space -= size;
        saved.push(item.cost ? item : Object.assign({}, item, { cost: size }));
    }
    return saved;
}

// Lines of "2026-12-27 25" to a map of day to minutes. Anything else is skipped.
function parse(text) {
    const days = {};
    for (const line of text.split("\n")) {
        const m = line.match(/^(\d{4}-\d\d-\d\d) (\d+)$/);
        if (m) days[m[1]] = (days[m[1]] ?? 0) + Number(m[2]);
    }
    return days;
}
function key(date) {
    return [
        date.getFullYear(),
        String(date.getMonth() + 1).padStart(2, "0"),
        String(date.getDate()).padStart(2, "0"),
    ].join("-");
}
// Minutes this week and last week (Monday first), and days in a row. Today only counts once it has a session.
function report(days, today) {
    const back = (n) => key(new Date(today.getFullYear(), today.getMonth(), today.getDate() - n, 12));
    const sum = (from, to) => {
        let s = 0;
        for (let n = from; n <= to; n++) s += days[back(n)] ?? 0;
        return s;
    };
    const monday = (today.getDay() + 6) % 7;
    let streak = 0;
    for (let n = days[back(0)] ? 0 : 1; days[back(n)]; n++) streak++;
    return { week: sum(0, monday), last: sum(monday + 1, monday + 7), streak };
}
function hours(minutes) {
    return minutes < 60
        ? minutes + " min"
        : Math.floor(minutes / 60) + " h" + (minutes % 60 ? " " + (minutes % 60) + " min" : "");
}
