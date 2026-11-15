// STEP 2: real database (Firebase Cloud Firestore).
//
// Setup:
//   flutter pub add firebase_core cloud_firestore
//   dart pub global activate flutterfire_cli
//   flutterfire configure            (creates lib/firebase_options.dart)
//
// In main():
//   WidgetsFlutterBinding.ensureInitialized();
//   await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);
//
// Firestore layout (one document per item, document id = item "id"):
//   places/{id}      -> Place.toJson()
//   activities/{id}  -> Activity.toJson()
//   transport/{id}   -> TransportOption.toJson()
//   reports/{auto}   -> incident reports from the Report screen
//
// Then: final TourismRepository repo = FirebaseRepository();

import "package:cloud_firestore/cloud_firestore.dart";

import "../models/models.dart";
import "repository.dart";

class FirebaseRepository implements TourismRepository {
  final _db = FirebaseFirestore.instance;

  @override
  Future<List<Place>> getPlaces({City? city}) async {
    Query<Map<String, dynamic>> q = _db.collection("places");
    if (city != null) q = q.where("city", isEqualTo: city.name);
    final snap = await q.get();
    return snap.docs.map((d) => Place.fromJson(d.data())).toList();
  }

  @override
  Future<List<Activity>> getActivities() async {
    final snap = await _db.collection("activities").get();
    return snap.docs.map((d) => Activity.fromJson(d.data())).toList();
  }

  @override
  Future<List<TransportOption>> getTransport() async {
    final snap = await _db.collection("transport").get();
    return snap.docs.map((d) => TransportOption.fromJson(d.data())).toList();
  }

  /// Save an incident report (call from ReportScreen._submit).
  Future<String> sendReport({
    required String type,
    required String description,
    double? lat,
    double? lng,
  }) async {
    final doc = await _db.collection("reports").add({
      "type": type,
      "description": description,
      "lat": lat,
      "lng": lng,
      "status": "sent",
      "createdAt": FieldValue.serverTimestamp(),
    });
    return doc.id;
  }

  /// ONE-TIME: upload egypt_data.json content into Firestore.
  /// Call once (e.g. from a hidden admin button), then remove.
  Future<void> seedFromJson(Map<String, dynamic> data) async {
    final batch = _db.batch();
    for (final key in ["places", "activities", "transport"]) {
      for (final item in data[key] as List) {
        final map = Map<String, dynamic>.from(item);
        batch.set(_db.collection(key).doc(map["id"]), map);
      }
    }
    await batch.commit();
  }
}
