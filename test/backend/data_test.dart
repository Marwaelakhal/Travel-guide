// BACKEND 1 – Data, models & database
import "package:flutter_test/flutter_test.dart";

import "package:travel_guide/data/egypt_data.dart";
import "package:travel_guide/models/models.dart";

void main() {
  test("Every place has a unique id, a map link and a photo", () {
    final ids = allPlaces.map((p) => p.id).toSet();
    expect(ids.length, allPlaces.length);
    expect(allPlaces.every((p) => p.mapUrl != null), isTrue);
    expect(allPlaces.every((p) => p.imageUrl != null), isTrue);
    expect(allPlaces.every((p) => p.imageCredit != null), isTrue);
  });

  test("Every city has at least one place", () {
    for (final c in City.values) {
      expect(allPlaces.any((p) => p.city == c), isTrue, reason: c.label);
    }
  });

  test("Place survives a JSON round trip (database format)", () {
    for (final p in allPlaces) {
      final back = Place.fromJson(p.toJson());
      expect(back.toJson(), p.toJson(), reason: p.id);
    }
  });
}
