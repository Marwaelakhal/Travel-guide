# Rafiq – Firebase security rules

The rules live in [`firestore.rules`](firestore.rules) and are deployed to the
**rafiq-egypt** Firebase project. They run on Google's servers, so they protect
the data even if someone changes the app or calls the database directly.
**Anything not allowed below is blocked.**

## Who can do what

| | Guest (no account) | Tourist | Hotel / restaurant owner | Admin |
|---|---|---|---|---|
| See places, hotels, restaurants, rooms, menus, reviews | ✅ | ✅ | ✅ | ✅ |
| Make a booking / order | ❌ | ✅ own only | ✅ own only | ✅ |
| See a booking | ❌ | own only | own business only | all |
| Add / edit a business | ❌ | ❌ | own only (starts *pending*) | ✅ |
| Approve a business, set commission / monthly fee | ❌ | ❌ | ❌ | ✅ |
| Add or edit places | ❌ | ❌ | ❌ | ✅ |
| Send a safety report | ✅ | ✅ | ✅ | ✅ |
| See reports, change their status | ❌ | own (read only) | own (read only) | all |
| Change someone's role | ❌ | ❌ | ❌ | ✅ |

## Requests that wait for the admin

1. **A hotel or restaurant fills in its form → a request to the admin.**
   - It is saved as **pending**, with the standard deal (10% commission, no monthly fee).
   - It is not shown to tourists, and nobody can book it, until the admin approves it.
   - The admin approves it in **Admin dashboard → Partners**.
2. **An owner can never** approve themself, change their commission or monthly fee,
   switch hotel ↔ restaurant, or give the business to another account.
3. **Nobody can make themself admin.** The admin role is set by the team in the
   Firebase console (`users/{uid}` → `role: "admin"`).
4. A user can't change their own role later (for example tourist → hotel owner).

## Requests that wait for the business

- Every hotel booking, table reservation and food order starts as **pending**
  (a request). Only the business (or admin) can accept or decline it.
- The business can only move a booking forward in the normal order:
  pending → confirmed → checked in / ready → completed (or declined, no-show, cancelled).
  It can't change the price, the guest or the dates.
- A tourist can only **cancel**: a pending request, or an accepted hotel booking or
  table. Food that the kitchen has already accepted can't be cancelled by the tourist.
- Food orders are blocked while the restaurant has orders switched off.

## Confirmed email

New accounts get a confirmation link by email and see a "Confirm your email" screen
until they open it. Booking, listing a business, writing a review and uploading photos
all need a confirmed email, so fake addresses can't be used. (Admins are exempt in the rules.)

## Photos

Hotels, restaurants and the admin can upload a photo from their phone or computer.
The app shrinks it (max 1280 px, JPEG) and saves it in Firestore `images/` (the free
Firebase plan has no file storage). Anyone can view photos; only partners with a
confirmed email and the admin can upload; nobody can change someone else's photo.

## Notifications

Saved in `notifications/`, shown live with a bell and a pop-up:

| Event | Who is told |
|---|---|
| New booking, table or food order | the business |
| Booking accepted, declined, ready, checked in, cancelled… | the tourist (or the business, if the tourist cancels) |
| New hotel / restaurant signs up | the admin team (shared inbox) |
| Business approved, paused, deal changed | the owner |
| New review / owner's reply | the business / the tourist |
| New safety report / report status | the admin team / the tourist |

The rules check the sender is really part of that booking, business, review or report,
so nobody can send fake notifications to strangers. Only the receiver can read one or
mark it read.

## Test payments (no real money)

Hotel bookings can be paid at the hotel, with a 20% deposit, or in full. Food orders can be
paid in cash or in the app. Payments are in **test mode**: only the test cards shown in the
checkout work, nothing is charged, and only the card's last 4 digits are saved.

| Rule | Why |
|---|---|
| "Paid" or "deposit" needs a test receipt (`TEST-XXXXXXXX`) | No "paid" without a payment |
| "Paid" means the whole total; the amount paid can't be more than the total | No wrong amounts |
| Nobody can mark a booking paid later, or change the amount paid | Money facts can't be edited |
| "Refunded" only when the booking is declined or cancelled | Money only goes back with the booking |

## Other protections

- **Private data:** bookings (names, phones, emails, addresses) are seen only by the
  tourist, that business and the admin. Favourites and profiles are private.
- **Taken dates** (`busy`) are public without personal details, and must match a
  real booking, so nobody can fake "fully booked".
- **Reviews:** one per tourist per place, 1–5 stars, in their own name only.
  The business can only reply; it can't change the stars or delete a review.
- **Size limits:** names, texts, prices and lists have sensible limits
  (for example discount 0–90%, prices not negative, report up to 2000 letters),
  so nobody can fill the database with junk.

## Testing the rules

`firebase_tests/rules_test.js` runs 123 checks (what must be allowed and what must
be blocked) on a **local** test database, never the real one. It needs Java 21
(Android Studio includes one). From the project folder:

```
firebase emulators:exec --only firestore "node firebase_tests/rules_test.js"
```

## Changing the rules

Edit `firestore.rules`, run the test above, then deploy:

```
firebase deploy --only firestore:rules --project rafiq-egypt
```

## Known limits

- Rules can't check that a booking's price matches the room price; the business
  sees the price before accepting.
- "One business per owner" and "review only after a completed visit" are checked by
  the app, not by the rules.
- Test payments happen in the app. For real money, a payment company (Paymob or
  Stripe) plus a small server (Cloud Functions, Blaze plan) must confirm each payment,
  because only a server can be trusted to mark a booking as paid.
