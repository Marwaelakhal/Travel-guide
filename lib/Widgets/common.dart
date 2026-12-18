import "package:material_ui/material_ui.dart";

import "../models/models.dart";
import "../screens/place_details_screen.dart";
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
              loadingBuilder: (context, child, progress) =>
                  progress == null ? child : fallback,
              errorBuilder: (context, error, stackTrace) => fallback,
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

// ------------------------------------------------------------ big screens
/// Screens at least this wide (tablet, laptop, desktop) get the wide layout.
const wideBreakpoint = 800.0;

/// On big screens keeps a page at a comfortable width, centred. Phones (and
/// anything narrower than [max]) are unchanged.
/// The Rihla logo: the round gold medallion.
class RihlaLogo extends StatelessWidget {
  final double size;
  const RihlaLogo({super.key, this.size = 40});

  @override
  Widget build(BuildContext context) => Image.asset(
    "assets/brand/medallion.png",
    width: size,
    height: size,
    semanticLabel: "Rihla",
  );
}

class PageWidth extends StatelessWidget {
  final double max;
  final Widget child;
  const PageWidth({super.key, this.max = 1100, required this.child});

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, box) {
      if (box.maxWidth <= max) return child;
      return Align(
        alignment: Alignment.topCenter,
        child: SizedBox(
          width: max,
          height: box.maxHeight.isFinite ? box.maxHeight : null,
          child: child,
        ),
      );
    },
  );
}

/// Cards in one column on phones, and side by side (2, 3…) on big screens.
class TileGrid extends StatelessWidget {
  final List<Widget> children;

  /// Narrowest a card may get before the grid drops a column.
  final double minTileWidth;
  final double gap;
  const TileGrid({
    super.key,
    required this.children,
    this.minTileWidth = 340,
    this.gap = 12,
  });

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, box) {
      final cols = ((box.maxWidth + gap) / (minTileWidth + gap)).floor();
      if (cols <= 1) {
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            for (final c in children)
              Padding(
                padding: EdgeInsets.only(bottom: gap - 2),
                child: c,
              ),
          ],
        );
      }
      final w = (box.maxWidth - gap * (cols - 1)) / cols;
      return Wrap(
        spacing: gap,
        runSpacing: gap,
        children: [for (final c in children) SizedBox(width: w, child: c)],
      );
    },
  );
}
