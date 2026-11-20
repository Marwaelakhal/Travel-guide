# Rafiq 🐪 – Your friendly guide to Egypt

A tourism application that helps travellers explore Egypt by discovering famous attractions, local activities, prices, locations, and detailed destination information.

A Flutter app for tourists in Egypt: places in Cairo, Giza, Alexandria, Luxor and Aswan
with photos, ticket prices, maps and booking links, things to do, Luxor ⇄ Aswan transport,
login / sign up, and an SOS report screen (Tourist Police 126).

Software Engineering course project – team of 4.

---

## ▶️ Run the app

```bash
flutter pub get
flutter run -d chrome
```

Run all tests and the code checker (do this before every Pull Request):

```bash
flutter analyze
flutter test
```

---

## 👥 Team – 2 frontend + 2 backend

| Role | Member | Branch | Owns | Tests |
|---|---|---|---|---|
| 🎨 **Frontend 1** | _Member 1_ | `frontend/home-login` | App shell, Home dashboard, Login screen | `test/frontend/home_test.dart`, `login_test.dart` |
| 🎨 **Frontend 2** | _Member 2_ | `frontend/explore-screens` | Explore, Place details, Things to do, Report screen, shared widgets | `test/frontend/explore_test.dart` |
| 🗄️ **Backend 1** | _Member 3_ | `backend/data` | Models, places & activities data, repository, database (JSON → Firebase) | `test/backend/data_test.dart` |
| 🗄️ **Backend 2** | _Member 4_ | `backend/auth-reports` | Login accounts, incident reports, all Firebase (setup, login, hosting) | `test/backend/auth_report_test.dart` |

**How the two sides talk:** the screens (frontend) only call three backend services –
`repo` (places, activities, transport), `auth` (accounts) and `reports` (SOS reports).
The backend can change how data is stored without touching any screen.

```
 FRONTEND  lib/screens/*  lib/widgets/*  main.dart  theme.dart
     │  calls
     ▼
 CONTRACT  repo.getPlaces()   auth.signIn()   reports.send()
     │  implemented by
     ▼
 BACKEND   lib/models/*  lib/data/*  lib/services/*  database_starter/*
```

Each member only edits the files of their role, so the 4 branches never touch the same
file. Shared files (`pubspec.yaml`, `test/helpers.dart`, `README.md`) → tell the team first.

### 📄 Team guides (step by step, from your own GitHub account)
- 👑 Team leader (repo owner): [team/0_OWNER_SETUP.md](team/0_OWNER_SETUP.md)
- 🎨 Frontend 1 – Home & Login: [team/FRONTEND_1.md](team/FRONTEND_1.md)
- 🎨 Frontend 2 – Explore & screens: [team/FRONTEND_2.md](team/FRONTEND_2.md)
- 🗄️ Backend 1 – Data & JSON: [team/BACKEND_1.md](team/BACKEND_1.md)
- 🗄️ Backend 2 – Accounts, reports & all Firebase: [team/BACKEND_2.md](team/BACKEND_2.md)

---

## 🌿 Git workflow (every member)

**1. First time only** – download the project:

```bash
git clone <REPO-URL>
cd rafiq_egypt
flutter pub get
```

**2. Go to your branch** (it already exists on GitHub):

```bash
git checkout frontend/home-login
```

(use your own branch name from the table)

**3. Work → save → upload** (repeat as often as you like):

```bash
git add .
git commit -m "Frontend: add profile page"
git push
```

**4. Get the latest `main` into your branch** (do this often, and always before a Pull Request):

```bash
git pull origin main
```

**5. Merge into `main`:** on GitHub open a **Pull Request** from your branch to `main`.
GitHub runs `flutter analyze` and `flutter test` automatically.
Another member reviews it, then click **Merge**.

### Rules
- ❌ Never push directly to `main` – always a Pull Request.
- ✅ Tests must pass (green ✔ on the Pull Request) before merging.
- ✅ At least 1 teammate reviews every Pull Request.
- ✅ Small commits with clear messages: `Frontend: ...` or `Backend: ...`.
- ✅ If you must change a file of another part, tell its owner first.

---

## 📁 Project structure

```
lib/
  main.dart                 app start, login gate, bottom tabs        (Frontend 1)
  navigation.dart           tab numbers + Explore filters             (Frontend 1)
  theme.dart                colors & style                            (Frontend 1)
  models/models.dart        Place, Activity, Tickets, Transport, City (Backend 1)
  data/egypt_data.dart      all places, activities, photos            (Backend 1)
  data/repository.dart      where screens get data from               (Backend 1)
  services/auth_service.dart login / sign up / guest / log out        (Backend 2)
  services/report_service.dart  SOS incident reports                 (Backend 2)
  screens/                  one file per screen   (Frontend 1 & 2)
  widgets/common.dart       shared cards, photo, labels               (Frontend 2)
  utils/links.dart          open maps / booking / call 126            (Frontend 2)
test/frontend, test/backend  tests for each side
database_starter/           JSON data + Firebase code for later       (Backend 1)
```

Photos: Wikimedia Commons (free licenses); the author and license of each photo
are shown in the app.
