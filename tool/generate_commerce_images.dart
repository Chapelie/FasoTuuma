import 'dart:io';

import 'package:image/image.dart' as img;

/// Génère des vignettes locales pour les commerces (mode hors-ligne).
void main() {
  const outDir = 'assets/images/commerces';
  Directory(outDir).createSync(recursive: true);

  final items = <_CommerceImageSpec>[
    _CommerceImageSpec(
      file: 'artisan_01.png',
      title: 'Garage Abdou',
      subtitle: 'Mécanicien',
      color: 0xFF455A64,
    ),
    _CommerceImageSpec(
      file: 'artisan_02.png',
      title: 'Couture Fatim',
      subtitle: 'Couturier',
      color: 0xFF8D6E63,
    ),
    _CommerceImageSpec(
      file: 'artisan_03.png',
      title: 'Coiffure Elite',
      subtitle: 'Coiffeur',
      color: 0xFF6A1B9A,
    ),
    _CommerceImageSpec(
      file: 'artisan_04.png',
      title: 'Electricite Pro',
      subtitle: 'Electricien',
      color: 0xFF1565C0,
    ),
    _CommerceImageSpec(
      file: 'artisan_05.png',
      title: 'Plomberie Saidou',
      subtitle: 'Plombier',
      color: 0xFF0277BD,
    ),
    _CommerceImageSpec(
      file: 'artisan_06.png',
      title: 'Soudure Issa',
      subtitle: 'Soudeur',
      color: 0xFFBF360C,
    ),
    _CommerceImageSpec(
      file: 'artisan_07.png',
      title: 'Mecanique Express',
      subtitle: 'Mecanicien',
      color: 0xFF37474F,
    ),
    _CommerceImageSpec(
      file: 'artisan_08.png',
      title: 'Coiffure Star',
      subtitle: 'Coiffeur',
      color: 0xFFAD1457,
    ),
    _CommerceImageSpec(
      file: 'artisan_09.png',
      title: 'Electricite Faso',
      subtitle: 'Electricien',
      color: 0xFFF57F17,
    ),
    _CommerceImageSpec(
      file: 'artisan_10.png',
      title: 'Couture Aminata',
      subtitle: 'Couturier',
      color: 0xFF6A1B9A,
    ),
    _CommerceImageSpec(
      file: 'artisan_11.png',
      title: 'Garage Central',
      subtitle: 'Mecanicien',
      color: 0xFF455A64,
    ),
    _CommerceImageSpec(
      file: 'artisan_12.png',
      title: 'Plomberie Rapide',
      subtitle: 'Plombier',
      color: 0xFF1565C0,
    ),
    _CommerceImageSpec(
      file: 'business_mecanique.png',
      title: 'Atelier mecanique',
      subtitle: 'Mecanicien',
      color: 0xFF546E7A,
    ),
    _CommerceImageSpec(
      file: 'business_soudeur.png',
      title: 'Atelier soudure',
      subtitle: 'Soudeur',
      color: 0xFFBF360C,
    ),
  ];

  for (final item in items) {
    final image = _render(item);
    final path = '$outDir/${item.file}';
    File(path).writeAsBytesSync(img.encodePng(image));
    stdout.writeln('Généré: $path');
  }
}

img.Image _render(_CommerceImageSpec spec) {
  const size = 512;
  final canvas = img.Image(width: size, height: size, numChannels: 4);
  final base = _colorFromArgb(spec.color);
  final dark = _darken(base, 0.22);
  final light = _lighten(base, 0.18);

  for (var y = 0; y < size; y++) {
    final t = y / size;
    final c = _lerpColor(dark, light, t);
    for (var x = 0; x < size; x++) {
      canvas.setPixel(x, y, c);
    }
  }

  final overlay = img.ColorRgba8(255, 255, 255, 28);
  for (var i = -size; i < size * 2; i += 36) {
    img.drawLine(
      canvas,
      x1: i,
      y1: 0,
      x2: i + size,
      y2: size,
      color: overlay,
    );
  }

  img.fillCircle(
    canvas,
    x: size ~/ 2,
    y: 190,
    radius: 88,
    color: img.ColorRgba8(255, 255, 255, 42),
  );

  img.drawString(
    canvas,
    spec.subtitle.toUpperCase(),
    font: img.arial24,
    x: 36,
    y: 300,
    color: img.ColorRgba8(255, 255, 255, 210),
  );
  img.drawString(
    canvas,
    _truncate(spec.title, 22),
    font: img.arial24,
    x: 36,
    y: 340,
    color: img.ColorRgb8(255, 255, 255),
  );
  img.drawString(
    canvas,
    'Faso Tuuma',
    font: img.arial24,
    x: 36,
    y: 430,
    color: img.ColorRgba8(255, 255, 255, 180),
  );

  return canvas;
}

img.ColorRgb8 _colorFromArgb(int argb) {
  return img.ColorRgb8(
    (argb >> 16) & 0xFF,
    (argb >> 8) & 0xFF,
    argb & 0xFF,
  );
}

img.ColorRgb8 _lerpColor(img.ColorRgb8 a, img.ColorRgb8 b, double t) {
  t = t.clamp(0.0, 1.0);
  return img.ColorRgb8(
    (a.r + (b.r - a.r) * t).round(),
    (a.g + (b.g - a.g) * t).round(),
    (a.b + (b.b - a.b) * t).round(),
  );
}

String _truncate(String value, int max) {
  if (value.length <= max) return value;
  return '${value.substring(0, max - 1)}…';
}

img.ColorRgb8 _darken(img.ColorRgb8 color, double amount) {
  return img.ColorRgb8(
    (color.r * (1 - amount)).round().clamp(0, 255),
    (color.g * (1 - amount)).round().clamp(0, 255),
    (color.b * (1 - amount)).round().clamp(0, 255),
  );
}

img.ColorRgb8 _lighten(img.ColorRgb8 color, double amount) {
  return img.ColorRgb8(
    (color.r + (255 - color.r) * amount).round().clamp(0, 255),
    (color.g + (255 - color.g) * amount).round().clamp(0, 255),
    (color.b + (255 - color.b) * amount).round().clamp(0, 255),
  );
}

class _CommerceImageSpec {
  const _CommerceImageSpec({
    required this.file,
    required this.title,
    required this.subtitle,
    required this.color,
  });

  final String file;
  final String title;
  final String subtitle;
  final int color;
}
