import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:nom_nom/features/login_page.dart';
import 'package:nom_nom/features/splash_page.dart';
import 'package:nom_nom/features/home/main_navigation.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  try {
    await Supabase.initialize(
      url: 'https://dvomqngagwnslomakahh.supabase.co',
      anonKey: 'sb_publishable_7PsDiW3IHXNfxsFAKjgQjQ_Y3q1oOmy',
    ).timeout(const Duration(seconds: 3));
  } catch (_) {
    // Tetap jalankan aplikasi meski inisialisasi awal tertunda atau offline.
  }

  runApp(const NomNomApp());
}

class NomNomApp extends StatelessWidget {
  const NomNomApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      home: SplashPage(
        nextPageBuilder: (_) {
          try {
            final session = Supabase.instance.client.auth.currentSession;
            return session != null
                ? const MainNavigation()
                : const LoginPage();
          } catch (_) {
            return const LoginPage();
          }
        },
      ),
    );
  }
}