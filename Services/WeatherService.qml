pragma Singleton

import QtQuick
import Quickshell

Singleton {
    id: root

    // Location & unit configuration
    property real latitude: -6.22
    property real longitude: 106.90
    property bool useFahrenheit: true
    property int updateInterval: 1800000 // 30 minutes

    property real temperature: NaN
    property real apparentTemperature: NaN
    property int humidity: 0
    property real windSpeed: 0
    property int weatherCode: -1
    property bool isDay: true
    property bool isLoading: false
    property bool hasData: false

    readonly property string temperatureText: root.hasData ? `${Math.round(root.temperature)}°` : "--°"
    readonly property string currentIcon: root.weatherIcon(root.weatherCode, root.isDay)
    readonly property string conditionText: root.weatherDescription(root.weatherCode)

    function weatherIcon(code, day) {
        if (code === 0) return day ? "\ue30d" : "\ue32b"; // Clear
        if (code === 1 || code === 2) return day ? "\ue302" : "\ue37e"; // Partly cloudy
        if (code === 3) return "\ue33d"; // Overcast
        if (code === 45 || code === 48) return "\ue313"; // Fog
        if (code >= 51 && code <= 57) return "\ue316"; // Drizzle
        if ((code >= 61 && code <= 67) || (code >= 80 && code <= 82)) return "\ue318"; // Rain
        if ((code >= 71 && code <= 77) || (code >= 85 && code <= 86)) return "\ue31a"; // Snow
        if (code >= 95 && code <= 99) return "\ue31d"; // Thunderstorm
        return day ? "\ue302" : "\ue37e";
    }

    function weatherDescription(code) {
        if (code === 0) return "Clear";
        if (code === 1 || code === 2) return "Partly Cloudy";
        if (code === 3) return "Overcast";
        if (code === 45 || code === 48) return "Fog";
        if (code >= 51 && code <= 57) return "Drizzle";
        if ((code >= 61 && code <= 67) || (code >= 80 && code <= 82)) return "Rain";
        if ((code >= 71 && code <= 77) || (code >= 85 && code <= 86)) return "Snow";
        if (code >= 95 && code <= 99) return "Thunderstorm";
        return "Loading...";
    }

    function refresh() {
        if (root.isLoading) return;
        root.isLoading = true;

        const unit = root.useFahrenheit ? "fahrenheit" : "celsius";
        const url = `https://api.open-meteo.com/v1/forecast?latitude=${root.latitude}&longitude=${root.longitude}&current=temperature_2m,apparent_temperature,relative_humidity_2m,weather_code,is_day,wind_speed_10m&temperature_unit=${unit}`;

        const xhr = new XMLHttpRequest();
        xhr.onreadystatechange = function() {
            if (xhr.readyState === XMLHttpRequest.DONE) {
                root.isLoading = false;
                if (xhr.status === 200) {
                    try {
                        const data = JSON.parse(xhr.responseText);
                        if (data.current) {
                            root.temperature = data.current.temperature_2m;
                            root.apparentTemperature = data.current.apparent_temperature;
                            root.humidity = data.current.relative_humidity_2m;
                            root.windSpeed = data.current.wind_speed_10m;
                            root.weatherCode = data.current.weather_code;
                            root.isDay = data.current.is_day === 1;
                            root.hasData = true;
                        }
                    } catch (e) {
                        console.warn("WeatherService parse error:", e);
                    }
                }
            }
        };
        xhr.open("GET", url);
        xhr.send();
    }

    readonly property Timer refreshTimer: Timer {
        interval: root.updateInterval
        running: true
        repeat: true
        triggeredOnStart: true
        onTriggered: root.refresh()
    }
}
