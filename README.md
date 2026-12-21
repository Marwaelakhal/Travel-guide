# Rihla – Egypt Travel Guide

## Project Overview
Rafiq is a travel guide application designed to help tourists discover Egypt, explore popular destinations, and access useful information about tourist attractions.

## Phase 1 Features
- Login, Sign Up, and Forgot Password screens.
- Home page with popular destinations.
- Explore page with search and filtering options.
- Tourist attraction information.
- Navigation between screens.

## Phase 2 Features
Accounts and start
Opening animation and welcome slides.
Email confirmation after sign up, so fake emails cannot book or write reviews.
Guest mode to look around without an account.
Profile page and notifications with a bell.

## For tourists
Home: weather, currency converter, festivals, one-day plans and places open now.
Arabic practice: the app says Arabic phrases and listens while you repeat them.
Favorites: save places and see recently viewed ones.
Bookings: book a hotel room, reserve a table or order food.
Test payments: pay with a test card, with no real money.
Reviews: rate hotels and restaurants.
SOS: send a safety report.

## For hotel and restaurant owners
Add a business and wait for the admin to approve it.
Manage rooms (hotels) or the menu (restaurants).
Accept or decline bookings and orders.
See earnings and reply to reviews.

## For the admin
Approve or suspend businesses.
Add and edit places.
Follow up on safety reports.

## Payments
A hotel booking can be paid at the hotel, with a 20% deposit, or in full.
A food order can be paid in cash or in the app.
Payments are in test mode, so no real money is taken.

## Security and Privacy
Booking, listing a business, writing a review and uploading photos need a confirmed email.
Only the tourist, the business and the admin can see a booking.
Owners cannot approve their own business.
Nobody can make themselves an admin from the app.
Only the last 4 digits of a test card are saved.

## Supported Destinations
- Cairo
- Giza
- Alexandria
- Luxor
- Aswan

## Technologies Used
- Flutter
- Dart
- Git & GitHub
- Firebase Authentication (accounts)
- Cloud Firestore (database)
- Firebase Hosting (live web app)
- GitHub Actions (automatic testing and deployment)

## Project Management
We use GitHub Projects, Issues, Milestones, branches, and Pull Requests to organize tasks, track progress, and manage team collaboration.

## Live App
https://rihla-egypt.web.app

## How to Run

Make sure Flutter SDK and Google Chrome are installed.

```bash
flutter pub get
flutter run -d chrome
```

## Testing

```bash
flutter test
```

## Project Status

Phase 2 – Completed

Phase 2 added Firebase, bookings, owner and admin dashboards, tests and automatic deployment.
