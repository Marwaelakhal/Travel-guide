## Use Case Diagram

We chose a use case diagram to show what each user can do in Rihla Egypt. Guests and tourists can both explore places and use SOS. Tourists can also book hotels and reserve tables. Business owners manage their services, while admins oversee users, partners, and reports.

### Booking relationships

- **Generalization** — Booking a hotel and reserving a table are two types of booking.
- **«include»** — Booking a hotel always requires checking room availability.
- **«extend»** — A tourist can optionally add dishes to a table reservation.

```mermaid
graph LR
    A5[Tourist] --- U13([Explore Places])
    A4[Guest] --- U13
    A5 --- U16([Search and Filter Places])
    A4 --- U16
    A5 --- U19([View Place Details])
    A4 --- U19
    A5 --- U22([View Activities])
    A4 --- U22
    A5 --- U25([View Travel Information])
    A4 --- U25
    A5 --- U28([View Weather])
    A4 --- U28
    A5 --- U31([Use Phrase Guide])
    A4 --- U31
    A5 --- U34([View Exchange Rates])
    A4 --- U34
    A5 --- U37([Use SOS])
    A4 --- U37
    A5 --- U40([Manage Favorites])
    A5 --- U42([Book Hotel])
    A5 --- U44([Reserve Restaurant Table])
    A5 --- U46([Order Food])
    A5 --- U48([Manage My Bookings])
    A5 --- U50([Write Review])
    A5 --- U52([Submit Report])
    A5 --- U54([Manage Profile])
    A5 --- U56([Delete Account])
    U58([Manage Business Details]) --- A6[Hotel Owner]
    U58 --- A7[Restaurant Owner]
    U61([Manage Partner Bookings]) --- A6
    U61 --- A7
    U64([Reply to Reviews]) --- A6
    U64 --- A7
    U67([View Revenue]) --- A6
    U67 --- A7
    U70([Manage Room Types]) --- A6
    U72([Manage Room Availability]) --- A6
    U74([Check In Tourist]) --- A6
    U76([Check Out Tourist]) --- A6
    U78([Manage Menu]) --- A7
    U80([Manage Tables]) --- A7
    U82([Manage Food Orders]) --- A7
    U84([Manage Places]) --- A8[Admin]
    U86([Manage Users]) --- A8
    U88([Manage User Roles]) --- A8
    U90([Manage Partners]) --- A8
    U92([Approve Businesses]) --- A8
    U94([Manage Partner Deals]) --- A8
    U96([View Bookings]) --- A8
    U98([Manage Reports]) --- A8
    U100([View Dashboard Statistics]) --- A8
    A4 --- U106([Continue as Guest])
    A5 --- U102([Sign Up])
    A5 --- U103([Log In])
    A5 --- U104([Reset Password])
    A5 --- U105([Log Out])
    U102 --- A6
    U103 --- A6
    U104 --- A6
    U105 --- A6
    U102 --- A7
    U103 --- A7
    U104 --- A7
    U105 --- A7
    U103 --- A8
    U104 --- A8
    U105 --- A8
    U42 -->|is a| U123([Make Booking])
    U44 -->|is a| U123
    U42 -. include .-> U124([Check Room Availability])
    U125([Add Dishes to Reservation]) -. extend .-> U44
    classDef tourist fill:#f4d2e3,stroke:#996185,color:#172b4d
    class U13,U16,U19,U22,U25,U28,U31,U34,U37,U40,U42,U44,U46,U48,U50,U52,U54,U56,U123,U124,U125 tourist
    classDef partner fill:#eaf8f0,stroke:#48658a,color:#172b4d
    class U58,U61,U64,U67,U70,U72,U74,U76,U78,U80,U82 partner
    classDef admin fill:#fff2df,stroke:#ad7940,color:#172b4d
    class U84,U86,U88,U90,U92,U94,U96,U98,U100 admin
    classDef access fill:#ccebc1,stroke:#568642,color:#172b4d
    class U102,U103,U104,U105,U106 access
```
