# Rihla Egypt Use Case Diagram

[Open the UML diagram in PlantUML](https://www.plantuml.com/plantuml/uml/VLPDRziu4BtxLn3PSmjReRuMHL0bJje2MoI8u-sPaHYBi2mA96N7sDt_laEB74csqalx_DuRSiWPZl9L6wPCkwjc5Nypn4YYnAOqf12AvqR8UgQtecwOOZkYIrR8WwWtv8rLcW-KIjJS71jE6baTxO-1rcgUCyrlMRxTADdMnPsif2A7KfWfcrG5LvtbZqKKXzboOAfbmJLlo88EICNghINJSCPo0t5NtrgkpHLXccJKSo-oLSApwFmk3Q_8uw7cgbCYhpp34go5jSrGZhsS5JjHTrmoirV5wat58KoK5IFtcsC3M_qp8_vSvEh-lO53SV9KiPphK-XwSJrqh3XJUKbONP07KHcknjvewFrRy4CdaoKtJ5JUbLwuCgZZNXZX5mg22ykBOdkuXn_rcrGxPilkhE65zHTdfdJNiGwIeRw6VvvAPV6tLXIyyrmlBjQuVyzBk2zEdfdnMLtJywLMZoidnKFf9wiPX3wmlLG2m-bywBcLSajEjNNgwCXGMgxsi7jVuXVsMhbywIYHHzkEv47AmgdHH2u_ZyJk22_3PpEwbrysJzXj3sVlz72KxQfztGa3XaOgump1n3PFIhu9dsOuIdF9AmvxP7aEByolCPNgRQlXUMezxfemcTeE1WCq_jdHeiNuAflgQAT6TphleHSb1vtNhSizcYheivGxyW93n2qIppyoPNl8dBsAIfYZyuwkwwxa-HQQcGpV_3gcbvx7rfoP9iiBcJjvwfvElUEIJgQIjjr3JetaNPFL7RprX4uOu4tW0j47EbnGdyjlYkeiwIZTh6cKtFSzuXTAWzzqnv8ptqNfPTd7lPDEfTsrlNSa5qiicIvV9LC5MHaOJTg8tC-w-VWPYKrDretNHad_9JVG45wwFfy61ewZzG6-FTv2pwEXLRms6eftiZO2Ejjg_NS7N6TdtN9_6SuGN5_sumVjlGX6wMH5GPP2brntByzEiy7GNi3K_c-MXUJJfzCN9gE871SX5o6N8fTw3ZuKZhF8SI5o8N89SeddOEexpYB7KUGeSZ5oiUTWbdk4-rACe9WpnTr2Z0Wn8iG868GmuIpCUXJFO9HvpY7BKUGeSZ5oiUVYkUVY0176nX4Yt2sP8meGTH49e0XHub4wHnGWmeWK8rACW1VXe2_clA_mFEXXtmjpsiFGhe370LSFQG_37k91l3VklN7l7HYItf3q1e3KhlNlJVSmeDoZNm7v_FdqWv8_oPSleiwhjk0tDpFRx9r6Euc_6ruNe7o5_-3Fsly1)

The five actors appear outside the system boundary. Each oval represents a use case. Solid lines show which actions each actor can perform.

- **Generalization** — Hotel and table reservations are two types of booking.
- **«include»** — Booking a hotel requires checking room availability.
- **«extend»** — A tourist can optionally add dishes to a table reservation.

## PlantUML source

```plantuml
@startuml
left to right direction
skinparam shadowing false
skinparam linetype polyline
skinparam usecaseBackgroundColor white
skinparam usecaseBorderColor #1675AD
skinparam nodesep 14
skinparam ranksep 95
actor "Guest" as A4
actor "Tourist" as A5
actor "Hotel Owner" as A6
actor "Restaurant Owner" as A7
actor "Admin" as A8
rectangle "Rihla Egypt" {
  usecase "Explore Places" as U13
  usecase "Search and Filter Places" as U16
  usecase "View Place Details" as U19
  usecase "View Activities" as U22
  usecase "View Travel Information" as U25
  usecase "View Weather" as U28
  usecase "Use Phrase Guide" as U31
  usecase "View Exchange Rates" as U34
  usecase "Use SOS" as U37
  usecase "Manage Favorites" as U40
  usecase "Book Hotel" as U42
  usecase "Reserve Restaurant Table" as U44
  usecase "Order Food" as U46
  usecase "Manage My Bookings" as U48
  usecase "Write Review" as U50
  usecase "Submit Report" as U52
  usecase "Manage Profile" as U54
  usecase "Delete Account" as U56
  usecase "Manage Business Details" as U58
  usecase "Manage Partner Bookings" as U61
  usecase "Reply to Reviews" as U64
  usecase "View Revenue" as U67
  usecase "Manage Room Types" as U70
  usecase "Manage Room Availability" as U72
  usecase "Check In Tourist" as U74
  usecase "Check Out Tourist" as U76
  usecase "Manage Menu" as U78
  usecase "Manage Tables" as U80
  usecase "Manage Food Orders" as U82
  usecase "Manage Places" as U84
  usecase "Manage Users" as U86
  usecase "Manage User Roles" as U88
  usecase "Manage Partners" as U90
  usecase "Approve Businesses" as U92
  usecase "Manage Partner Deals" as U94
  usecase "View Bookings" as U96
  usecase "Manage Reports" as U98
  usecase "View Dashboard Statistics" as U100
  usecase "Sign Up" as U102
  usecase "Log In" as U103
  usecase "Reset Password" as U104
  usecase "Log Out" as U105
  usecase "Continue as Guest" as U106
  usecase "Make Booking" as U123
  usecase "Check Room Availability" as U124
  usecase "Add Dishes to Reservation" as U125
}
A5 -- U13
A4 -- U13
A5 -- U16
A4 -- U16
A5 -- U19
A4 -- U19
A5 -- U22
A4 -- U22
A5 -- U25
A4 -- U25
A5 -- U28
A4 -- U28
A5 -- U31
A4 -- U31
A5 -- U34
A4 -- U34
A5 -- U37
A4 -- U37
A5 -- U40
A5 -- U42
A5 -- U44
A5 -- U46
A5 -- U48
A5 -- U50
A5 -- U52
A5 -- U54
A5 -- U56
U58 -- A6
U58 -- A7
U61 -- A6
U61 -- A7
U64 -- A6
U64 -- A7
U67 -- A6
U67 -- A7
U70 -- A6
U72 -- A6
U74 -- A6
U76 -- A6
U78 -- A7
U80 -- A7
U82 -- A7
U84 -- A8
U86 -- A8
U88 -- A8
U90 -- A8
U92 -- A8
U94 -- A8
U96 -- A8
U98 -- A8
U100 -- A8
A4 -- U106
A5 -- U102
A5 -- U103
A5 -- U104
A5 -- U105
U102 -- A6
U103 -- A6
U104 -- A6
U105 -- A6
U102 -- A7
U103 -- A7
U104 -- A7
U105 -- A7
U103 -- A8
U104 -- A8
U105 -- A8
U42 --|> U123
U44 --|> U123
U42 ..> U124 : <<include>>
U125 ..> U44 : <<extend>>
@enduml
```
