import QtTest
import "../shell/stats.js" as Stats

TestCase {
    name: "stats"

    function test_cpu() {
        const a = Stats.cpuTicks("cpu  100 0 100 700 100 0 0 0 50 0\ncpu0 1 1 1 1");
        const b = Stats.cpuTicks("cpu  150 0 125 770 105 0 0 0 90 0\n");
        compare(a.total, 1000);
        compare(Stats.cpuPercent(a, b), 50);
        compare(Stats.cpuPercent(a, a), 0);
    }
    function test_memory() {
        const m = Stats.memory("MemTotal:       16777216 kB\nMemFree: 1 kB\nMemAvailable:   12582912 kB\n");
        compare(m.gib, 4);
        compare(m.percent, 25);
    }
}
