.pragma library

// Newest first, 50 at most. An app that changes a popup changes its entry instead of adding one.
function remember(history, entry) {
    return [entry, ...history.filter(e => e.id !== entry.id)].slice(0, 50);
}
