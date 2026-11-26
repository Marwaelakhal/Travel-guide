import "package:flutter/foundation.dart";

import "../models/models.dart";


class Tabs {
  static const home = 0, explore = 1;
}


final ValueNotifier<City?> exploreCity = ValueNotifier<City?>(null);
final ValueNotifier<String> exploreCategory = ValueNotifier<String>("All");
final ValueNotifier<String> exploreSearch = ValueNotifier<String>("");

void resetExplore() {
  exploreCity.value = null;
  exploreCategory.value = "All";
  exploreSearch.value = "";
}
