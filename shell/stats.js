.pragma library

// First line of /proc/stat: user nice system idle iowait irq softirq steal, in ticks since boot.
function cpuTicks(text) {
    const t = text.split("\n")[0].trim().split(/\s+/).slice(1, 9).map(Number);
    return { idle: t[3] + t[4], total: t.reduce((a, b) => a + b, 0) };
}

function cpuPercent(before, now) {
    const total = now.total - before.total;
    return total > 0 ? Math.round(100 * (1 - (now.idle - before.idle) / total)) : 0;
}

function memory(text) {
    const kib = (key) => Number(text.match(new RegExp("^" + key + ":\\s+(\\d+)", "m"))[1]);
    const total = kib("MemTotal"),
        used = total - kib("MemAvailable");
    return { gib: used / 1048576, percent: Math.round((100 * used) / total) };
}
