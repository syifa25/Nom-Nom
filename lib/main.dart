import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:nom_nom/features/login_page.dart';
import 'package:nom_nom/features/splash_page.dart';
import 'package:nom_nom/features/home/main_navigation.dart';
import 'package:nom_nom/theme/app_colors.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  await AppThemeController.loadTheme();

  try {
    await Supabase.initialize(
      url: 'https://dvomqngagwnslomakahh.supabase.co',
      anonKey: 'sb_publishable_7PsDiW3IHXNfxsFAKjgQjQ_Y3q1oOmy',
    ).timeout(const Duration(seconds: 3));
  } catch (_) {}

  runApp(const NomNomApp());
}

class NomNomApp extends StatelessWidget {
  const NomNomApp({super.key});

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<AppThemeOption>(
      valueListenable: AppThemeController.currentTheme,
      builder: (context, activeTheme, _) {
        return MaterialApp(
          debugShowCheckedModeBanner: false,
          theme: ThemeData(
            useMaterial3: true,
            scaffoldBackgroundColor: AppColors.bgPage,
            colorScheme: ColorScheme.fromSeed(
              seedColor: AppColors.coral,
              primary: AppColors.coral,
              surface: AppColors.cardBg,
              onSurface: AppColors.textPrimary,
            ),
          ),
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
      },
    );
  }
}