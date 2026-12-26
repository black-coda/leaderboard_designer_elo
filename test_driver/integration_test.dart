import 'package:integration_test/integration_test_driver_extended.dart';

/// Host-side driver for `flutter drive`.
///
/// Screenshots are rendered and written on-device by
/// `integration_test/demo_flow_test.dart` (straight from the root
/// `RepaintBoundary`), so the driver only needs to collect the test results.
Future<void> main() async {
  await integrationDriver(
    responseDataCallback: (Map<String, dynamic>? data) async {},
  );
}
