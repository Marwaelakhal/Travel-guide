# Rihla Egypt Use Case Diagram

Rectangles represent actors. Solid lines connect actors to the actions they can perform.

## Account access

```mermaid
flowchart LR
    A4["Guest"]
    A5["Tourist"]
    A6["Hotel Owner"]
    A7["Restaurant Owner"]
    A8["Admin"]
    U102(["Sign Up"])
    U103(["Log In"])
    U104(["Reset Password"])
    U105(["Log Out"])
    U106(["Continue as Guest"])
    A4 --- U106
    A5 --- U102
    A5 --- U103
    A5 --- U104
    A5 --- U105
    A6 --- U102
    A6 --- U103
    A6 --- U104
    A6 --- U105
    A7 --- U102
    A7 --- U103
    A7 --- U104
    A7 --- U105
    A8 --- U103
    A8 --- U104
    A8 --- U105
```

## Guest and tourist features

```mermaid
flowchart LR
    A4["Guest"]
    A5["Tourist"]
    U13(["Explore Places"])
    U16(["Search and Filter Places"])
    U19(["View Place Details"])
    U22(["View Activities"])
    U25(["View Travel Information"])
    U28(["View Weather"])
    U31(["Use Phrase Guide"])
    U34(["View Exchange Rates"])
    U37(["Use SOS"])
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
```

## Tourist features

```mermaid
flowchart LR
    A5["Tourist"]
    U40(["Manage Favorites"])
    U42(["Book Hotel"])
    U44(["Reserve Restaurant Table"])
    U46(["Order Food"])
    U48(["Manage My Bookings"])
    U50(["Write Review"])
    U52(["Submit Report"])
    U54(["Manage Profile"])
    U56(["Delete Account"])
    A5 --- U40
    A5 --- U42
    A5 --- U44
    A5 --- U46
    A5 --- U48
    A5 --- U50
    A5 --- U52
    A5 --- U54
    A5 --- U56
```

## Hotel and restaurant owners

```mermaid
flowchart LR
    A6["Hotel Owner"]
    A7["Restaurant Owner"]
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
    A6 --- U58
    A7 --- U58
    A6 --- U61
    A7 --- U61
    A6 --- U64
    A7 --- U64
    A6 --- U67
    A7 --- U67
    A6 --- U70
    A6 --- U72
    A6 --- U74
    A6 --- U76
    A7 --- U78
    A7 --- U80
    A7 --- U82
```

## Administration

```mermaid
flowchart LR
    A8["Admin"]
    U84(["Manage Places"])
    U86(["Manage Users"])
    U88(["Manage User Roles"])
    U90(["Manage Partners"])
    U92(["Approve Businesses"])
    U94(["Manage Partner Deals"])
    U96(["View Bookings"])
    U98(["Manage Reports"])
    U100(["View Dashboard Statistics"])
    A8 --- U84
    A8 --- U86
    A8 --- U88
    A8 --- U90
    A8 --- U92
    A8 --- U94
    A8 --- U96
    A8 --- U98
    A8 --- U100
```

## Booking relationships

Booking a hotel and reserving a restaurant table are both forms of **Make Booking**. Hotel bookings require a room availability check. Adding dishes to a table reservation is optional.

```mermaid
flowchart LR
    U42(["Book Hotel"])
    U44(["Reserve Restaurant Table"])
    U123(["Make Booking"])
    U124(["Check Room Availability"])
    U125(["Add Dishes to Reservation"])
    U42 -->|"is a"| U123
    U44 -->|"is a"| U123
    U42 -.->|"«include»"| U124
    U125 -.->|"«extend»"| U44
```
