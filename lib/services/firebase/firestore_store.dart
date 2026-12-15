// BACKEND 2 – writes the services' changes to Cloud Firestore.
import "package:cloud_firestore/cloud_firestore.dart";

import "../data_store.dart";

class FirestoreStore implements DataStore {
  FirestoreStore(this.db);
  final FirebaseFirestore db;

  Future<void> _run(Future<void> Function() write) async {
    try {
      await write();
    } on FirebaseException catch (e) {
      throw SaveException(switch (e.code) {
        "permission-denied" => "You are not allowed to change this.",
        "unavailable" => "No connection. Check your internet and try again.",
        _ => "Couldn't save (${e.code}). Please try again.",
      });
    }
  }

  @override
  Future<void> put(String collection, String id, Map<String, dynamic> data) =>
      _run(() => db.collection(collection).doc(id).set(data));

  @override
  Future<void> remove(String collection, String id) =>
      _run(() => db.collection(collection).doc(id).delete());
}
