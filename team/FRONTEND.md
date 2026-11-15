# 🎨 Frontend team (2 members)

The frontend is **everything the user sees and touches**: screens, layout, colors, navigation,
buttons, forms. The frontend **never stores data itself** – it asks the backend through
the services listed in [The contract](#-the-contract-with-the-backend).

| | Member | Branch | Owns |
|---|---|---|---|
| **Frontend 1** | _write your name_ | `frontend/home-login` | App shell, Home dashboard, Login screen |
| **Frontend 2** | _write your name_ | `frontend/explore-screens` | Explore, Place details, Things to do, Report screen, shared widgets |

---

## 👤 Frontend 1 – App shell, Home & Login
**Branch:** `frontend/home-login` · **Tests:** `test/frontend/home_test.dart`, `test/frontend/login_test.dart`

**Your files**
- `lib/main.dart` – app start, login gate, bottom tabs
- `lib/navigation.dart` – tab numbers and Explore filters
- `lib/theme.dart` – colors and style
- `lib/screens/home_screen.dart` – Home dashboard
- `lib/screens/login_screen.dart` – Log in / Sign up page

**Your tasks**
1. **Use the backend properly:** `home_screen.dart` reads `allPlaces` / `allActivities` directly.
   Change it to load them with `repo.getPlaces()` / `repo.getActivities()` (like `explore_screen.dart` does),
   so Home keeps working when the backend moves to Firebase.
2. **Profile page:** the avatar on Home opens a full page (name, email, Log out) instead of the bottom sheet.
3. **Dark mode:** add a dark theme in `theme.dart` + a switch on the profile page.
4. **Login polish:** show/hide the demo account hint, loading state on every button, nicer error messages.
5. **Bonus:** Arabic language (right-to-left).

---

## 👤 Frontend 2 – Explore, details & other screens
**Branch:** `frontend/explore-screens` · **Tests:** `test/frontend/explore_test.dart`

**Your files**
- `lib/screens/explore_screen.dart` – search, city & category filters, places list
- `lib/screens/place_details_screen.dart` – the page of one place
- `lib/screens/activities_screen.dart` – Things to do + Luxor ⇄ Aswan transport
- `lib/screens/report_screen.dart` – SOS button and incident report form
- `lib/widgets/common.dart` – shared pieces (place card, photo, labels)
- `lib/utils/links.dart` – open maps / booking links, call 126

**Your tasks**
1. **Favorites ❤️:** heart button on each place + a *Favorites* filter in Explore
   (ask Backend 1 to add `getFavorites` / `toggleFavorite` to the repository – that is the contract).
2. **Sort:** sort places by name or by ticket price.
3. **My reports:** on the Report screen, show the list from `reports.myReports(userId)`.
4. **Share button** on the details page (name + map link).
5. **Bonus:** photo gallery (swipe several photos) on the details page.

---

## 🤝 The contract with the backend
The frontend only uses these. If you need something new, **ask the backend team to add it**
(open a GitHub Issue) – don't write data code inside a screen.

| Use this | From file | Gives you |
|---|---|---|
| `repo.getPlaces(city: ...)` | `lib/data/repository.dart` | list of `Place` |
| `repo.getActivities()` / `repo.getTransport()` | `lib/data/repository.dart` | activities, transport options |
| `auth.signIn / signUp / signInAsGuest / signOut` | `lib/services/auth_service.dart` | the logged-in `AppUser` |
| `auth.currentUser` | `lib/services/auth_service.dart` | who is logged in (listen to it) |
| `reports.send(...)` / `reports.myReports(userId)` | `lib/services/report_service.dart` | saved `Report` with case number |

All of them return a `Future` → use `await` or `.then(...)` and show a loading state.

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
git checkout frontend/home-login
```
(Frontend 2: `git checkout frontend/explore-screens`)
```bash
flutter pub get
```
```bash
flutter run -d chrome
```
5. **First commit:** write your name in the table at the top of this file, then:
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
git pull origin main
```
…code… then check before pushing:
```bash
flutter analyze
```
```bash
flutter test test/frontend
```
```bash
git add .
```
```bash
git commit -m "Frontend: what I did"
```
```bash
git push
```

## 🔀 Finished a task → Pull Request
1. On GitHub: **Compare & pull request** → base `main` ← your branch.
2. Fill the checklist and **add a screenshot** (frontend PRs always show the screen).
3. Wait for the green ✔, ask a teammate to review, then **Merge**. Keep your branch.

## 📏 Frontend rules
- Only edit your own files; shared files (`pubspec.yaml`, `test/helpers.dart`, `README.md`) → tell the team first.
- No data, prices or links written inside screens – they come from the backend.
- Every screen must work at phone size (390 px wide) with no yellow/black overflow stripes.
- Add a widget test in your test file for every new feature.

## 🆘 Problems
| Problem | Fix |
|---|---|
| `git push` rejected | `git pull` then `git push` |
| Merge conflict | VS Code shows the file → choose *Current / Incoming / Both* → save → `git add .` → `git commit` → `git push` |
| Tests fail | read the red message in `flutter test`, fix, run again |
| Wrong branch | `git branch` shows where you are → `git checkout <your branch>` |
