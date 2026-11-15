// STEP 1 of going "database": load data from a JSON file instead of Dart code.
// Works right now with no server. Later the same JSON is uploaded to the DB.
//
// Setup:
//   1. copy database_starter/egypt_data.json  ->  assets/data/egypt_data.json
//   2. in pubspec.yaml under `flutter:` add
//        assets:
//          - assets/data/egypt_data.json
//   3. in lib/data/repository.dart change
//        final TourismRepository repo = LocalRepository();
//      to
//        final TourismRepository repo = JsonRepository();

import "dart:convert";

import "package:flutter/services.dart" show rootBundle;

import "../models/models.dart";
import "repository.dart";

class JsonRepository implements TourismRepository {
  Map<String, dynamic>? _cache;

  Future<Map<String, dynamic>> _load() async {
    return _cache ??= jsonDecode(
            await rootBundle.loadString("assets/data/egypt_data.json"))
        as Map<String, dynamic>;
  }

  List<Map<String, dynamic>> _list(Map<String, dynamic> d, String key) =>
      (d[key] as List).map((e) => Map<String, dynamic>.from(e)).toList();

  @override
  Future<List<Place>> getPlaces({City? city}) async {
    final places = _list(await _load(), "places").map(Place.fromJson).toList();
    return city == null ? places : places.where((p) => p.city == city).toList();
  }

  @override
  Future<List<Activity>> getActivities() async =>
      _list(await _load(), "activities").map(Activity.fromJson).toList();

  @override
  Future<List<TransportOption>> getTransport() async =>
      _list(await _load(), "transport").map(TransportOption.fromJson).toList();
}
