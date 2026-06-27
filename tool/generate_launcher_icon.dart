import 'dart:io';
import 'dart:math' as math;

import 'package:image/image.dart' as img;

/// Génère un PNG 1024×1024 avec le logo agrandi pour l'icône launcher.
void main() {
  const size = 1024;
  const fillRatio = 0.78;

  final sourceBytes = File('assets/images/logo.png').readAsBytesSync();
  final source = img.decodeImage(sourceBytes);
  if (source == null) {
    stderr.writeln('Impossible de lire assets/images/logo.png');
    exit(1);
  }

  final bounds = _contentBounds(source);
  final cropped = img.copyCrop(
    source,
    x: bounds.left,
    y: bounds.top,
    width: bounds.width,
    height: bounds.height,
  );

  final target = math.min(size * fillRatio, size * fillRatio).round();
  final scale = target / math.max(cropped.width, cropped.height);
  final resized = img.copyResize(
    cropped,
    width: (cropped.width * scale).round(),
    height: (cropped.height * scale).round(),
    interpolation: img.Interpolation.cubic,
  );

  final canvas = img.Image(width: size, height: size, numChannels: 4);
  img.fill(canvas, color: img.ColorRgba8(0, 0, 0, 0));
  img.compositeImage(
    canvas,
    resized,
    dstX: (size - resized.width) ~/ 2,
    dstY: (size - resized.height) ~/ 2,
  );

  final out = File('assets/images/logo_launcher.png');
  out.writeAsBytesSync(img.encodePng(canvas));
  stdout.writeln('Généré: ${out.path} (${size}x$size, fill ${(fillRatio * 100).round()}%)');
}

({int left, int top, int width, int height}) _contentBounds(img.Image image) {
  var left = image.width;
  var top = image.height;
  var right = 0;
  var bottom = 0;

  for (var y = 0; y < image.height; y++) {
    for (var x = 0; x < image.width; x++) {
      final pixel = image.getPixel(x, y);
      if (_isContentPixel(pixel)) {
        left = math.min(left, x);
        top = math.min(top, y);
        right = math.max(right, x);
        bottom = math.max(bottom, y);
      }
    }
  }

  if (right < left || bottom < top) {
    return (left: 0, top: 0, width: image.width, height: image.height);
  }

  return (
    left: left,
    top: top,
    width: right - left + 1,
    height: bottom - top + 1,
  );
}

bool _isContentPixel(img.Pixel pixel) {
  if (pixel.a < 20) return false;
  // Ignore le fond noir du PNG source.
  if (pixel.r < 30 && pixel.g < 30 && pixel.b < 30) return false;
  return true;
}
