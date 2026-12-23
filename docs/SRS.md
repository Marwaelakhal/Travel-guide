# Rihla – Software Requirements Specification

Egypt Travel Guide · Phase 2 · December 2026

## 1. Introduction

### 1.1 Purpose

This document specifies the requirements of Rihla, an Egypt travel guide application. It is intended for the development team and course evaluators.

### 1.2 Scope

Rihla helps tourists discover places in Egypt, book hotel rooms and restaurant tables, order food and send safety reports. Hotel and restaurant owners manage their businesses, and an admin team supervises the platform. Real money payments are out of scope: payments run in test mode only.

### 1.3 Definitions

|Term|Meaning|
|---|---|
|Guest|A visitor using the app without an account|
|Tourist|A registered user who can book, order and review|
|Partner|A hotel owner or restaurant owner|
|Admin|A member of the Rihla team|
|Booking|A hotel stay, table reservation or food order|
|FR / NFR|Functional / non-functional requirement|

## 2. Overall Description

### 2.1 Product Perspective

Rihla is a Flutter client application. It uses Firebase Authentication for accounts, Cloud Firestore for data and Firebase Hosting for the web version. Weather comes from open-meteo.com and currency rates from open.er-api.com.

### 2.2 User Classes

|User|Main goals|
|---|---|
|Guest|Browse places and businesses, send a safety report|
|Tourist|Save places, book, order, pay, review|
|Hotel owner|Manage rooms and bookings, track earnings|
|Restaurant owner|Manage menu, tables and orders, track earnings|
|Admin|Approve businesses, manage places and reports|

### 2.3 Operating Environment

The primary release is the web application. The Flutter project also includes mobile and desktop targets. An internet connection is required for accounts and live data.

### 2.4 Constraints and Assumptions

- The Firebase free plan has no file storage, so compressed photos are stored in Firestore.
- No server-side code is used; data access is enforced by Firestore security rules.
- Voice features depend on the device having Arabic speech support and microphone permission.

## 3. Functional Requirements

### 3.1 Accounts

- FR-01: The system shall allow sign up as a tourist, hotel owner or restaurant owner.
- FR-02: A password shall have at least 8 characters, including a letter and a number.
- FR-03: The system shall allow login, password reset and guest access.
- FR-04: The system shall require new accounts to confirm their email before use.

### 3.2 Discovery

- FR-05: The system shall list places in Cairo, Giza, Alexandria, Luxor and Aswan, with search and filters.
- FR-06: The system shall show place details and a map link.
- FR-07: A user shall be able to save favorites and see recently viewed places.
- FR-08: The home page shall show weather, currency conversion, festivals, one-day plans and places open now.
- FR-09: The system shall pronounce Arabic phrases and listen to the user repeating them.

### 3.3 Booking, Payment and Reviews

- FR-10: A tourist shall be able to book a room for 1 to 30 nights, within the room's guest limit and availability.
- FR-11: A tourist shall be able to reserve a table for 1 to 20 people at a future time.
- FR-12: A tourist shall be able to order food for pickup or delivery, where the restaurant offers it.
- FR-13: Every booking shall start as pending until the business accepts or declines it.
- FR-14: A tourist shall be able to cancel a pending request, or a confirmed room or table booking.
- FR-15: The system shall accept test cards only, for a 20% hotel deposit or full payment, or for food orders.
- FR-16: A tourist shall be able to write one review per business, from 1 to 5 stars.

### 3.4 Partner Management

- FR-17: A partner shall be able to register one business, which stays pending until approved.
- FR-18: A hotel owner shall be able to manage rooms, prices and closed dates.
- FR-19: A restaurant owner shall be able to manage the menu and mark dishes as sold out.
- FR-20: A partner shall be able to accept, decline and update bookings.
- FR-21: A partner shall be able to view earnings and reply to reviews.

### 3.5 Administration, Safety and Notifications

- FR-22: An admin shall be able to approve or suspend businesses and set their deal (commission or monthly fee).
- FR-23: An admin shall be able to add and edit places.
- FR-24: Any user, including a guest, shall be able to report a scam, accident, or theft or lost item.
- FR-25: An admin shall be able to update a report status: received, in review or closed.
- FR-26: The system shall notify users about booking, approval, review and report events.

## 4. External Interface Requirements

|Interface|Requirement|
|---|---|
|User interface|Bottom navigation on small screens and a side menu on wide screens: Home, Explore, SOS, Profile|
|Hardware|Microphone and speaker for phrase practice; camera or gallery for photo upload|
|Software|Firebase Authentication, Cloud Firestore, weather and currency services|
|Communication|HTTPS|

## 5. Non-Functional Requirements

The numeric values below are design targets. They have not yet been measured.

- NFR-01 Performance: Main pages should open within 3 seconds on a normal connection.
- NFR-02 Usability: A new tourist should be able to send a booking request without training.
- NFR-03 Availability: The service should be available 99% of the time (at most 14.4 minutes of downtime per day).
- NFR-04 Reliability: The probability of failure on demand (POFOD) for a booking request should be at most 0.002.
- NFR-05 Portability: The web application should run on current versions of Google Chrome.
- NFR-06 Maintainability: Screens shall access data through services and a repository, not directly.
- NFR-07 Quality: Code shall pass analysis and tests in CI before automatic deployment.

## 6. Dependability and Security Specification

### 6.1 Risk Assessment

Risks are classified with a probability and severity matrix. The ratings are the team's estimates.

|ID|Risk|Probability|Severity|Acceptability|
|---|---|---|---|---|
|R1|Unauthorized access to private data|Medium|High|Intolerable|
|R2|A user gains admin or owner rights|Low|High|ALARP|
|R3|Fake accounts make false bookings|Medium|Medium|ALARP|
|R4|A real card number is entered or stored|Medium|High|Intolerable|
|R5|Invalid or oversized input corrupts data|Medium|Medium|ALARP|
|R6|The same room is booked beyond capacity|Low|Medium|Acceptable|
|R7|Firebase or the network is unavailable|Low|High|ALARP|

### 6.2 Root Causes and Risk Reduction

|Risk|Root cause|Requirement|
|---|---|---|
|R1|Weak database permissions|SR-01|
|R2|Client is trusted to set roles|SR-02|
|R3|Unconfirmed email addresses|SR-03|
|R4|Open card entry field|SR-04|
|R5|Missing checks|SR-05|
|R6|Availability not checked|SR-06|
|R7|Dependence on external services|SR-07|

### 6.3 Safety, Security and Reliability Requirements

- SR-01: A booking shall be readable only by its tourist, its business and the admin.
- SR-02: The system shall not allow a user to assign themselves the admin role or approve their own business.
- SR-03: Booking, listing a business, reviewing and uploading photos shall require a confirmed email.
- SR-04: Checkout shall accept listed test cards only and store no more than the last 4 digits.
- SR-05: The system shall check the ranges and lengths of user input.
- SR-06: The system shall refuse a booking when no room or table is available.
- SR-07: The system should show a clear message when a save or external service fails.

### 6.4 Known Limitations

- Security rules do not verify that a booking price matches the room price.
- One business per owner and availability are checked by the application, not fully by the database rules.
- Real payments would require a payment provider and server-side verification.

## 7. Main Use Cases

|Use case|Actor|Main flow|Alternative flow|
|---|---|---|---|
|UC-01 Register|Visitor|Enter details, choose role, confirm email|Email already used: show an error|
|UC-02 Book a room|Tourist|Choose hotel, room and dates, choose payment, send request|Room full or card declined: no booking is made|
|UC-03 Order food|Tourist|Choose dishes, pickup or delivery, send order|Dish sold out: ask to change the order|
|UC-04 Handle a booking|Partner|Open request, accept or decline, tourist is notified|Booking cancelled by the tourist|
|UC-05 Approve a business|Admin|Review pending business, approve it|Business stays hidden or is suspended|
|UC-06 Send a safety report|Any user|Choose type, describe, send|Empty description: the report is not sent|

## 8. Verification

|Area|How it is verified|
|---|---|
|Business logic|Tests in test/backend|
|Screens|Widget tests in the frontend test folder|
|Security rules|firebase_tests/rules_test.js on the local emulator|
|Build and deployment|GitHub Actions workflows|
|Performance and availability|Manual measurement and monitoring (to be done)|
