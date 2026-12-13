// BACKEND – live data from free public services (no account, no key):
//   weather:  open-meteo.com      currency: open.er-api.com
// Only a city's coordinates are sent; nothing about the user.
import "dart:convert";

import "package:http/http.dart" as http;

import "../models/models.dart";

class Weather {
  final double tempC;
  final int code;
  const Weather(this.tempC, this.code);

  /// Short words for the WMO weather code open-meteo returns.
  String get label => switch (code) {
    0 => "Clear sky",
    1 || 2 => "Partly cloudy",
    3 => "Cloudy",
    45 || 48 => "Foggy",
    >= 51 && <= 67 => "Rain",
    >= 80 && <= 82 => "Showers",
    >= 95 => "Thunderstorm",
    _ => "Fair",
  };
}

/// Exchange rates, per 1 US dollar.
class Rates {
  final double egpPerUsd;
  final double eurPerUsd;
  final DateTime fetched;
  const Rates(this.egpPerUsd, this.eurPerUsd, this.fetched);

  double toEgp(double amount, String from) => switch (from) {
    "USD" => amount * egpPerUsd,
    "EUR" => amount / eurPerUsd * egpPerUsd,
    _ => amount,
  };

  double fromEgp(double egp, String to) => switch (to) {
    "USD" => egp / egpPerUsd,
    "EUR" => egp / egpPerUsd * eurPerUsd,
    _ => egp,
  };
}

const _coords = {
  City.cairo: (30.0444, 31.2357),
  City.giza: (29.9792, 31.1342),
  City.alexandria: (31.2001, 29.9187),
  City.luxor: (25.6872, 32.6396),
  City.aswan: (24.0889, 32.8998),
};

class LiveService {
  final http.Client _client;
  LiveService([http.Client? client]) : _client = client ?? http.Client();

  final Map<City, Weather> _weatherCache = {};
  Rates? _ratesCache;

  /// Current weather for a city, or null when offline / the service fails.
  Future<Weather?> weather(City city) async {
    if (_weatherCache[city] != null) return _weatherCache[city];
    final c = _coords[city]!;
    try {
      final res = await _client
          .get(
            Uri.https("api.open-meteo.com", "/v1/forecast", {
              "latitude": "${c.$1}",
              "longitude": "${c.$2}",
              "current": "temperature_2m,weather_code",
            }),
          )
          .timeout(const Duration(seconds: 8));
      if (res.statusCode != 200) return null;
      final cur = (jsonDecode(res.body) as Map<String, dynamic>)["current"];
      final w = Weather(
        (cur["temperature_2m"] as num).toDouble(),
        (cur["weather_code"] as num).toInt(),
      );
      return _weatherCache[city] = w;
    } catch (_) {
      return null;
    }
  }

  /// Today's exchange rates, or null when offline / the service fails.
  Future<Rates?> rates() async {
    if (_ratesCache != null) return _ratesCache;
    try {
      final res = await _client
          .get(Uri.https("open.er-api.com", "/v6/latest/USD"))
          .timeout(const Duration(seconds: 8));
      if (res.statusCode != 200) return null;
      final r = (jsonDecode(res.body) as Map<String, dynamic>)["rates"];
      return _ratesCache = Rates(
        (r["EGP"] as num).toDouble(),
        (r["EUR"] as num).toDouble(),
        DateTime.now(),
      );
    } catch (_) {
      return null;
    }
  }
}

/// The one live service the app uses.
final live = LiveService();
