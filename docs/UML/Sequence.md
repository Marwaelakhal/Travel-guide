# Rihla Sequence Diagrams

## 1. Logging in

```mermaid
%%{init: {"sequence": {"mirrorActors": false}}}%%
sequenceDiagram
    actor User as User
    participant RihlaLogin as Rihla login
    participant FirebaseAuthentication as Firebase Authentication
    participant UserProfiles as User profiles
    activate User
    activate RihlaLogin
    User->>RihlaLogin: Enter email and password
    activate FirebaseAuthentication
    RihlaLogin->>FirebaseAuthentication: Validate credentials
    FirebaseAuthentication-->>RihlaLogin: Return authentication result
    deactivate FirebaseAuthentication
    alt Login accepted
        activate UserProfiles
        RihlaLogin->>UserProfiles: Retrieve user role
        UserProfiles-->>RihlaLogin: Return user role
        deactivate UserProfiles
        RihlaLogin-->>User: Display role-based dashboard
    else Login rejected
        RihlaLogin-->>User: Display error message
    end
    deactivate RihlaLogin
    deactivate User
```

For example, a tourist sees the home screen after login. An admin sees the dashboard.

## 2. Exploring places

```mermaid
%%{init: {"sequence": {"mirrorActors": false}}}%%
sequenceDiagram
    actor Tourist as Tourist
    participant ExploreScreen as Explore screen
    participant PlaceDetailsScreen as Place details screen
    participant PlaceRecords as Place records
    activate Tourist
    activate ExploreScreen
    Tourist->>ExploreScreen: Open Explore
    activate PlaceRecords
    ExploreScreen->>PlaceRecords: Request place list
    PlaceRecords-->>ExploreScreen: Return available places
    ExploreScreen-->>Tourist: Display place list
    Tourist->>ExploreScreen: Select a place
    activate PlaceDetailsScreen
    ExploreScreen->>PlaceDetailsScreen: Open place details
    deactivate ExploreScreen
    PlaceDetailsScreen-->>Tourist: Display photos and description
    deactivate Tourist
    PlaceDetailsScreen->>PlaceRecords: Update viewing history
    PlaceRecords-->>PlaceDetailsScreen: Confirm history update
    deactivate PlaceRecords
    deactivate PlaceDetailsScreen
```

If you open the Pyramids of Giza, Rihla shows the details and remembers your visit to that page.

## 3. Saving or removing a favorite

```mermaid
%%{init: {"sequence": {"mirrorActors": false}}}%%
sequenceDiagram
    actor Tourist as Tourist
    participant PlaceDetailsScreen as Place details screen
    participant FavoritesService as Favorites service
    participant SavedPlaces as Saved places
    activate Tourist
    activate PlaceDetailsScreen
    Tourist->>PlaceDetailsScreen: Tap the heart icon
    activate FavoritesService
    PlaceDetailsScreen->>FavoritesService: Toggle favorite status
    activate SavedPlaces
    FavoritesService->>SavedPlaces: Save updated favorites
    SavedPlaces-->>FavoritesService: Confirm update
    deactivate SavedPlaces
    FavoritesService-->>PlaceDetailsScreen: Return favorite status
    deactivate FavoritesService
    alt Place added
        PlaceDetailsScreen-->>Tourist: Display filled heart
    else Place removed
        PlaceDetailsScreen-->>Tourist: Display empty heart
    end
    deactivate PlaceDetailsScreen
    deactivate Tourist
```

Tap the heart once to save a place. Tap it again to remove it from your favorites.

## 4. Booking a hotel room

```mermaid
%%{init: {"sequence": {"mirrorActors": false}}}%%
sequenceDiagram
    actor Tourist as Tourist
    participant HotelBookingForm as Hotel booking form
    participant BookingService as Booking service
    participant BookingRecords as Booking records
    activate Tourist
    activate HotelBookingForm
    Tourist->>HotelBookingForm: Select room, dates and guests
    activate BookingService
    HotelBookingForm->>BookingService: Validate stay and check availability
    alt Valid stay and room available
        activate BookingRecords
        BookingService->>BookingRecords: Save booking and total price
        BookingRecords-->>BookingService: Confirm booking saved
        deactivate BookingRecords
        BookingService-->>HotelBookingForm: Return booking details
        HotelBookingForm-->>Tourist: Display dates and total price
    else Room full or details invalid
        BookingService-->>HotelBookingForm: Return booking error
        HotelBookingForm-->>Tourist: Display error message
    end
    deactivate BookingService
    deactivate HotelBookingForm
    deactivate Tourist
```

If the hotel has no rooms left for your dates, Rihla explains why and saves no booking.

## 5. Reserving a restaurant table

```mermaid
%%{init: {"sequence": {"mirrorActors": false}}}%%
sequenceDiagram
    actor Tourist as Tourist
    participant ReservationForm as Reservation form
    participant BookingService as Booking service
    participant ReservationRecords as Reservation records
    activate Tourist
    activate ReservationForm
    Tourist->>ReservationForm: Select time and party size
    activate BookingService
    ReservationForm->>BookingService: Check time, group size and tables
    alt Request valid and table free
        activate ReservationRecords
        BookingService->>ReservationRecords: Save table reservation
        ReservationRecords-->>BookingService: Confirm reservation saved
        deactivate ReservationRecords
        BookingService-->>ReservationForm: Return reservation details
        ReservationForm-->>Tourist: Display time and party size
    else No table or invalid request
        BookingService-->>ReservationForm: Return reservation error
        ReservationForm-->>Tourist: Display error message
    end
    deactivate BookingService
    deactivate ReservationForm
    deactivate Tourist
```

If all tables are taken at 7 pm, the tourist can try another time.

## 6. Sending a written SOS report

```mermaid
%%{init: {"sequence": {"mirrorActors": false}}}%%
sequenceDiagram
    actor Tourist as Tourist
    participant ReportScreen as Report screen
    participant ReportService as Report service
    participant ReportRecords as Report records
    activate Tourist
    activate ReportScreen
    Tourist->>ReportScreen: Enter description and submit
    alt Description provided
        activate ReportService
        ReportScreen->>ReportService: Submit incident report
        activate ReportRecords
        ReportService->>ReportRecords: Save report and case number
        ReportRecords-->>ReportService: Confirm report saved
        deactivate ReportRecords
        ReportService-->>ReportScreen: Return case number
        deactivate ReportService
        ReportScreen-->>Tourist: Display case number
    else Description missing
        ReportScreen-->>Tourist: Request incident description
    end
    deactivate ReportScreen
    deactivate Tourist
```

The case number identifies the written report. Holding the SOS button starts a separate phone call.

## 7. Registering a hotel or restaurant

```mermaid
%%{init: {"sequence": {"mirrorActors": false}}}%%
sequenceDiagram
    actor BusinessOwner as Business owner
    participant RegistrationForm as Registration form
    participant BusinessService as Business service
    participant BusinessRecords as Business records
    activate BusinessOwner
    activate RegistrationForm
    BusinessOwner->>RegistrationForm: Submit business details
    activate BusinessService
    RegistrationForm->>BusinessService: Validate business and owner
    alt Eligible new business
        activate BusinessRecords
        BusinessService->>BusinessRecords: Save registration as pending
        BusinessRecords-->>BusinessService: Confirm registration saved
        deactivate BusinessRecords
        BusinessService-->>RegistrationForm: Return approval status
        RegistrationForm-->>BusinessOwner: Display pending approval status
    else Invalid or duplicate entry
        BusinessService-->>RegistrationForm: Return registration error
        RegistrationForm-->>BusinessOwner: Display error message
    end
    deactivate BusinessService
    deactivate RegistrationForm
    deactivate BusinessOwner
```

A saved registration is still waiting for approval. The business is not yet visible to tourists.

## 8. Adding a tourist attraction

```mermaid
%%{init: {"sequence": {"mirrorActors": false}}}%%
sequenceDiagram
    actor Admin as Admin
    participant NewPlaceForm as New place form
    participant PlaceService as Place service
    participant PlaceRecords as Place records
    activate Admin
    activate NewPlaceForm
    Admin->>NewPlaceForm: Submit attraction details
    alt Required details complete
        activate PlaceService
        NewPlaceForm->>PlaceService: Create attraction
        activate PlaceRecords
        PlaceService->>PlaceRecords: Save attraction details
        PlaceRecords-->>PlaceService: Confirm attraction saved
        deactivate PlaceRecords
        PlaceService-->>NewPlaceForm: Confirm attraction added
        deactivate PlaceService
        NewPlaceForm-->>Admin: Return to admin screen
    else Required details missing
        NewPlaceForm-->>Admin: Highlight missing fields
    end
    deactivate NewPlaceForm
    deactivate Admin
```

If a required field is empty, the admin can fix it before Rihla saves the attraction.
