// ============================================================
//  RAFIQ - built-in data (prototype version)
//  Later this same data lives in the database / JSON file
//  (see database_starter/ folder). Edit here to change the app.
// ============================================================

import "../models/models.dart";
import "culture_places.dart" show culturePlaces;

const String egyMonuments = "https://egymonuments.com";
const String touristPoliceNumber = "126";
const String bestTimeToVisit =
    "October to May is the best period to enjoy mild weather and Nile cruises.";

String mapsSearch(String q) =>
    "https://www.google.com/maps/search/?api=1&query=${Uri.encodeComponent(q)}";

const _checkLive = Tickets(note: "Check the live price before you go.");

final List<Place> _basePlaces = [
  // ---------------------------------------------------------- GIZA
  const Place(
    id: "giza-pyramids",
    imageUrl:
        "https://upload.wikimedia.org/wikipedia/commons/thumb/9/96/Pyramids_of_the_Giza_Necropolis.jpg/960px-Pyramids_of_the_Giza_Necropolis.jpg",
    imageCredit: "Photo: KennyOMG · CC BY-SA 4.0, via Wikimedia Commons",
    name: "The Great Pyramids of Giza",
    city: City.giza,
    category: "History",
    emoji: "🔺",
    about:
        "Among the most famous historical landmarks in the world. Located on the Giza Plateau, they were built over 4,500 years ago as tombs for ancient Egyptian pharaohs.",
    area: "Giza, Al Haram",
    openingHours: "Generally 7:00 AM – 4:00 PM",
    bestTime: "Early morning, especially during cooler months",
    tickets: Tickets(
      note:
          "Book online on the official site. Entrance: Giza Plateau main visitor entrance.",
    ),
    bookingUrl: egyMonuments,
    bookingLabel: "Official online booking",
    mapUrl: "https://maps.app.goo.gl/pwj7mdpXfacrvm3dA?g_st=ic",
    highlights: [
      "The Great Pyramid of Khufu",
      "The Pyramid of Khafre",
      "The Pyramid of Menkaure",
    ],
    facilities: [
      "Parking",
      "Restrooms",
      "Visitor services",
      "Guided tours",
      "Souvenir shops",
    ],
    tips: [
      "Wear comfortable walking shoes.",
      "Bring water, sunscreen and a hat.",
      "Consider hiring a licensed tour guide.",
    ],
  ),
  const Place(
    id: "giza-gem",
    imageUrl:
        "https://upload.wikimedia.org/wikipedia/commons/thumb/6/60/Grand_Egyptian_Museum.jpg/960px-Grand_Egyptian_Museum.jpg",
    imageCredit:
        "Photo: Mohamed abdelzaher · CC BY-SA 4.0, via Wikimedia Commons",
    name: "The Grand Egyptian Museum",
    city: City.giza,
    category: "Museum",
    emoji: "🏛️",
    about:
        "One of the largest museums in the world dedicated to a single civilization, located near the Pyramids. It displays thousands of artifacts, including the treasures of King Tutankhamun. Explore the Main Galleries, the Grand Hall, the Grand Staircase and Khufu's Boats Museum. Its modern design combines ancient heritage with contemporary technology.",
    area: "El Remaya Square, Giza",
    openingHours:
        "Sun, Mon, Tue, Thu, Fri: 9:00 AM – 6:00 PM\nWed & Sat: 9:00 AM – 9:00 PM",
    tickets: Tickets(
  foreigners: "600 EGP",
  foreignersStudent: "300 EGP",
  egyptians: "40 EGP",
  egyptiansStudent: "20 EGP",
),
    bookingUrl: "https://tickets.gem.eg/",
    bookingLabel: "Official GEM tickets",
    mapUrl: "https://maps.app.goo.gl/81w6LRKc44u6ifMZ8?g_st=ic",
    highlights: [
      "Tutankhamun treasures",
      "The Grand Hall",
      "The Grand Staircase",
      "Khufu's Boats Museum",
    ],
    facilities: [
      "Restaurants",
      "Cafés",
      "Gift shops",
      "Restrooms",
      "Gardens",
      "Guided tours",
      "Visitor services",
    ],
  ),

  // ---------------------------------------------------------- CAIRO
  Place(
    id: "cairo-egyptian-museum",
    imageUrl:
        "https://upload.wikimedia.org/wikipedia/commons/thumb/3/33/1897_bis_1902_wurde_das_%C3%84gyptische_Museum_in_Kairo_gebaut._04.jpg/960px-1897_bis_1902_wurde_das_%C3%84gyptische_Museum_in_Kairo_gebaut._04.jpg",
    imageCredit:
        "Photo: Holger Uwe Schmitt · CC BY-SA 4.0, via Wikimedia Commons",
    name: "Egyptian Museum – Tahrir",
    city: City.cairo,
    category: "Museum",
    emoji: "🏺",
    about:
        "One of the most famous museums in Egypt, with a large collection of ancient artifacts: statues, jewelry, coffins and objects from different pharaonic periods. Ideal for anyone interested in ancient Egyptian history.",
    area: "Downtown Cairo",
    metro: "Sadat Station (Lines 1 & 2)",
    tickets: Tickets(
      foreigners: "550 EGP",
      foreignersStudent: "275 EGP",
      egyptians: "30 EGP",
      egyptiansStudent: "10 EGP",
    ),
    bookingUrl: egyMonuments,
    mapUrl: mapsSearch("Egyptian Museum Tahrir Square Cairo"),
  ),
  Place(
    id: "cairo-khan-el-khalili",
    imageUrl:
        "https://upload.wikimedia.org/wikipedia/commons/thumb/7/74/%D8%AE%D8%A7%D9%86_%D8%A7%D9%84%D8%AE%D9%84%D9%8A%D9%84%D9%8A_1.jpg/960px-%D8%AE%D8%A7%D9%86_%D8%A7%D9%84%D8%AE%D9%84%D9%8A%D9%84%D9%8A_1.jpg",
    imageCredit: "Photo: Heba otefy · CC BY-SA 4.0, via Wikimedia Commons",
    name: "Khan El Khalili Bazaar",
    city: City.cairo,
    category: "Market",
    emoji: "🏮",
    about:
        "One of the oldest and most famous traditional markets in Cairo. Explore narrow historic streets, buy handmade souvenirs, lanterns, jewelry, spices and gifts, and relax in traditional cafés like the famous El Fishawy Café.",
    area: "Islamic Cairo",
    metro: "Bab El Shaaria Station (Line 3)",
    tickets: const Tickets(note: "Free to walk around."),
    mapUrl: mapsSearch("Khan El Khalili Cairo"),
    tips: const ["Bargaining is normal – start around half the first price."],
  ),
  Place(
    id: "cairo-citadel",
    imageUrl:
        "https://upload.wikimedia.org/wikipedia/commons/thumb/9/93/Flickr_-_HuTect_ShOts_-_Citadel_of_Salah_El.Din_and_Masjid_Muhammad_Ali_%D9%82%D9%84%D8%B9%D8%A9_%D8%B5%D9%84%D8%A7%D8%AD_%D8%A7%D9%84%D8%AF%D9%8A%D9%86_%D8%A7%D9%84%D8%A3%D9%8A%D9%88%D8%A8%D9%8A_%D9%88%D9%85%D8%B3%D8%AC%D8%AF_%D9%85%D8%AD%D9%85%D8%AF_%D8%B9%D9%84%D9%8A_-_Cairo_-_Egypt_-_17_04_2010_%284%29.jpg/960px-thumbnail.jpg",
    imageCredit: "Photo: Ahmed Al.Badawy · CC BY-SA 2.0, via Wikimedia Commons",
    name: "Cairo Citadel (Saladin Citadel)",
    city: City.cairo,
    category: "History",
    emoji: "🏰",
    about:
        "A historic fortress built by Saladin in the 12th century and one of Cairo's most important landmarks. Visit the famous Mosque of Muhammad Ali, historical buildings and enjoy panoramic views of Cairo.",
    area: "Islamic Cairo",
    metro: "El-Malek El-Saleh Station (Line 1), then a taxi",
    tickets: Tickets(
      foreigners: "550 EGP",
      foreignersStudent: "275 EGP",
      egyptians: "60 EGP",
      egyptiansStudent: "30 EGP",
    ),
    bookingUrl: egyMonuments,
    mapUrl: mapsSearch("Saladin Citadel Cairo"),
  ),
  Place(
    id: "cairo-hanging-church",
    imageUrl:
        "https://upload.wikimedia.org/wikipedia/commons/thumb/3/3d/Kairo_Hanging_Church_BW_1.jpg/960px-Kairo_Hanging_Church_BW_1.jpg",
    imageCredit: "Photo: Berthold Werner · CC BY-SA 3.0, via Wikimedia Commons",
    name: "The Hanging Church",
    city: City.cairo,
    category: "Religious",
    emoji: "⛪",
    about:
        "One of the oldest and most important churches in Egypt, famous for its unique architecture, wooden ceiling and icons. The surrounding Coptic Cairo area has several historic churches and religious landmarks.",
    area: "Old Cairo (Coptic Cairo)",
    metro: "Mar Girgis Station (Line 1)",
    tickets: const Tickets(note: "Free entry. Dress modestly."),
    mapUrl: mapsSearch("The Hanging Church Coptic Cairo"),
  ),
  Place(
    id: "cairo-nmec",
    imageUrl:
        "https://upload.wikimedia.org/wikipedia/commons/thumb/c/c2/NMEC-MainEntrance.jpg/960px-NMEC-MainEntrance.jpg",
    imageCredit: "Photo: Roland Unger · CC BY-SA 4.0, via Wikimedia Commons",
    name: "National Museum of Egyptian Civilization",
    city: City.cairo,
    category: "Museum",
    emoji: "👑",
    about:
        "Presents Egypt's history from prehistoric times through ancient, Islamic and modern periods. Its most famous attraction is the Royal Mummies Hall with the mummies of ancient kings and queens.",
    area: "Fustat, Old Cairo",
    metro: "Mar Girgis Station (Line 1), then a short walk or ride",
    tickets: Tickets(
  foreigners: "550 EGP",
  foreignersStudent: "275 EGP",
  egyptians: "30 EGP",
  egyptiansStudent: "10 EGP",
),
    bookingUrl: "https://nmec.gov.eg",
    mapUrl: mapsSearch("National Museum of Egyptian Civilization"),
    highlights: const ["Royal Mummies Hall"],
  ),
  Place(
    id: "cairo-azhar-park",
    imageUrl:
        "https://upload.wikimedia.org/wikipedia/commons/thumb/e/e7/Azhar_Park_Cairo_View.jpg/960px-Azhar_Park_Cairo_View.jpg",
    imageCredit: "Photo: Yasser Nazmi · CC BY-SA 3.0, via Wikimedia Commons",
    name: "Al-Azhar Park",
    city: City.cairo,
    category: "Nature",
    emoji: "🌳",
    about:
        "A beautiful green space in the heart of historic Cairo with gardens, walking paths, restaurants and great views of the city's historic mosques and skyline. Perfect for relaxing and watching the sunset.",
    area: "El-Darb El-Ahmar",
    metro: "Bab El Shaaria Station (Line 3), then walk or ride",
    tickets: Tickets(
    foreigners: "50 EGP",
  egyptians: "30 EGP",
  egyptiansStudent: "20 EGP",
  note: "Egyptians pay 50 EGP on Fridays, Saturdays and holidays.",
),
    mapUrl: mapsSearch("Al-Azhar Park Cairo"),
  ),
  Place(
    id: "cairo-muizz",
    imageUrl:
        "https://upload.wikimedia.org/wikipedia/commons/thumb/3/3a/Cairo%2C_madrasa_del_sultano_qalaun%2C_02.JPG/960px-Cairo%2C_madrasa_del_sultano_qalaun%2C_02.JPG",
    imageCredit: "Photo: Sailko · CC BY 3.0, via Wikimedia Commons",
    name: "Al-Muizz Street",
    city: City.cairo,
    category: "History",
    emoji: "🕌",
    about:
        "One of the most beautiful historical streets in Cairo, famous for medieval Islamic architecture, historic mosques and traditional houses. Great for walking, photography and shopping.",
    area: "Islamic Cairo",
    metro: "Bab El Shaaria Station (Line 3)",
    tickets: const Tickets(
      note: "Street is free. Some buildings need a ticket.",
    ),
    mapUrl: mapsSearch("Al-Muizz Street Cairo"),
  ),
  Place(
    id: "cairo-tower",
    imageUrl:
        "https://upload.wikimedia.org/wikipedia/commons/thumb/8/83/Cairo_Tower_%2814795997855%29.jpg/960px-Cairo_Tower_%2814795997855%29.jpg",
    imageCredit: "Photo: Jorge Láscar · CC BY 2.0, via Wikimedia Commons",
    name: "Cairo Tower",
    city: City.cairo,
    category: "Sightseeing",
    emoji: "🗼",
    about:
        "One of the most recognizable landmarks in Egypt. Its observation deck gives panoramic views of Cairo and the Nile – very popular for photography.",
    area: "Zamalek, Gezira Island",
    metro: "Opera Station (Line 2)",
    tickets: Tickets(
    foreigners: "340 EGP",
    foreignersStudent: "170 EGP",
    egyptians: "20 EGP",
    egyptiansStudent: "10 EGP",
    ),
    mapUrl: mapsSearch("Cairo Tower"),
  ),
  Place(
    id: "cairo-islamic-art",
    imageUrl:
        "https://upload.wikimedia.org/wikipedia/commons/thumb/d/da/GD-EG-Caire-Mus%C3%A9eIslam001.JPG/960px-GD-EG-Caire-Mus%C3%A9eIslam001.JPG",
    imageCredit:
        "Photo: Wikimedia Commons · CC BY-SA 2.5, via Wikimedia Commons",
    name: "Museum of Islamic Art",
    city: City.cairo,
    category: "Museum",
    emoji: "📜",
    about:
        "An impressive collection of Islamic artifacts from Egypt and the wider Islamic world: manuscripts, ceramics, metalwork, textiles and architectural decorations.",
    area: "Bab El-Khalq, Downtown Cairo",
    metro: "Mohamed Naguib Station (Line 2)",
    tickets: Tickets(
  foreigners: "340 EGP",
  foreignersStudent: "170 EGP",
  egyptians: "20 EGP",
  egyptiansStudent: "10 EGP",),
    bookingUrl: egyMonuments,
    mapUrl: mapsSearch("Museum of Islamic Art Cairo"),
  ),
  Place(
    id: "cairo-abdeen",
    imageUrl:
        "https://upload.wikimedia.org/wikipedia/commons/1/17/Abdeen_Palace.jpg",
    imageCredit: "Photo: ThutmoseIII · CC BY-SA 3.0, via Wikimedia Commons",
    name: "Abdeen Palace Museum",
    city: City.cairo,
    category: "Museum",
    emoji: "🎖️",
    about:
        "A historic royal palace used by Egypt's rulers. Parts of it are now museums showing royal collections, medals, weapons and gifts – a window into Egypt's modern royal history.",
    area: "Abdeen, Downtown Cairo",
    metro: "Mohamed Naguib Station (Line 2)",
    tickets: Tickets(
  foreigners: "100 EGP",
  foreignersStudent: "50 EGP",
  egyptians: "20 EGP",
  egyptiansStudent: "10 EGP",
  
  ),
    mapUrl: mapsSearch("Abdeen Palace Museum"),
  ),
    Place(
    id: "giza-saqqara",
    imageUrl: "https://upload.wikimedia.org/wikipedia/commons/a/af/All_Gizah_Pyramids.jpg?utm_source=commons.wikimedia.org&utm_campaign=index&utm_content=original",
    imageCredit: "Photograph by Ricardo Liberato, licensed under CC BY-SA 2.0 via Wikimedia Commons.",
    name: "Saqqara & the Step Pyramid",
    city: City.giza,
    category: "History",
    emoji: "🔺",
    about:
        "The vast burial ground of ancient Memphis and home to the Step Pyramid of Djoser, designed by the architect Imhotep around 2670 BCE and considered the first large stone monument in the world.",
    area: "Saqqara, Giza Governorate",
    openingHours: "Daily 8:00 AM - 4:00 PM (last entry 4:00 PM, 3:30 PM in Ramadan)",
    tickets: Tickets(
      foreigners: "600 EGP",
      foreignersStudent: "300 EGP",
      egyptians: "30 EGP",
      egyptiansStudent: "10 EGP",
    ),
    bookingUrl: egyMonuments,
    mapUrl: mapsSearch("Step Pyramid of Djoser, Saqqara"),
    highlights: [
      "Step Pyramid of Djoser",
      "Tombs with colourful wall paintings",
      "Pyramid of Unas and its Pyramid Texts",
    ],
  ),

  // ---------------------------------------------------------- ALEXANDRIA
  Place(
    id: "alex-qaitbay",
    imageUrl:
        "https://upload.wikimedia.org/wikipedia/commons/thumb/f/f1/%D9%82%D9%84%D8%B9%D8%A9_%D9%82%D8%A7%D9%8A%D8%AA%D8%A8%D8%A7%D9%8A_%D9%85%D9%86_%D8%A7%D9%84%D8%AC%D9%88.jpg/960px-%D9%82%D9%84%D8%B9%D8%A9_%D9%82%D8%A7%D9%8A%D8%AA%D8%A8%D8%A7%D9%8A_%D9%85%D9%86_%D8%A7%D9%84%D8%AC%D9%88.jpg",
    imageCredit: "Photo: Hmkree · CC BY-SA 4.0, via Wikimedia Commons",
    name: "Citadel of Qaitbay",
    city: City.alexandria,
    category: "History",
    emoji: "🏰",
    about:
        "A 15th-century sea fortress built by Sultan Qaitbay on the exact spot of the ancient Lighthouse of Alexandria, one of the Seven Wonders of the Ancient World. Great sea views from its walls.",
    area: "Eastern Harbour, Anfoushi",
    tickets: Tickets(
  foreigners: "200 EGP",
  foreignersStudent: "100 EGP",
  egyptians: "60 EGP",
  egyptiansStudent: "30 EGP",
),
    bookingUrl: egyMonuments,
    mapUrl: mapsSearch("Citadel of Qaitbay Alexandria"),
    tips: const ["Go late afternoon for the sunset over the harbour."],
  ),
  Place(
    id: "alex-bibliotheca",
    imageUrl:
        "https://upload.wikimedia.org/wikipedia/commons/thumb/a/a8/Alexandrina_Library_in_Alexandria%2C_Egypt._03.jpg/960px-Alexandrina_Library_in_Alexandria%2C_Egypt._03.jpg",
    imageCredit: "Photo: Azniv Stepanian · CC BY-SA 4.0, via Wikimedia Commons",
    name: "Bibliotheca Alexandrina",
    city: City.alexandria,
    category: "Museum",
    emoji: "📚",
    about:
        "A modern landmark library that revives the spirit of the ancient Library of Alexandria. It includes museums, a planetarium, exhibitions and a stunning reading hall.",
    area: "El Shatby, Corniche",
    tickets: Tickets(
  foreigners: "150 EGP",
  foreignersStudent: "20 EGP",
  egyptians: "10 EGP",
  egyptiansStudent: "5 EGP",
  note: "Main Library ticket. The Inclusive ticket (Antiquities and Manuscripts museums too) is 300 EGP foreigners, 50 EGP Egyptians.",
),
    bookingUrl: "https://www.bibalex.org",
    mapUrl: mapsSearch("Bibliotheca Alexandrina"),
  ),
  Place(
    id: "alex-kom-el-shoqafa",
    imageUrl:
        "https://upload.wikimedia.org/wikipedia/commons/thumb/7/72/...Catacombsa.jpg/960px-...Catacombsa.jpg",
    imageCredit: "Photo: Bilal Detailz · CC BY-SA 4.0, via Wikimedia Commons",
    name: "Catacombs of Kom El Shoqafa",
    city: City.alexandria,
    category: "History",
    emoji: "⚱️",
    about:
        "Underground tombs from the 2nd century AD that mix Egyptian, Greek and Roman art in one place – one of the most unusual archaeological sites in Egypt.",
    area: "Karmouz",
    tickets: Tickets(
  foreigners: "200 EGP",
  foreignersStudent: "100 EGP",
  egyptians: "30 EGP",
  egyptiansStudent: "10 EGP",
),
    bookingUrl: egyMonuments,
    mapUrl: mapsSearch("Catacombs of Kom El Shoqafa"),
  ),
  Place(
    id: "alex-pompeys-pillar",
    imageUrl:
        "https://upload.wikimedia.org/wikipedia/commons/thumb/b/be/AlexSarapeionPompeysPillar.jpg/960px-AlexSarapeionPompeysPillar.jpg",
    imageCredit: "Photo: Roland Unger · CC BY-SA 3.0, via Wikimedia Commons",
    name: "Pompey's Pillar & the Serapeum",
    city: City.alexandria,
    category: "History",
    emoji: "🗿",
    about:
        "A giant Roman granite column (about 27 m) standing on the ruins of the Serapeum temple, with sphinxes and underground galleries around it.",
    area: "Karmouz",
    tickets: Tickets(
  foreigners: "200 EGP",
  foreignersStudent: "100 EGP",
  egyptians: "20 EGP",
  egyptiansStudent: "5 EGP",
),
    bookingUrl: egyMonuments,
    mapUrl: mapsSearch("Pompey's Pillar Alexandria"),
  ),
  Place(
    id: "alex-roman-amphitheatre",
    imageUrl:
        "https://upload.wikimedia.org/wikipedia/commons/thumb/d/db/Alexandrie_Th%C3%A9%C3%A2tre_romain_2.jpg/960px-Alexandrie_Th%C3%A9%C3%A2tre_romain_2.jpg",
    imageCredit: "Photo: Codex · CC BY-SA 3.0, via Wikimedia Commons",
    name: "Roman Amphitheatre (Kom El Dikka)",
    city: City.alexandria,
    category: "History",
    emoji: "🏟️",
    about:
        "The only Roman amphitheatre found in Egypt, with marble seats, Roman baths and mosaic villas nearby, right in the city centre.",
    area: "Kom El Dikka, near Misr Station",
    tickets: Tickets(
  foreigners: "200 EGP",
  foreignersStudent: "100 EGP",
  egyptians: "20 EGP",
  egyptiansStudent: "10 EGP",
),
    bookingUrl: egyMonuments,
    mapUrl: mapsSearch("Roman Amphitheatre Kom El Dikka"),
  ),

  // ---------------------------------------------------------- LUXOR
  const Place(
    id: "luxor-karnak",
    imageUrl:
        "https://upload.wikimedia.org/wikipedia/commons/thumb/6/60/Temple_de_Louxor_68.jpg/960px-Temple_de_Louxor_68.jpg",
    imageCredit: "Photo: René Hourdry · CC BY-SA 4.0, via Wikimedia Commons",
    name: "Karnak Temple",
    city: City.luxor,
    category: "History",
    emoji: "🏛️",
    about:
        "The largest place of worship in history, dedicated to the god Amun, featuring the famous Great Hypostyle Hall with 134 massive columns.",
    area: "East Bank",
    tickets: Tickets(
      foreigners: "600 EGP",
      foreignersStudent: "300 EGP",
      egyptians: "40 EGP",
      egyptiansStudent: "20 EGP",
    ),
    bookingUrl: egyMonuments,
    mapUrl: "https://maps.app.goo.gl/jhkRdYhfQTBRVpNi7?g_st=ic",
    highlights: ["Great Hypostyle Hall – 134 columns"],
  ),
  const Place(
    id: "luxor-temple",
    imageUrl:
        "https://upload.wikimedia.org/wikipedia/commons/thumb/0/0e/1550_bis_1070_v._Chr._ca._wurde_der_Tempel_von_Luxor_erbaut._01.jpg/960px-1550_bis_1070_v._Chr._ca._wurde_der_Tempel_von_Luxor_erbaut._01.jpg",
    imageCredit:
        "Photo: Holger Uwe Schmitt · CC BY-SA 4.0, via Wikimedia Commons",
    name: "Luxor Temple",
    city: City.luxor,
    category: "History",
    emoji: "🦁",
    about:
        "Located on the east bank of the Nile and built during the New Kingdom era, famous for its grand statues of Ramesses II and the Avenue of Sphinxes.",
    area: "East Bank",
    tickets: Tickets(
      foreigners: "500 EGP",
      foreignersStudent: "250 EGP",
      egyptians: "40 EGP",
      egyptiansStudent: "20 EGP",
    ),
    bookingUrl: egyMonuments,
    mapUrl: "https://maps.app.goo.gl/qnr1MXKtrxRfz1Fe9?g_st=ic",
    highlights: ["Statues of Ramesses II", "Avenue of Sphinxes"],
  ),
  const Place(
    id: "luxor-valley-kings",
    imageUrl:
        "https://upload.wikimedia.org/wikipedia/commons/0/0c/Luxor%2C_Tal_der_K%C3%B6nige_%281995%2C_860x605%29.jpg",
    imageCredit:
        "Photo: Peter J. Bubenik · CC BY-SA 2.0, via Wikimedia Commons",
    name: "Valley of the Kings",
    city: City.luxor,
    category: "History",
    emoji: "👑",
    about:
        "Home to the rock-cut tombs of Egypt's greatest New Kingdom pharaohs, including the famous tomb of Tutankhamun. The Valley of the Queens is nearby.",
    area: "West Bank",
    tickets: Tickets(
      foreigners: "750 EGP",
      foreignersStudent: "375 EGP",
      egyptians: "60 EGP",
      egyptiansStudent: "30 EGP",
      note: "Extra ticket required for Tutankhamun's tomb.",
    ),
    bookingUrl: egyMonuments,
    mapUrl: "https://maps.app.goo.gl/6hQFh6wgskx6SXUQA?g_st=ic",
  ),
  const Place(
    id: "luxor-hatshepsut",
    imageUrl:
        "https://upload.wikimedia.org/wikipedia/commons/thumb/7/74/Templo_funerario_de_Hatshepsut%2C_Luxor%2C_Egipto%2C_2022-04-03%2C_DD_13.jpg/960px-Templo_funerario_de_Hatshepsut%2C_Luxor%2C_Egipto%2C_2022-04-03%2C_DD_13.jpg",
    imageCredit: "Photo: Diego Delso · CC BY-SA 4.0, via Wikimedia Commons",
    name: "Temple of Hatshepsut",
    city: City.luxor,
    category: "History",
    emoji: "⛰️",
    about:
        "Deir el-Bahari: a stunning terraced mortuary temple carved directly into the towering limestone cliffs of the West Bank for Queen Hatshepsut.",
    area: "West Bank (Deir el-Bahari)",
    tickets: Tickets(
      foreigners: "440 EGP",
      foreignersStudent: "220 EGP",
      egyptians: "40 EGP",
      egyptiansStudent: "20 EGP",
    ),
    bookingUrl: egyMonuments,
    mapUrl: "https://maps.app.goo.gl/rAp5JoG8GzN2j2PQA?g_st=ic",
  ),

  // ---------------------------------------------------------- ASWAN
  const Place(
    id: "aswan-philae",
    imageUrl:
        "https://upload.wikimedia.org/wikipedia/commons/thumb/6/67/1977_bis_1980_wurde_die_Tempel_auf_der_Insel_Philae_auf_die_h%C3%B6her_gelegene_Insel_Agilka_versetzt._01.jpg/960px-1977_bis_1980_wurde_die_Tempel_auf_der_Insel_Philae_auf_die_h%C3%B6her_gelegene_Insel_Agilka_versetzt._01.jpg",
    imageCredit:
        "Photo: Holger Uwe Schmitt · CC BY-SA 4.0, via Wikimedia Commons",
    name: "Philae Temple",
    city: City.aswan,
    category: "History",
    emoji: "🛕",
    about:
        "A breathtaking island temple on Agilkia Island dedicated to the goddess Isis, famously relocated block by block with the help of UNESCO to save it from flooding.",
    area: "Agilkia Island",
    tickets: Tickets(
      foreigners: "550 EGP",
      foreignersStudent: "275 EGP",
      egyptians: "40 EGP",
      egyptiansStudent: "20 EGP",
      note: "Motorboat ride from the marina is paid separately.",
    ),
    bookingUrl: egyMonuments,
    mapUrl: "https://maps.app.goo.gl/EhXrzbxgpB1xxgSP9?g_st=ic",
  ),
  const Place(
    id: "aswan-unfinished-obelisk",
    imageUrl:
        "https://upload.wikimedia.org/wikipedia/commons/thumb/3/39/Obelisco_inacabado%2C_Asu%C3%A1n%2C_Egipto%2C_2022-04-01%2C_DD_153.jpg/960px-Obelisco_inacabado%2C_Asu%C3%A1n%2C_Egipto%2C_2022-04-01%2C_DD_153.jpg",
    imageCredit: "Photo: Diego Delso · CC BY-SA 4.0, via Wikimedia Commons",
    name: "The Unfinished Obelisk",
    city: City.aswan,
    category: "History",
    emoji: "🪨",
    about:
        "The largest known ancient obelisk still attached to the bedrock in Aswan's northern quarries – a unique look into how ancient Egyptians carved stone.",
    area: "Northern quarries",
    tickets: Tickets(
      foreigners: "220 EGP",
      foreignersStudent: "110 EGP",
      egyptians: "20 EGP",
      egyptiansStudent: "10 EGP",
    ),
    bookingUrl: egyMonuments,
    mapUrl: "https://maps.app.goo.gl/py7RiBC963LNv8jv6?g_st=ic",
  ),
  const Place(
    id: "aswan-high-dam",
    imageUrl:
        "https://upload.wikimedia.org/wikipedia/commons/thumb/e/e2/High_Aswan_Dam_%28built_to_control_the_Nile_floods%2C_store_water_and_produce_2%2C1_GW_of_electricity%29_%2814284086878%29.jpg/960px-High_Aswan_Dam_%28built_to_control_the_Nile_floods%2C_store_water_and_produce_2%2C1_GW_of_electricity%29_%2814284086878%29.jpg",
    imageCredit: "Photo: Jorge Láscar · CC BY 2.0, via Wikimedia Commons",
    name: "The High Dam & Lotus Tower",
    city: City.aswan,
    category: "Sightseeing",
    emoji: "🌊",
    about:
        "A modern engineering landmark built across the Nile to control annual flooding and generate electricity, featuring the Lotus Tower (Symbol of Friendship).",
    tickets: Tickets(
      foreigners: "~250 EGP",
      egyptians: "~20 EGP",
      note: "Tickets are bought on-site at the gate.",
    ),
    bookingUrl: "https://www.viator.com",
    bookingLabel: "Tours on Viator",
    mapUrl: "https://maps.app.goo.gl/aDcm11g8782x5HMS6?g_st=ic",
  ),
  Place(
    id: "aswan-nubian-village",
    imageUrl:
        "https://upload.wikimedia.org/wikipedia/commons/thumb/0/0e/Blue_Door%2C_Nubian_Village.jpg/960px-Blue_Door%2C_Nubian_Village.jpg",
    imageCredit: "Photo: Richard Kahler · CC BY 3.0, via Wikimedia Commons",
    name: "The Nubian Village",
    city: City.aswan,
    category: "Culture",
    emoji: "🎨",
    about:
        "A vibrant cultural destination on the West Bank known for its brightly painted houses, traditional handicraft markets and warm Nubian hospitality.",
    area: "West Bank (Gharb Soheil)",
    tickets: const Tickets(
      note:
          "Free entry to walk around. Nile boat transfer and house visits vary by tour.",
    ),
    bookingUrl: "https://luxorandaswan.com",
    bookingLabel: "Tours: luxorandaswan.com",
    mapUrl: mapsSearch("Nubian Village Gharb Soheil Aswan"),
  ),
    Place(
    id: "aswan-abu-simbel",
    imageUrl: "https://upload.wikimedia.org/wikipedia/commons/2/28/Abu_Simbel%2C_Ramesses_Temple%2C_front%2C_Egypt%2C_Oct_2004.jpg?utm_source=commons.wikimedia.org&utm_campaign=index&utm_content=original",
    imageCredit: "Photograph by Przemyslaw \"Blueshade\" Idzkiewicz, licensed under CC BY-SA 2.0 via Wikimedia Commons.",
    name: "Abu Simbel Temples",
    city: City.aswan,
    category: "History",
    emoji: "🗿",
    about:
        "Two rock-cut temples built by Ramesses II, guarded by four colossal seated statues. The whole complex was cut up and moved to higher ground in the 1960s to save it from the rising waters of Lake Nasser.",
    area: "Abu Simbel, Aswan Governorate",
    openingHours: "Daily 6:00 AM - 4:00 PM (last entry 4:00 PM)",
    tickets: Tickets(
      foreigners: "822 EGP",
      foreignersStudent: "445.5 EGP",
      egyptians: "30.5 EGP",
      egyptiansStudent: "10.5 EGP",
      note: "On 22 Feb and 22 Oct (sun alignment) foreigners pay 1272 EGP, students 670.5 EGP.",
    ),
    bookingUrl: egyMonuments,
    mapUrl: mapsSearch("Abu Simbel Temples, Aswan"),
    highlights: [
      "Great Temple of Ramesses II",
      "Temple of Nefertari and Hathor",
      "The sun lighting the inner sanctuary twice a year",
    ],
    tips: [
      "Most visitors come on a day trip from Aswan, so arrive early.",
    ],
  ),

];

final List<Place> allPlaces = [
  ..._basePlaces,
  ...culturePlaces.where(
    (place) => !_basePlaces.any(
      (existing) => existing.id == place.id,
    ),
  ),
];

// ------------------------------------------------------------ ACTIVITIES
const List<Activity> allActivities = [
  Activity(
    id: "act-snorkeling",
    title: "Snorkeling & underwater life",
    category: "Water sports",
    emoji: "🤿",
    description:
        "Explore the underwater world of the Red Sea – colorful coral reefs, tropical fish and diverse marine life. Suitable for beginners and experienced visitors with proper supervision.",
    bestPlaces: [
      BestPlace(
        "Sharm El Sheikh",
        "Ras Mohammed National Park and its coral reefs",
      ),
      BestPlace("Hurghada", "Snorkeling boat trips and marine life"),
      BestPlace("Dahab", "Coastal snorkeling spots and clear water"),
    ],
    aiTip:
        "Rafiq can recommend snorkeling trips by your location, budget, experience level and preferred duration.",
  ),
  Activity(
    id: "act-desert",
    title: "Desert safari & Bedouin culture",
    category: "Adventure",
    emoji: "🐪",
    description:
        "Discover Egypt's desert landscapes, natural rock formations and traditional Bedouin culture with guided excursions, traditional meals and sunset views.",
    bestPlaces: [
      BestPlace("Siwa Oasis", "Salt lakes, palm trees and traditional culture"),
      BestPlace(
        "White Desert National Park",
        "Unique white chalk rock formations",
      ),
      BestPlace("Bahariya Oasis", "Popular starting point for desert trips"),
    ],
    aiTip:
        "Rafiq can suggest organized desert tours, licensed local guides, transport options and estimated prices.",
  ),
  Activity(
    id: "act-felucca",
    title: "Nile boat trips & felucca sailing",
    category: "Relax",
    emoji: "⛵",
    description:
        "A felucca is a traditional Egyptian sailing boat. Enjoy relaxing trips, river views and unforgettable sunsets on the Nile.",
    bestPlaces: [
      BestPlace("Aswan", "Peaceful scenery around Elephantine Island"),
      BestPlace("Luxor", "River views of the historical landscape"),
      BestPlace("Cairo", "Felucca trips with the capital's skyline"),
    ],
    aiTip:
        "Rafiq can compare boat trips, prices, departure points, durations and services.",
  ),
  Activity(
    id: "act-temples",
    title: "Ancient temples & historical sites",
    category: "History",
    emoji: "🏛️",
    description:
        "Explore ancient temples, royal tombs and monuments while learning about the pharaohs, religion, architecture and civilization of ancient Egypt.",
    bestPlaces: [
      BestPlace(
        "Karnak Temple – Luxor",
        "Enormous columns and a huge religious complex",
      ),
      BestPlace("Valley of the Kings – Luxor", "Tombs of many pharaohs"),
      BestPlace("Abu Simbel – Aswan", "Monumental statues of Ramesses II"),
    ],
    aiTip:
        "Rafiq can give history, ticket details, visiting hours, transport and guided tours.",
  ),
  Activity(
    id: "act-food",
    title: "Traditional Egyptian food & cooking",
    category: "Food",
    emoji: "🍲",
    description:
        "Food is a big part of Egyptian culture. Try traditional dishes, visit local restaurants and markets, and join cooking experiences.",
    bestPlaces: [
      BestPlace("Khan El Khalili – Cairo", "Traditional cafés and local food"),
      BestPlace("Downtown Cairo", "Classic Egyptian restaurants"),
      BestPlace("Aswan", "Nubian cuisine and hospitality"),
      BestPlace("Luxor", "Traditional meals and local restaurants"),
    ],
    aiTip:
        "Rafiq can suggest restaurants by location, taste, budget and ratings.",
    extrasTitle: "Dishes to try",
    extras: [
      "Koshary",
      "Ful Medames",
      "Taameya (Egyptian falafel)",
      "Molokhia",
      "Fattah",
      "Mahshi",
    ],
  ),
  // ------- Alexandria activities
  Activity(
    id: "act-alex-corniche",
    title: "Alexandria Corniche & Stanley Bridge",
    category: "Alexandria",
    emoji: "🌅",
    description:
        "Walk or drive along the long seafront Corniche, stop at Stanley Bridge for photos and watch the Mediterranean sunset.",
    bestPlaces: [
      BestPlace("Stanley Bridge", "Iconic bridge and sea views"),
      BestPlace(
        "Eastern Harbour",
        "Fishing boats with Qaitbay in the background",
      ),
    ],
    aiTip: "Best at sunset; Rafiq can plan a Corniche walk ending at Qaitbay.",
  ),
  Activity(
    id: "act-alex-seafood",
    title: "Fresh seafood in Anfoushi",
    category: "Alexandria",
    emoji: "🐟",
    description:
        "Pick your fish fresh from the display and have it grilled or fried – a must-do Alexandrian experience near the old fishing harbour.",
    bestPlaces: [
      BestPlace(
        "Anfoushi & Bahary",
        "Classic seafood restaurants by the harbour",
      ),
    ],
    aiTip: "Ask for the price per kilo before they cook it.",
  ),
  Activity(
    id: "act-alex-montaza",
    title: "Montaza Palace Gardens",
    category: "Alexandria",
    emoji: "🌴",
    description:
        "Large royal gardens by the sea around the historic Montaza Palace – palm trees, beaches and picnic spots.",
    bestPlaces: [BestPlace("Montaza", "Gardens, beach and the palace view")],
    aiTip: "A relaxing half-day; combine with a beach stop in summer.",
  ),
  Activity(
    id: "act-alex-cafes",
    title: "Historic cafés & sweets",
    category: "Alexandria",
    emoji: "☕",
    description:
        "Alexandria is famous for its old European-style cafés and patisseries from the early 20th century – perfect for coffee and Alexandrian sweets.",
    bestPlaces: [BestPlace("Raml Station area", "Old cafés and patisseries")],
    aiTip: "Try a feteer or Alexandrian sweets with Turkish coffee.",
  ),
  Activity(
    id: "act-alex-history-walk",
    title: "Greco-Roman history walk",
    category: "Alexandria",
    emoji: "🗺️",
    description:
        "In one day visit Kom El Shoqafa, Pompey's Pillar and the Roman Amphitheatre – they are all close to each other.",
    bestPlaces: [
      BestPlace("Karmouz", "Catacombs + Pompey's Pillar"),
      BestPlace("Kom El Dikka", "Roman Amphitheatre"),
    ],
    aiTip: "Start in the morning; a taxi between sites takes ~10 minutes.",
  ),
];

// ------------------------------------------------------------ TRANSPORT
const List<TransportOption> luxorAswanTransport = [
  TransportOption(
    id: "tr-cruise",
    title: "Nile Cruise",
    emoji: "🛳️",
    description:
        "The most famous experience: luxury accommodation with guided temple visits (Kom Ombo, Edfu) along the Nile.",
    duration: "3–7 nights",
    bookingUrl: "https://luxorandaswan.com",
    mapUrl: "https://maps.app.goo.gl/RuuUYXAuxEiTfTWu7?g_st=ic",
  ),
  TransportOption(
    id: "tr-train",
    title: "Train",
    emoji: "🚆",
    description: "A direct and scenic route along the Nile Valley.",
    duration: "~3 hours",
    bookingUrl: "https://www.enr.gov.eg",
  ),
  TransportOption(
    id: "tr-car",
    title: "Car or tourist bus",
    emoji: "🚌",
    description:
        "About 240 km via the Luxor-Aswan Agricultural Road or Desert Road.",
    duration: "~3 h 40 min",
  ),
];
