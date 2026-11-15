# 🗄️ Backend team (2 members)

The backend is **the data and the logic behind the screens**: the data models, where data
is stored (local file → JSON → Firebase), login accounts and incident reports.
The backend **never builds screens** – it gives the frontend clean services
(see [The contract](#-the-contract-with-the-frontend)).

| | Member | Branch | Owns |
|---|---|---|---|
| **Backend 1** | _write your name_ | `backend/data` | Models, places & activities data, repository, database |
| **Backend 2** | _write your name_ | `backend/auth-reports` | Login accounts, incident reports, Firebase Auth |

---

## 👤 Backend 1 – Data & database
**Branch:** `backend/data` · **Tests:** `test/backend/data_test.dart`

**Your files**
- `lib/models/models.dart` – `Place`, `Activity`, `Tickets`, `TransportOption`, `City`
- `lib/data/egypt_data.dart` – **all the information** (25 places, prices, photos, activities)
- `lib/data/repository.dart` – `TourismRepository` (the contract) + the one `repo` the app uses
- `tool/export_json.dart` – writes `database_starter/egypt_data.json`
- `database_starter/egypt_data.json`, `database_starter/lib/data/*`, `database_starter/lib/models/*`

**Your tasks**
1. **Missing prices:** add ticket prices for the Cairo and Alexandria places (check <https://egymonuments.com>).
2. **More places:** add at least 5 places, each with map link, photo and photo credit (Wikimedia Commons).
3. **JSON source:** move to `JsonRepository` (`database_starter/lib/data/json_repository.dart`) so the
   data is read from `assets/data/egypt_data.json` instead of Dart code. Run
   `dart run tool/export_json.dart` after every data change.
4. **Favorites:** add `getFavorites(userId)` / `toggleFavorite(userId, placeId)` to the repository (Frontend 2 needs it).
5. **Firebase (bonus):** follow `database_starter/README.md` → `FirebaseRepository` + `seedFromJson`.

---

## 👤 Backend 2 – Accounts & reports
**Branch:** `backend/auth-reports` · **Tests:** `test/backend/auth_report_test.dart`

**Your files**
- `lib/services/auth_service.dart` – `AppUser`, `AuthService` (the contract), `LocalAuthService`, validators
- `lib/services/report_service.dart` – `Report`, `ReportService` (the contract), `LocalReportService`
- `database_starter/lib/services/*` – Firebase versions

**Your tasks**
1. **Remember me:** keep the user logged in after the app restarts (package `shared_preferences` –
   it changes `pubspec.yaml`, tell the team first).
2. **Stronger validation:** password needs a letter and a number; trim and lowercase emails everywhere.
3. **Report status:** add `updateStatus(reportId, status)` (received → in review → closed) with tests.
4. **Firebase Auth:** finish `database_starter/lib/services/firebase_auth_service.dart` and connect it.
5. **Firebase reports (bonus):** write `FirebaseReportService` that saves to the `reports` collection.

---

## 🤝 The contract with the frontend
These names are **promises**. The frontend calls them; you can change *how* they work inside,
but **don't rename them or change what they return** without telling the frontend team.

| Service | File | Owner |
|---|---|---|
| `repo.getPlaces({city})`, `repo.getActivities()`, `repo.getTransport()` | `lib/data/repository.dart` | Backend 1 |
| `auth.currentUser`, `signIn`, `signUp`, `signInAsGuest`, `sendPasswordReset`, `signOut` | `lib/services/auth_service.dart` | Backend 2 |
| `reports.send(...)`, `reports.myReports(userId)` | `lib/services/report_service.dart` | Backend 2 |

To switch storage (memory → JSON → Firebase) change **one line** at the bottom of the file
(`repo = ...`, `auth = ...`, `reports = ...`). The screens don't change.

If the frontend needs something new, they open a GitHub **Issue** → you add it to the contract + a test.

---

## ✅ Setup (each member, once, from **your own** GitHub account)
1. Install **Git** (<https://git-scm.com/download/win>), **Flutter** (<https://docs.flutter.dev/get-started/install/windows>),
   **VS Code** + Flutter extension, and **Chrome**.
2. Send your GitHub username to the team leader → accept the invite (email or <https://github.com/notifications>).
3. Tell Git who you are – **same email as your GitHub account** so the commits count for you:
```bash
git config --global user.name "Your Name"
```
```bash
git config --global user.email "your-github-email@example.com"
```
4. Download the project and go to **your** branch:
```bash
git clone https://github.com/LEADER-NAME/rafiq_egypt.git
```
```bash
cd rafiq_egypt
```
```bash
git checkout backend/data
```
(Backend 2: `git checkout backend/auth-reports`)
```bash
flutter pub get
```
5. **First commit:** write your name in the table at the top of this file, then:
```bash
git add .
```
```bash
git commit -m "Backend: add my name"
```
```bash
git push
```
The first push opens a GitHub sign-in window → sign in with **your** account.

---

## 🔁 Every working day
```bash
git pull origin main
```
…code… then check before pushing:
```bash
flutter analyze
```
```bash
flutter test test/backend
```
```bash
git add .
```
```bash
git commit -m "Backend: what I did"
```
```bash
git push
```

## 🔀 Finished a task → Pull Request
1. On GitHub: **Compare & pull request** → base `main` ← your branch.
2. In the description write **what changed in the contract** (new method? new field?).
3. Wait for the green ✔, ask a teammate to review, then **Merge**. Keep your branch.

## 📏 Backend rules
- Only edit your own files; shared files (`pubspec.yaml`, `test/helpers.dart`, `README.md`) → tell the team first.
- Every model has `fromJson` / `toJson` (that is the database format) + a round-trip test.
- Every new method gets a unit test in your test file – no screens needed to test the backend.
- Never put passwords, API keys or Firebase secrets in the code or on GitHub.

## 🆘 Problems
| Problem | Fix |
|---|---|
| `git push` rejected | `git pull` then `git push` |
| Merge conflict | VS Code shows the file → choose *Current / Incoming / Both* → save → `git add .` → `git commit` → `git push` |
| Tests fail | read the red message in `flutter test`, fix, run again |
| Wrong branch | `git branch` shows where you are → `git checkout <your branch>` |
