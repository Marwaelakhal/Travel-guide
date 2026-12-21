## Use Case Diagram

We chose a use case diagram to show what each user can do in Rihla Egypt. Guests and tourists can both explore places and use SOS. Tourists can also book hotels and reserve tables. Business owners manage their services, while admins oversee users, partners, and reports.

### Booking relationships

- **Generalization** — Booking a hotel and reserving a table are two types of booking.
- **«include»** — Booking a hotel always requires checking room availability.
- **«extend»** — A tourist can optionally add dishes to a table reservation.

```mermaid
flowchart LR
    A4["👤 Guest"]:::actor
    A5["👤 Tourist"]:::actor
    A6["👤 Hotel Owner"]:::actor
    A7["👤 Restaurant Owner"]:::actor
    A8["👤 Admin"]:::actor
    subgraph Rihla["Rihla Egypt"]
        U13(["Explore Places"]):::tourist
        U16(["Search and Filter Places"]):::tourist
        U19(["View Place Details"]):::tourist
        U22(["View Activities"]):::tourist
        U25(["View Travel Information"]):::tourist
        U28(["View Weather"]):::tourist
        U31(["Use Phrase Guide"]):::tourist
        U34(["View Exchange Rates"]):::tourist
        U37(["Use SOS"]):::tourist
        U40(["Manage Favorites"]):::tourist
        U42(["Book Hotel"]):::tourist
        U44(["Reserve Restaurant Table"]):::tourist
        U46(["Order Food"]):::tourist
        U48(["Manage My Bookings"]):::tourist
        U50(["Write Review"]):::tourist
        U52(["Submit Report"]):::tourist
        U54(["Manage Profile"]):::tourist
        U56(["Delete Account"]):::tourist
        U58(["Manage Business Details"]):::partner
        U61(["Manage Partner Bookings"]):::partner
        U64(["Reply to Reviews"]):::partner
        U67(["View Revenue"]):::partner
        U70(["Manage Room Types"]):::partner
        U72(["Manage Room Availability"]):::partner
        U74(["Check In Tourist"]):::partner
        U76(["Check Out Tourist"]):::partner
        U78(["Manage Menu"]):::partner
        U80(["Manage Tables"]):::partner
        U82(["Manage Food Orders"]):::partner
        U84(["Manage Places"]):::admin
        U86(["Manage Users"]):::admin
        U88(["Manage User Roles"]):::admin
        U90(["Manage Partners"]):::admin
        U92(["Approve Businesses"]):::admin
        U94(["Manage Partner Deals"]):::admin
        U96(["View Bookings"]):::admin
        U98(["Manage Reports"]):::admin
        U100(["View Dashboard Statistics"]):::admin
        U102(["Sign Up"]):::access
        U103(["Log In"]):::access
        U104(["Reset Password"]):::access
        U105(["Log Out"]):::access
        U106(["Continue as Guest"]):::access
        U123(["Make Booking"]):::tourist
        U124(["Check Room Availability"]):::tourist
        U125(["Add Dishes to Reservation"]):::tourist
    end
    A5 --- U13
    A4 --- U13
    A5 --- U16
    A4 --- U16
    A5 --- U19
    A4 --- U19
    A5 --- U22
    A4 --- U22
    A5 --- U25
    A4 --- U25
    A5 --- U28
    A4 --- U28
    A5 --- U31
    A4 --- U31
    A5 --- U34
    A4 --- U34
    A5 --- U37
    A4 --- U37
    A5 --- U40
    A5 --- U42
    A5 --- U44
    A5 --- U46
    A5 --- U48
    A5 --- U50
    A5 --- U52
    A5 --- U54
    A5 --- U56
    U58 --- A6
    U58 --- A7
    U61 --- A6
    U61 --- A7
    U64 --- A6
    U64 --- A7
    U67 --- A6
    U67 --- A7
    U70 --- A6
    U72 --- A6
    U74 --- A6
    U76 --- A6
    U78 --- A7
    U80 --- A7
    U82 --- A7
    U84 --- A8
    U86 --- A8
    U88 --- A8
    U90 --- A8
    U92 --- A8
    U94 --- A8
    U96 --- A8
    U98 --- A8
    U100 --- A8
    A4 --- U106
    A5 --- U102
    A5 --- U103
    A5 --- U104
    A5 --- U105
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
    U42 -->|"is a"| U123
    U44 -->|"is a"| U123
    U42 -.->|"«include»"| U124
    U125 -.->|"«extend»"| U44

    classDef actor fill:#fff,stroke:#64748b,color:#172b4d,stroke-width:2px
    classDef access fill:#ccebc1,stroke:#568642,color:#18391f
    classDef tourist fill:#f4d2e3,stroke:#996185,color:#48213b
    classDef partner fill:#eaf8f0,stroke:#48658a,color:#172b4d
    classDef admin fill:#fff2df,stroke:#48658a,color:#172b4d
    style Rihla fill:#ffffff,stroke:#64748b,color:#172b4d
```
