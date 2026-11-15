// Data models for Rafiq.
// Every model has fromJson / toJson so the SAME classes work later
// with a database (Firebase / Supabase / your own API).

enum City { cairo, giza, alexandria, luxor, aswan }

extension CityInfo on City {
  String get label => const {
    City.cairo: "Cairo",
    City.giza: "Giza",
    City.alexandria: "Alexandria",
    City.luxor: "Luxor",
    City.aswan: "Aswan",
  }[this]!;

  String get tagline => const {
    City.cairo: "The city of a thousand minarets",
    City.giza: "Home of the Great Pyramids",
    City.alexandria: "The pearl of the Mediterranean",
    City.luxor: "Capital of Ancient Egypt - East & West Banks",
    City.aswan: "City of peace and nature",
  }[this]!;

  String get emoji => const {
    City.cairo: "🕌",
    City.giza: "🔺",
    City.alexandria: "🌊",
    City.luxor: "🏛️",
    City.aswan: "⛵",
  }[this]!;

  static City fromName(String name) =>
      City.values.firstWhere((c) => c.name == name, orElse: () => City.cairo);
}

class Tickets {
  final String? foreigners;
  final String? foreignersStudent;
  final String? egyptians;
  final String? egyptiansStudent;
  final String? note;

  const Tickets({
    this.foreigners,
    this.foreignersStudent,
    this.egyptians,
    this.egyptiansStudent,
    this.note,
  });

  bool get isEmpty => foreigners == null && egyptians == null && note == null;

  factory Tickets.fromJson(Map<String, dynamic> j) => Tickets(
    foreigners: j["foreigners"],
    foreignersStudent: j["foreignersStudent"],
    egyptians: j["egyptians"],
    egyptiansStudent: j["egyptiansStudent"],
    note: j["note"],
  );

  Map<String, dynamic> toJson() => {
    "foreigners": foreigners,
    "foreignersStudent": foreignersStudent,
    "egyptians": egyptians,
    "egyptiansStudent": egyptiansStudent,
    "note": note,
  };
}

class Place {
  final String id;
  final String name;
  final City city;
  final String category;
  final String emoji;
  final String about;
  final String? area;
  final String? metro;
  final String? openingHours;
  final String? bestTime;
  final Tickets tickets;
  final String? bookingUrl;
  final String? bookingLabel;
  final String? mapUrl;

  /// Photo of the place (web link). null -> the emoji is shown instead.
  final String? imageUrl;

  /// Who took the photo + license, shown under it (required by CC licenses).
  final String? imageCredit;
  final List<String> highlights;
  final List<String> facilities;
  final List<String> tips;

  const Place({
    required this.id,
    required this.name,
    required this.city,
    required this.category,
    required this.emoji,
    required this.about,
    this.area,
    this.metro,
    this.openingHours,
    this.bestTime,
    this.tickets = const Tickets(),
    this.bookingUrl,
    this.bookingLabel,
    this.mapUrl,
    this.imageUrl,
    this.imageCredit,
    this.highlights = const [],
    this.facilities = const [],
    this.tips = const [],
  });

  factory Place.fromJson(Map<String, dynamic> j) => Place(
    id: j["id"],
    name: j["name"],
    city: CityInfo.fromName(j["city"]),
    category: j["category"],
    emoji: j["emoji"] ?? "📍",
    about: j["about"],
    area: j["area"],
    metro: j["metro"],
    openingHours: j["openingHours"],
    bestTime: j["bestTime"],
    tickets: j["tickets"] == null
        ? const Tickets()
        : Tickets.fromJson(Map<String, dynamic>.from(j["tickets"])),
    bookingUrl: j["bookingUrl"],
    bookingLabel: j["bookingLabel"],
    mapUrl: j["mapUrl"],
    imageUrl: j["imageUrl"],
    imageCredit: j["imageCredit"],
    highlights: List<String>.from(j["highlights"] ?? const []),
    facilities: List<String>.from(j["facilities"] ?? const []),
    tips: List<String>.from(j["tips"] ?? const []),
  );

  Map<String, dynamic> toJson() => {
    "id": id,
    "name": name,
    "city": city.name,
    "category": category,
    "emoji": emoji,
    "about": about,
    "area": area,
    "metro": metro,
    "openingHours": openingHours,
    "bestTime": bestTime,
    "tickets": tickets.toJson(),
    "bookingUrl": bookingUrl,
    "bookingLabel": bookingLabel,
    "mapUrl": mapUrl,
    "imageUrl": imageUrl,
    "imageCredit": imageCredit,
    "highlights": highlights,
    "facilities": facilities,
    "tips": tips,
  };
}

class BestPlace {
  final String name;
  final String note;
  const BestPlace(this.name, this.note);

  factory BestPlace.fromJson(Map<String, dynamic> j) =>
      BestPlace(j["name"], j["note"]);
  Map<String, dynamic> toJson() => {"name": name, "note": note};
}

class Activity {
  final String id;
  final String title;
  final String category;
  final String emoji;
  final String description;
  final List<BestPlace> bestPlaces;
  final String aiTip;
  final List<String> extras; // e.g. dishes to try
  final String? extrasTitle;

  const Activity({
    required this.id,
    required this.title,
    required this.category,
    required this.emoji,
    required this.description,
    required this.bestPlaces,
    required this.aiTip,
    this.extras = const [],
    this.extrasTitle,
  });

  factory Activity.fromJson(Map<String, dynamic> j) => Activity(
    id: j["id"],
    title: j["title"],
    category: j["category"],
    emoji: j["emoji"] ?? "✨",
    description: j["description"],
    bestPlaces: (j["bestPlaces"] as List? ?? const [])
        .map((e) => BestPlace.fromJson(Map<String, dynamic>.from(e)))
        .toList(),
    aiTip: j["aiTip"] ?? "",
    extras: List<String>.from(j["extras"] ?? const []),
    extrasTitle: j["extrasTitle"],
  );

  Map<String, dynamic> toJson() => {
    "id": id,
    "title": title,
    "category": category,
    "emoji": emoji,
    "description": description,
    "bestPlaces": bestPlaces.map((e) => e.toJson()).toList(),
    "aiTip": aiTip,
    "extras": extras,
    "extrasTitle": extrasTitle,
  };
}

class TransportOption {
  final String id;
  final String title;
  final String emoji;
  final String description;
  final String? duration;
  final String? bookingUrl;
  final String? mapUrl;

  const TransportOption({
    required this.id,
    required this.title,
    required this.emoji,
    required this.description,
    this.duration,
    this.bookingUrl,
    this.mapUrl,
  });

  factory TransportOption.fromJson(Map<String, dynamic> j) => TransportOption(
    id: j["id"],
    title: j["title"],
    emoji: j["emoji"] ?? "🚆",
    description: j["description"],
    duration: j["duration"],
    bookingUrl: j["bookingUrl"],
    mapUrl: j["mapUrl"],
  );

  Map<String, dynamic> toJson() => {
    "id": id,
    "title": title,
    "emoji": emoji,
    "description": description,
    "duration": duration,
    "bookingUrl": bookingUrl,
    "mapUrl": mapUrl,
  };
}
