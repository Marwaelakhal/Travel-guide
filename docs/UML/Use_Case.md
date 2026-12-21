# Rihla Egypt | Use Case Diagram

The diagram shows which features each role can access. Guests and tourists share the travel tools. Tourists can also make bookings, while hotel and restaurant owners manage their services. Admins oversee users, partners, places, and reports.

```mermaid
%%{init: {"flowchart": {"nodeSpacing": 16, "rankSpacing": 95, "curve": "linear"}}}%%
flowchart LR
    A4["○<br/>╱│╲<br/>╱ ╲<br/>Guest"]
    A5["○<br/>╱│╲<br/>╱ ╲<br/>Tourist"]
    A6["○<br/>╱│╲<br/>╱ ╲<br/>Hotel Owner"]
    A7["○<br/>╱│╲<br/>╱ ╲<br/>Restaurant Owner"]
    A8["○<br/>╱│╲<br/>╱ ╲<br/>Admin"]
        U13(["Explore Places"])
        U16(["Search and Filter Places"])
        U19(["View Place Details"])
        U22(["View Activities"])
        U25(["View Travel Information"])
        U28(["View Weather"])
        U31(["Use Phrase Guide"])
        U34(["View Exchange Rates"])
        U37(["Use SOS"])
        U40(["Manage Favorites"])
        U42(["Book Hotel"])
        U44(["Reserve Restaurant Table"])
        U46(["Order Food"])
        U48(["Manage My Bookings"])
        U50(["Write Review"])
        U52(["Submit Report"])
        U54(["Manage Profile"])
        U56(["Delete Account"])
        U58(["Manage Business Details"])
        U61(["Manage Partner Bookings"])
        U64(["Reply to Reviews"])
        U67(["View Revenue"])
        U70(["Manage Room Types"])
        U72(["Manage Room Availability"])
        U74(["Check In Tourist"])
        U76(["Check Out Tourist"])
        U78(["Manage Menu"])
        U80(["Manage Tables"])
        U82(["Manage Food Orders"])
        U84(["Manage Places"])
        U86(["Manage Users"])
        U88(["Manage User Roles"])
        U90(["Manage Partners"])
        U92(["Approve Businesses"])
        U94(["Manage Partner Deals"])
        U96(["View Bookings"])
        U98(["Manage Reports"])
        U100(["View Dashboard Statistics"])
        U102(["Sign Up"])
        U103(["Log In"])
        U104(["Reset Password"])
        U105(["Log Out"])
        U106(["Continue as Guest"])
        U123(["Make Booking"])
        U124(["Check Room Availability"])
        U125(["Add Dishes to Reservation"])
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
    U42 -->|is a| U123
    U44 -->|is a| U123
    U42 -. include .-> U124
    U125 -. extend .-> U44
    U106 ~~~ U58
    U22 ~~~ U70
    U28 ~~~ U74
    U34 ~~~ U78
    U37 ~~~ U80
    U42 ~~~ U84
    U48 ~~~ U90
    U50 ~~~ U92
    U54 ~~~ U96
    U56 ~~~ U98
    U56 ~~~ U100
    classDef c0 fill:#f4c8df,stroke:#996185,color:#172b4d
    class U13,U16,U19,U22,U25,U28,U31,U34,U37,U40,U42,U44,U46,U48,U50,U52,U54,U56 c0
    classDef c1 fill:#eaf8f0,stroke:#48658a,color:#172b4d
    class U58,U61,U64,U67,U70,U72,U74,U76,U78,U80,U82 c1
    classDef c2 fill:#fff2df,stroke:#48658a,color:#172b4d
    class U84,U86,U88,U90,U92,U94,U96,U98,U100 c2
    classDef c3 fill:#ccebc1,stroke:#568642,color:#172b4d
    class U102,U103,U104,U105,U106 c3
    classDef c4 fill:#f4c8df,stroke:#996185,color:#172b4d
    class U123,U124,U125 c4
    classDef person fill:transparent,stroke:transparent,font-weight:bold
    class A4,A5,A6,A7,A8 person
```

### Booking relationships

- **Generalization** — Booking a hotel and reserving a table are two forms of booking.
- **«include»** — A hotel booking always requires a room availability check.
- **«extend»** — A tourist can add dishes to a table reservation if they choose.
