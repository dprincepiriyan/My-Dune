import QtTest
import "../shell/wifi.js" as Wifi

TestCase {
    name: "Wifi"
    function net(name, signalStrength, known, connected) { return { name, signalStrength, known, connected }; }
    function test_order() {
        const nets = [net("weak", 0.1, false, false), net("", 1, false, false), net("strong", 0.9, false, false), net("saved", 0.2, true, false), net("on", 0.1, true, true)];
        compare(Wifi.order(nets).map(n => n.name).join(), "on,saved,strong,weak");
    }
    function test_step() {
        compare(Wifi.step(net("a", 1, true, true), "password"), "leave");
        compare(Wifi.step(net("a", 1, true, false), "other"), "join");
        compare(Wifi.step(net("a", 1, false, false), "open"), "join");
        compare(Wifi.step(net("a", 1, false, false), "password"), "ask");
        compare(Wifi.step(net("a", 1, false, false), "other"), "settings");
    }
}
