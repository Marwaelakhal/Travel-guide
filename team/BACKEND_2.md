# 🗄️ Backend 2 – Accounts, reports & Firebase

- **Project:** Rafiq – tourist guide app for Egypt (Flutter / Dart)
- **Role holder:** team leader
- **Your name:** _write your name here_ ← your first commit 🙂
- **Your branch:** `backend/auth-reports`
- **Your tests:** `test/backend/auth_report_test.dart`
- **Your teammate on the same side:** Backend 1 (Data & database)

You are on the **backend** side: the **data and logic behind the screens** – models, where data is stored (local → JSON → Firebase), accounts and reports. You never build screens; you give the frontend clean services (the contract below).

You work from **your own GitHub account** – every commit you push shows your name,
so the teacher can see your work.

---

## 📂 Your files (only edit these)
- `lib/services/auth_service.dart` – `AppUser`, `AuthService` (the contract), `LocalAuthService`, validators
- `lib/services/report_service.dart` – `Report`, `ReportService` (the contract), `LocalReportService`
- `database_starter/lib/services/*` – Firebase login code
- `database_starter/lib/data/firebase_repository.dart` – Firestore version of the data (optional)
- Firebase setup files you create: `lib/firebase_options.dart`, `firebase.json`, `.github/workflows/` deploy
- `test/backend/auth_report_test.dart` – your tests

**All Firebase work is yours:** project setup, login, Firestore, security rules and hosting.
Backend 1 has no Firebase – they keep the places in JSON.

You can **read** every file in the project. If you must change a file that belongs to
someone else, ask them first. Shared files (`pubspec.yaml`, `test/helpers.dart`, `README.md`)
→ tell the whole team first.

## 🎯 Your tasks (in this order)

**Feature 1 – Phase 1: safer accounts and reports** (branch `feature/<issue#>-password-report-status`)
1. **Stronger validation:** password needs at least one letter and one number; trim and lowercase emails everywhere (+ tests).
2. **Report status:** add `updateStatus(reportId, status)` (received → in_review → closed) + tests.

**Feature 2 – Phase 2: Firebase** (branch `feature/<issue#>-firebase`)
3. **Connect Firebase:** create the project in the Firebase console, run `flutterfire configure`, add `firebase_core` + `firebase_auth` to `pubspec.yaml` (tell the team), start Firebase in `main.dart`.
4. **Firebase login:** turn on Email/Password + Anonymous, finish `database_starter/lib/services/firebase_auth_service.dart`, switch the one line `auth = FirebaseAuthService()`. **Remember me comes free** – Firebase keeps users logged in after a restart (no `shared_preferences` needed).
5. **Security rules:** users can only read/write their own data.

**Bonus (leader extras, own branches)**
6. **Firebase reports:** `FirebaseReportService` saving to the `reports` collection.
7. **Deploy:** a GitHub Actions workflow that tests, builds the web app and deploys it to Firebase Hosting on every merge to `main` (the deploy token goes in GitHub → Settings → Secrets, never in code).

For every task: add a test in your test file, then open a Pull Request (see below).

## 🤝 The contract (how frontend and backend talk)
The screens only use these three backend services:

| Service | What it does | File | Owner |
|---|---|---|---|
| `repo.getPlaces()`, `repo.getActivities()`, `repo.getTransport()` | places, activities, transport | `lib/data/repository.dart` | Backend 1 |
| `auth.signIn / signUp / signInAsGuest / signOut`, `auth.currentUser` | accounts, who is logged in | `lib/services/auth_service.dart` | Backend 2 |
| `reports.send(...)`, `reports.myReports(userId)` | SOS incident reports | `lib/services/report_service.dart` | Backend 2 |

These names are **promises** to the frontend: you can change *how* they work inside, but **don't rename them or change what they return** without telling the frontend team. To switch storage (memory → JSON → Firebase) change one line at the bottom of the file (`repo = ...`, `auth = ...`, `reports = ...`).

---

## ✅ Step 1 – Install (once)
1. **Git:** <https://git-scm.com/download/win> (default options)
2. **Flutter:** <https://docs.flutter.dev/get-started/install/windows> → then run `flutter doctor`
3. **VS Code:** <https://code.visualstudio.com> + the **Flutter** extension
4. **Chrome** (to run the app)

## ✅ Step 2 – Join the GitHub repository (once)
1. Create a GitHub account if you don't have one: <https://github.com/signup>
2. Send your **GitHub username** to the team leader.
3. Open the invite email (or <https://github.com/notifications>) → **Accept invitation**.

## ✅ Step 3 – Tell Git who you are (once)
Use the **same email as your GitHub account**, so the commits count for you:
```bash
git config --global user.name "Your Name"
```
```bash
git config --global user.email "your-github-email@example.com"
```

## ✅ Step 4 – Download the project and go to your branch (once)
```bash
git clone https://github.com/LEADER-NAME/rafiq_egypt.git
```
```bash
cd rafiq_egypt
```
```bash
git checkout backend/auth-reports
```
```bash
flutter pub get
```
```bash
flutter run -d chrome
```
Open the project in VS Code: `code .`

## ✅ Step 5 – Your first commit
1. Open **this file** in the project: `team/BACKEND_2.md` and write your name on the "Your name" line.
2. Save, then:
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
git checkout backend/auth-reports
```
```bash
git pull origin main
```
…write your code… then check:
```bash
flutter analyze
```
```bash
flutter test test/backend
```
and upload:
```bash
git add .
```
```bash
git commit -m "Backend: what I did"
```
```bash
git push
```

## 🔀 Task finished → Pull Request
1. On GitHub you'll see **"backend/auth-reports had recent pushes" → Compare & pull request**.
2. Base: `main` ← Compare: `backend/auth-reports`.
3. Fill the checklist. In the description write **what changed in the contract** (new method? new field?).
4. Wait for the green ✔ (automatic tests), ask a teammate to **review**.
5. After approval → **Merge pull request**. Keep your branch – you continue on it.

## 📏 Rules
- ✅ Every model has `fromJson` / `toJson` (the database format) + a round-trip test.
- ✅ Every new method gets a unit test – the backend is tested without screens.
- ❌ Never put passwords, API keys or Firebase secrets in the code or on GitHub.
- ❌ Never push directly to `main`.
- ✅ Small commits with clear messages: `Backend: what I did`.

## 🆘 If something goes wrong
| Problem | Fix |
|---|---|
| `git push` rejected | `git pull` then `git push` again |
| Merge conflict after `git pull origin main` | VS Code shows the file in red → choose *Accept Current / Incoming / Both* → save → `git add .` → `git commit` → `git push` |
| Tests fail | read the red message in `flutter test`, fix, run again |
| Wrong branch | `git branch` shows where you are → `git checkout backend/auth-reports` |
| Confused | don't run commands you don't know – ask the team first |