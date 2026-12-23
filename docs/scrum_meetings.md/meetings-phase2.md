[Team Scrum records](README.md) / Phase 2

# Phase 2 | From browsing to booking

## Meeting 3

**1 December 2026 · Phase 1 review and Phase 2 planning**

The team reviewed the existing app and identified what would change when tourists could book a hotel or reserve a restaurant table. This meeting covered planning. The implementation review below records the later results.

| Member | Work reviewed or selected | Challenge | Agreed approach |
|---|---|---|---|
| **Shahd** | Reviewed the completed screens and planned new Home sections, account features and owner dashboards. | Adding new routes without disrupting the original login and Home flow. | Reviewed the existing structure and separated account, onboarding and partner screens. |
| **Marwa** | Planned saved places, activities, SOS, tourist bookings and the admin dashboard. | Tourists and administrators needed different actions on the same place data. | Kept browsing and booking in tourist screens and placed editing tools in a separate admin area. |
| **Adel** | Identified hotel and restaurant models, reservation services and backend tests. | Booking rules had to work alongside payments and notifications without changing destination browsing. | Defined booking responsibilities separately from payment and notification handling and retained the tourist repository. |
| **Abdullah** | Identified the account, storage, notice and payment services needed by both sides of a booking. | A transaction could fail or a partner could decline a request after a deposit. | Planned separate payment outcomes for declined cards, deposits and refunds, with booking references on related notices. |

**Next checkpoint** — Review which fields each screen needs, who checks availability and how each party receives a booking update.

## Meeting 4

**9 December 2026 · Development progress and dependencies**

| Member | Progress and current focus | Main dependency | Next action |
|---|---|---|---|
| **Shahd** | Organized the new Home, account and owner dashboard work. | Restaurant forms needed to agree with menu and business models. | Separate the forms from the dashboard and validate input before submitting. |
| **Marwa** | Mapped the tourist route from a business list to its details, checkout and My Bookings. | The route needed shared business data, images and a payment result. | Connect the service responses to the screens and test both accepted and rejected payments. |
| **Adel** | Worked on business models, tourist data, helpers and booking services. Reviewed testing requirements. | Room capacity, availability and pricing had to stay consistent across both frontends and Backend 2. | Test unavailable rooms, invalid dates, guest limits and different price rules. |
| **Abdullah** | Coordinated the Firebase, account and payment work with the booking flow. | Guest restrictions, updates and payment status had to remain consistent across sessions. | Check access rules, saved notices and payment outcomes against the booking service. |

## Delivery

**Implementation review through 22 December 2026** — The following results are grouped by contributor. They include work completed after the 9 December planning checkpoint.

### Shahd · Frontend 1

Shahd updated Home and added the splash screen, onboarding, email verification, profile and notifications. She built the owner dashboard and restaurant management screens, added tests and organized the work into smaller Git commits.

| Challenge | How Shahd handled it | Evidence |
|---|---|---|
| Restaurant setup and menu editing made the dashboard difficult to manage. | Separated the dashboard, restaurant actions and forms. Added validation before accepting input. | [Partner screens](https://github.com/Marwaelakhal/Travel-guide/tree/5095328746b555e779ff43679e6125cd8187c3af/lib/Screens/partner) |
| Voice tests depended on microphone and speech support. | Used a fake voice service to exercise successful practice and unavailable microphone or Arabic voice cases. | [Partner and voice tests](https://github.com/Marwaelakhal/Travel-guide/blob/5095328746b555e779ff43679e6125cd8187c3af/test/Frontend/partner_voice_test.dart) |
| New start screens changed how users reached login and Home. | Added checks for the splash sequence, login, guest access and navigation. | [Splash tests](https://github.com/Marwaelakhal/Travel-guide/blob/5095328746b555e779ff43679e6125cd8187c3af/test/Frontend/splash_test.dart) · [Login tests](https://github.com/Marwaelakhal/Travel-guide/blob/5095328746b555e779ff43679e6125cd8187c3af/test/Frontend/login_test.dart) |

### Marwa · Frontend 2

Marwa added activities, transport, favorites, SOS, hotel and restaurant browsing, checkout, My Bookings and admin place management. She updated Explore, navigation and shared widgets.

| Challenge | How Marwa handled it | Evidence |
|---|---|---|
| Shared widgets could not resolve `AnyPhoto`. | Added the photo widget and corrected the import so multiple screens could use it. | [Photo widget](https://github.com/Marwaelakhal/Travel-guide/blob/5095328746b555e779ff43679e6125cd8187c3af/lib/Widgets/photo.dart) |
| Test setup could not find `sampleService()`. | Imported the partner fixture and initialized the sample service before the widget tests. | [Test setup](https://github.com/Marwaelakhal/Travel-guide/blob/5095328746b555e779ff43679e6125cd8187c3af/test/flutter_test_config.dart) |
| The admin branch lacked a Firebase dependency and later had merge conflicts. | Brought in the missing sync file from main, resolved the conflicts and completed the merge commit. | [Admin screens](https://github.com/Marwaelakhal/Travel-guide/tree/5095328746b555e779ff43679e6125cd8187c3af/lib/Screens/admin) · [Firebase sync](https://github.com/Marwaelakhal/Travel-guide/blob/5095328746b555e779ff43679e6125cd8187c3af/lib/services/firebase/firebase_sync.dart) |

### Adel · Backend 1

Adel extended the tourist data and repository, added business models and booking logic, and provided opening-hours, Arabic matching, weather and voice helpers.

| Challenge | How Adel handled it | Evidence |
|---|---|---|
| A reservation could exceed room capacity or overlap unavailable inventory. | Checked dates, guest limits and remaining capacity before accepting a request. Covered past dates and overbooking in tests. | [Booking service](https://github.com/Marwaelakhal/Travel-guide/blob/5095328746b555e779ff43679e6125cd8187c3af/lib/services/business_service.dart) |
| Weekend rates and discounts could change a booking total. | Kept pricing calculations in the service and added scenarios for weekend nights, discounts and commission. | [Partner tests](https://github.com/Marwaelakhal/Travel-guide/blob/5095328746b555e779ff43679e6125cd8187c3af/test/backend/partner_test.dart) |
| The owner and tourist interfaces needed consistent reservation states. | Restricted check-in to valid dates and prevented guest cancellation after check-in. | [Business models](https://github.com/Marwaelakhal/Travel-guide/blob/5095328746b555e779ff43679e6125cd8187c3af/lib/models/business.dart) · [Service tests](https://github.com/Marwaelakhal/Travel-guide/blob/5095328746b555e779ff43679e6125cd8187c3af/test/backend/partner_test.dart) |

### Abdullah · Backend 2

Abdullah extended authentication and reports, added Firebase synchronization and access rules, and implemented notices, photo handling and simulated payments.

| Challenge | How Abdullah handled it | Evidence |
|---|---|---|
| Loading saved notices could make old messages appear new. | Kept the first load quiet, triggered alerts for later arrivals and saved read status. | [Notice service](https://github.com/Marwaelakhal/Travel-guide/blob/5095328746b555e779ff43679e6125cd8187c3af/lib/services/notice_service.dart) |
| Oversized photos were difficult to store and some uploads were invalid. | Reduced large images before storage, rejected non-image files and blocked guest uploads. | [Photo service](https://github.com/Marwaelakhal/Travel-guide/blob/5095328746b555e779ff43679e6125cd8187c3af/lib/services/photo_service.dart) |
| A rejected payment could leave an invalid booking, or a hotel could decline after a deposit. | Stopped the booking on a declined test card and handled refunding the 20% deposit when the hotel declined. | [Payment tests](https://github.com/Marwaelakhal/Travel-guide/blob/5095328746b555e779ff43679e6125cd8187c3af/test/backend/payment_test.dart) |
| Different users needed different access to stored information. | Defined Firestore rules and provided rule tests alongside the Flutter service tests. | [Rules](https://github.com/Marwaelakhal/Travel-guide/blob/5095328746b555e779ff43679e6125cd8187c3af/firestore.rules) · [Rule tests](https://github.com/Marwaelakhal/Travel-guide/blob/5095328746b555e779ff43679e6125cd8187c3af/firebase_tests/rules_test.js) |

## Integration and testing

**Suggested joint demonstration** — A tourist requests a room and pays a simulated deposit. The hotel declines. The team checks the booking outcome, refund and notification together.

| Contributor | Check during the demonstration | Supporting tests |
|---|---|---|
| Shahd | The hotel owner can review the incoming request. | [Partner dashboard](https://github.com/Marwaelakhal/Travel-guide/blob/5095328746b555e779ff43679e6125cd8187c3af/test/Frontend/partner_voice_test.dart) |
| Marwa | The tourist sees the checkout result and can reach My Bookings. | [Checkout](https://github.com/Marwaelakhal/Travel-guide/blob/5095328746b555e779ff43679e6125cd8187c3af/test/Frontend/chechout_test.dart) |
| Adel | Availability and price match the chosen room, dates and party size. | [Booking rules](https://github.com/Marwaelakhal/Travel-guide/blob/5095328746b555e779ff43679e6125cd8187c3af/test/backend/partner_test.dart) |
| Abdullah | The simulated deposit is refunded and the right user receives the update. | [Payments](https://github.com/Marwaelakhal/Travel-guide/blob/5095328746b555e779ff43679e6125cd8187c3af/test/backend/payment_test.dart) · [Notices](https://github.com/Marwaelakhal/Travel-guide/blob/5095328746b555e779ff43679e6125cd8187c3af/test/backend/notice_test.dart) |

### CI/CD and deployment · 21–22 December

Marwa configured [Flutter CI](https://github.com/Marwaelakhal/Travel-guide/blob/5095328746b555e779ff43679e6125cd8187c3af/.github/workflows/ci.yml) to install dependencies, analyze the code, run tests and build the web app. Abdullah’s [Firebase configuration](https://github.com/Marwaelakhal/Travel-guide/blob/5095328746b555e779ff43679e6125cd8187c3af/firebase.json) defines the hosting setup. The [deployment workflow](https://github.com/Marwaelakhal/Travel-guide/blob/5095328746b555e779ff43679e6125cd8187c3af/.github/workflows/deploy.yml) publishes the web release after successful CI on main or a manual trigger.

The linked tests document individual scenarios. The combined demonstration and latest [Actions run](https://github.com/Marwaelakhal/Travel-guide/actions) still need confirmation against the [live application](https://rihla-egypt.web.app/).

[Team retrospective](final-retrospective.md)
