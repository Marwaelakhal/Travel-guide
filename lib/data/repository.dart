// BACKEND 1 – the app reads and writes data ONLY through this repository.
// LocalRepository: the built-in places plus the admin's changes, and each
// user's favourites and history. Changes are saved through a [DataStore]
// (Firebase in the app, nothing in tests); the screens do not change.

import "package:flutter/foundation.dart";

import "../models/models.dart";
import "../services/data_store.dart";
import "egypt_data.dart";

abstract class TourismRepository {
  /// Goes up by one every time places, favorites or history change,
  /// so screens can listen and refresh.
  ValueListenable<int> get changes;

  Future<List<Place>> getPlaces({City? city});
  Future<Place?> getPlace(String id);
  Future<List<Activity>> getActivities();
  Future<List<TransportOption>> getTransport();

  // Admin: manage places.
  Future<void> addPlace(Place place);
  Future<void> updatePlace(Place place);
  Future<void> deletePlace(String id);

  // Each user's saved places and history.
  Future<Set<String>> getFavorites(String userId);
  Future<bool> toggleFavorite(String userId, String placeId);
  Future<void> markViewed(String userId, String placeId);
  Future<List<Place>> recentlyViewed(String userId, {int max = 6});
}

class LocalRepository implements TourismRepository {
  LocalRepository({this.store});

  /// Saves changes (Firebase in the app). null = memory only (tests).
  final DataStore? store;
  List<Place> _places = [...allPlaces];
  final Map<String, Set<String>> _favorites = {};
  final Map<String, List<String>> _recent = {};
  final _changes = ValueNotifier<int>(0);

  void _changed() => _changes.value++;

  /// Built-in places with the admin's saved changes on top. A saved
  /// document with "deleted": true hides that place.
  void loadPlaces(Iterable<Map<String, dynamic>> saved) {
    final byId = {for (final p in allPlaces) p.id: p};
    for (final j in saved) {
      final id = j["id"] as String;
      if (j["deleted"] == true) {
        byId.remove(id);
      } else {
        byId[id] = Place.fromJson(j);
      }
    }
    _places = byId.values.toList();
    _changed();
  }

  /// One user's saved places and history from the database.
  void loadUserData(String userId, Map<String, dynamic>? data) {
    _favorites[userId] = {...?(data?["favorites"] as List?)?.cast<String>()};
    _recent[userId] = [...?(data?["recent"] as List?)?.cast<String>()];
    _changed();
  }

  Future<void> _saveUser(String userId) async {
    if (userId == "guest") return; // guests are not saved
    await store?.put("userData", userId, {
      "favorites": [...?_favorites[userId]],
      "recent": [...?_recent[userId]],
    });
  }

  @override
  ValueListenable<int> get changes => _changes;

  @override
  Future<List<Place>> getPlaces({City? city}) async => city == null
      ? List.unmodifiable(_places)
      : _places.where((p) => p.city == city).toList();

  @override
  Future<Place?> getPlace(String id) async {
    for (final p in _places) {
      if (p.id == id) return p;
    }
    return null;
  }

  @override
  Future<List<Activity>> getActivities() async => allActivities;

  @override
  Future<List<TransportOption>> getTransport() async => luxorAswanTransport;

  @override
  Future<void> addPlace(Place place) async {
    if (_places.any((p) => p.id == place.id)) {
      throw ArgumentError("a place with id ${place.id} already exists");
    }
    _places.add(place);
    await store?.put("places", place.id, place.toJson());
    _changed();
  }

  @override
  Future<void> updatePlace(Place place) async {
    final i = _places.indexWhere((p) => p.id == place.id);
    if (i == -1) throw ArgumentError("no place with id ${place.id}");
    _places[i] = place;
    await store?.put("places", place.id, place.toJson());
    _changed();
  }

  @override
  Future<void> deletePlace(String id) async {
    _places.removeWhere((p) => p.id == id);
    await store?.put("places", id, {"id": id, "deleted": true});
    for (final f in _favorites.values) {
      f.remove(id);
    }
    for (final r in _recent.values) {
      r.remove(id);
    }
    _changed();
  }

  @override
  Future<Set<String>> getFavorites(String userId) async => {
    ...?_favorites[userId],
  };

  @override
  Future<bool> toggleFavorite(String userId, String placeId) async {
    final set = _favorites.putIfAbsent(userId, () => {});
    // Already saved -> remove it; otherwise save it.
    final nowSaved = !set.remove(placeId);
    if (nowSaved) set.add(placeId);
    await _saveUser(userId);
    _changed();
    return nowSaved;
  }

  @override
  Future<void> markViewed(String userId, String placeId) async {
    final list = _recent.putIfAbsent(userId, () => []);
    list
      ..remove(placeId)
      ..insert(0, placeId);
    if (list.length > 20) list.removeLast();
    await _saveUser(userId);
    _changed();
  }

  @override
  Future<List<Place>> recentlyViewed(String userId, {int max = 6}) async {
    final ids = _recent[userId] ?? const [];
    return [
      for (final id in ids.take(max)) ..._places.where((p) => p.id == id),
    ];
  }
}

/// One shared instance used by all screens. main() connects it to Firebase.
TourismRepository repo = LocalRepository();
