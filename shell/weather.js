.pragma library

// Open-Meteo's weather codes, in groups.
function sky(code) {
    if (code === 0) return "Clear sky";
    if (code <= 2) return "Few clouds";
    if (code === 3) return "Overcast";
    if (code <= 48) return "Fog";
    if (code <= 57) return "Drizzle";
    if (code <= 67) return "Rain";
    if (code <= 77) return "Snow";
    if (code <= 82) return "Showers";
    if (code <= 86) return "Snow showers";
    return "Thunderstorm";
}
// What a Fremen would say about it. The most urgent first.
function advice(code, temp, wind) {
    if (code >= 95 || wind >= 50) return "A Coriolis storm. Stay in the sietch.";
    if (code >= 51) return "Water falls from the sky. Waste none.";
    if (temp >= 38) return "The sun kills today. Stay in the sietch.";
    if (temp >= 30) return "Seal your stillsuit.";
    if (temp <= 10) return "The desert is cold. Take a cloak.";
    return "A good day to cross the sand.";
}
