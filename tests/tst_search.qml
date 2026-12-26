import QtTest
import "../shell/search.js" as Search

TestCase {
    name: "search"
    readonly property var apps: [
        { name: "Visual Studio Code", genericName: "Text Editor" },
        { name: "Discord" }, { name: "Alacritty", genericName: "Terminal" }, { name: "Color Picker" }
    ]
    function names(q) { return Search.search(apps, q).map(a => a.name).join(",") }

    function test_order() { compare(names("co"), "Color Picker,Visual Studio Code,Discord") }
    function test_generic() { compare(names(" TERM "), "Alacritty") }
    function test_none() { compare(names("zzz"), "") }
    function test_empty() { compare(names(""), "Visual Studio Code,Discord,Alacritty,Color Picker") }
}
