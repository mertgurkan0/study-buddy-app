// Strips the alpha channel from captured screenshots.
//
// simctl writes RGBA PNGs, and App Store Connect rejects screenshots that carry
// an alpha channel. The captured pixels are fully opaque, so this drops the
// channel rather than blending — but it checks that assumption first and
// composites over white if anything is genuinely translucent.
//
// Usage: dart run tool/flatten_screenshots.dart <dir>

import 'dart:io';

import 'package:image/image.dart' as img;

void main(List<String> args) {
  final dir = Directory(args.isNotEmpty ? args.first : 'ios/fastlane/screenshots/en-US');
  if (!dir.existsSync()) {
    stderr.writeln('No such directory: ${dir.path}');
    exit(1);
  }

  final files = dir
      .listSync()
      .whereType<File>()
      .where((f) => f.path.toLowerCase().endsWith('.png'))
      .toList()
    ..sort((a, b) => a.path.compareTo(b.path));

  if (files.isEmpty) {
    stderr.writeln('No PNGs found in ${dir.path}');
    exit(1);
  }

  for (final file in files) {
    final decoded = img.decodePng(file.readAsBytesSync());
    if (decoded == null) {
      stderr.writeln('Could not decode ${file.path}');
      exit(1);
    }

    if (decoded.numChannels < 4) {
      stdout.writeln('${_name(file)}: already opaque, left alone');
      continue;
    }

    var translucent = 0;
    for (final pixel in decoded) {
      if (pixel.a < 255) translucent++;
    }

    // Compositing over white is a no-op when everything is opaque, and the
    // correct answer when it is not, so just always do it.
    final canvas = img.Image(
      width: decoded.width,
      height: decoded.height,
      numChannels: 3,
    )..clear(img.ColorRgb8(255, 255, 255));
    img.compositeImage(canvas, decoded);

    file.writeAsBytesSync(img.encodePng(canvas));

    final note = translucent == 0
        ? 'alpha dropped'
        : 'composited over white ($translucent translucent px)';
    stdout.writeln('${_name(file)}: $note');
  }
}

String _name(File f) => f.uri.pathSegments.last.padRight(24);
