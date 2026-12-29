import QtTest
import "../shell/study.js" as Study

TestCase {
    name: "study"

    function test_remember() {
        let h = [];
        for (let i = 0; i < 60; i++) h = Study.remember(h, { id: i });
        compare(h.length, 50);
        h = Study.remember(h, { id: 20, name: "new" });
        compare(h.length, 50);
        compare(h[0].name, "new");
        compare(h.filter(e => e.id === 20).length, 1);
    }

    function test_large_history() {
        let entries = [];
        for (let i = 0; i < 50; i++)
            entries = Study.remember(entries, { id: i, body: "界".repeat(16384) });
        verify(entries.length > 0 && entries.length < 50);
        compare(entries[0].id, 49);
        verify(JSON.stringify(entries).length * 3 <= 256 * 1024);
    }

    function test_report() {
        // 1 March 2026 is a Sunday, so the week began on 23 February.
        const days = Study.parse("2026-02-28 25\n2026-02-28 25\nrubbish\n2026-02-27 25\n2026-02-22 50\n");
        compare(days["2026-02-28"], 50);
        const r = Study.report(days, new Date(2026, 2, 1));
        compare([r.week, r.last, r.streak].join(), "75,50,2"); // today still to come does not break the streak
        compare(Study.report(days, new Date(2026, 2, 2)).streak, 0);
        compare(Study.report({}, new Date(2026, 2, 1)).streak, 0);
        compare(Study.hours(25) + "|" + Study.hours(120) + "|" + Study.hours(145), "25 min|2 h|2 h 25 min");
    }
}
