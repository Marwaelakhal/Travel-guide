// Shared navigation state so the Home dashboard can open
// other tabs with filters already applied.

import "package:flutter/foundation.dart";

import "models/models.dart";

class Tabs {
  static const home = 0, explore = 1, activities = 2, report = 3;
}

/// Explore filters (Home sets them, Explore listens).
final ValueNotifier<City?> exploreCity = ValueNotifier<City?>(null);
final ValueNotifier<String> exploreCategory = ValueNotifier<String>("All");
final ValueNotifier<String> exploreSearch = ValueNotifier<String>("");

/// Clears all Explore filters.
void resetExplore() {
  exploreCity.value = null;
  exploreCategory.value = "All";
  exploreSearch.value = "";
}
