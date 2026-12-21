// FRONTEND – phrase coach with a fake microphone, partner dashboard,
// booking a room as a tourist, and the admin approving a partner.
import "package:material_ui/material_ui.dart";
import "package:flutter_test/flutter_test.dart";

import "package:travel_guide/data/home_content.dart";
import "package:travel_guide/services/auth_service.dart";
import "package:travel_guide/services/business_service.dart";
import "package:travel_guide/services/voice_service.dart";

import "helpers.dart";
import "partner_demo_data.dart" as demo;

class FakeVoice implements VoiceService {
  String? answer;
  final spoken = <String>[];
  bool hasArabicVoice = true;
  @override
  Future<bool> speak(String arabic) async {
    spoken.add(arabic);
    return hasArabicVoice;
  }

  @override
  Future<String?> listen() async => answer;
}

Future<void> signInAs(
  WidgetTester tester,
  String email,
  String password,
) async {
  await pumpPhone(tester, signedIn: false);
  await tester.runAsync(() => auth.signIn(email, password));
  await tester.pumpAndSettle();
}

void main() {
  late FakeVoice fake;
  setUp(() {
    auth = demo.demoAuth();
    partners = demo.sampleService();
    fake = FakeVoice();
    voice = fake;
    learnedPhrases.clear();
  });

  testWidgets("Phrase coach: listen, say it right, then a new word", (
    tester,
  ) async {
    await pumpPhone(tester);
    await tester.pumpAndSettle();
    final phrase = phraseOfTheDay(DateTime.now());

    await tapVisible(tester, find.text("Listen"));
    await tester.pumpAndSettle();
    expect(fake.spoken, [phrase.arabic]);

    fake.answer = "something else entirely";
    await tapVisible(tester, find.text("Say it"));
    await tester.pumpAndSettle();
    expect(find.textContaining("Almost!"), findsOneWidget);

    fake.answer = phrase.arabic;
    await tapVisible(tester, find.text("Say it"));
    await tester.pumpAndSettle();
    expect(find.textContaining("You said it right"), findsOneWidget);
    expect(find.textContaining("1/${phrases.length} LEARNED"), findsOneWidget);

    await tapVisible(tester, find.text("Next word"));
    await tester.pumpAndSettle();
    expect(find.text("Tap Listen, then Say it."), findsOneWidget);
    expect(find.textContaining(phrase.meaning), findsNothing);
  });

  testWidgets("Phrase coach explains when there is no microphone", (
    tester,
  ) async {
    await pumpPhone(tester);
    await tester.pumpAndSettle();
    fake.answer = null;
    await tapVisible(tester, find.text("Say it"));
    await tester.pumpAndSettle();
    expect(find.textContaining("microphone isn't available"), findsOneWidget);
  });

  testWidgets("Phrase coach explains when there is no Arabic voice", (
    tester,
  ) async {
    await pumpPhone(tester);
    await tester.pumpAndSettle();
    fake.hasArabicVoice = false;
    await tapVisible(tester, find.text("Listen"));
    await tester.pumpAndSettle();
    expect(find.textContaining("no Arabic voice"), findsOneWidget);
    fake.hasArabicVoice = true;
  });

  testWidgets("Hotel partner lands on the dashboard and accepts a booking", (
    tester,
  ) async {
    await signInAs(tester, "hotel@rafiq.app", "hotel123");
    expect(find.text("Khan Courtyard Hotel"), findsOneWidget);
    expect(find.text("Today at the front desk"), findsOneWidget);
    await tester.tap(find.widgetWithText(Tab, "Bookings"));
    await tester.pumpAndSettle();
    expect(find.text("Demo Traveler"), findsOneWidget);
    await tester.tap(find.text("Accept"));
    await tester.pumpAndSettle();
    expect(find.text("Booking confirmed"), findsOneWidget);
    await tester.tap(find.widgetWithText(Tab, "Rooms"));
    await tester.pumpAndSettle();
    expect(find.text("Mashrabiya suite"), findsOneWidget);
  });

  testWidgets("Hotel front desk: check a guest in, close a room", (
    tester,
  ) async {
    await signInAs(tester, "hotel@rafiq.app", "hotel123");
    expect(find.text("Today at the front desk"), findsOneWidget);
    expect(find.text("Omar Hassan"), findsOneWidget);
    await tapVisible(tester, find.text("Check in"));
    await tester.pumpAndSettle();
    expect(find.text("Omar Hassan checked in · Room 102"), findsOneWidget);

    await tester.tap(find.widgetWithText(Tab, "Rooms"));
    await tester.pumpAndSettle();
    expect(find.text("Tonight"), findsOneWidget);
    expect(
      find.descendant(
        of: find.byKey(const Key("unit-102")),
        matching: find.text("In room"),
      ),
      findsOneWidget,
    );
    await tapVisible(tester, find.byKey(const Key("unit-101")));
    await tester.pumpAndSettle();
    await tapVisible(tester, find.text("Close this room"));
    await tester.pumpAndSettle();
    await tester.enterText(find.byKey(const Key("blockReason")), "Leak");
    await tester.tap(find.widgetWithText(FilledButton, "Close room"));
    await tester.pumpAndSettle();
    expect(find.text("Room 101 closed"), findsOneWidget);
    expect(
      find.descendant(
        of: find.byKey(const Key("unit-101")),
        matching: find.text("Leak"),
      ),
      findsOneWidget,
    );
  });

  testWidgets("Restaurant kitchen: accept an order, mark it ready, sell out", (
    tester,
  ) async {
    await signInAs(tester, "restaurant@rafiq.app", "food1234");
    expect(find.text("Kitchen right now"), findsOneWidget);

    await tester.tap(find.widgetWithText(Tab, "Orders"));
    await tester.pumpAndSettle();
    expect(find.text("New (1)"), findsOneWidget);
    expect(find.text("Lina Haddad"), findsOneWidget);
    await tapVisible(tester, find.text("Accept").first);
    await tester.pumpAndSettle();
    await tester.tap(find.text("15 minutes"));
    await tester.pumpAndSettle();
    expect(find.text("Order accepted · ready in 15 min"), findsOneWidget);
    expect(find.text("Preparing (2)"), findsOneWidget);

    await tapVisible(tester, find.text("Mark ready"));
    await tester.pumpAndSettle();
    expect(find.text("Order ready for pickup"), findsOneWidget);
    await tapVisible(tester, find.text("Picked up"));
    await tester.pumpAndSettle();
    expect(find.text("Order picked up"), findsOneWidget);

    await tapVisible(tester, find.widgetWithText(Tab, "Menu"));
    await tester.pumpAndSettle();
    await tapVisible(tester, find.byKey(const Key("avail-dish-k-1")));
    await tester.pumpAndSettle();
    expect(find.textContaining("Sold out today"), findsOneWidget);
  });

  testWidgets("Tourist opens Hotels and books a room", (tester) async {
    await signInAs(tester, "demo@rafiq.app", "rafiq123");
    await tapVisible(tester, find.text("Hotels"));
    expect(find.text("Khan Courtyard Hotel"), findsOneWidget);
    await tapVisible(tester, find.text("Khan Courtyard Hotel"));
    await tester.scrollUntilVisible(
      find.text("Book"),
      300,
      scrollable: find.byType(Scrollable).first,
    );
    await tapVisible(tester, find.text("Book").first);
    // Pick the check-in day by typing it, then stay 2 nights.
    expect(find.text("Check-in day"), findsOneWidget);
    await tester.tap(find.byTooltip("Switch to input"));
    await tester.pumpAndSettle();
    final n = DateTime.now().add(const Duration(days: 20));
    String f(DateTime d) =>
        "${d.month.toString().padLeft(2, "0")}/${d.day.toString().padLeft(2, "0")}/${d.year}";
    await tester.enterText(find.byType(TextField).last, f(n));
    await tester.tap(find.text("OK"));
    await tester.pumpAndSettle();
    expect(find.textContaining("left for these dates"), findsOneWidget);
    await tester.tap(find.byTooltip("More nights"));
    await tester.pumpAndSettle();
    expect(find.text("2 nights"), findsOneWidget);
    await tapVisible(tester, find.text("Send booking request"));
    expect(find.text("Request sent!"), findsOneWidget);
  });

  testWidgets("Admin approves a waiting partner", (tester) async {
    await signInAs(tester, "admin@rafiq.app", "admin123");
    expect(find.text("Rihla income"), findsOneWidget);
    await tester.tap(find.widgetWithText(Tab, "Partners"));
    await tester.pumpAndSettle();
    expect(find.text("Pyramids View Inn"), findsOneWidget);
    await tester.tap(find.text("Approve"));
    await tester.pumpAndSettle();
    expect(find.text("Pyramids View Inn is live"), findsOneWidget);
  });

  testWidgets("Sign up as a restaurant owner opens the setup form", (
    tester,
  ) async {
    await pumpPhone(tester, signedIn: false);
    await tapVisible(tester, find.text("Create New Account"));
    await tester.pumpAndSettle();
    await tester.enterText(
      find.descendant(
        of: find.byKey(const Key("name")),
        matching: find.byType(TextFormField),
      ),
      "Hana Ali",
    );
    await tester.enterText(
      find.descendant(
        of: find.byKey(const Key("email")),
        matching: find.byType(TextFormField),
      ),
      "hana@food.eg",
    );
    await tester.enterText(
      find.descendant(
        of: find.byKey(const Key("password")),
        matching: find.byType(TextFormField),
      ),
      "falafel99",
    );
    await tester.enterText(
      find.descendant(
        of: find.byKey(const Key("confirm")),
        matching: find.byType(TextFormField),
      ),
      "falafel99",
    );
    await tapVisible(tester, find.text("Restaurant owner"));
    await tapVisible(tester, find.widgetWithText(FilledButton, "Sign Up"));
    expect(find.text("Add your restaurant"), findsOneWidget);
  });
}
