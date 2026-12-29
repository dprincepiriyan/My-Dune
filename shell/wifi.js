.pragma library

// Connected first, then saved, then strongest. Strength in steps of a quarter, so rows do not jump at every scan.
function order(networks) {
    const rank = (n) => (n.connected ? 100 : 0) + (n.known ? 10 : 0) + Math.ceil(n.signalStrength * 4);
    return networks.filter((n) => n.name).sort((a, b) => rank(b) - rank(a) || a.name.localeCompare(b.name));
}

// What choosing a network does. lock is "open", "password" or "other", such as a company login.
function step(network, lock) {
    if (network.connected) return "leave";
    if (network.known || lock === "open") return "join";
    return lock === "password" ? "ask" : "settings";
}
