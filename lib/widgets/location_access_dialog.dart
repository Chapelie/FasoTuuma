import 'package:flutter/material.dart';

import '../models/user_location.dart';
import '../services/location_service.dart';

Future<void> showLocationAccessDialog(
  BuildContext context, {
  required LocationAccessStatus status,
}) async {
  if (status == LocationAccessStatus.granted ||
      status == LocationAccessStatus.denied) {
    return;
  }

  final isServiceDisabled = status == LocationAccessStatus.serviceDisabled;

  await showDialog<void>(
    context: context,
    builder: (context) => AlertDialog(
      title: Text(isServiceDisabled ? 'GPS désactivé' : 'Localisation refusée'),
      content: Text(
        isServiceDisabled
            ? 'Activez le GPS de votre téléphone pour voir les artisans autour de vous.'
            : 'Autorisez Faso Tuuma à accéder à votre position dans les paramètres de l\'application.',
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: const Text('Plus tard'),
        ),
        FilledButton(
          onPressed: () async {
            Navigator.of(context).pop();
            if (isServiceDisabled) {
              await LocationService.openLocationSettings();
            } else {
              await LocationService.openAppSettings();
            }
          },
          child: Text(isServiceDisabled ? 'Ouvrir GPS' : 'Paramètres'),
        ),
      ],
    ),
  );
}

String locationStatusMessage(LocationAccessStatus status) {
  return switch (status) {
    LocationAccessStatus.granted => 'Position localisée',
    LocationAccessStatus.denied =>
      'Autorisez la localisation pour utiliser « Autour de moi »',
    LocationAccessStatus.deniedForever =>
      'Localisation bloquée. Activez-la dans les paramètres.',
    LocationAccessStatus.serviceDisabled =>
      'Activez le GPS pour utiliser « Autour de moi »',
  };
}
