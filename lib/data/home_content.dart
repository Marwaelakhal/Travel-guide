// BACKEND 1 – extra content for the Home page: one-day plans, festivals,
// Arabic phrases and safety tips. Kept as data so it can move to the
// database later like the places.

class PlanStop {
  final String time;
  final String text;
  final String? placeId;
  const PlanStop(this.time, this.text, [this.placeId]);
}

class DayPlan {
  final String title;
  final String city;
  final String photoKey;
  final List<PlanStop> stops;
  const DayPlan(this.title, this.city, this.photoKey, this.stops);
}

const dayPlans = [
  DayPlan("Giza in one day", "Giza", "pyramids", [
    PlanStop(
      "7:00",
      "Pyramids of Giza – arrive at opening, fewer crowds",
      "giza-pyramids",
    ),
    PlanStop("12:30", "Lunch break – koshary nearby"),
    PlanStop(
      "14:00",
      "Grand Egyptian Museum – Tutankhamun's treasures",
      "giza-gem",
    ),
    PlanStop("18:00", "Wed and Sat the museum stays open until 9 PM"),
  ]),
  DayPlan("Islamic Cairo walk", "Cairo", "muizz", [
    PlanStop(
      "9:00",
      "Saladin Citadel and the Muhammad Ali Mosque",
      "cairo-citadel",
    ),
    PlanStop(
      "13:00",
      "Al-Muizz Street – medieval mosques and madrasas",
      "cairo-muizz",
    ),
    PlanStop(
      "16:00",
      "Khan El Khalili bazaar and a mint tea",
      "cairo-khan-el-khalili",
    ),
    PlanStop(
      "18:00",
      "Sunset over Cairo from Al-Azhar Park",
      "cairo-azhar-park",
    ),
  ]),
  DayPlan("Luxor East Bank", "Luxor", "karnak", [
    PlanStop(
      "6:00",
      "Karnak Temple – the Great Hypostyle Hall",
      "luxor-karnak",
    ),
    PlanStop("12:00", "Rest during the midday heat"),
    PlanStop("18:00", "Luxor Temple lit up at night", "luxor-temple"),
  ]),
  DayPlan("Aswan and the Nile", "Aswan", "felucca", [
    PlanStop(
      "8:00",
      "Philae Temple – short boat ride to the island",
      "aswan-philae",
    ),
    PlanStop("11:00", "The Unfinished Obelisk", "aswan-unfinished-obelisk"),
    PlanStop("16:00", "Felucca ride at sunset"),
    PlanStop("18:00", "Dinner in a Nubian village", "aswan-nubian-village"),
  ]),
];

class Festival {
  final String name;
  final String when;
  final String where;
  final String about;
  const Festival(this.name, this.when, this.where, this.about);
}

const festivals = [
  Festival(
    "Abu Simbel Sun Festival",
    "22 February and 22 October",
    "Abu Simbel, south of Aswan",
    "At sunrise the sun lights up the statues deep inside Ramesses II's temple.",
  ),
  Festival(
    "Ramadan nights",
    "The holy month (dates change every year)",
    "Al-Muizz Street and Al-Hussein, Cairo",
    "Lanterns, late-night food and Tanoura shows after iftar.",
  ),
  Festival(
    "Coptic Christmas",
    "7 January",
    "Coptic Cairo",
    "Midnight mass at the old churches of Coptic Cairo.",
  ),
  Festival(
    "Sham El-Nessim",
    "The Monday after Coptic Easter (spring)",
    "All over Egypt",
    "An ancient spring festival: families picnic in parks and by the Nile.",
  ),
];

class Phrase {
  final String arabic;
  final String sayIt;
  final String meaning;
  const Phrase(this.arabic, this.sayIt, this.meaning);
}

const phrases = [
  Phrase("شكراً", "Shukran", "Thank you"),
  Phrase("من فضلك", "Min fadlak", "Please"),
  Phrase("بكام؟", "Bikam?", "How much is it?"),
  Phrase("السلام عليكم", "As-salamu alaykum", "Hello (peace be upon you)"),
  Phrase("مع السلامة", "Ma'a as-salama", "Goodbye"),
  Phrase("لا شكراً", "La, shukran", "No, thank you"),
  Phrase("فين الحمام؟", "Fein el-hammam?", "Where is the bathroom?"),
  Phrase("ممكن الحساب؟", "Mumkin el-hesab?", "The bill, please"),
  Phrase("جميل جداً", "Gamil giddan", "Very beautiful"),
  Phrase("أيوه", "Aywa", "Yes"),
  Phrase("صباح الخير", "Sabah el-kheir", "Good morning"),
  Phrase("مساء الخير", "Masa' el-kheir", "Good evening"),
  Phrase("إزيك؟", "Ezzayak?", "How are you?"),
  Phrase("الحمد لله", "El-hamdu lillah", "I'm fine, thank God"),
  Phrase("غالي قوي", "Ghali awi", "That's too expensive"),
  Phrase("مية", "Mayya", "Water"),
  Phrase("أكل", "Akl", "Food"),
  Phrase("يمين", "Yemeen", "Right"),
  Phrase("شمال", "Shemal", "Left"),
  Phrase("على طول", "Ala tool", "Straight ahead"),
];

/// A different phrase each day of the year.
Phrase phraseOfTheDay(DateTime day) =>
    phrases[(day.difference(DateTime(day.year)).inDays) % phrases.length];

/// Phrases the tourist has already said correctly (by index in [phrases]).
final learnedPhrases = <int>{};

/// The next phrase to practise after [current]: the first one not learned yet.
int nextPhraseIndex(int current) {
  for (var step = 1; step <= phrases.length; step++) {
    final i = (current + step) % phrases.length;
    if (!learnedPhrases.contains(i)) return i;
  }
  return (current + 1) % phrases.length;
}

const safetyTips = [
  "Tourist Police: 126 · Ambulance: 123 – free from any phone.",
  "Agree on the price before a taxi, camel or boat ride.",
  "Buy tickets on the official sites to avoid fake sellers.",
  "Carry water and sunscreen – midday sun is strong most of the year.",
  "Dress modestly (shoulders and knees covered) in mosques and churches.",
];
