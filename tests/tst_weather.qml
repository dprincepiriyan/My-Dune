import QtTest
import "../shell/weather.js" as Weather

TestCase {
    name: "weather"
    function test_words() {
        compare([0, 2, 3, 45, 55, 63, 75, 81, 86, 99].map(Weather.sky).join(),
            "Clear sky,Few clouds,Overcast,Fog,Drizzle,Rain,Snow,Showers,Snow showers,Thunderstorm");
        compare(Weather.advice(0, 45, 60), "A Coriolis storm. Stay in the sietch.");
        compare(Weather.advice(63, 31, 5), "Water falls from the sky. Waste none.");
        compare(Weather.advice(0, 31, 5), "Seal your stillsuit.");
        compare(Weather.advice(0, 20, 5), "A good day to cross the sand.");
    }
}
