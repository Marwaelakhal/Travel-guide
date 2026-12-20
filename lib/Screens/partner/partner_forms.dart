// PARTNER – forms for the business details, a room type and a menu dish.
import "package:material_ui/material_ui.dart";

import "../../widgets/common.dart";
import "../../models/business.dart";
import "../../models/models.dart";
import "../../services/auth_service.dart";
import "../../services/business_service.dart";
import "../../theme.dart";
import "../../widgets/business_widgets.dart";
import "../../widgets/photo.dart";

String? _required(String? v) => (v ?? "").trim().isEmpty ? "Required" : null;

String? _link(String? v) {
  final s = (v ?? "").trim();
  if (s.isEmpty) return null;
  return s.startsWith("https://") ? null : "Must start with https://";
}

String? _positive(String? v) {
  final n = int.tryParse((v ?? "").trim());
  return n == null || n <= 0 ? "Enter a number above 0" : null;
}

String? _optionalPositive(String? v) {
  if ((v ?? "").trim().isEmpty) return null;
  return _positive(v);
}

String? _clean(TextEditingController c) =>
    c.text.trim().isEmpty ? null : c.text.trim();

List<String> _list(TextEditingController c) =>
    c.text.split(",").map((s) => s.trim()).where((s) => s.isNotEmpty).toList();

Widget _field(
  String label,
  TextEditingController c, {
  String? Function(String?)? validator,
  int lines = 1,
  String? hint,
  String? helper,
  TextInputType? keyboard,
  Key? key,
}) => Padding(
  padding: const EdgeInsets.only(bottom: 12),
  child: TextFormField(
    key: key,
    controller: c,
    validator: validator,
    maxLines: lines,
    keyboardType: keyboard,
    decoration: InputDecoration(
      labelText: label,
      hintText: hint,
      helperText: helper,
    ),
  ),
);

Future<void> _save(
  BuildContext context,
  GlobalKey<FormState> form,
  Future<void> Function() work,
  String done,
) async {
  if (!form.currentState!.validate()) return;
  try {
    await work();
    if (!context.mounted) return;
    Navigator.pop(context);
    showSnack(context, done);
  } on BusinessException catch (e) {
    if (context.mounted) showSnack(context, e.message);
  }
}

// =================================================================== business
class BusinessFormScreen extends StatefulWidget {
  final BusinessKind kind;
  final Business? business;

  /// true = shown inside the dashboard (no back button, no pop on save).
  final bool embedded;
  const BusinessFormScreen({
    super.key,
    required this.kind,
    this.business,
    this.embedded = false,
  });

  @override
  State<BusinessFormScreen> createState() => _BusinessFormScreenState();
}

class _BusinessFormScreenState extends State<BusinessFormScreen> {
  final _form = GlobalKey<FormState>();
  Business? get _b => widget.business;
  late final _name = TextEditingController(text: _b?.name);
  late final _area = TextEditingController(text: _b?.area);
  late final _about = TextEditingController(text: _b?.about);
  late final _phone = TextEditingController(text: _b?.phone);
  late final _hours = TextEditingController(text: _b?.openingHours);
  late final _tags = TextEditingController(text: _b?.tags.join(", "));
  late final _policies = TextEditingController(text: _b?.policies);
  late final _discount = TextEditingController(
    text: "${_b?.discountPercent ?? 0}",
  );
  late final _image = TextEditingController(text: _b?.imageUrl);
  late final _credit = TextEditingController(text: _b?.imageCredit);
  late final _map = TextEditingController(text: _b?.mapUrl);
  late City _city = _b?.city ?? City.cairo;

  bool get _hotel => widget.kind == BusinessKind.hotel;

  @override
  void dispose() {
    for (final c in [
      _name,
      _area,
      _about,
      _phone,
      _hours,
      _tags,
      _policies,
      _discount,
      _image,
      _credit,
      _map,
    ]) {
      c.dispose();
    }
    super.dispose();
  }

  Future<void> _submit() async {
    if (!_form.currentState!.validate()) return;
    final me = auth.currentUser.value!;
    final b = Business(
      id: _b?.id ?? "",
      ownerId: _b?.ownerId ?? me.id,
      kind: widget.kind,
      name: _name.text.trim(),
      city: _city,
      area: _area.text.trim(),
      about: _about.text.trim(),
      phone: _phone.text.trim(),
      imageUrl: _clean(_image),
      imageCredit: _clean(_credit),
      mapUrl: _clean(_map),
      openingHours: _clean(_hours),
      tags: _list(_tags),
      policies: _clean(_policies),
      discountPercent: int.tryParse(_discount.text.trim()) ?? 0,
      status: _b?.status ?? BusinessStatus.pending,
      deal: _b?.deal ?? DealType.commission,
      commissionPercent: _b?.commissionPercent ?? 10,
      monthlyFee: _b?.monthlyFee ?? 0,
    );
    try {
      await partners.saveBusiness(me, b);
      if (!mounted) return;
      if (!widget.embedded) Navigator.pop(context);
      showSnack(
        context,
        _b == null ? "Sent to the Rihla team for approval" : "Saved",
      );
    } on BusinessException catch (e) {
      if (mounted) showSnack(context, e.message);
    }
  }

  @override
  Widget build(BuildContext context) {
    final body = Form(
      key: _form,
      child: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          _field(
            _hotel ? "Hotel name" : "Restaurant name",
            _name,
            validator: _required,
            key: const Key("bizName"),
          ),
          DropdownButtonFormField<City>(
            initialValue: _city,
            isExpanded: true,
            decoration: const InputDecoration(labelText: "City"),
            items: [
              for (final c in City.values)
                DropdownMenuItem(value: c, child: Text(c.label)),
            ],
            onChanged: (v) => setState(() => _city = v!),
          ),
          const SizedBox(height: 12),
          _field(
            "Area / address",
            _area,
            validator: _required,
            key: const Key("bizArea"),
          ),
          _field(
            "About",
            _about,
            validator: _required,
            lines: 3,
            key: const Key("bizAbout"),
          ),
          _field(
            "Phone",
            _phone,
            validator: _required,
            keyboard: TextInputType.phone,
            key: const Key("bizPhone"),
          ),
          if (!_hotel)
            _field("Opening hours", _hours, hint: "10:00 AM – 11:00 PM"),
          _field(
            _hotel ? "Amenities" : "Cuisine",
            _tags,
            helper: "Separate with commas",
            hint: _hotel
                ? "Free Wi-Fi, Pool, Breakfast included"
                : "Egyptian, Seafood, Vegetarian",
          ),
          _field(
            _hotel ? "Hotel rules" : "Reservation rules",
            _policies,
            lines: 2,
            hint: _hotel
                ? "Check-in from 2 PM. Free cancellation until 24 h before."
                : "Tables are held for 15 minutes.",
          ),
          _field(
            "Offer for Rihla users (%)",
            _discount,
            keyboard: TextInputType.number,
            helper:
                "0 = no offer. Shown as a badge and taken off every booking.",
            validator: (v) {
              final n = int.tryParse((v ?? "").trim());
              return n == null || n < 0 || n > 90 ? "0 to 90" : null;
            },
          ),
          PhotoField(controller: _image),
          _field("Photo credit", _credit),
          _field(
            "Google Maps link",
            _map,
            validator: _link,
            hint: "https://maps.app.goo.gl/…",
          ),
          FilledButton(
            onPressed: _submit,
            child: Text(_b == null ? "Send for approval" : "Save changes"),
          ),
        ],
      ),
    );
    if (widget.embedded) return body;
    return Scaffold(
      appBar: AppBar(
        title: Text(
          _hotel ? "Your hotel" : "Your restaurant",
          style: serif(size: 22),
        ),
      ),
      body: PageWidth(max: 760, child: body),
    );
  }
}

// =================================================================== room
class RoomFormScreen extends StatefulWidget {
  final String businessId;
  final Room? room;
  const RoomFormScreen({super.key, required this.businessId, this.room});
  @override
  State<RoomFormScreen> createState() => _RoomFormScreenState();
}

class _RoomFormScreenState extends State<RoomFormScreen> {
  final _form = GlobalKey<FormState>();
  late final _name = TextEditingController(text: widget.room?.name);
  late final _about = TextEditingController(text: widget.room?.about);
  late final _price = TextEditingController(
    text: widget.room?.pricePerNight.toString(),
  );
  late final _guests = TextEditingController(
    text: "${widget.room?.maxGuests ?? 2}",
  );
  late final _count = TextEditingController(text: "${widget.room?.count ?? 1}");
  late final _amenities = TextEditingController(
    text: widget.room?.amenities.join(", "),
  );
  late final _weekend = TextEditingController(
    text: widget.room?.weekendPrice?.toString(),
  );
  late final _numbers = TextEditingController(
    text: widget.room?.numbers.join(", "),
  );
  late bool _active = widget.room?.active ?? true;

  @override
  void dispose() {
    for (final c in [
      _name,
      _about,
      _price,
      _guests,
      _count,
      _amenities,
      _weekend,
      _numbers,
    ]) {
      c.dispose();
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(
      title: Text(
        widget.room == null ? "Add room type" : "Edit room",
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
              "Room name",
              _name,
              validator: _required,
              hint: "Standard double",
              key: const Key("roomName"),
            ),
            _field("Description", _about, lines: 2),
            _field(
              "Price per night (EGP)",
              _price,
              validator: _positive,
              keyboard: TextInputType.number,
              key: const Key("roomPrice"),
            ),
            _field(
              "Weekend price (optional)",
              _weekend,
              validator: _optionalPositive,
              keyboard: TextInputType.number,
              helper: "Charged for Thursday and Friday nights",
              key: const Key("roomWeekend"),
            ),
            Row(
              children: [
                Expanded(
                  child: _field(
                    "Max guests",
                    _guests,
                    validator: _positive,
                    keyboard: TextInputType.number,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: _field(
                    "How many rooms",
                    _count,
                    validator: _positive,
                    keyboard: TextInputType.number,
                  ),
                ),
              ],
            ),
            _field(
              "Room numbers (optional)",
              _numbers,
              helper: "e.g. 101, 102, 103 – fills \"How many rooms\" for you",
              key: const Key("roomNumbers"),
            ),
            _field(
              "Amenities",
              _amenities,
              helper: "Separate with commas",
              hint: "Air conditioning, Balcony",
            ),
            SwitchListTile(
              contentPadding: EdgeInsets.zero,
              title: const Text("Open for booking"),
              value: _active,
              onChanged: (v) => setState(() => _active = v),
            ),
            const SizedBox(height: 8),
            FilledButton(
              onPressed: () => _save(
                context,
                _form,
                () => partners.saveRoom(
                  auth.currentUser.value!,
                  Room(
                    id: widget.room?.id ?? "",
                    businessId: widget.businessId,
                    name: _name.text,
                    about: _about.text.trim(),
                    pricePerNight: int.parse(_price.text.trim()),
                    maxGuests: int.parse(_guests.text.trim()),
                    count: int.parse(_count.text.trim()),
                    amenities: _list(_amenities),
                    active: _active,
                    numbers: _list(_numbers),
                    weekendPrice: int.tryParse(_weekend.text.trim()),
                  ),
                ),
                "Room saved",
              ),
              child: const Text("Save room"),
            ),
          ],
        ),
      ),
    ),
  );
}

// =================================================================== dish
class MenuItemFormScreen extends StatefulWidget {
  final String businessId;
  final MenuItem? item;
  const MenuItemFormScreen({super.key, required this.businessId, this.item});
  @override
  State<MenuItemFormScreen> createState() => _MenuItemFormScreenState();
}

class _MenuItemFormScreenState extends State<MenuItemFormScreen> {
  final _form = GlobalKey<FormState>();
  late final _name = TextEditingController(text: widget.item?.name);
  late final _about = TextEditingController(text: widget.item?.about);
  late final _price = TextEditingController(
    text: widget.item?.price.toString(),
  );
  late final _section = TextEditingController(
    text: widget.item?.section ?? "Main dishes",
  );
  late bool _active = widget.item?.active ?? true;

  @override
  void dispose() {
    for (final c in [_name, _about, _price, _section]) {
      c.dispose();
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(
      title: Text(
        widget.item == null ? "Add dish" : "Edit dish",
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
              "Dish name",
              _name,
              validator: _required,
              key: const Key("dishName"),
            ),
            _field("Description", _about, lines: 2),
            _field(
              "Price (EGP)",
              _price,
              validator: _positive,
              keyboard: TextInputType.number,
              key: const Key("dishPrice"),
            ),
            _field(
              "Menu section",
              _section,
              hint: "Main dishes, Desserts, Drinks",
            ),
            SwitchListTile(
              contentPadding: EdgeInsets.zero,
              title: const Text("Available today"),
              value: _active,
              onChanged: (v) => setState(() => _active = v),
            ),
            const SizedBox(height: 8),
            FilledButton(
              onPressed: () => _save(
                context,
                _form,
                () => partners.saveMenuItem(
                  auth.currentUser.value!,
                  MenuItem(
                    id: widget.item?.id ?? "",
                    businessId: widget.businessId,
                    name: _name.text,
                    about: _about.text.trim(),
                    price: int.parse(_price.text.trim()),
                    section: _section.text,
                    active: _active,
                  ),
                ),
                "Dish saved",
              ),
              child: const Text("Save dish"),
            ),
          ],
        ),
      ),
    ),
  );
}
