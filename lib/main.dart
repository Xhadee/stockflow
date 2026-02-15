import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:intl/date_symbol_data_local.dart'; // <--- 1. Import indispensable
import 'config/router.dart';
import 'firebase_options.dart';

void main() async {
  // Indispensable pour l'initialisation asynchrone (Firebase, Intl, etc.)
  WidgetsFlutterBinding.ensureInitialized();

  // 2. Initialisation des formats de date (Français) pour éviter l'erreur LocaleDataException
  await initializeDateFormatting('fr_FR', null);

  // Initialisation de Firebase
  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );

  runApp(
    const ProviderScope(
      child: MyApp(),
    ),
  );
}

class MyApp extends ConsumerWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    // On récupère la configuration du router
    final router = ref.watch(routerProvider);

    return MaterialApp.router(
      debugShowCheckedModeBanner: false,
      title: 'StockFlow',
      theme: ThemeData(
        useMaterial3: true,
        colorSchemeSeed: const Color(0xFF18534F),
        visualDensity: VisualDensity.adaptivePlatformDensity,
        // Astuce : On peut forcer la police ici si besoin pour le look UX
      ),
      routerConfig: router,
    );
  }
}