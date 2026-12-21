
import "dart:async";

import "package:travel_guide/services/auth_service.dart";
import "package:travel_guide/services/business_service.dart";

import "fixtures/sample_data.dart";
import "fixtures/partner_sample_data.dart";

Future<void> testExecutable(FutureOr<void> Function() testMain) async {
  auth = demoAuth();
  partners = sampleService();
  await testMain();
}
