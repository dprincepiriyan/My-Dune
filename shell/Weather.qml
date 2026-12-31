pragma Singleton
import QtQuick
import Quickshell
import Quickshell.Io
import "weather.js" as Logic

// Weather from open-meteo.com. Asks nothing of anyone until a city has been typed in the calendar.
Singleton {
    id: root
    readonly property string city: file.text().trim()
    property var now: null // { place, temp, high, low, wind, code }
    property string problem: ""
    property real asked: 0
    property var activeRequest: null
    Timer {
        id: deadline
        interval: 12000
        onTriggered: root.cancelRequest()
    }
    function cancelRequest() {
        if (!activeRequest) return;
        const previous = activeRequest;
        activeRequest = null;
        deadline.stop();
        previous.abort();
        problem = "Weather request timed out";
        asked = 0;
    }
    readonly property string sky: now ? Logic.sky(now.code) : ""
    readonly property string advice: now ? Logic.advice(now.code, now.temp, now.wind) : ""

    FileView {
        id: file
        path: (Quickshell.env("XDG_CONFIG_HOME") || Quickshell.env("HOME") + "/.config") + "/my-dune/city"
        printErrors: false
        blockLoading: true
    }
    function move(name) {
        cancelRequest();
        file.setText(name.trim() + "\n");
        now = null;
        problem = "";
        asked = 0;
        refresh(name.trim());
    }
    // At most every half hour, and only when someone looks.
    function refresh(name = city) {
        if (!name || Date.now() - asked < 30 * 60000) return;
        asked = Date.now();
        now = null; // too old to pass for today's, also when no answer comes
        const mine = asked;
        const fail = why => { if (mine === root.asked) { problem = why; asked = 0; } };
        get("https://geocoding-api.open-meteo.com/v1/search?count=1&name=" + encodeURIComponent(name), found => {
            const at = found.results?.[0];
            if (!at) return fail("No such place: " + name);
            get(`https://api.open-meteo.com/v1/forecast?latitude=${at.latitude}&longitude=${at.longitude}`
                + "&current=temperature_2m,weather_code,wind_speed_10m&daily=temperature_2m_max,temperature_2m_min&timezone=auto&forecast_days=1", w => {
                if (mine !== root.asked) return; // the city changed meanwhile
                problem = "";
                now = {
                    place: at.name, code: w.current.weather_code,
                    temp: Math.round(w.current.temperature_2m), wind: Math.round(w.current.wind_speed_10m),
                    high: Math.round(w.daily.temperature_2m_max[0]), low: Math.round(w.daily.temperature_2m_min[0])
                };
            }, fail);
        }, fail);
    }
    function get(url, done, fail) {
        const request = new XMLHttpRequest();
        activeRequest = request;
        request.onreadystatechange = () => {
            if (request !== root.activeRequest || request.readyState !== XMLHttpRequest.DONE) return;
            deadline.stop();
            root.activeRequest = null;
            try {
                if (request.status !== 200) throw request.status;
                done(JSON.parse(request.responseText));
            } catch (e) {
                fail("No word from the sky");
            }
        };
        request.open("GET", url);
        deadline.restart();
        request.send();
    }
}
