import "package:material_ui/material_ui.dart";

import "../data/repository.dart";
import "../models/models.dart";
import "../theme.dart";
import "../utils/links.dart";
import "../Widgets/common.dart";
import "../Widgets/figma.dart";

/// Real photo for an activity, when we have one.
String? _photoFor(String activityId) => switch (activityId) {
  "act-desert" => Photos.camelPyramids.url,
  "act-felucca" => Photos.feluccas.url,
  "act-temples" => Photos.luxorNight.url,
  "act-food" => Photos.spices.url,
  "act-alex-history-walk" => Photos.muizzPeople.url,
  _ => null,
};

class ActivitiesScreen extends StatefulWidget {
  const ActivitiesScreen({super.key});
  @override
  State<ActivitiesScreen> createState() => _ActivitiesScreenState();
}

class _ActivitiesScreenState extends State<ActivitiesScreen> {
  List<Activity> _activities = [];
  List<TransportOption> _transport = [];

  @override
  void initState() {
    super.initState();
    Future.wait([repo.getActivities(), repo.getTransport()]).then((r) {
      setState(() {
        _activities = r[0] as List<Activity>;
        _transport = r[1] as List<TransportOption>;
      });
    });
  }

  @override
  Widget build(BuildContext context) {
    final top = _activities.where((a) => a.category != "Alexandria");
    final alex = _activities.where((a) => a.category == "Alexandria");
    return Scaffold(
      body: PageWidth(
        max: 900,
        child: ListView(
          padding: const EdgeInsets.only(bottom: 24),
          children: [
            CurvedPhotoHeader(
              url: Photos.feluccas.url,
              credit: Photos.feluccas.credit,
              height: 250,
              title: "Things to do",
              subtitle: "Experiences across Egypt",
              child: SafeArea(
                child: Align(
                  alignment: Alignment.topLeft,
                  child: Padding(
                    padding: const EdgeInsets.all(8),
                    child: IconButton.filled(
                      tooltip: "Back",
                      style: IconButton.styleFrom(
                        backgroundColor: Colors.white,
                        foregroundColor: AppColors.ink,
                      ),
                      onPressed: () => Navigator.maybePop(context),
                      icon: const Icon(Icons.arrow_back),
                    ),
                  ),
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  const SectionTitle("Top 5 activities in Egypt"),
                  ...top.map((a) => _ActivityTile(a)),
                  const SectionTitle("In Alexandria"),
                  ...alex.map((a) => _ActivityTile(a)),
                  const SectionTitle("Luxor ⇄ Aswan"),
                  ..._transport.map((t) => _TransportTile(t)),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _ActivityTile extends StatelessWidget {
  final Activity a;
  const _ActivityTile(this.a);

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(bottom: 10),
    child: Card(
      child: ListTile(
        contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
        leading: _photoFor(a.id) == null
            ? EmojiBox(a.emoji, color: AppColors.mintLight)
            : ClipRRect(
                borderRadius: BorderRadius.circular(12),
                child: SizedBox(
                  width: 56,
                  height: 56,
                  child: NetPhoto(_photoFor(a.id)!),
                ),
              ),
        title: Text(
          a.title,
          style: const TextStyle(fontWeight: FontWeight.w700),
        ),
        subtitle: Text(
          a.bestPlaces.map((b) => b.name).join(" · "),
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
        ),
        trailing: const Icon(Icons.chevron_right),
        onTap: () => _showDetails(context),
      ),
    ),
  );

  void _showDetails(BuildContext context) => showModalBottomSheet(
    context: context,
    isScrollControlled: true,
    backgroundColor: AppColors.sand,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
    ),
    builder: (_) => DraggableScrollableSheet(
      expand: false,
      initialChildSize: 0.75,
      maxChildSize: 0.95,
      builder: (_, controller) => ListView(
        controller: controller,
        padding: const EdgeInsets.all(20),
        children: [
          Row(
            children: [
              EmojiBox(a.emoji, color: const Color(0xFFFFF3D6), size: 60),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Pill(a.category),
                    const SizedBox(height: 4),
                    Text(
                      a.title,
                      style: const TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          Text(a.description, style: const TextStyle(height: 1.5)),
          const SectionTitle("Best places"),
          ...a.bestPlaces.map(
            (b) => Card(
              margin: const EdgeInsets.only(bottom: 8),
              child: ListTile(
                leading: const Icon(Icons.place, color: AppColors.teal),
                title: Text(
                  b.name,
                  style: const TextStyle(fontWeight: FontWeight.w700),
                ),
                subtitle: Text(b.note),
              ),
            ),
          ),
          if (a.extras.isNotEmpty) ...[
            SectionTitle(a.extrasTitle ?? "More"),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: a.extras.map((e) => Chip(label: Text(e))).toList(),
            ),
          ],
          // The AI tip (a.aiTip) is hidden until the AI part returns.
        ],
      ),
    ),
  );
}

class _TransportTile extends StatelessWidget {
  final TransportOption t;
  const _TransportTile(this.t);

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(bottom: 10),
    child: Card(
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                EmojiBox(t.emoji, color: const Color(0xFFE6F4F1), size: 44),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    t.title,
                    style: const TextStyle(
                      fontWeight: FontWeight.w800,
                      fontSize: 16,
                    ),
                  ),
                ),
                if (t.duration != null) Pill(t.duration!),
              ],
            ),
            const SizedBox(height: 8),
            Text(t.description, style: const TextStyle(color: AppColors.muted)),
            if (t.bookingUrl != null || t.mapUrl != null)
              Padding(
                padding: const EdgeInsets.only(top: 8),
                child: Wrap(
                  spacing: 8,
                  children: [
                    if (t.bookingUrl != null)
                      FilledButton.tonal(
                        onPressed: () => openLink(context, t.bookingUrl!),
                        child: const Text("Book"),
                      ),
                    if (t.mapUrl != null)
                      OutlinedButton(
                        onPressed: () => openLink(context, t.mapUrl!),
                        child: const Text("Map"),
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
