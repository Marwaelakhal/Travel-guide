// The app reads data ONLY through this repository.
// Today: LocalRepository (built-in Dart data).
// Later: swap for a database repository (see database_starter/) –
// the screens do not need to change.

import "../models/models.dart";
import "egypt_data.dart";

abstract class TourismRepository {
  Future<List<Place>> getPlaces({City? city});
  Future<List<Activity>> getActivities();
  Future<List<TransportOption>> getTransport();
}

class LocalRepository implements TourismRepository {
  @override
  Future<List<Place>> getPlaces({City? city}) async => city == null
      ? allPlaces
      : allPlaces.where((p) => p.city == city).toList();

  @override
  Future<List<Activity>> getActivities() async => allActivities;

  @override
  Future<List<TransportOption>> getTransport() async => luxorAswanTransport;
}

/// One shared instance used by all screens.
final TourismRepository repo = LocalRepository();
