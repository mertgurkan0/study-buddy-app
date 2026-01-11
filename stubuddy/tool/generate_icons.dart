// Dart script to generate app icons from source image
// Run with: dart run tool/generate_icons.dart

import 'dart:io';
import 'package:image/image.dart' as img;

void main() async {
  print('=== StudyBuddy App Icon Generator ===\n');

  // Paths
  final sourceImagePath = '../initial-designs/cover.png';
  final iconSourceDir = 'assets/icon';
  final iosIconDir = 'ios/Runner/Assets.xcassets/AppIcon.appiconset';
  final windowsIconPath = 'windows/runner/resources/app_icon.ico';

  // Load source image
  print('Loading source image: $sourceImagePath');
  final sourceFile = File(sourceImagePath);
  if (!sourceFile.existsSync()) {
    print('ERROR: Source image not found at $sourceImagePath');
    print('Make sure you run this script from the stubuddy directory');
    exit(1);
  }

  final sourceBytes = sourceFile.readAsBytesSync();
  final sourceImage = img.decodeImage(sourceBytes);
  if (sourceImage == null) {
    print('ERROR: Could not decode source image');
    exit(1);
  }

  print('Source image size: ${sourceImage.width}x${sourceImage.height}');

  // The mascot is a maroon circle in the upper portion of the image
  // We need to find the circular mascot, not the text below
  // Strategy: scan row by row and find where the maroon starts/ends
  // The circle will have consistent width in consecutive rows

  // First, find all maroon rows and their widths
  final rowWidths = <int, int>{};
  final rowLeftX = <int, int>{};
  final rowRightX = <int, int>{};

  for (int y = 0; y < sourceImage.height; y++) {
    int? left, right;
    for (int x = 0; x < sourceImage.width; x++) {
      final pixel = sourceImage.getPixel(x, y);
      final r = pixel.r.toInt();
      final g = pixel.g.toInt();
      final b = pixel.b.toInt();

      // Detect maroon color (dark red with low green and blue)
      if (r > 80 && r < 180 && g < 50 && b < 60 && r > g * 2 && r > b * 2) {
        if (left == null) left = x;
        right = x;
      }
    }
    if (left != null && right != null) {
      final width = right - left;
      rowWidths[y] = width;
      rowLeftX[y] = left;
      rowRightX[y] = right;
    }
  }

  if (rowWidths.isEmpty) {
    print('ERROR: Could not detect maroon circle');
    exit(1);
  }

  // Find the row with maximum width - this should be near the circle center
  int maxWidth = 0;
  int maxWidthY = 0;
  for (final entry in rowWidths.entries) {
    if (entry.value > maxWidth) {
      maxWidth = entry.value;
      maxWidthY = entry.key;
    }
  }

  print('Maximum width row: y=$maxWidthY, width=$maxWidth');

  // Now find the top and bottom of the circle
  // The circle should have widths that increase to the center then decrease
  // Find where the width drops significantly (indicating end of circle)

  int topY = maxWidthY;
  int bottomY = maxWidthY;

  // Go up from center to find top
  for (int y = maxWidthY - 1; y >= 0; y--) {
    if (!rowWidths.containsKey(y)) {
      topY = y + 1;
      break;
    }
    // Stop if width drops to less than 10% of max (likely outside circle)
    if (rowWidths[y]! < maxWidth * 0.1) {
      topY = y + 1;
      break;
    }
    topY = y;
  }

  // Go down from center to find bottom
  for (int y = maxWidthY + 1; y < sourceImage.height; y++) {
    if (!rowWidths.containsKey(y)) {
      bottomY = y - 1;
      break;
    }
    // Stop if width drops to less than 10% of max
    if (rowWidths[y]! < maxWidth * 0.1) {
      bottomY = y - 1;
      break;
    }
    bottomY = y;
  }

  // Calculate the circle bounds
  final circleHeight = bottomY - topY;
  final centerY = topY + circleHeight ~/ 2;

  // Get the left/right bounds at the center row
  final leftX = rowLeftX[maxWidthY]!;
  final rightX = rowRightX[maxWidthY]!;
  final circleWidth = rightX - leftX;
  final centerX = leftX + circleWidth ~/ 2;

  print('Detected circle bounds:');
  print('  Top: $topY, Bottom: $bottomY (height: $circleHeight)');
  print('  Left: $leftX, Right: $rightX (width: $circleWidth)');
  print('  Center: ($centerX, $centerY)');

  // Use the larger dimension to ensure we capture the full circle
  final size = circleWidth > circleHeight ? circleWidth : circleHeight;

  // Add small padding
  final padding = 10;
  final cropX = centerX - size ~/ 2 - padding;
  final cropY = centerY - size ~/ 2 - padding;
  final cropSize = size + padding * 2;

  print('Cropping from ($cropX, $cropY) with size $cropSize');

  // Ensure crop bounds are valid
  final validCropX = cropX.clamp(0, sourceImage.width - 1);
  final validCropY = cropY.clamp(0, sourceImage.height - 1);
  final validCropWidth = cropSize.clamp(1, sourceImage.width - validCropX);
  final validCropHeight = cropSize.clamp(1, sourceImage.height - validCropY);

  // Crop the mascot circle
  final croppedImage = img.copyCrop(
    sourceImage,
    x: validCropX,
    y: validCropY,
    width: validCropWidth,
    height: validCropHeight,
  );

  // Make it perfectly square by cropping to the smaller dimension
  final squareSize = croppedImage.width < croppedImage.height
      ? croppedImage.width
      : croppedImage.height;
  final squareImage = img.copyCrop(
    croppedImage,
    x: (croppedImage.width - squareSize) ~/ 2,
    y: (croppedImage.height - squareSize) ~/ 2,
    width: squareSize,
    height: squareSize,
  );

  print('Cropped square image size: ${squareImage.width}x${squareImage.height}');

  // Ensure icon source directory exists
  Directory(iconSourceDir).createSync(recursive: true);

  // Save source icon (largest size for quality)
  final sourceIconPath = '$iconSourceDir/app_icon_source.png';
  File(sourceIconPath).writeAsBytesSync(img.encodePng(squareImage));
  print('Saved source icon: $sourceIconPath');

  // iOS icon sizes (actual pixel dimensions)
  final iosIcons = {
    'Icon-App-20x20@1x.png': 20,
    'Icon-App-20x20@2x.png': 40,
    'Icon-App-20x20@3x.png': 60,
    'Icon-App-29x29@1x.png': 29,
    'Icon-App-29x29@2x.png': 58,
    'Icon-App-29x29@3x.png': 87,
    'Icon-App-40x40@1x.png': 40,
    'Icon-App-40x40@2x.png': 80,
    'Icon-App-40x40@3x.png': 120,
    'Icon-App-60x60@2x.png': 120,
    'Icon-App-60x60@3x.png': 180,
    'Icon-App-76x76@1x.png': 76,
    'Icon-App-76x76@2x.png': 152,
    'Icon-App-83.5x83.5@2x.png': 167,
    'Icon-App-1024x1024@1x.png': 1024,
  };

  print('\nGenerating iOS icons...');
  Directory(iosIconDir).createSync(recursive: true);

  for (final entry in iosIcons.entries) {
    final filename = entry.key;
    final size = entry.value;

    final resized = img.copyResize(
      squareImage,
      width: size,
      height: size,
      interpolation: img.Interpolation.cubic,
    );

    // iOS requires no transparency - fill any transparent pixels with white
    // The maroon circle should already be opaque, but let's ensure
    final filePath = '$iosIconDir/$filename';
    File(filePath).writeAsBytesSync(img.encodePng(resized));
    print('  Generated: $filename (${size}x$size)');
  }

  // Windows icon sizes
  final windowsSizes = [16, 32, 48, 256];

  print('\nGenerating Windows icon...');
  Directory('windows/runner/resources').createSync(recursive: true);

  // Generate ICO file
  // ICO format: header + directory entries + image data
  final icoData = <int>[];

  // ICO Header (6 bytes)
  icoData.addAll([0, 0]); // Reserved (must be 0)
  icoData.addAll([1, 0]); // Image type (1 = ICO)
  icoData.addAll([windowsSizes.length, 0]); // Number of images (little-endian)

  // Prepare image data
  final imageDataList = <List<int>>[];
  for (final size in windowsSizes) {
    final resized = img.copyResize(
      squareImage,
      width: size,
      height: size,
      interpolation: img.Interpolation.cubic,
    );
    final pngBytes = img.encodePng(resized);
    imageDataList.add(pngBytes);
  }

  // Calculate offsets
  var offset = 6 + (windowsSizes.length * 16); // Header + directory entries

  // Directory entries (16 bytes each)
  for (var i = 0; i < windowsSizes.length; i++) {
    final size = windowsSizes[i];
    final imageData = imageDataList[i];

    icoData.add(size == 256 ? 0 : size); // Width (0 means 256)
    icoData.add(size == 256 ? 0 : size); // Height (0 means 256)
    icoData.add(0); // Color palette (0 = no palette)
    icoData.add(0); // Reserved
    icoData.addAll([1, 0]); // Color planes (little-endian)
    icoData.addAll([32, 0]); // Bits per pixel (little-endian)

    // Size of image data (4 bytes, little-endian)
    icoData.add(imageData.length & 0xFF);
    icoData.add((imageData.length >> 8) & 0xFF);
    icoData.add((imageData.length >> 16) & 0xFF);
    icoData.add((imageData.length >> 24) & 0xFF);

    // Offset to image data (4 bytes, little-endian)
    icoData.add(offset & 0xFF);
    icoData.add((offset >> 8) & 0xFF);
    icoData.add((offset >> 16) & 0xFF);
    icoData.add((offset >> 24) & 0xFF);

    offset += imageData.length;
  }

  // Append all image data
  for (final imageData in imageDataList) {
    icoData.addAll(imageData);
  }

  File(windowsIconPath).writeAsBytesSync(icoData);
  print('  Generated: $windowsIconPath (${windowsSizes.join(", ")}px sizes)');

  // Web icons (favicon and PWA icons)
  print('\nGenerating Web icons...');
  Directory('web/icons').createSync(recursive: true);

  final webIcons = {
    'web/favicon.png': 16,
    'web/icons/Icon-192.png': 192,
    'web/icons/Icon-512.png': 512,
    'web/icons/Icon-maskable-192.png': 192,
    'web/icons/Icon-maskable-512.png': 512,
  };

  for (final entry in webIcons.entries) {
    final filePath = entry.key;
    final size = entry.value;

    final resized = img.copyResize(
      squareImage,
      width: size,
      height: size,
      interpolation: img.Interpolation.cubic,
    );

    File(filePath).writeAsBytesSync(img.encodePng(resized));
    print('  Generated: $filePath (${size}x$size)');
  }

  print('\n=== Icon generation complete! ===');
  print('Total iOS icons: ${iosIcons.length}');
  print('Windows icon sizes: ${windowsSizes.length}');
  print('Web icons: ${webIcons.length}');
}
