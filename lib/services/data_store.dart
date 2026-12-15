// BACKEND 2 – where the services save their changes.
// The services keep a working copy in memory (fast, and the same rules run
// in tests). Every change is also written through a [DataStore]:
//   - in the app: FirestoreStore (lib/services/firebase/) → Firebase
//   - in tests:   nothing (null), so tests stay offline.
// Data coming back from the database is loaded with the services' load...
// methods by FirebaseSync.

/// Thrown with a message that is safe to show on screen.
class SaveException implements Exception {
  final String message;
  const SaveException(this.message);
  @override
  String toString() => message;
}

abstract class DataStore {
  /// Creates or replaces document [id] in [collection].
  Future<void> put(String collection, String id, Map<String, dynamic> data);

  /// Deletes document [id] from [collection].
  Future<void> remove(String collection, String id);
}
