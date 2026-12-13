import "package:material_ui/material_ui.dart";

import "/data/repository.dart";
import "/models/models.dart";
import "/services/auth_service.dart";
import "/theme.dart";
import "/Widgets/common.dart";
import "place_details_screen.dart";

String get _userId => auth.currentUser.value?.id ?? "guest";

/// Heart that saves / un-saves a place for the signed-in user.
class FavoriteButton extends StatelessWidget {
  final String placeId;
  final Color color;
  const FavoriteButton({
    super.key,
    required this.placeId,
    this.color = Colors.white,
  });

  @override
  Widget build(BuildContext context) => ValueListenableBuilder<int>(
    valueListenable: repo.changes,
    builder: (_, _, _) => FutureBuilder<Set<String>>(
      future: repo.getFavorites(_userId),
      builder: (_, snap) {
        final saved = snap.data?.contains(placeId) ?? false;
        return IconButton(
          tooltip: saved ? "Remove from saved" : "Save place",
          icon: Icon(
            saved ? Icons.favorite : Icons.favorite_border,
            color: saved ? AppColors.red : color,
          ),
          onPressed: () => repo.toggleFavorite(_userId, placeId),
        );
      },
    ),
  );
}

class FavoritesScreen extends StatelessWidget {
  const FavoritesScreen({super.key});

  Future<List<Place>> _load() async {
    final ids = await repo.getFavorites(_userId);
    final all = await repo.getPlaces();
    return all.where((p) => ids.contains(p.id)).toList();
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: Text("Saved places", style: serif(size: 22))),
    body: PageWidth(
      max: 1000,
      child: ValueListenableBuilder<int>(
        valueListenable: repo.changes,
        builder: (_, _, _) => FutureBuilder<List<Place>>(
          future: _load(),
          builder: (_, snap) {
            final list = snap.data ?? const <Place>[];
            if (snap.connectionState == ConnectionState.done && list.isEmpty) {
              return const Center(
                child: Padding(
                  padding: EdgeInsets.all(32),
                  child: Text(
                    "Nothing saved yet.\nTap the ♥ on any place to keep it here.",
                    textAlign: TextAlign.center,
                    style: TextStyle(height: 1.5),
                  ),
                ),
              );
            }
            return ListView.separated(
              padding: const EdgeInsets.all(16),
              itemCount: list.length,
              separatorBuilder: (_, _) => const SizedBox(height: 8),
              itemBuilder: (_, i) {
                final p = list[i];
                return Card(
                  child: ListTile(
                    contentPadding: const EdgeInsets.all(8),
                    leading: PlacePhoto(p, width: 56, height: 56),
                    title: Text(
                      p.name,
                      style: const TextStyle(fontWeight: FontWeight.w600),
                    ),
                    subtitle: Text("${p.city.label} · ${p.category}"),
                    trailing: FavoriteButton(
                      placeId: p.id,
                      color: AppColors.muted,
                    ),
                    onTap: () => Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => PlaceDetailsScreen(place: p),
                      ),
                    ),
                  ),
                );
              },
            );
          },
        ),
      ),
    ),
  );
}
