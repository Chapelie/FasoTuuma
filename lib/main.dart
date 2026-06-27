import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';

import 'core/theme/app_theme.dart';
import 'data/repositories/app_repository.dart';
import 'features/main/root_shell.dart';
import 'state/app_state.dart';
import 'services/voice_intent_service.dart';
import 'widgets/header_pattern_background.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Cache images adapté aux listes avec vignettes.
  PaintingBinding.instance.imageCache.maximumSize = 150;
  PaintingBinding.instance.imageCache.maximumSizeBytes = 48 << 20;

  SystemChrome.setSystemUIOverlayStyle(
    const SystemUiOverlayStyle(
      statusBarColor: Colors.transparent,
      statusBarIconBrightness: Brightness.light,
      statusBarBrightness: Brightness.dark,
    ),
  );

  final appState = AppState(AppRepository());

  runApp(
    ChangeNotifierProvider.value(
      value: appState,
      child: const FasoTuumaApp(),
    ),
  );

  // Chargement BD en arrière-plan — le splash s'affiche immédiatement.
  appState.init();

  // Précharge MiniLM (Android) + assets visuels en arrière-plan.
  VoiceIntentService.instance.init();

  // Précharge logo et motif header pour éviter un pic au premier affichage.
  WidgetsBinding.instance.addPostFrameCallback((_) {
    for (final path in [AppAssets.headerPattern, AppAssets.logo]) {
      AssetImage(path, bundle: rootBundle).resolve(const ImageConfiguration());
    }
  });
}

class FasoTuumaApp extends StatelessWidget {
  const FasoTuumaApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: AppAssets.appName,
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light,
      home: const RootShell(),
    );
  }
}
