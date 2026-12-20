import "package:flutter_test/flutter_test.dart";
import "package:travel_guide/data/culture_places.dart";
import "package:travel_guide/data/repository.dart";

void main() {
  test("repository includes all culture places", () async {
    final repo = LocalRepository();
    final places = await repo.getPlaces();
    final ids = places.map((p) => p.id).toSet();

    expect(places.length, greaterThanOrEqualTo(54));
    expect(ids.length, places.length);

    for (final place in culturePlaces) {
      expect(ids, contains(place.id));
    }
  });

  test("loading saved data preserves culture places", () async {
    final repo = LocalRepository();
    repo.loadPlaces([]);

    final places = await repo.getPlaces();
    final ids = places.map((p) => p.id).toSet();

    for (final place in culturePlaces) {
      expect(ids, contains(place.id));
    }
  });

  test("important culture places have photos and maps", () async {
    final repo = LocalRepository();

    for (final id in [
      "aswan-abu-simbel",
      "cairo-wikala-ghuri",
      "luxor-medinet-habu",
    ]) {
      final place = await repo.getPlace(id);

      expect(place, isNotNull, reason: id);
      expect(place!.imageUrl, startsWith("https://upload.wikimedia.org/"));
      expect(place.imageCredit, isNotNull);
      expect(place.mapUrl, isNotNull);
    }
  });
}
