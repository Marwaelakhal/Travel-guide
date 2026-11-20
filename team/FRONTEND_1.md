# 🎨 Frontend 1 – App shell, Home & Login

- **Project:** Rafiq – tourist guide app for Egypt (Flutter / Dart)
- **Your name:** _write your name here_ ← your first commit 🙂
- **Your branch:** `frontend/home-login`
- **Your tests:** `test/frontend/home_test.dart`, `test/frontend/login_test.dart`
- **Your teammate on the same side:** Frontend 2 (Explore & screens)

You are on the **frontend** side: everything the user **sees and touches** – screens, layout, colors, buttons, forms, navigation. You never store data yourself; you ask the backend through the contract below.

You work from **your own GitHub account** – every commit you push shows your name,
so the teacher can see your work.

---

## 📂 Your files (only edit these)
- `lib/main.dart` – app start, login gate, bottom tabs
- `lib/navigation.dart` – tab numbers and Explore filters
- `lib/theme.dart` – colors and style
- `lib/screens/home_screen.dart` – the Home dashboard
- `lib/screens/login_screen.dart` – Log in / Sign up page
- `test/frontend/home_test.dart`, `test/frontend/login_test.dart` – your tests

You can **read** every file in the project. If you must change a file that belongs to
someone else, ask them first. Shared files (`pubspec.yaml`, `test/helpers.dart`, `README.md`)
→ tell the whole team first.

## 🎯 Your tasks (in this order)
1. **Use the backend properly (do this first):** `home_screen.dart` reads `allPlaces` / `allActivities` directly. Load them with `repo.getPlaces()` / `repo.getActivities()` instead (like `explore_screen.dart` does), so Home keeps working when the backend moves to JSON or Firebase.
2. **Profile page:** the avatar on Home opens a full page (name, email, Log out) instead of the bottom sheet.
3. **Dark mode:** add a dark theme in `theme.dart` + a switch on the profile page.
4. **Login polish:** loading state on every button, clearer error messages, show the demo account hint.
5. **Bonus:** Arabic language (right-to-left).

For every task: add a test in your test file, then open a Pull Request (see below).

## 🤝 The contract (how frontend and backend talk)
The screens only use these three backend services:

| Service | What it does | File | Owner |
|---|---|---|---|
| `repo.getPlaces()`, `repo.getActivities()`, `repo.getTransport()` | places, activities, transport | `lib/data/repository.dart` | Backend 1 |
| `auth.signIn / signUp / signInAsGuest / signOut`, `auth.currentUser` | accounts, who is logged in | `lib/services/auth_service.dart` | Backend 2 |
| `reports.send(...)`, `reports.myReports(userId)` | SOS incident reports | `lib/services/report_service.dart` | Backend 2 |

If you need something new from the backend (e.g. favorites), **open a GitHub Issue** for the backend team – don't write data code inside a screen. All services return a `Future` → use `await` and show a loading state.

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
git checkout frontend/home-login
```
```bash
flutter pub get
```
```bash
flutter run -d chrome
```
Open the project in VS Code: `code .`

## ✅ Step 5 – Your first commit
1. Open **this file** in the project: `team/FRONTEND_1.md` and write your name on the "Your name" line.
2. Save, then:
```bash
git add .
```
```bash
git commit -m "Frontend: add my name"
```
```bash
git push
```
The first push opens a GitHub sign-in window → sign in with **your** account.

---

## 🔁 Every working day
```bash
git checkout frontend/home-login
```
```bash
git pull origin main
```
…write your code… then check:
```bash
flutter analyze
```
```bash
flutter test test/frontend
```
and upload:
```bash
git add .
```
```bash
git commit -m "Frontend: what I did"
```
```bash
git push
```

## 🔀 Task finished → Pull Request
1. On GitHub you'll see **"frontend/home-login had recent pushes" → Compare & pull request**.
2. Base: `main` ← Compare: `frontend/home-login`.
3. Fill the checklist. **Add a screenshot** of the screen you changed.
4. Wait for the green ✔ (automatic tests), ask a teammate to **review**.
5. After approval → **Merge pull request**. Keep your branch – you continue on it.

## 📏 Rules
- ✅ Every screen works at phone size (390 px wide) with no yellow/black overflow stripes.
- ✅ No data, prices or links written inside screens – they come from the backend.
- ✅ Add a widget test for every new feature.
- ❌ Never push directly to `main`.
- ✅ Small commits with clear messages: `Frontend: what I did`.

## 🆘 If something goes wrong
| Problem | Fix |
|---|---|
| `git push` rejected | `git pull` then `git push` again |
| Merge conflict after `git pull origin main` | VS Code shows the file in red → choose *Accept Current / Incoming / Both* → save → `git add .` → `git commit` → `git push` |
| Tests fail | read the red message in `flutter test`, fix, run again |
| Wrong branch | `git branch` shows where you are → `git checkout frontend/home-login` |
| Confused | don't run commands you don't know – ask the team first |