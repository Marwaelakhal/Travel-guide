# 🗄️ Part 3 – Data & database

**Your name:** _write your name here_ (this is your first commit 🙂)
**Your branch:** `feature/data`
**Your test file:** `test/data_test.dart`

You work from **your own GitHub account**. Every commit you push shows your name on GitHub,
so the teacher can see your work.

---

## ✅ Step 1 – Install (once)
1. **Git:** <https://git-scm.com/download/win> → install with the default options.
2. **Flutter:** <https://docs.flutter.dev/get-started/install/windows> → then in a terminal run `flutter doctor`.
3. **VS Code:** <https://code.visualstudio.com> → install the **Flutter** extension.
4. **Chrome** (to run the app).

## ✅ Step 2 – Join the repository (once)
1. Make a GitHub account if you don't have one: <https://github.com/signup>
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
git checkout feature/data
```
```bash
flutter pub get
```
```bash
flutter run -d chrome
```
Open the folder in VS Code: `code .`

## ✅ Step 5 – First commit (warm-up)
1. In **this file** (`team/3_DATA.md`), write your name on the "Your name" line at the top.
2. Save, then:
```bash
git add .
```
```bash
git commit -m "Part 3: add my name"
```
```bash
git push
```
The first push opens a GitHub sign-in window → sign in with **your** account.

---

## 📂 Your files (only edit these)
- `lib/models/models.dart` – Place, Activity, Tickets, Transport, City
- `lib/data/egypt_data.dart` – **all the information** (places, prices, photos, activities)
- `lib/data/repository.dart` – where the screens get the data from
- `tool/export_json.dart` – makes `database_starter/egypt_data.json`
- `database_starter/` – JSON + Firebase code for later
- `test/data_test.dart` – your tests

Everyone can **read** all files. If you really need to change a file of another part,
ask its owner first. Shared files (`pubspec.yaml`, `test/helpers.dart`, `README.md`) – tell the team first.

## 🎯 Your tasks
1. **Prices:** add the ticket prices for Cairo and Alexandria places (check <https://egymonuments.com>).
2. **More places:** add at least 5 new places (with map link, photo and photo credit from Wikimedia Commons).
3. **JSON:** after every data change run `dart run tool/export_json.dart` and commit the new JSON.
4. **Database (bonus):** follow `database_starter/README.md` to load the data from Firebase instead of the Dart file.

When you finish a task, add a test for it in `test/data_test.dart`.

---

## 🔁 Every working day
```bash
git checkout feature/data
```
```bash
git pull origin main
```
…write code… then check:
```bash
flutter analyze
```
```bash
flutter test
```
and upload:
```bash
git add .
```
```bash
git commit -m "Part 3: what I did"
```
```bash
git push
```

## 🔀 When a task is finished → Pull Request
1. Go to the repository on GitHub → you will see **"feature/data had recent pushes" → Compare & pull request**.
2. Base: `main` ← Compare: `feature/data`.
3. Fill the checklist, add a screenshot if the screen changed.
4. Wait for the green ✔ (tests). Ask a teammate to **review**.
5. After approval → **Merge pull request**. Keep the branch (don't delete it) – you will continue on it.

## 🆘 If something goes wrong
| Problem | Fix |
|---|---|
| `git push` rejected | run `git pull` then `git push` again |
| **Merge conflict** after `git pull origin main` | VS Code shows the file in red → choose *Accept Current / Incoming / Both* → save → `git add .` → `git commit` → `git push` |
| Tests fail | read the red message in `flutter test`, fix, run again |
| Wrong branch | `git branch` shows where you are; `git checkout feature/data` |
| Lost / confused | don't force anything – ask the team before running commands you don't know |