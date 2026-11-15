# 👑 Owner setup (team leader – do this once)

You own the GitHub repository. Your teammates work from **their own GitHub accounts**.

## 1. Create the repository
1. Go to <https://github.com/new>
2. Name: `rafiq_egypt` → Private or Public (as your course requires)
3. **Do not** add a README, .gitignore or license (the project already has them).
4. Click **Create repository** and copy the link (`https://github.com/YOUR-NAME/rafiq_egypt.git`).

## 2. Upload the project (from your PC, in the project folder)
```bash
git remote add origin https://github.com/YOUR-NAME/rafiq_egypt.git
```
```bash
git push -u origin main feature/home feature/explore feature/data feature/auth-sos
```
A GitHub sign-in window opens the first time → sign in with your account.

## 3. Invite your 3 teammates
Repository → **Settings → Collaborators → Add people** → type each teammate's GitHub username.
They must open the email (or <https://github.com/notifications>) and click **Accept**.

## 4. Protect `main` (so nobody pushes to it directly)
**Settings → Branches → Add branch ruleset** (or *Add rule*):
- Branch name: `main`
- ✅ Require a pull request before merging → required approvals: **1**
- ✅ Require status checks to pass → choose **Flutter checks / test**

## 5. Send each teammate their file
| Teammate | Their guide |
|---|---|
| Member 1 | [`team/1_HOME.md`](1_HOME.md) |
| Member 2 | [`team/2_EXPLORE.md`](2_EXPLORE.md) |
| Member 3 | [`team/3_DATA.md`](3_DATA.md) |
| Member 4 | [`team/4_AUTH_SOS.md`](4_AUTH_SOS.md) |

(If you are one of the 4 members too, also follow your own part's file.)

## 6. Every time someone opens a Pull Request
1. Open it on GitHub → **Files changed** → read the code.
2. Wait for the green ✔ (tests passed).
3. **Review changes → Approve**, then **Merge pull request**.
4. Tell the team in the group chat: "main updated – run `git pull origin main`".

### Suggested merge order (fewer conflicts)
**Part 3 (data) → Part 4 (auth & SOS) → Part 2 (explore) → Part 1 (home)**
Data first because the other parts read it.
