[Team Scrum records](README.md) / Phase 1

# Phase 1 | Account access and destination discovery

**2 November 2026 · Kickoff** — The initial project discussion identified the main tourist journey. A visitor should be able to access the app, browse places and open a destination.

## Meeting 1

**15 November 2026 · Technology and responsibilities**

The team compared development options and chose Flutter and Dart. Learning a new framework was part of the project goal. Each member would practise it through a small part of the first user journey.

| Member | Work and progress | Challenge | Approach |
|---|---|---|---|
| **Shahd** | Discussed the framework options and took responsibility for account screens. | Learning Dart and Flutter while building the first interface. | Agreed to learn through implementation, beginning with the login and registration forms. |
| **Marwa** | Mapped the route from Home to Explore and place details. | A category selection had to lead to the right results without creating a separate screen for every category. | Planned one Explore screen that could receive a filter from Home. |
| **Adel** | Reviewed requirements and defined the scope of the data layer. | Both frontend contributors needed consistent information about each place. | Organized tourist data into models and a repository that the screens could share. |
| **Abdullah** | Took responsibility for account access and the report service. | The interface needed to distinguish a signed-out visitor from a registered user and handle invalid credentials. | Kept account state and credential checks in the authentication service so the screens could use a common sign-in flow. |

**Next checkpoint** — Shahd and Abdullah would check account access together. Marwa and Adel would follow a destination from the list to its details page.

## Meeting 2

**30 November 2026 · Phase 1 integration review**

The review followed a single path through the app, from login to destination details. This made it easier to identify missing files and mismatches between the screens and the data layer.

| Member | Progress since planning | Challenge | How it was handled |
|---|---|---|---|
| **Shahd** | Reviewed the existing Phase 1 code, ran the project and fixed minor errors. | Some required files had not yet been uploaded by teammates. | Followed up with the file owners, reviewed the available code and corrected the errors she found as files became available. |
| **Marwa** | Connected Home and Explore with the place details screen. | Flutter-generated desktop files blocked a Git branch switch during integration. | Used `git stash` to preserve local edits before switching branches and kept generated changes separate from feature work. |
| **Adel** | Prepared the initial tourist data, models and repository and checked frontend integration. | Different implementations could make a place appear differently in a list and on its details page. | Reviewed how the frontend retrieved destination records and checked the shared data during integration. |
| **Abdullah** | Provided the account and report logic used by the first release. | Invalid passwords, duplicate registrations and blank reports needed predictable handling. | Centralized account checks and rejected empty report descriptions before saving. Valid reports received a case number. |

### Review outcome · 1 December

The project record lists 17 closed issues for Phase 1. The next planning discussion focused on extending the existing screens and services without breaking the original tourist journey.

| Member | Evidence to review | Next responsibility |
|---|---|---|
| Shahd | [Login](https://github.com/Marwaelakhal/Travel-guide/blob/5095328746b555e779ff43679e6125cd8187c3af/lib/Screens/login_screen.dart) · [Password recovery](https://github.com/Marwaelakhal/Travel-guide/blob/5095328746b555e779ff43679e6125cd8187c3af/lib/Screens/forgot_password_screen.dart) | Extend account access and build partner tools. |
| Marwa | [Home PR #23](https://github.com/Marwaelakhal/Travel-guide/pull/23) · [Explore](https://github.com/Marwaelakhal/Travel-guide/blob/5095328746b555e779ff43679e6125cd8187c3af/lib/Screens/explore_screen.dart) | Add tourist actions and admin screens. |
| Adel | [Repository](https://github.com/Marwaelakhal/Travel-guide/blob/5095328746b555e779ff43679e6125cd8187c3af/lib/data/repository.dart) · [Models](https://github.com/Marwaelakhal/Travel-guide/blob/5095328746b555e779ff43679e6125cd8187c3af/lib/models/models.dart) | Model businesses, prices and reservations. |
| Abdullah | [Authentication](https://github.com/Marwaelakhal/Travel-guide/blob/5095328746b555e779ff43679e6125cd8187c3af/lib/services/auth_service.dart) · [Reports](https://github.com/Marwaelakhal/Travel-guide/blob/5095328746b555e779ff43679e6125cd8187c3af/lib/services/report_service.dart) | Connect the services to Firebase and support payments and notices. |

Code links open the integrated project revision. The original Phase 1 versions may differ.

[Continue to Meeting 3](phase-2-meetings.md#meeting-3)
