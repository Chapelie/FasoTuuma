import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';

/// Tuiles cartographiques.
List<Widget> buildMapLayers(BuildContext context) {
  return [
    TileLayer(
      urlTemplate:
          'https://{s}.basemaps.cartocdn.com/rastertiles/voyager/{z}/{x}/{y}{r}.png',
      subdomains: const ['a', 'b', 'c', 'd'],
      userAgentPackageName: 'com.example.doni',
      retinaMode: RetinaMode.isHighDensity(context),
      maxNativeZoom: 19,
      keepBuffer: 4,
      panBuffer: 2,
      fallbackUrl:
          'https://{s}.tile.openstreetmap.org/{z}/{x}/{y}.png',
    ),
  ];
}

/// Attribution cartes.
Widget? get mapAttribution {
  return const RichAttributionWidget(
    attributions: [
      TextSourceAttribution('OpenStreetMap contributors'),
      TextSourceAttribution('CARTO'),
    ],
  );
}
