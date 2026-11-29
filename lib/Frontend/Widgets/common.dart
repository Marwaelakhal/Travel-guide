import "package:material_ui/material_ui.dart";

import "/models/models.dart";
import "../Screens/place_details_screen.dart";
import "../theme.dart";

Color cityColor(City c) => const {
  City.cairo: Color(0xFFFFE3B3),
  City.giza: Color(0xFFFFD58A),
  City.alexandria: Color(0xFFBFE6F2),
  City.luxor: Color(0xFFF9C98F),
  City.aswan: Color(0xFFBDEBD6),
}[c]!;

class SectionTitle extends StatelessWidget {
  final String text;
  final String? action;
  final VoidCallback? onAction;
  const SectionTitle(this.text, {super.key, this.action, this.onAction});

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.fromLTRB(0, 20, 0, 10),
    child: Row(
      children: [
        Expanded(
          child: Text(
            text,
            style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w800),
          ),
        ),
        if (action != null)
          TextButton(onPressed: onAction, child: Text(action!)),
      ],
    ),
  );
}

class EmojiBox extends StatelessWidget {
  final String emoji;
  final Color color;
  final double size;
  const EmojiBox(this.emoji, {super.key, required this.color, this.size = 52});

  @override
  Widget build(BuildContext context) => Container(
    width: size,
    height: size,
    alignment: Alignment.center,
    decoration: BoxDecoration(
      color: color,
      borderRadius: BorderRadius.circular(size * 0.28),
    ),
    child: Text(emoji, style: TextStyle(fontSize: size * 0.48)),
  );
}

class Pill extends StatelessWidget {
  final String text;
  final Color color;
  final Color textColor;
  const Pill(
    this.text, {
    super.key,
    this.color = const Color(0xFFE6F4F1),
    this.textColor = AppColors.teal,
  });

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
    decoration: BoxDecoration(
      color: color,
      borderRadius: BorderRadius.circular(20),
    ),
    child: Text(
      text,
      style: TextStyle(
        color: textColor,
        fontSize: 12,
        fontWeight: FontWeight.w700,
      ),
    ),
  );
}

/// Photo of a place. While it loads, or if there is no internet / no photo,
/// the place's emoji on its city color is shown instead.
class PlacePhoto extends StatelessWidget {
  final Place place;
  final double? width, height;
  final double radius;
  final double emojiSize;
  const PlacePhoto(
    this.place, {
    super.key,
    this.width,
    this.height,
    this.radius = 14,
    this.emojiSize = 28,
  });

  @override
  Widget build(BuildContext context) {
    final fallback = Container(
      width: width,
      height: height,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [cityColor(place.city), AppColors.gold],
        ),
      ),
      child: Text(place.emoji, style: TextStyle(fontSize: emojiSize)),
    );
    final url = place.imageUrl;
    return ClipRRect(
      borderRadius: BorderRadius.circular(radius),
      child: url == null
          ? fallback
          : Image.network(
              url,
              width: width,
              height: height,
              fit: BoxFit.cover,
              // On web, still show photos from sites that block canvas use.
              webHtmlElementStrategy: WebHtmlElementStrategy.fallback,
              loadingBuilder: (_, child, progress) =>
                  progress == null ? child : fallback,
              errorBuilder: (_, _, _) => fallback,
            ),
    );
  }
}

/// List row used in Explore / Home.
class PlaceTile extends StatelessWidget {
  final Place place;
  const PlaceTile(this.place, {super.key});

  @override
  Widget build(BuildContext context) {
    final price = place.tickets.foreigners;
    return Card(
      child: InkWell(
        borderRadius: BorderRadius.circular(18),
        onTap: () => Navigator.push(
          context,
          MaterialPageRoute(builder: (_) => PlaceDetailsScreen(place: place)),
        ),
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: Row(
            children: [
              PlacePhoto(place, width: 72, height: 72),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      place.name,
                      style: const TextStyle(
                        fontWeight: FontWeight.w700,
                        fontSize: 15,
                      ),
                    ),
                    const SizedBox(height: 3),
                    Text(
                      "${place.city.label} · ${place.category}"
                      "${place.area != null ? " · ${place.area}" : ""}",
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        color: AppColors.muted,
                        fontSize: 13,
                      ),
                    ),
                  ],
                ),
              ),
              if (price != null) ...[
                const SizedBox(width: 8),
                Text(
                  price,
                  style: const TextStyle(
                    fontWeight: FontWeight.w800,
                    fontSize: 13,
                  ),
                ),
              ] else
                const Icon(Icons.chevron_right, color: AppColors.muted),
            ],
          ),
        ),
      ),
    );
  }
}