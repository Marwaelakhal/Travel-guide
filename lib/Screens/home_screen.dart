// FRONTEND 1 – Home (Figma: "Home • Explore Egypt").
import "package:material_ui/material_ui.dart";

import "../data/repository.dart";
import "../models/business.dart";
import "../models/models.dart";
import "../navigation.dart";
import "../services/auth_service.dart";
import "../theme.dart";
import "../Widgets/common.dart";
import "../Widgets/figma.dart";
import "activities_screen.dart";
import "admin/admin_screen.dart";
import "favorites_screen.dart";
import "home_sections.dart";
import "place_details_screen.dart";
import "stays/business_list_screen.dart";
import "stays/my_bookings_screen.dart";
import "notices_screen.dart";

void openPlace(BuildContext context, Place p) => Navigator.push(
  context,
  MaterialPageRoute(builder: (_) => PlaceDetailsScreen(place: p)),
);

class HomeScreen extends StatefulWidget {
  final void Function(int tab) goTo;
  const HomeScreen({super.key, required this.goTo});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  /// Popular places shown first, by id.
  static const _popular = [
    "luxor-karnak",
    "aswan-philae",
    "giza-pyramids",
    "giza-gem",
    "alex-qaitbay",
    "cairo-egyptian-museum",
  ];
  List<Place> _places = [];

  @override
  void initState() {
    super.initState();
    _load();
    // Refresh when an admin adds, edits or deletes a place.
    repo.changes.addListener(_load);
  }

  @override
  void dispose() {
    repo.changes.removeListener(_load);
    super.dispose();
  }

  void _load() => repo.getPlaces().then((p) {
    if (mounted) setState(() => _places = p);
  });

  void _explore({City? city, String category = "All", String search = ""}) {
    exploreCity.value = city;
    exploreCategory.value = category;
    exploreSearch.value = search;
    widget.goTo(Tabs.explore);
  }

  void _push(Widget screen) =>
      Navigator.push(context, MaterialPageRoute(builder: (_) => screen));

  void _openActivities() => Navigator.push(
    context,
    MaterialPageRoute(builder: (_) => const ActivitiesScreen()),
  );

  void _pickCity() => showModalBottomSheet(
    context: context,
    backgroundColor: Colors.white,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
    ),
    isScrollControlled: true,
    builder: (sheet) => SafeArea(
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(20, 20, 20, 8),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text("Governorates", style: serif(size: 22)),
            const SizedBox(height: 8),
            ...City.values.map(
              (c) => ListTile(
                contentPadding: EdgeInsets.zero,
                leading: const Icon(
                  Icons.location_on_outlined,
                  color: AppColors.ink,
                ),
                title: Text(
                  c.label,
                  style: const TextStyle(fontWeight: FontWeight.w600),
                ),
                subtitle: Text(c.tagline),
                onTap: () {
                  Navigator.pop(sheet);
                  _explore(city: c);
                },
              ),
            ),
          ],
        ),
      ),
    ),
  );

  @override
  Widget build(BuildContext context) {
    final byId = {for (final p in _places) p.id: p};
    final popular = [
      for (final id in _popular)
        if (byId[id] != null) byId[id]!,
    ];
    final name = auth.currentUser.value?.firstName ?? "traveler";
    final tiles = [
      (Icons.location_on_outlined, "Governorates", _pickCity),
      (
        Icons.hotel_outlined,
        "Hotels",
        () => _push(const BusinessListScreen(kind: BusinessKind.hotel)),
      ),
      (
        Icons.restaurant_outlined,
        "Restaurants",
        () => _push(const BusinessListScreen(kind: BusinessKind.restaurant)),
      ),
      (Icons.change_history, "Historical", () => _explore(category: "History")),
      (
        Icons.theater_comedy_outlined,
        "Culture",
        () => _explore(category: "Culture"),
      ),
      (Icons.auto_awesome_outlined, "Activities", _openActivities),
      (Icons.directions_bus_outlined, "Transport", _openActivities),
      (
        Icons.favorite_border,
        "Saved Places",
        () => _push(const FavoritesScreen()),
      ),
      (
        Icons.event_note_outlined,
        "My bookings",
        () => _push(const MyBookingsScreen()),
      ),
    ];
    final wide = MediaQuery.sizeOf(context).width >= wideBreakpoint;

    return SingleChildScrollView(
      child: Stack(
        children: [
          CurvedPhotoHeader(
            url: Photos.pyramidsDusk.url,
            credit: Photos.pyramidsDusk.credit,
            height: 300,
            curved: false,
            child: Positioned(
              left: 18,
              right: 18,
              top: MediaQuery.paddingOf(context).top + 26,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          "Hello, $name",
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 13,
                          ),
                        ),
                      ),
                      const SizedBox(width: 8),
                      const Flexible(child: WeatherPill()),
                      if (auth.currentUser.value?.isGuest == false &&
                          MediaQuery.sizeOf(context).width < wideBreakpoint)
                        const NoticeBell(color: Colors.white),
                      if (auth.currentUser.value?.isAdmin == true)
                        IconButton(
                          tooltip: "Admin dashboard",
                          onPressed: () => Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (_) => const AdminScreen(),
                            ),
                          ),
                          icon: const Icon(
                            Icons.admin_panel_settings_outlined,
                            color: Colors.white,
                          ),
                        ),
                    ],
                  ),
                  Text(
                    "Explore Egypt!",
                    style: serif(
                      size: 30,
                      weight: FontWeight.w700,
                      color: Colors.white,
                    ),
                  ),
                  const SizedBox(height: 16),
                  TextField(
                    textInputAction: TextInputAction.search,
                    onSubmitted: (q) => _explore(search: q),
                    decoration: InputDecoration(
                      hintText: "Where do you want to go?",
                      fillColor: Colors.white,
                      suffixIcon: const Icon(
                        Icons.search,
                        color: AppColors.ink,
                      ),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(30),
                        borderSide: BorderSide.none,
                      ),
                      enabledBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(30),
                        borderSide: BorderSide.none,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
          Container(
            margin: const EdgeInsets.only(top: 262),
            decoration: const BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                // Mint panel with the 6 shortcuts.
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: const BoxDecoration(
                    color: AppColors.mint,
                    borderRadius: BorderRadius.vertical(
                      top: Radius.circular(28),
                    ),
                  ),
                  // Phone: 3 by 2. Computer: all 6 in one row.
                  child: GridView.count(
                    crossAxisCount: wide ? 6 : 3,
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    mainAxisSpacing: 10,
                    crossAxisSpacing: 10,
                    childAspectRatio: wide ? 1.4 : 1.08,
                    children: [
                      for (final t in tiles)
                        Material(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(16),
                          child: InkWell(
                            borderRadius: BorderRadius.circular(16),
                            onTap: t.$3,
                            child: Column(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Icon(t.$1, color: AppColors.ink, size: 28),
                                const SizedBox(height: 8),
                                Text(
                                  t.$2,
                                  textAlign: TextAlign.center,
                                  style: const TextStyle(
                                    fontSize: 12,
                                    fontWeight: FontWeight.w500,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                    ],
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.fromLTRB(18, 8, 18, 24),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      const PhraseCard(),
                      const MyPlacesSection(),
                      HomeTitle(
                        "Popular Places",
                        action: "See all",
                        onAction: () => _explore(),
                      ),
                      SizedBox(
                        height: 236,
                        child: ListView.separated(
                          scrollDirection: Axis.horizontal,
                          itemCount: popular.length,
                          separatorBuilder: (_, _) => const SizedBox(width: 12),
                          itemBuilder: (_, i) => _PopularCard(
                            place: popular[i],
                            onTap: () => openPlace(context, popular[i]),
                          ),
                        ),
                      ),
                      OpenNowSection(places: _places),
                      DayPlansSection(places: _places),
                      const HomeTitle("Feel the culture"),
                      SizedBox(
                        height: 200,
                        child: ListView(
                          scrollDirection: Axis.horizontal,
                          children: const [
                            _CultureCard(
                              Photos.muizzPeople,
                              "Al-Muizz Street",
                              "Bread sellers and old mosques",
                            ),
                            _CultureCard(
                              Photos.tanoura,
                              "Tanoura dance",
                              "Whirling skirts of light",
                            ),
                            _CultureCard(
                              Photos.spices,
                              "Aswan spice market",
                              "Hibiscus, saffron and color",
                            ),
                            _CultureCard(
                              Photos.nubian,
                              "Nubian village",
                              "Blue houses on the Nile",
                            ),
                            _CultureCard(
                              Photos.luxorNight,
                              "Luxor by night",
                              "Temples under the stars",
                            ),
                          ],
                        ),
                      ),
                      const FestivalsSection(),
                      const CurrencyCard(),
                      const SafetyBanner(),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _PopularCard extends StatelessWidget {
  final Place place;
  final VoidCallback onTap;
  const _PopularCard({required this.place, required this.onTap});

  @override
  Widget build(BuildContext context) => SizedBox(
    width: 176,
    child: Card(
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Padding(
              padding: const EdgeInsets.all(6),
              child: PlacePhoto(
                place,
                height: 118,
                width: double.infinity,
                radius: 12,
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(10, 2, 10, 10),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    place.name,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: serif(size: 17),
                  ),
                  Text(
                    "${place.city.label}, Egypt",
                    style: const TextStyle(
                      fontSize: 11,
                      color: AppColors.muted,
                    ),
                  ),
                  const SizedBox(height: 8),
                  const Text(
                    "Explore destination",
                    style: TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.w600,
                      color: AppColors.ink,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    ),
  );
}

class _CultureCard extends StatelessWidget {
  final ({String url, String credit}) photo;
  final String title;
  final String subtitle;
  const _CultureCard(this.photo, this.title, this.subtitle);

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(right: 12),
    child: ClipRRect(
      borderRadius: BorderRadius.circular(18),
      child: SizedBox(
        width: 170,
        child: Stack(
          fit: StackFit.expand,
          children: [
            NetPhoto(photo.url, fallback: const Color(0xFF7A4A3C)),
            const DecoratedBox(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.center,
                  end: Alignment.bottomCenter,
                  colors: [Color(0x00000000), Color(0xAA000000)],
                ),
              ),
            ),
            Positioned(
              left: 12,
              right: 12,
              bottom: 12,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(title, style: serif(size: 16, color: Colors.white)),
                  Text(
                    subtitle,
                    style: const TextStyle(fontSize: 11, color: Colors.white),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    ),
  );
}
