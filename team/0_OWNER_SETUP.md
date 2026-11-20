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
git push -u origin main frontend/home-login frontend/explore-screens backend/data backend/auth-reports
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

## 5. Send each teammate their own file
| Teammate | Role | Branch | Guide |
|---|---|---|---|
| Member 1 | Frontend 1 – Home & Login | `frontend/home-login` | [`team/FRONTEND_1.md`](FRONTEND_1.md) |
| Member 2 | Frontend 2 – Explore & screens | `frontend/explore-screens` | [`team/FRONTEND_2.md`](FRONTEND_2.md) |
| Member 3 | Backend 1 – Data & JSON | `backend/data` | [`team/BACKEND_1.md`](BACKEND_1.md) |
| Member 4 | Backend 2 – Accounts, reports & all Firebase | `backend/auth-reports` | [`team/BACKEND_2.md`](BACKEND_2.md) |

(If you are one of the 4 members too, also follow your own file.)

**Tip:** in GitHub, open **Issues** for each task in the guides and assign them –
when the frontend needs something from the backend, they open an Issue too.
This shows the teacher how the team planned and communicated.

## 6. Every time someone opens a Pull Request
1. Open it on GitHub → **Files changed** → read the code.
2. Wait for the green ✔ (tests passed).
3. **Review changes → Approve**, then **Merge pull request**.
4. Tell the team in the group chat: "main updated – run `git pull origin main`".

### Suggested merge order (fewer conflicts)
**Backend first, then frontend:** `backend/data` → `backend/auth-reports` →
`frontend/explore-screens` → `frontend/home-login`.
The screens use the backend, so the backend changes should be in `main` first.
