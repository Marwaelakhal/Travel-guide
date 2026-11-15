# Rafiq 🐪 – Your friendly guide to Egypt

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

## 👥 Team – 4 parts

Each member owns **their own files**. You can read everything, but only edit the files of
your part. This way 4 branches never touch the same file and merging is easy.

| Part | Member | Branch | Files you own | Your tests |
|---|---|---|---|---|
| **1. Home & app shell** | _Member 1_ | `feature/home` | `lib/main.dart`, `lib/navigation.dart`, `lib/theme.dart`, `lib/screens/home_screen.dart` | `test/home_test.dart` |
| **2. Explore & place details** | _Member 2_ | `feature/explore` | `lib/screens/explore_screen.dart`, `lib/screens/place_details_screen.dart`, `lib/widgets/common.dart`, `lib/utils/links.dart` | `test/explore_test.dart` |
| **3. Data & database** | _Member 3_ | `feature/data` | `lib/models/models.dart`, `lib/data/egypt_data.dart`, `lib/data/repository.dart`, `tool/export_json.dart`, `database_starter/**` | `test/data_test.dart` |
| **4. Login, Things to do & SOS** | _Member 4_ | `feature/auth-sos` | `lib/services/auth_service.dart`, `lib/screens/login_screen.dart`, `lib/screens/activities_screen.dart`, `lib/screens/report_screen.dart` | `test/auth_test.dart` |

Shared (change only after telling the team): `pubspec.yaml`, `test/helpers.dart`, `README.md`.

### 📄 Personal guide for each member (step by step, from your own GitHub account)
- 👑 Team leader (repo owner): [team/0_OWNER_SETUP.md](team/0_OWNER_SETUP.md)
- 🏠 Member 1: [team/1_HOME.md](team/1_HOME.md)
- 🗺️ Member 2: [team/2_EXPLORE.md](team/2_EXPLORE.md)
- 🗄️ Member 3: [team/3_DATA.md](team/3_DATA.md)
- 🔐 Member 4: [team/4_AUTH_SOS.md](team/4_AUTH_SOS.md)

### Ideas for each part (next tasks)
- **Part 1:** profile page, dark mode, Arabic language (RTL), app icon & splash screen.
- **Part 2:** favorites ❤️, sort by price, map view, photo gallery per place.
- **Part 3:** connect Firebase (see `database_starter/README.md`), add Cairo & Alexandria prices, more places.
- **Part 4:** Firebase login, save SOS reports to the database, bookings tab.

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
git checkout feature/home
```

(use your own branch name from the table)

**3. Work → save → upload** (repeat as often as you like):

```bash
git add .
git commit -m "Home: add profile page"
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
- ✅ Small commits with clear messages: `Part: what you did`.
- ✅ If you must change a file of another part, tell its owner first.

---

## 📁 Project structure

```
lib/
  main.dart                 app start, login gate, bottom tabs        (Part 1)
  navigation.dart           tab numbers + Explore filters             (Part 1)
  theme.dart                colors & style                            (Part 1)
  models/models.dart        Place, Activity, Tickets, Transport, City (Part 3)
  data/egypt_data.dart      all places, activities, photos            (Part 3)
  data/repository.dart      where screens get data from               (Part 3)
  services/auth_service.dart login / sign up / guest / log out        (Part 4)
  screens/                  one file per screen
  widgets/common.dart       shared cards, photo, labels               (Part 2)
  utils/links.dart          open maps / booking / call 126            (Part 2)
test/                       one test file per part
database_starter/           JSON data + Firebase code for later       (Part 3)
```

Photos: Wikimedia Commons (free licenses); the author and license of each photo
are shown in the app.
