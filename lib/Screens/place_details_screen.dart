import "package:material_ui/material_ui.dart";

import "../data/repository.dart";
import "../models/models.dart";
import "../services/auth_service.dart";
import "../theme.dart";
import "../Utils/links.dart";
import "../Widgets/common.dart";
import "favorites_screen.dart";

class PlaceDetailsScreen extends StatefulWidget {
  final Place place;
  const PlaceDetailsScreen({super.key, required this.place});

  @override
  State<PlaceDetailsScreen> createState() => _PlaceDetailsScreenState();
}

class _PlaceDetailsScreenState extends State<PlaceDetailsScreen> {
  Place get place => widget.place;

  @override
  void initState() {
    super.initState();
    // Remember it for the "Recently viewed" row on Home.
    // After the first frame, so Home is not rebuilt while this page builds.
    Future.microtask(
      () => repo.markViewed(auth.currentUser.value?.id ?? "guest", place.id),
    );
  }

  @override
  Widget build(BuildContext context) {
    final t = place.tickets;
    return Scaffold(
      body: PageWidth(
        max: 960,
        child: CustomScrollView(
          slivers: [
            SliverAppBar(
              pinned: true,
              expandedHeight: 280,
              backgroundColor: cityColor(place.city),
              foregroundColor: Colors.white,
              leading: Padding(
                padding: const EdgeInsets.all(8),
                child: CircleAvatar(
                  backgroundColor: Colors.black38,
                  child: IconButton(
                    tooltip: "Back",
                    icon: const Icon(Icons.arrow_back, color: Colors.white),
                    onPressed: () => Navigator.pop(context),
                  ),
                ),
              ),
              actions: [
                Padding(
                  padding: const EdgeInsets.all(8),
                  child: CircleAvatar(
                    backgroundColor: Colors.black38,
                    child: FavoriteButton(placeId: place.id),
                  ),
                ),
              ],
              flexibleSpace: FlexibleSpaceBar(
                background: Stack(
                  fit: StackFit.expand,
                  children: [
                    PlacePhoto(place, radius: 0, emojiSize: 90),
                    // Soft dark fade at the bottom so the credit is readable.
                    const DecoratedBox(
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          begin: Alignment.center,
                          end: Alignment.bottomCenter,
                          colors: [Colors.transparent, Colors.black54],
                        ),
                      ),
                    ),
                    if (place.imageCredit != null)
                      Positioned(
                        right: 10,
                        bottom: 8,
                        left: 10,
                        child: Text(
                          place.imageCredit!,
                          textAlign: TextAlign.right,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            color: Colors.white70,
                            fontSize: 10,
                          ),
                        ),
                      ),
                  ],
                ),
              ),
            ),
            SliverPadding(
              padding: const EdgeInsets.fromLTRB(20, 20, 20, 120),
              sliver: SliverList.list(
                children: [
                  Wrap(
                    spacing: 8,
                    children: [
                      Pill("${place.city.emoji} ${place.city.label}"),
                      Pill(
                        place.category,
                        color: const Color(0xFFFFF3D6),
                        textColor: const Color(0xFF9A6B00),
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),
                  Text(
                    place.name,
                    style: const TextStyle(
                      fontSize: 26,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  const SizedBox(height: 10),
                  Text(
                    place.about,
                    style: const TextStyle(
                      fontSize: 15,
                      height: 1.5,
                      color: AppColors.text,
                    ),
                  ),
                  if (place.highlights.isNotEmpty) ...[
                    const SectionTitle("Highlights"),
                    ...place.highlights.map((h) => _Bullet(h)),
                  ],
                  const SectionTitle("Good to know"),
                  Card(
                    child: Padding(
                      padding: const EdgeInsets.all(14),
                      child: Column(
                        children: [
                          if (place.area != null)
                            _InfoRow(
                              Icons.place_outlined,
                              "Location",
                              place.area!,
                            ),
                          if (place.metro != null)
                            _InfoRow(
                              Icons.subway_outlined,
                              "Nearest metro",
                              place.metro!,
                            ),
                          if (place.openingHours != null)
                            _InfoRow(
                              Icons.schedule,
                              "Opening hours",
                              place.openingHours!,
                            ),
                          if (place.bestTime != null)
                            _InfoRow(
                              Icons.wb_sunny_outlined,
                              "Best time",
                              place.bestTime!,
                            ),
                        ],
                      ),
                    ),
                  ),
                  if (!t.isEmpty) ...[
                    const SectionTitle("Tickets"),
                    _TicketsCard(t),
                  ],
                  if (place.facilities.isNotEmpty) ...[
                    const SectionTitle("Facilities"),
                    Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: place.facilities
                          .map((f) => Chip(label: Text(f)))
                          .toList(),
                    ),
                  ],
                  if (place.tips.isNotEmpty) ...[
                    const SectionTitle("Rihla tips"),
                    ...place.tips.map((h) => _Bullet(h, icon: "💡")),
                  ],
                ],
              ),
            ),
          ],
        ),
      ),
      bottomSheet: Container(
        color: Colors.white,
        padding: const EdgeInsets.fromLTRB(16, 12, 16, 24),
        child: Row(
          children: [
            if (place.mapUrl != null)
              Expanded(
                child: OutlinedButton.icon(
                  onPressed: () => openLink(context, place.mapUrl!),
                  icon: const Icon(Icons.map_outlined),
                  label: const Text("Open map"),
                  style: OutlinedButton.styleFrom(
                    minimumSize: const Size.fromHeight(50),
                  ),
                ),
              ),
            if (place.mapUrl != null && place.bookingUrl != null)
              const SizedBox(width: 10),
            if (place.bookingUrl != null)
              Expanded(
                child: FilledButton.icon(
                  onPressed: () => openLink(context, place.bookingUrl!),
                  icon: const Icon(Icons.confirmation_number_outlined),
                  label: Text(
                    place.bookingLabel ?? "Book tickets",
                    overflow: TextOverflow.ellipsis,
                  ),
                  style: FilledButton.styleFrom(
                    minimumSize: const Size.fromHeight(50),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

class _Bullet extends StatelessWidget {
  final String text;
  final String icon;
  const _Bullet(this.text, {this.icon = "•"});
  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(bottom: 6),
    child: Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SizedBox(width: 24, child: Text(icon)),
        Expanded(child: Text(text, style: const TextStyle(height: 1.4))),
      ],
    ),
  );
}

class _InfoRow extends StatelessWidget {
  final IconData icon;
  final String label;
  final String value;
  const _InfoRow(this.icon, this.label, this.value);
  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.symmetric(vertical: 6),
    child: Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(icon, size: 20, color: AppColors.teal),
        const SizedBox(width: 10),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                label,
                style: const TextStyle(fontSize: 12, color: AppColors.muted),
              ),
              Text(value, style: const TextStyle(fontWeight: FontWeight.w600)),
            ],
          ),
        ),
      ],
    ),
  );
}

class _TicketsCard extends StatelessWidget {
  final Tickets t;
  const _TicketsCard(this.t);

  @override
  Widget build(BuildContext context) {
    Widget row(String who, String? adult, String? student) => Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        children: [
          Expanded(
            child: Text(
              who,
              style: const TextStyle(fontWeight: FontWeight.w600),
            ),
          ),
          SizedBox(
            width: 80,
            child: Text(
              adult ?? "–",
              textAlign: TextAlign.end,
              style: const TextStyle(fontWeight: FontWeight.w800),
            ),
          ),
          SizedBox(
            width: 80,
            child: Text(
              student ?? "–",
              textAlign: TextAlign.end,
              style: const TextStyle(color: AppColors.muted),
            ),
          ),
        ],
      ),
    );

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (t.foreigners != null || t.egyptians != null) ...[
              const Row(
                children: [
                  Expanded(child: SizedBox()),
                  SizedBox(
                    width: 80,
                    child: Text(
                      "Adult",
                      textAlign: TextAlign.end,
                      style: TextStyle(fontSize: 12, color: AppColors.muted),
                    ),
                  ),
                  SizedBox(
                    width: 80,
                    child: Text(
                      "Student",
                      textAlign: TextAlign.end,
                      style: TextStyle(fontSize: 12, color: AppColors.muted),
                    ),
                  ),
                ],
              ),
              row("🌍 Foreigners", t.foreigners, t.foreignersStudent),
              const Divider(color: AppColors.border),
              row("🏠 Egyptians", t.egyptians, t.egyptiansStudent),
            ],
            if (t.note != null)
              Padding(
                padding: const EdgeInsets.only(top: 6),
                child: Text(
                  "ℹ️ ${t.note!}",
                  style: const TextStyle(color: AppColors.muted),
                ),
              ),
          ],
        ),
      ),
    );
  }
}
