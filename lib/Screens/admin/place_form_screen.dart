import "package:material_ui/material_ui.dart";

import "../../Widgets/common.dart";
import "../../data/repository.dart";
import "../../models/models.dart";
import "../../theme.dart";
import "../../Widgets/photo.dart";

class PlaceFormScreen extends StatefulWidget {
  /// null = add a new place.
  final Place? place;
  const PlaceFormScreen({super.key, this.place});

  @override
  State<PlaceFormScreen> createState() => _PlaceFormScreenState();
}

class _PlaceFormScreenState extends State<PlaceFormScreen> {
  static const _categories = [
    "History",
    "Museum",
    "Market",
    "Nature",
    "Landmark",
    "Religious",
    "Culture",
    "Sightseeing",
  ];

  final _form = GlobalKey<FormState>();
  late final _name = TextEditingController(text: widget.place?.name);
  late final _about = TextEditingController(text: widget.place?.about);
  late final _area = TextEditingController(text: widget.place?.area);
  late final _hours = TextEditingController(text: widget.place?.openingHours);
  late final _foreigners = TextEditingController(
    text: widget.place?.tickets.foreigners,
  );
  late final _egyptians = TextEditingController(
    text: widget.place?.tickets.egyptians,
  );
  late final _image = TextEditingController(text: widget.place?.imageUrl);
  late final _credit = TextEditingController(text: widget.place?.imageCredit);
  late final _map = TextEditingController(text: widget.place?.mapUrl);
  late City _city = widget.place?.city ?? City.cairo;
  late String _category = _categories.contains(widget.place?.category)
      ? widget.place!.category
      : "History";
  bool _saving = false;

  @override
  void dispose() {
    for (final c in [
      _name,
      _about,
      _area,
      _hours,
      _foreigners,
      _egyptians,
      _image,
      _credit,
      _map,
    ]) {
      c.dispose();
    }
    super.dispose();
  }

  String? _required(String? v) => (v ?? "").trim().isEmpty ? "Required" : null;

  String? _link(String? v) {
    final s = (v ?? "").trim();
    if (s.isEmpty) return null;
    return s.startsWith("https://") ? null : "Must start with https://";
  }

  String? _clean(TextEditingController c) =>
      c.text.trim().isEmpty ? null : c.text.trim();

  Future<void> _save() async {
    if (!_form.currentState!.validate()) return;
    setState(() => _saving = true);
    final old = widget.place;
    final place = Place(
      id: old?.id ?? "custom-${DateTime.now().microsecondsSinceEpoch}",
      name: _name.text.trim(),
      city: _city,
      category: _category,
      emoji: old?.emoji ?? "📍",
      about: _about.text.trim(),
      area: _clean(_area),
      metro: old?.metro,
      openingHours: _clean(_hours),
      bestTime: old?.bestTime,
      tickets: Tickets(
        foreigners: _clean(_foreigners),
        foreignersStudent: old?.tickets.foreignersStudent,
        egyptians: _clean(_egyptians),
        egyptiansStudent: old?.tickets.egyptiansStudent,
        note: old?.tickets.note,
      ),
      bookingUrl: old?.bookingUrl,
      bookingLabel: old?.bookingLabel,
      mapUrl: _clean(_map),
      imageUrl: _clean(_image),
      imageCredit: _clean(_credit),
      highlights: old?.highlights ?? const [],
      facilities: old?.facilities ?? const [],
      tips: old?.tips ?? const [],
    );
    if (old == null) {
      await repo.addPlace(place);
    } else {
      await repo.updatePlace(place);
    }
    if (!mounted) return;
    Navigator.pop(context);
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          old == null ? "${place.name} added" : "${place.name} saved",
        ),
      ),
    );
  }

  Widget _field(
    String label,
    TextEditingController c, {
    String? Function(String?)? validator,
    int lines = 1,
    String? hint,
    Key? key,
  }) => Padding(
    padding: const EdgeInsets.only(bottom: 12),
    child: TextFormField(
      key: key,
      controller: c,
      validator: validator,
      maxLines: lines,
      decoration: InputDecoration(labelText: label, hintText: hint),
    ),
  );

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(
      title: Text(
        widget.place == null ? "Add place" : "Edit place",
        style: serif(size: 22),
      ),
    ),
    body: PageWidth(
      max: 760,
      child: Form(
        key: _form,
        child: ListView(
          padding: const EdgeInsets.all(20),
          children: [
            _field(
              "Name",
              _name,
              validator: _required,
              key: const Key("placeName"),
            ),
            Row(
              children: [
                Expanded(
                  child: DropdownButtonFormField<City>(
                    isExpanded: true,
                    initialValue: _city,
                    decoration: const InputDecoration(labelText: "City"),
                    items: [
                      for (final c in City.values)
                        DropdownMenuItem(value: c, child: Text(c.label)),
                    ],
                    onChanged: (v) => setState(() => _city = v!),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: DropdownButtonFormField<String>(
                    isExpanded: true,
                    initialValue: _category,
                    decoration: const InputDecoration(labelText: "Category"),
                    items: [
                      for (final c in _categories)
                        DropdownMenuItem(value: c, child: Text(c)),
                    ],
                    onChanged: (v) => setState(() => _category = v!),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            _field(
              "About",
              _about,
              validator: _required,
              lines: 3,
              key: const Key("placeAbout"),
            ),
            _field("Area", _area, hint: "Old Cairo"),
            _field("Opening hours", _hours, hint: "9:00 AM – 5:00 PM"),
            Row(
              children: [
                Expanded(
                  child: _field(
                    "Price – foreigners",
                    _foreigners,
                    hint: "500 EGP",
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: _field(
                    "Price – Egyptians",
                    _egyptians,
                    hint: "40 EGP",
                  ),
                ),
              ],
            ),
            PhotoField(controller: _image),
            _field("Photo credit", _credit, hint: "Photographer, license"),
            _field(
              "Map link",
              _map,
              validator: _link,
              hint: "https://maps.app.goo.gl/…",
            ),
            const SizedBox(height: 8),
            FilledButton(
              onPressed: _saving ? null : _save,
              child: Text(widget.place == null ? "Add place" : "Save changes"),
            ),
          ],
        ),
      ),
    ),
  );
}
