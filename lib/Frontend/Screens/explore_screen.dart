import "package:material_ui/material_ui.dart";

import "../../data/repository.dart";
import "../../models/models.dart";
import "../navigation.dart";
import "../theme.dart";
import "../widgets/common.dart";
import "../widgets/figma.dart";

class ExploreScreen extends StatefulWidget {
  const ExploreScreen({super.key});
  @override
  State<ExploreScreen> createState() => _ExploreScreenState();
}

class _ExploreScreenState extends State<ExploreScreen> {
  List<Place> _all = [];
  final _search = TextEditingController();

  @override
  void initState() {
    super.initState();
    repo.getPlaces().then((p) => setState(() => _all = p));
    for (final n in [exploreCity, exploreCategory, exploreSearch]) {
      n.addListener(_rebuild);
    }
  }

  @override
  void dispose() {
    for (final n in [exploreCity, exploreCategory, exploreSearch]) {
      n.removeListener(_rebuild);
    }
    _search.dispose();
    super.dispose();
  }

  void _rebuild() {
    // Keep the text box in sync when Home sets a search.
    if (_search.text != exploreSearch.value) {
      _search.text = exploreSearch.value;
    }
    setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    final city = exploreCity.value;
    final category = exploreCategory.value;
    final query = exploreSearch.value.toLowerCase();
    final categories = <String>{"All", ..._all.map((p) => p.category)}.toList();
    final places = _all.where((p) {
      if (city != null && p.city != city) return false;
      if (category != "All" && p.category != category) return false;
      if (query.isNotEmpty &&
          !"${p.name} ${p.about} ${p.area ?? ""} ${p.city.label}"
              .toLowerCase()
              .contains(query)) {
        return false;
      }
      return true;
    }).toList();

    return ListView(
      padding: const EdgeInsets.only(bottom: 24),
      children: [
        CurvedPhotoHeader(
          url: Photos.muizzNight.url,
          credit: Photos.muizzNight.credit,
          height: 230,
          title: "Explore Egypt",
          subtitle: "Picked for you",
        ),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              TextField(
                controller: _search,
                onChanged: (v) => exploreSearch.value = v,
                decoration: InputDecoration(
                  hintText: "Search places…",
                  prefixIcon: const Icon(Icons.search),
                  suffixIcon: query.isEmpty
                      ? null
                      : IconButton(
                          icon: const Icon(Icons.close),
                          onPressed: () => exploreSearch.value = "",
                        ),
                  filled: true,
                  fillColor: Colors.white,
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(16),
                    borderSide: const BorderSide(color: AppColors.border),
                  ),
                  enabledBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(16),
                    borderSide: const BorderSide(color: AppColors.border),
                  ),
                ),
              ),
              const SizedBox(height: 14),
              SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                child: Row(
                  children: [
                    _chip(
                      "All cities",
                      city == null,
                      () => exploreCity.value = null,
                    ),
                    ...City.values.map(
                      (c) => _chip(
                        c.label,
                        city == c,
                        () => exploreCity.value = c,
                        emoji: c.emoji,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 8),
              SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                child: Row(
                  children: categories
                      .map(
                        (c) => _chip(
                          c,
                          category == c,
                          () => exploreCategory.value = c,
                          small: true,
                        ),
                      )
                      .toList(),
                ),
              ),
              if (city != null) ...[
                const SizedBox(height: 14),
                _CityBanner(city),
              ],
              const SizedBox(height: 14),
              Text(
                "${places.length} places",
                style: const TextStyle(color: AppColors.muted),
              ),
              const SizedBox(height: 8),
              if (places.isEmpty)
                const Padding(
                  padding: EdgeInsets.all(40),
                  child: Center(child: Text("No places match your filters")),
                ),
              ...places.map(
                (p) => Padding(
                  padding: const EdgeInsets.only(bottom: 10),
                  child: PlaceTile(p),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _chip(
    String label,
    bool selected,
    VoidCallback onTap, {
    bool small = false,
    String? emoji,
  }) => Padding(
    padding: const EdgeInsets.only(right: 8),
    child: ChoiceChip(
      // Emoji goes in its own avatar slot so the city name is never cut off.
      avatar: emoji == null
          ? null
          : SizedBox(
              width: 20,
              child: Text(emoji, style: const TextStyle(fontSize: 14)),
            ),
      label: Text(label, softWrap: false),
      selected: selected,
      showCheckmark: false,
      onSelected: (_) => onTap(),
      labelStyle: TextStyle(
        color: selected ? Colors.white : AppColors.text,
        fontWeight: FontWeight.w600,
        fontSize: small ? 12 : 14,
      ),
    ),
  );
}

class _CityBanner extends StatelessWidget {
  final City city;
  const _CityBanner(this.city);
  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.all(16),
    decoration: BoxDecoration(
      color: cityColor(city),
      borderRadius: BorderRadius.circular(18),
    ),
    child: Row(
      children: [
        Text(city.emoji, style: const TextStyle(fontSize: 40)),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                city.label,
                style: const TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.w800,
                ),
              ),
              Text(city.tagline),
            ],
          ),
        ),
      ],
    ),
  );
}
