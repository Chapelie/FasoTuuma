import 'package:flutter/material.dart';

import '../../../widgets/header_pattern_background.dart';

class ArtisanHeader extends StatelessWidget {
  const ArtisanHeader({super.key, this.bottomPadding = 56});

  final double bottomPadding;

  @override
  Widget build(BuildContext context) {
    final width = MediaQuery.sizeOf(context).width;
    final horizontalPadding = width * 0.041;

    return HeaderPatternBackground(
      bottomPadding: bottomPadding,
      child: Padding(
        padding: EdgeInsets.fromLTRB(
          horizontalPadding,
          MediaQuery.paddingOf(context).top > 0 ? 4 : 10,
          horizontalPadding,
          0,
        ),
        child: Text(
          'Tableau de bord artisan',
          style: TextStyle(
            fontSize: width * 0.042,
            fontWeight: FontWeight.w700,
            color: Colors.white,
          ),
        ),
      ),
    );
  }
}
