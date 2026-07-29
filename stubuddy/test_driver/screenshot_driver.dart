// Host side of the App Store screenshot capture.
//
// integration_test buffers screenshot requests during the test and replays them
// to this callback once the test finishes, so the bytes must come from the
// framework's own capture at the moment `takeScreenshot` was called — grabbing
// the simulator framebuffer here would just photograph the final screen N times.

import 'dart:io';

import 'package:integration_test/integration_test_driver_extended.dart';

const _outputDir = 'ios/fastlane/screenshots/en-US';

Future<void> main() async {
  await integrationDriver(
    onScreenshot: (String name, List<int> bytes, [Map<String, Object?>? _]) async {
      if (bytes.isEmpty) {
        stderr.writeln('$name: framework returned 0 bytes');
        return false;
      }

      final dir = Directory(_outputDir)..createSync(recursive: true);
      final file = File('${dir.path}/$name.png')..writeAsBytesSync(bytes);
      stdout.writeln('captured ${file.path} (${bytes.length ~/ 1024} KB)');
      return true;
    },
  );
}
