# Rafiq – database starter

The basic code you need when the app is linked to a database.
The data file `egypt_data.json` holds the same info as the prototype (`lib/data/egypt_data.dart`).

| File | What it is |
|---|---|
| `egypt_data.json` | All places, activities and transport, as JSON (the "info file") |
| `lib/models/models.dart` | Place / Activity / TransportOption with `fromJson` + `toJson` |
| `lib/data/repository.dart` | The interface the screens use |
| `lib/data/json_repository.dart` | Step 1: read from the JSON file (no server) |
| `lib/data/firebase_repository.dart` | Step 2: read/write Cloud Firestore + `seedFromJson` uploader |
| `lib/services/auth_service.dart` | Login interface + `AppUser` (same as the app) |
| `lib/services/firebase_auth_service.dart` | Firebase login: email/password, guest, reset password, `users` collection |

## Steps
1. **JSON first:** copy `egypt_data.json` to `assets/data/`, register it in `pubspec.yaml`,
   copy `json_repository.dart` into `lib/data/`, and set `repo = JsonRepository()`.
2. **Firebase:** follow the setup comment at the top of `firebase_repository.dart`,
   run `seedFromJson` once to upload the data, then set `repo = FirebaseRepository()`.
3. **Login:** enable Email/Password and Anonymous in Firebase Authentication, copy `firebase_auth_service.dart` into `lib/services/`, and set `auth = FirebaseAuthService()`.

To update the JSON after editing `lib/data/egypt_data.dart`:

```bash
dart run tool/export_json.dart
```
