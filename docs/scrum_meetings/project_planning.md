[Team Scrum records](README.md) / Project planning

# Who owned each part of Rihla Egypt?

The first release helped tourists discover destinations. The second connected tourist requests to the partners and administrators responsible for them.

| Member | Phase 1 foundation | Phase 2 responsibilities | Selected code |
|---|---|---|---|
| **Shahd · Frontend 1** | Login, sign-up and password recovery | Home sections, splash, onboarding, profile, email verification, notifications, hotel and restaurant dashboards | [Home](https://github.com/Marwaelakhal/Travel-guide/blob/5095328746b555e779ff43679e6125cd8187c3af/lib/Screens/home_screen.dart) · [Partner forms](https://github.com/Marwaelakhal/Travel-guide/blob/5095328746b555e779ff43679e6125cd8187c3af/lib/Screens/partner/partner_forms.dart) |
| **Marwa · Frontend 2** | Home, Explore and destination details | Activities, transport, favorites, SOS, booking screens, checkout, admin tools and CI/CD workflows | [Tourist screens](https://github.com/Marwaelakhal/Travel-guide/tree/5095328746b555e779ff43679e6125cd8187c3af/lib/Screens/stays) · [Admin screens](https://github.com/Marwaelakhal/Travel-guide/tree/5095328746b555e779ff43679e6125cd8187c3af/lib/Screens/admin) |
| **Adel · Backend 1** | Tourist data, models and repository | Hotels, restaurants, reservations, pricing, opening hours, Arabic matching, live information and voice support | [Business models](https://github.com/Marwaelakhal/Travel-guide/blob/5095328746b555e779ff43679e6125cd8187c3af/lib/models/business.dart) · [Booking service](https://github.com/Marwaelakhal/Travel-guide/blob/5095328746b555e779ff43679e6125cd8187c3af/lib/services/business_service.dart) |
| **Abdullah · Backend 2 / Team lead** | Accounts, authentication and reports | Firebase, synchronization, access rules, notices, photo storage, simulated payments and hosting configuration | [Firebase](https://github.com/Marwaelakhal/Travel-guide/tree/5095328746b555e779ff43679e6125cd8187c3af/lib/services/firebase) · [Payment service](https://github.com/Marwaelakhal/Travel-guide/blob/5095328746b555e779ff43679e6125cd8187c3af/lib/services/payment_service.dart) |

## How a hotel booking connects the four roles

1. **Marwa** presents the hotel, dates, guest count and checkout choices to the tourist.
2. **Adel** checks capacity and date availability and calculates the price.
3. **Abdullah** handles the simulated payment and stores the notification for the intended recipient.
4. **Shahd** gives the hotel owner a dashboard to accept or decline the request.

If the hotel declines a prepaid reservation, the team can check the refund in the payment service and the booking status in the tourist interface.

[Phase 1 meetings](phase-1-meetings.md) · [Phase 2 meetings](phase-2-meetings.md)
