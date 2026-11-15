// The contract every data source must follow.
// Screens only talk to `repo`, so switching Local -> JSON -> Firebase
// is a one-line change.

import "../models/models.dart";

abstract class TourismRepository {
  Future<List<Place>> getPlaces({City? city});
  Future<List<Activity>> getActivities();
  Future<List<TransportOption>> getTransport();
}

// Pick ONE:
// final TourismRepository repo = LocalRepository();    // built-in Dart data (prototype)
// final TourismRepository repo = JsonRepository();     // assets/data/egypt_data.json
// final TourismRepository repo = FirebaseRepository(); // Cloud Firestore
