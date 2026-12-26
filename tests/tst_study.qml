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
}
