# 🔐 Part 4 – Login, Things to do & SOS

**Your name:** _write your name here_ (this is your first commit 🙂)
**Your branch:** `feature/auth-sos`
**Your test file:** `test/auth_test.dart`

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
git checkout feature/auth-sos
```
```bash
flutter pub get
```
```bash
flutter run -d chrome
```
Open the folder in VS Code: `code .`

## ✅ Step 5 – First commit (warm-up)
1. In **this file** (`team/4_AUTH_SOS.md`), write your name on the "Your name" line at the top.
2. Save, then:
```bash
git add .
```
```bash
git commit -m "Part 4: add my name"
```
```bash
git push
```
The first push opens a GitHub sign-in window → sign in with **your** account.

---

## 📂 Your files (only edit these)
- `lib/services/auth_service.dart` – log in, sign up, guest, log out
- `lib/screens/login_screen.dart` – the login / sign-up page
- `lib/screens/activities_screen.dart` – Things to do + Luxor ⇄ Aswan transport
- `lib/screens/report_screen.dart` – SOS button and incident report
- `test/auth_test.dart` – your tests

Everyone can **read** all files. If you really need to change a file of another part,
ask its owner first. Shared files (`pubspec.yaml`, `test/helpers.dart`, `README.md`) – tell the team first.

## 🎯 Your tasks
1. **My reports:** after sending a report, keep it in a *My reports* list on the Report screen.
2. **Report form:** require a description, let the user choose the city, show a confirmation dialog.
3. **Remember me:** stay logged in after refreshing the app (package `shared_preferences` – tell the team, it changes `pubspec.yaml`).
4. **Firebase login (bonus):** follow `database_starter/README.md` step 3.

When you finish a task, add a test for it in `test/auth_test.dart`.

---

## 🔁 Every working day
```bash
git checkout feature/auth-sos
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
git commit -m "Part 4: what I did"
```
```bash
git push
```

## 🔀 When a task is finished → Pull Request
1. Go to the repository on GitHub → you will see **"feature/auth-sos had recent pushes" → Compare & pull request**.
2. Base: `main` ← Compare: `feature/auth-sos`.
3. Fill the checklist, add a screenshot if the screen changed.
4. Wait for the green ✔ (tests). Ask a teammate to **review**.
5. After approval → **Merge pull request**. Keep the branch (don't delete it) – you will continue on it.

## 🆘 If something goes wrong
| Problem | Fix |
|---|---|
| `git push` rejected | run `git pull` then `git push` again |
| **Merge conflict** after `git pull origin main` | VS Code shows the file in red → choose *Accept Current / Incoming / Both* → save → `git add .` → `git commit` → `git push` |
| Tests fail | read the red message in `flutter test`, fix, run again |
| Wrong branch | `git branch` shows where you are; `git checkout feature/auth-sos` |
| Lost / confused | don't force anything – ask the team before running commands you don't know |