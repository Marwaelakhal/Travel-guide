import "package:flutter/material.dart";

import "../data/egypt_data.dart";
import "../models/models.dart";
import "../navigation.dart";
import "../services/auth_service.dart";
import "../theme.dart";
import "../utils/links.dart";
import "../widgets/common.dart";
import "place_details_screen.dart";

Place placeById(String id) => allPlaces.firstWhere((p) => p.id == id);

void openPlace(BuildContext context, Place p) => Navigator.push(
  context,
  MaterialPageRoute(builder: (_) => PlaceDetailsScreen(place: p)),
);

class HomeScreen extends StatelessWidget {
  final void Function(int tab) goTo;
  const HomeScreen({super.key, required this.goTo});

  void _explore({City? city, String category = "All", String search = ""}) {
    exploreCity.value = city;
    exploreCategory.value = category;
    exploreSearch.value = search;
    goTo(Tabs.explore);
  }

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: ListView(
        padding: EdgeInsets.zero,
        children: [
          _Hero(onSearch: (q) => _explore(search: q)),
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 0, 20, 32),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                const SizedBox(height: 18),
                _QuickActions(
                  onCategory: (c) => _explore(category: c),
                  goTo: goTo,
                ),
                SectionTitle(
                  "Choose your city",
                  action: "All places",
                  onAction: () => _explore(),
                ),
                _CityCarousel(onCity: (c) => _explore(city: c)),
                const SectionTitle("Plan your day in Giza"),
                const _DayPlan(),
                SectionTitle(
                  "Ticket prices at a glance",
                  action: "See all",
                  onAction: () => _explore(),
                ),
                const _TicketPrices(),
                const SectionTitle("Did you know?"),
                const _FactsCarousel(),
                SectionTitle(
                  "Taste of Egypt",
                  action: "More",
                  onAction: () => goTo(Tabs.activities),
                ),
                const _Dishes(),
                SectionTitle(
                  "Luxor ⇄ Aswan",
                  action: "Details",
                  onAction: () => goTo(Tabs.activities),
                ),
                const _TransportRow(),
                const SectionTitle("Traveler essentials"),
                const _Essentials(),
                const SizedBox(height: 18),
                _SosBanner(onTap: () => goTo(Tabs.report)),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

// ============================================================ HERO
class _Hero extends StatelessWidget {
  final void Function(String) onSearch;
  const _Hero({required this.onSearch});

  String get _greeting {
    final h = DateTime.now().hour;
    if (h < 12) return "Good morning";
    if (h < 18) return "Good afternoon";
    return "Good evening";
  }

  @override
  Widget build(BuildContext context) {
    final cities = City.values.length;
    return Container(
      padding: const EdgeInsets.fromLTRB(20, 18, 20, 22),
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [AppColors.teal, AppColors.tealDark],
        ),
        borderRadius: BorderRadius.vertical(bottom: Radius.circular(28)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      "$_greeting, ${auth.currentUser.value?.firstName ?? "traveler"} 👋",
                      style: const TextStyle(color: Colors.white70),
                    ),
                    const SizedBox(height: 2),
                    const Text(
                      "Discover Egypt",
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 28,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ],
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 8,
                ),
                decoration: BoxDecoration(
                  color: Colors.white.withValues(alpha: 0.15),
                  borderRadius: BorderRadius.circular(14),
                ),
                child: const Column(
                  children: [
                    Text("☀️", style: TextStyle(fontSize: 18)),
                    Text(
                      "Oct–May",
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 11,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              const _ProfileButton(),
            ],
          ),
          const SizedBox(height: 16),
          TextField(
            onSubmitted: onSearch,
            textInputAction: TextInputAction.search,
            decoration: InputDecoration(
              hintText: "Search pyramids, temples, museums…",
              prefixIcon: const Icon(Icons.search),
              filled: true,
              fillColor: Colors.white,
              contentPadding: const EdgeInsets.symmetric(vertical: 14),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(16),
                borderSide: BorderSide.none,
              ),
            ),
          ),
          const SizedBox(height: 16),
          Row(
            children: [
              _Stat("${allPlaces.length}", "Places"),
              _Stat("$cities", "Cities"),
              _Stat("${allActivities.length}", "Activities"),
              const _Stat("126", "Tourist police"),
            ],
          ),
        ],
      ),
    );
  }
}

/// Round avatar with the user's initial; opens the profile sheet.
class _ProfileButton extends StatelessWidget {
  const _ProfileButton();

  @override
  Widget build(BuildContext context) {
    final user = auth.currentUser.value;
    return Tooltip(
      message: "Profile",
      child: InkWell(
        customBorder: const CircleBorder(),
        onTap: () => _showProfile(context),
        child: CircleAvatar(
          radius: 22,
          backgroundColor: AppColors.gold,
          child: user == null || user.isGuest
              ? const Icon(Icons.person, color: Colors.white)
              : Text(
                  user.initial,
                  style: const TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.w800,
                    fontSize: 18,
                  ),
                ),
        ),
      ),
    );
  }

  void _showProfile(BuildContext context) {
    final user = auth.currentUser.value;
    showModalBottomSheet(
      context: context,
      backgroundColor: AppColors.sand,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (sheet) => SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 20, 20, 12),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              ListTile(
                contentPadding: EdgeInsets.zero,
                leading: CircleAvatar(
                  backgroundColor: AppColors.gold,
                  child: Text(
                    user?.initial ?? "?",
                    style: const TextStyle(color: Colors.white),
                  ),
                ),
                title: Text(
                  user?.name ?? "",
                  style: const TextStyle(fontWeight: FontWeight.w800),
                ),
                subtitle: Text(
                  user == null || user.isGuest
                      ? "Guest – create an account to save your trip"
                      : user.email,
                ),
              ),
              const SizedBox(height: 8),
              FilledButton.tonalIcon(
                onPressed: () {
                  Navigator.pop(sheet);
                  auth.signOut();
                },
                icon: const Icon(Icons.logout),
                label: Text(
                  user?.isGuest == true ? "Log in or sign up" : "Log out",
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _Stat extends StatelessWidget {
  final String value, label;
  const _Stat(this.value, this.label);
  @override
  Widget build(BuildContext context) => Expanded(
    child: Column(
      children: [
        Text(
          value,
          style: const TextStyle(
            color: Colors.white,
            fontSize: 20,
            fontWeight: FontWeight.w800,
          ),
        ),
        Text(
          label,
          textAlign: TextAlign.center,
          style: const TextStyle(color: Colors.white70, fontSize: 11),
        ),
      ],
    ),
  );
}

// ============================================================ QUICK ACTIONS
class _QuickActions extends StatelessWidget {
  final void Function(String category) onCategory;
  final void Function(int tab) goTo;
  const _QuickActions({required this.onCategory, required this.goTo});

  @override
  Widget build(BuildContext context) {
    final items = <(String, String, Color, VoidCallback)>[
      ("🏛️", "Temples", const Color(0xFFFFE9C7), () => onCategory("History")),
      ("🏺", "Museums", const Color(0xFFE3EEFF), () => onCategory("Museum")),
      ("🛍️", "Markets", const Color(0xFFFDE2EC), () => onCategory("Market")),
      ("🌳", "Nature", const Color(0xFFDDF4E4), () => onCategory("Nature")),
      (
        "🤿",
        "Activities",
        const Color(0xFFD9F2F7),
        () => goTo(Tabs.activities),
      ),
      ("🍲", "Food", const Color(0xFFFFE4D1), () => goTo(Tabs.activities)),
      ("🚆", "Transport", const Color(0xFFEDE6FF), () => goTo(Tabs.activities)),
      ("🚨", "SOS", AppColors.redSoft, () => goTo(Tabs.report)),
    ];
    return GridView.count(
      crossAxisCount: 4,
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      mainAxisSpacing: 10,
      crossAxisSpacing: 10,
      childAspectRatio: 0.95,
      children: items
          .map(
            (i) => InkWell(
              onTap: i.$4,
              borderRadius: BorderRadius.circular(18),
              child: Container(
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(18),
                  border: Border.all(color: AppColors.border),
                ),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    EmojiBox(i.$1, color: i.$3, size: 42),
                    const SizedBox(height: 6),
                    Text(
                      i.$2,
                      style: const TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          )
          .toList(),
    );
  }
}

// ============================================================ CITIES
class _CityCarousel extends StatelessWidget {
  final void Function(City) onCity;
  const _CityCarousel({required this.onCity});

  @override
  Widget build(BuildContext context) => SizedBox(
    height: 170,
    child: ListView(
      scrollDirection: Axis.horizontal,
      children: City.values.map((c) {
        final count = allPlaces.where((p) => p.city == c).length;
        return Padding(
          padding: const EdgeInsets.only(right: 12),
          child: InkWell(
            onTap: () => onCity(c),
            borderRadius: BorderRadius.circular(22),
            child: SizedBox(
              width: 200,
              child: Stack(
                fit: StackFit.expand,
                children: [
                  PlacePhoto(placeById(_cover[c]!), radius: 22, emojiSize: 60),
                  DecoratedBox(
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(22),
                      gradient: const LinearGradient(
                        begin: Alignment.topCenter,
                        end: Alignment.bottomCenter,
                        colors: [Colors.black12, Colors.black87],
                      ),
                    ),
                  ),
                  Padding(
                    padding: const EdgeInsets.all(14),
                    child: _cityText(c, count),
                  ),
                ],
              ),
            ),
          ),
        );
      }).toList(),
    ),
  );

  /// The photo used for each city card.
  static const _cover = {
    City.cairo: "cairo-citadel",
    City.giza: "giza-pyramids",
    City.alexandria: "alex-qaitbay",
    City.luxor: "luxor-karnak",
    City.aswan: "aswan-philae",
  };

  Widget _cityText(City c, int count) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      Row(
        mainAxisAlignment: MainAxisAlignment.end,
        children: [
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
            decoration: BoxDecoration(
              color: Colors.white.withValues(alpha: 0.7),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Text(
              "$count places",
              style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w700),
            ),
          ),
        ],
      ),
      const Spacer(),
      Text(
        c.label,
        style: const TextStyle(
          color: Colors.white,
          fontSize: 20,
          fontWeight: FontWeight.w800,
        ),
      ),
      Flexible(
        child: Text(
          c.tagline,
          maxLines: 2,
          overflow: TextOverflow.ellipsis,
          style: const TextStyle(fontSize: 12, color: Colors.white70),
        ),
      ),
    ],
  );
}

// ============================================================ DAY PLAN
class _DayPlan extends StatelessWidget {
  const _DayPlan();

  @override
  Widget build(BuildContext context) {
    final steps = [
      ("7:00", "Pyramids of Giza – enter early, fewer crowds", "giza-pyramids"),
      ("12:30", "Lunch break – try koshary nearby", null),
      ("14:00", "Grand Egyptian Museum – Tutankhamun treasures", "giza-gem"),
      ("18:00", "Wed & Sat the museum is open until 9 PM", null),
    ];
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [Color(0xFF13403E), AppColors.teal],
        ),
        borderRadius: BorderRadius.circular(22),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Text(
                "ONE-DAY ROUTE",
                style: TextStyle(
                  color: Colors.white70,
                  fontSize: 12,
                  letterSpacing: 1.2,
                ),
              ),
              const Spacer(),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 4,
                ),
                decoration: BoxDecoration(
                  color: AppColors.gold,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: const Text(
                  "Suggested",
                  style: TextStyle(fontSize: 11, fontWeight: FontWeight.w800),
                ),
              ),
            ],
          ),
          const SizedBox(height: 6),
          const Text(
            "Pyramids & Grand Egyptian Museum",
            style: TextStyle(
              color: Colors.white,
              fontSize: 20,
              fontWeight: FontWeight.w800,
            ),
          ),
          const SizedBox(height: 12),
          ...steps.map(
            (s) => InkWell(
              onTap: s.$3 == null
                  ? null
                  : () => openPlace(context, placeById(s.$3!)),
              child: Padding(
                padding: const EdgeInsets.symmetric(vertical: 8),
                child: Row(
                  children: [
                    const Icon(
                      Icons.radio_button_checked,
                      size: 16,
                      color: AppColors.gold,
                    ),
                    const SizedBox(width: 10),
                    SizedBox(
                      width: 48,
                      child: Text(
                        s.$1,
                        style: const TextStyle(
                          color: Colors.white,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                    ),
                    Expanded(
                      child: Text(
                        s.$2,
                        style: const TextStyle(color: Colors.white),
                      ),
                    ),
                    if (s.$3 != null)
                      const Icon(Icons.chevron_right, color: Colors.white54),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

// ============================================================ TICKETS
class _TicketPrices extends StatelessWidget {
  const _TicketPrices();

  @override
  Widget build(BuildContext context) {
    final priced = allPlaces
        .where((p) => p.tickets.foreigners != null)
        .toList();
    return SizedBox(
      height: 214,
      child: ListView(
        scrollDirection: Axis.horizontal,
        children: priced
            .map(
              (p) => Padding(
                padding: const EdgeInsets.only(right: 12),
                child: SizedBox(
                  width: 170,
                  child: Card(
                    clipBehavior: Clip.antiAlias,
                    child: InkWell(
                      onTap: () => openPlace(context, p),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          Stack(
                            children: [
                              PlacePhoto(p, height: 90, radius: 0),
                              Positioned(
                                top: 8,
                                right: 8,
                                child: Pill(p.city.label, color: Colors.white),
                              ),
                            ],
                          ),
                          Expanded(
                            child: Padding(
                              padding: const EdgeInsets.fromLTRB(12, 8, 12, 10),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    p.name,
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: const TextStyle(
                                      fontWeight: FontWeight.w700,
                                    ),
                                  ),
                                  const Spacer(),
                                  _priceLine("🌍", p.tickets.foreigners!),
                                  _priceLine("🏠", p.tickets.egyptians ?? "–"),
                                ],
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            )
            .toList(),
      ),
    );
  }

  Widget _priceLine(String icon, String price) => Padding(
    padding: const EdgeInsets.only(top: 2),
    child: Row(
      children: [
        Text(icon, style: const TextStyle(fontSize: 12)),
        const SizedBox(width: 6),
        Text(
          price,
          style: const TextStyle(
            fontWeight: FontWeight.w800,
            color: AppColors.teal,
          ),
        ),
      ],
    ),
  );
}

// ============================================================ FACTS
class _FactsCarousel extends StatefulWidget {
  const _FactsCarousel();
  @override
  State<_FactsCarousel> createState() => _FactsCarouselState();
}

class _FactsCarouselState extends State<_FactsCarousel> {
  static const _facts = [
    (
      "🔺",
      "The Pyramids of Giza were built over 4,500 years ago as tombs for the pharaohs.",
      "giza-pyramids",
    ),
    (
      "🏛️",
      "Karnak's Great Hypostyle Hall has 134 massive columns.",
      "luxor-karnak",
    ),
    (
      "🛕",
      "Philae Temple was moved block by block with UNESCO's help to save it from flooding.",
      "aswan-philae",
    ),
    (
      "🪨",
      "The Unfinished Obelisk is still attached to the bedrock in Aswan's quarries.",
      "aswan-unfinished-obelisk",
    ),
    (
      "🏰",
      "Qaitbay Citadel stands on the spot of the ancient Lighthouse of Alexandria.",
      "alex-qaitbay",
    ),
  ];
  final _ctrl = PageController(viewportFraction: 0.92);
  int _page = 0;

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => Column(
    children: [
      SizedBox(
        height: 112,
        child: PageView.builder(
          controller: _ctrl,
          padEnds: false,
          itemCount: _facts.length,
          onPageChanged: (i) => setState(() => _page = i),
          itemBuilder: (_, i) {
            final f = _facts[i];
            return Padding(
              padding: const EdgeInsets.only(right: 10),
              child: InkWell(
                borderRadius: BorderRadius.circular(20),
                onTap: () => openPlace(context, placeById(f.$3)),
                child: Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: const Color(0xFFFFF6E3),
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(color: const Color(0xFFF3DFB3)),
                  ),
                  child: Row(
                    children: [
                      PlacePhoto(
                        placeById(f.$3),
                        width: 76,
                        height: 76,
                        emojiSize: 34,
                      ),
                      const SizedBox(width: 14),
                      Expanded(
                        child: Text(
                          f.$2,
                          style: const TextStyle(
                            height: 1.4,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            );
          },
        ),
      ),
      const SizedBox(height: 10),
      Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: List.generate(
          _facts.length,
          (i) => AnimatedContainer(
            duration: const Duration(milliseconds: 250),
            margin: const EdgeInsets.symmetric(horizontal: 3),
            width: i == _page ? 18 : 7,
            height: 7,
            decoration: BoxDecoration(
              color: i == _page ? AppColors.teal : AppColors.border,
              borderRadius: BorderRadius.circular(4),
            ),
          ),
        ),
      ),
    ],
  );
}

// ============================================================ FOOD
class _Dishes extends StatelessWidget {
  const _Dishes();

  static const _emoji = {
    "Koshary": "🍝",
    "Ful Medames": "🫘",
    "Taameya (Egyptian falafel)": "🧆",
    "Molokhia": "🥬",
    "Fattah": "🍚",
    "Mahshi": "🫑",
  };

  @override
  Widget build(BuildContext context) {
    final dishes = allActivities.firstWhere((a) => a.id == "act-food").extras;
    return SizedBox(
      height: 104,
      child: ListView(
        scrollDirection: Axis.horizontal,
        children: dishes
            .map(
              (d) => Container(
                width: 96,
                margin: const EdgeInsets.only(right: 10),
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(18),
                  border: Border.all(color: AppColors.border),
                ),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text(
                      _emoji[d] ?? "🍽️",
                      style: const TextStyle(fontSize: 32),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      d.split(" (").first,
                      textAlign: TextAlign.center,
                      maxLines: 2,
                      style: const TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ],
                ),
              ),
            )
            .toList(),
      ),
    );
  }
}

// ============================================================ TRANSPORT
class _TransportRow extends StatelessWidget {
  const _TransportRow();

  @override
  Widget build(BuildContext context) => Row(
    children: luxorAswanTransport
        .map(
          (t) => Expanded(
            child: Padding(
              padding: EdgeInsets.only(
                right: t == luxorAswanTransport.last ? 0 : 10,
              ),
              child: InkWell(
                borderRadius: BorderRadius.circular(18),
                onTap: t.bookingUrl == null
                    ? null
                    : () => openLink(context, t.bookingUrl!),
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    vertical: 14,
                    horizontal: 8,
                  ),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(18),
                    border: Border.all(color: AppColors.border),
                  ),
                  child: Column(
                    children: [
                      Text(t.emoji, style: const TextStyle(fontSize: 28)),
                      const SizedBox(height: 6),
                      Text(
                        t.title,
                        textAlign: TextAlign.center,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          fontWeight: FontWeight.w700,
                          fontSize: 13,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Pill(t.duration ?? ""),
                    ],
                  ),
                ),
              ),
            ),
          ),
        )
        .toList(),
  );
}

// ============================================================ ESSENTIALS
class _Essentials extends StatelessWidget {
  const _Essentials();

  @override
  Widget build(BuildContext context) {
    const tips = [
      ("👮", "Tourist Police", "Call 126 – free, 24/7"),
      ("💵", "Baksheesh", "10–20 EGP tip is normal"),
      ("🛍️", "Bargaining", "Start near half the first price"),
      ("🧢", "Sun & water", "Hat, sunscreen, water"),
      ("👟", "Comfy shoes", "Sites mean lots of walking"),
      ("🧕", "Dress modestly", "At mosques and churches"),
    ];
    // Two tiles per row; each row grows to fit its text (no overflow).
    Widget tile((String, String, String) t) => Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.border),
      ),
      child: Row(
        children: [
          Text(t.$1, style: const TextStyle(fontSize: 26)),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  t.$2,
                  style: const TextStyle(
                    fontWeight: FontWeight.w800,
                    fontSize: 13,
                  ),
                ),
                Text(
                  t.$3,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(fontSize: 11, color: AppColors.muted),
                ),
              ],
            ),
          ),
        ],
      ),
    );

    return Column(
      children: [
        for (var i = 0; i < tips.length; i += 2)
          Padding(
            padding: const EdgeInsets.only(bottom: 10),
            child: IntrinsicHeight(
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Expanded(child: tile(tips[i])),
                  const SizedBox(width: 10),
                  Expanded(
                    child: i + 1 < tips.length
                        ? tile(tips[i + 1])
                        : const SizedBox(),
                  ),
                ],
              ),
            ),
          ),
      ],
    );
  }
}

// ============================================================ SOS
class _SosBanner extends StatelessWidget {
  final VoidCallback onTap;
  const _SosBanner({required this.onTap});

  @override
  Widget build(BuildContext context) => InkWell(
    onTap: onTap,
    borderRadius: BorderRadius.circular(20),
    child: Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.redSoft,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: const Color(0xFFF7C9C9)),
      ),
      child: const Row(
        children: [
          EmojiBox("🚨", color: AppColors.red, size: 46),
          SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  "Had a problem?",
                  style: TextStyle(fontWeight: FontWeight.w800, fontSize: 16),
                ),
                Text(
                  "Report a scam or accident to the Tourist Police",
                  style: TextStyle(color: AppColors.red),
                ),
              ],
            ),
          ),
          Icon(Icons.chevron_right, color: AppColors.red),
        ],
      ),
    ),
  );
}
