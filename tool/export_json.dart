// Exports the built-in data to database_starter/egypt_data.json
// Run:  dart run tool/export_json.dart
import "dart:convert";
import "dart:io";

import "package:travel_guide/data/egypt_data.dart";

void main() {
  final data = {
    "places": allPlaces.map((p) => p.toJson()).toList(),
    "activities": allActivities.map((a) => a.toJson()).toList(),
    "transport": luxorAswanTransport.map((t) => t.toJson()).toList(),
  };
  final file = File("database_starter/egypt_data.json")
    ..createSync(recursive: true)
    ..writeAsStringSync(const JsonEncoder.withIndent("  ").convert(data));
  stdout.writeln("Wrote ${file.path}: ${allPlaces.length} places, "
      "${allActivities.length} activities, ${luxorAswanTransport.length} transport");
}
