# Rihla Egypt — Class diagram

Each class lists its attributes above its operations. Solid lines show associations and dashed arrows show dependencies.

```mermaid
classDiagram
    direction TB
    class ReportService {
        send()
        myReports()
        allReports()
    }

    class Report {
        id
        userId
        type
        status
        toJson()
    }

    class DayPlan {
        title
        city
        photoKey
    }

    class PlanStop {
        time
        text
        placeId
    }

    class Tickets {
        foreigners
        egyptians
        note
        toJson()
    }

    class Review {
        userId
        businessId
        stars
        text
        withReply()
    }

    class AppUser {
        id
        name
        email
        role
        withRole()
        toJson()
    }

    class AuthService {
        currentUser
        signIn()
        signUp()
        signOut()
    }

    class BestPlace {
        name
        note
        toJson()
    }

    class Place {
        id
        name
        city
        category
        toJson()
    }

    class Business {
        name
        kind
        status
        copyWith()
    }

    class Booking {
        id
        start
        end
        status
        staysOn()
        withStatus()
    }

    class OrderLine {
        name
        price
        qty
        /total
    }

    class Activity {
        id
        title
        category
        toJson()
    }

    class TourismRepository {
        changes
        getPlaces()
        getActivities()
        getTransport()
    }

    class TransportOption {
        id
        title
        duration
        toJson()
    }

    class MenuItem {
        businessId
        name
        price
        active
        withActive()
    }

    class Room {
        name
        pricePerNight
        maxGuests
        priceFor()
        stayPrice()
    }

    class BusinessService {
        changes
        bookRoom()
        reserveTable()
        placeOrder()
    }

    class Weather {
        tempC
        code
    }

    class LiveService {
        _client
        _weatherCache
        weather()
        rates()
    }

    class Rates {
        egpPerUsd
        eurPerUsd
        fetched
    }

    class RoomBlock {
        roomId
        roomNumber
        start
        end
        covers()
        overlaps()
    }

    class Phrase {
        arabic
        sayIt
        meaning
    }

    class _PhraseCardState {
        _index
        _heard
        _listen()
    }

    class VoiceService {
        speak()
        listen()
    }

    ReportService ..> Report : sends
    AppUser "1" -- "0..*" Report : submits
    AuthService ..> AppUser : authenticates
    AppUser "1" -- "0..*" Review : writes
    Review "0..*" -- "1" Business : rates
    AppUser "1" -- "0..*" Booking : makes
    Business "1" -- "0..*" Booking : receives
    Booking "1" -- "0..*" OrderLine : includes
    Business "1" -- "0..*" MenuItem : offers
    Booking "0..*" -- "0..1" Room : reserves
    Room "1" -- "0..*" RoomBlock : has
    BusinessService ..> Room : manages
    DayPlan "1" -- "0..*" PlanStop : contains
    PlanStop "0..*" -- "0..1" Place : references
    Activity "1" -- "0..*" BestPlace : suggests
    TourismRepository ..> Place : lists
    TourismRepository ..> Activity : lists
    TourismRepository ..> TransportOption : lists
    LiveService ..> Weather : fetches
    LiveService ..> Rates : fetches
    _PhraseCardState ..> Phrase : displays
    _PhraseCardState ..> VoiceService : uses
    Business "1" -- "0..*" Room : offers
    AppUser "1" -- "0..*" Business : owns
    Place "0..*" -- "1" Tickets : has
    BusinessService ..> Booking : creates
```

| Type | Values |
| --- | --- |
| UserRole | tourist, admin, hotelOwner, restaurantOwner |
| BusinessKind | hotel, restaurant |

For example, one user can make zero or more bookings. Each booking belongs to one user.
