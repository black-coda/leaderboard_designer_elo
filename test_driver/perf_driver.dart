import 'dart:convert';
import 'dart:io';

import 'package:integration_test/integration_test_driver_extended.dart';

/// Host-side driver for the profile-mode frame timing run.
///
/// Writes the `FrameTimingSummarizer` summaries reported by `watchPerformance`
/// in `integration_test/perf_test.dart` to `/tmp/perf_response.json`.
Future<void> main() async {
  await integrationDriver(
    responseDataCallback: (Map<String, dynamic>? data) async {
      if (data == null) return;
      final Map<String, dynamic> summaries = <String, dynamic>{};
      for (final MapEntry<String, dynamic> entry in data.entries) {
        final dynamic value = entry.value;
        if (value is Map &&
            value.containsKey('average_frame_build_time_millis')) {
          summaries[entry.key] = Map<String, dynamic>.from(value);
        }
      }
      await File('/tmp/perf_response.json').writeAsString(
        const JsonEncoder.withIndent('  ').convert(summaries),
      );
    },
  );
}
