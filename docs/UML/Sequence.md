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
    RihlaLogin->>FirebaseAuthentication: Check the login details
    FirebaseAuthentication-->>RihlaLogin: Return the sign-in result
    deactivate FirebaseAuthentication
    alt Login accepted
        activate UserProfiles
        RihlaLogin->>UserProfiles: Look up the user’s role
        UserProfiles-->>RihlaLogin: Return the role
        deactivate UserProfiles
        RihlaLogin-->>User: Open the right screen for this role
    else Login rejected
        RihlaLogin-->>User: Explain why sign-in failed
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
    ExploreScreen->>PlaceRecords: Request the list of places
    PlaceRecords-->>ExploreScreen: Return available places
    ExploreScreen-->>Tourist: Show the list
    Tourist->>ExploreScreen: Choose a place
    activate PlaceDetailsScreen
    ExploreScreen->>PlaceDetailsScreen: Open the selected place
    deactivate ExploreScreen
    PlaceDetailsScreen-->>Tourist: Show its photos and description
    deactivate Tourist
    PlaceDetailsScreen->>PlaceRecords: Add it to recently viewed places
    PlaceRecords-->>PlaceDetailsScreen: History updated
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
    Tourist->>PlaceDetailsScreen: Tap the heart beside a place
    activate FavoritesService
    PlaceDetailsScreen->>FavoritesService: Add it if missing, remove it if saved
    activate SavedPlaces
    FavoritesService->>SavedPlaces: Save the updated list
    SavedPlaces-->>FavoritesService: List saved
    deactivate SavedPlaces
    FavoritesService-->>PlaceDetailsScreen: Return the new favorite status
    deactivate FavoritesService
    alt Place added
        PlaceDetailsScreen-->>Tourist: Show a filled heart
    else Place removed
        PlaceDetailsScreen-->>Tourist: Show an empty heart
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
    Tourist->>HotelBookingForm: Choose a room, dates and guests
    activate BookingService
    HotelBookingForm->>BookingService: Check dates, capacity and availability
    alt Valid stay and room available
        activate BookingRecords
        BookingService->>BookingRecords: Save the booking and total price
        BookingRecords-->>BookingService: Booking saved
        deactivate BookingRecords
        BookingService-->>HotelBookingForm: Return the booking details
        HotelBookingForm-->>Tourist: Show the stay dates and total
    else Room full or details invalid
        BookingService-->>HotelBookingForm: Explain why the booking failed
        HotelBookingForm-->>Tourist: Show what needs to change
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
    Tourist->>ReservationForm: Choose a time and party size
    activate BookingService
    ReservationForm->>BookingService: Check time, party size and tables
    alt Request valid and table free
        activate ReservationRecords
        BookingService->>ReservationRecords: Save the table reservation
        ReservationRecords-->>BookingService: Reservation saved
        deactivate ReservationRecords
        BookingService-->>ReservationForm: Return the reservation details
        ReservationForm-->>Tourist: Show the time and party size
    else No table or invalid request
        BookingService-->>ReservationForm: Return the reason
        ReservationForm-->>Tourist: Explain why no table was booked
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
    Tourist->>ReportScreen: Describe the incident and tap Send
    alt Description provided
        activate ReportService
        ReportScreen->>ReportService: Submit the incident details
        activate ReportRecords
        ReportService->>ReportRecords: Save the report with a case number
        ReportRecords-->>ReportService: Report saved
        deactivate ReportRecords
        ReportService-->>ReportScreen: Return the case number
        deactivate ReportService
        ReportScreen-->>Tourist: Show the case number
    else Description missing
        ReportScreen-->>Tourist: Ask what happened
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
    BusinessOwner->>RegistrationForm: Submit the business details
    activate BusinessService
    RegistrationForm->>BusinessService: Check details and owner eligibility
    alt Eligible new business
        activate BusinessRecords
        BusinessService->>BusinessRecords: Save as pending approval
        BusinessRecords-->>BusinessService: Business saved
        deactivate BusinessRecords
        BusinessService-->>RegistrationForm: Return the pending status
        RegistrationForm-->>BusinessOwner: Show that approval is still needed
    else Invalid or duplicate entry
        BusinessService-->>RegistrationForm: Explain why registration failed
        RegistrationForm-->>BusinessOwner: Show the reason to the owner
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
    Admin->>NewPlaceForm: Enter the attraction details and save
    alt Required details complete
        activate PlaceService
        NewPlaceForm->>PlaceService: Create the attraction
        activate PlaceRecords
        PlaceService->>PlaceRecords: Save the new place
        PlaceRecords-->>PlaceService: Place saved
        deactivate PlaceRecords
        PlaceService-->>NewPlaceForm: Confirm the place was added
        deactivate PlaceService
        NewPlaceForm-->>Admin: Return to the admin screen
    else Required details missing
        NewPlaceForm-->>Admin: Highlight the fields to complete
    end
    deactivate NewPlaceForm
    deactivate Admin
```

If a required field is empty, the admin can fix it before Rihla saves the attraction.
