// TOURIST – list of hotels or restaurants on Rihla, by city.
import "package:material_ui/material_ui.dart";

import "../../models/business.dart";
import "../../models/models.dart";
import "../../services/business_service.dart";
import "../../theme.dart";
import "../../Widgets/business_widgets.dart";
import "../../Widgets/common.dart";
import "business_details_screen.dart";

class BusinessListScreen extends StatefulWidget {
  final BusinessKind kind;
  const BusinessListScreen({super.key, required this.kind});
  @override
  State<BusinessListScreen> createState() => _BusinessListScreenState();
}

class _BusinessListScreenState extends State<BusinessListScreen> {
  City? _city;
  bool get _hotel => widget.kind == BusinessKind.hotel;

  Future<List<(Business, int?, double, int)>> _load() async {
    final list = await partners.businesses(kind: widget.kind, city: _city);
    final out = <(Business, int?, double, int)>[];
    for (final b in list) {
      int? from; // cheapest room
      if (_hotel) {
        for (final r in await partners.rooms(b.id, onlyActive: true)) {
          if (from == null || r.pricePerNight < from) from = r.pricePerNight;
        }
      }
      final (avg, count) = ratingOf(await partners.reviews(b.id));
      out.add((b, from, avg, count));
    }
    return out;
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(
      title: Text(_hotel ? "Hotels" : "Restaurants", style: serif(size: 22)),
    ),
    body: PageWidth(
      max: 1100,
      child: ValueListenableBuilder<int>(
        valueListenable: partners.changes,
        builder: (_, _, _) => FutureBuilder(
          future: _load(),
          builder: (_, snap) {
            final rows = snap.data ?? const [];
            return ListView(
              padding: const EdgeInsets.all(16),
              children: [
                SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  child: Row(
                    children: [
                      for (final c in [null, ...City.values])
                        Padding(
                          padding: const EdgeInsets.only(right: 8),
                          child: ChoiceChip(
                            label: Text(c?.label ?? "All cities"),
                            selected: _city == c,
                            onSelected: (_) => setState(() => _city = c),
                          ),
                        ),
                    ],
                  ),
                ),
                const SizedBox(height: 12),
                if (snap.connectionState == ConnectionState.done &&
                    rows.isEmpty)
                  Padding(
                    padding: const EdgeInsets.all(24),
                    child: Text(
                      "No ${_hotel ? "hotels" : "restaurants"} on Rihla in ${_city?.label ?? "Egypt"} yet. Try another city.",
                      textAlign: TextAlign.center,
                    ),
                  ),
                TileGrid(
                  gap: 14,
                  children: [
                    for (final (b, from, avg, count) in rows)
                      Card(
                        clipBehavior: Clip.antiAlias,
                        child: InkWell(
                          onTap: () => Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (_) =>
                                  BusinessDetailsScreen(business: b),
                            ),
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Stack(
                                children: [
                                  BusinessPhoto(
                                    b,
                                    height: 150,
                                    width: double.infinity,
                                    radius: 0,
                                  ),
                                  if (b.discountPercent > 0)
                                    Positioned(
                                      top: 10,
                                      left: 10,
                                      child: Pill(
                                        "${b.discountPercent}% off",
                                        color: AppColors.red,
                                        textColor: Colors.white,
                                      ),
                                    ),
                                ],
                              ),
                              Padding(
                                padding: const EdgeInsets.all(12),
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(b.name, style: serif(size: 19)),
                                    Text(
                                      "${b.city.label} · ${b.area}",
                                      style: const TextStyle(
                                        color: AppColors.muted,
                                        fontSize: 12,
                                      ),
                                    ),
                                    const SizedBox(height: 6),
                                    Wrap(
                                      spacing: 12,
                                      runSpacing: 4,
                                      crossAxisAlignment:
                                          WrapCrossAlignment.center,
                                      children: [
                                        if (count > 0) ...[
                                          Row(
                                            mainAxisSize: MainAxisSize.min,
                                            children: [
                                              Stars(avg, size: 14),
                                              Text(
                                                " ${avg.toStringAsFixed(1)} ($count)",
                                                style: const TextStyle(
                                                  fontSize: 12,
                                                ),
                                              ),
                                            ],
                                          ),
                                        ] else
                                          const Text(
                                            "New on Rihla",
                                            style: TextStyle(fontSize: 12),
                                          ),
                                        if (from != null)
                                          Text(
                                            "from ${egp(from)} / night",
                                            style: const TextStyle(
                                              fontWeight: FontWeight.w700,
                                            ),
                                          ),
                                        if (!_hotel && b.tags.isNotEmpty)
                                          Text(
                                            b.tags.first,
                                            style: const TextStyle(
                                              fontWeight: FontWeight.w600,
                                            ),
                                          ),
                                      ],
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                  ],
                ),
              ],
            );
          },
        ),
      ),
    ),
  );
}
